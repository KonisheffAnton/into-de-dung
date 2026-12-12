extends RefCounted
class_name BattleV09BT

## Веса — эвристика выбора, не боевые формулы. Последствия считает настоящая очередь.
enum Policy { BALANCED, AGGRESSIVE, CONTROL }


static func candidates(session: BattleDemoSession, actor: UnitState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if session == null or actor == null or actor.rules_version != 9 or not actor.is_alive(): return result
	if session.context == null or session.context.is_busy() or session.context.is_faulted(): return result
	var units: Array[UnitState] = session.board.get_alive_units()
	units.sort_custom(func(a: UnitState, b: UnitState) -> bool: return a.id < b.id)
	var loadout: Dictionary = (session as BattleCoreReactionsSession).actor_loadouts.get(actor.id, {}) if session is BattleCoreReactionsSession else {}
	var attack_id: StringName = loadout.get("attack_id", &"demo_strike")
	# Как команда, читаем дальность без прогрева живого кэша.
	var source := session.board.get_unit_by_id(actor.id)
	if source == null: return result
	var reach := _ordinary_reach(source)
	if session.state.is_summon(actor.id) and actor.creature_kind == &"undead": attack_id = MageDeckRules.RAISED_ATTACK
	for target: UnitState in units:
		if not actor.is_hostile_to(target): continue
		if not _in_range(source, target, attack_id, reach): continue
		var intent := BattleAIIntent.new()
		intent.kind = BattleAIIntent.Kind.ATTACK
		intent.actor_id = actor.id
		intent.target_id = target.id
		intent.attack_definition_id = attack_id
		_append(result, intent, AttackCommand.new(actor.id, target.id, actor.cell, target.cell, attack_id, session.context.get_revision()), session.context)
	for ability_id: StringName in BattleV09Actions.ids(actor):
		if ability_id == &"safe_retreat":
			# Отход после основного действия сохраняет наступление и не создаёт вечное кайтирование.
			if actor.action_resources.get_main_left() > 0: continue
			for direction: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
				var destination: Vector2i = actor.cell + direction
				if not _safe_cell(session, actor.cell, destination): continue
				var path: Array[Vector2i] = [actor.cell, destination]
				_add_class(result, session, actor, ability_id, [], path)
		elif ability_id in [&"unit.raise_shields", &"unit.fortify"]:
			_add_class(result, session, actor, ability_id, [])
		elif ability_id in [&"attack:v09_sweep", &"attack:v09_volley"]:
			_add_series(result, session, source, units, ability_id, reach)
		else:
			var attack := StringName(String(ability_id).trim_prefix("attack:")) if String(ability_id).begins_with("attack:") else &""
			for target: UnitState in units:
				if attack != &"" and not _in_range(source, target, attack, reach): continue
				if ClassV09Kit.is_support(ability_id) and source != target and not _aligned(source, target): continue
				var ids: Array[int] = [target.id]
				_add_class(result, session, actor, ability_id, ids)
	return result


static func _aligned(actor: UnitState, target: UnitState) -> bool:
	return actor.cell.x == target.cell.x or actor.cell.y == target.cell.y


static func _in_range(actor: UnitState, target: UnitState, attack: StringName, ordinary: float) -> bool:
	if not _aligned(actor, target): return false
	var reach := 1.0 if WarriorKit.is_skill(attack) else ClassV09Kit.reach(attack, ordinary)
	return not is_finite(reach) or _distance(actor, target) <= reach


static func _ordinary_reach(actor: UnitState) -> float:
	if actor.stats == null or actor.stats.get_script() != StatsBag or not actor.stats.snapshot_runtime_valid(): return NAN
	return actor.stats.snapshot_value_unchecked(StatTypes.StatType.ATTACK_RANGE)


static func _add_series(result: Array[Dictionary], session: BattleDemoSession, actor: UnitState,
		units: Array[UnitState], ability: StringName, ordinary: float) -> void:
	var volley := ability == &"attack:v09_volley"
	var attack := ClassV09Kit.VOLLEY if volley else ClassV09Kit.SWEEP
	var aligned: Array[UnitState] = []
	for target: UnitState in units:
		if not actor.is_hostile_to(target) or not _in_range(actor, target, attack, ordinary): continue
		aligned.append(target)
	for target: UnitState in aligned:
		_add_class(result, session, actor, ability, [target.id])
		# Вторая цель Залпа может закрывать первую. Не отбрасываем пары после
		# отказа одиночного выстрела и сохраняем оба порядка обхода по ID.
		for other: UnitState in aligned:
			if other == target or (volley and _distance(target, other) != 1): continue
			_add_class(result, session, actor, ability, [target.id, other.id])


static func _distance(a: UnitState, b: UnitState) -> int:
	return absi(a.cell.x - b.cell.x) + absi(a.cell.y - b.cell.y)


static func _append(result: Array[Dictionary], intent: BattleAIIntent, command: Command, context: ActionContext) -> void:
	if command != null and command.validate(context) == &"": result.append({"intent": intent, "command": command})


static func _add_class(result: Array[Dictionary], session: BattleDemoSession, actor: UnitState, ability_id: StringName, targets: Array[int], path: Array[Vector2i] = []) -> void:
	var intent := BattleAIIntent.new()
	intent.kind = BattleAIIntent.Kind.CLASS_ACTION
	intent.actor_id = actor.id
	intent.ability_id = ability_id
	intent.target_ids = targets.duplicate()
	intent.path = path.duplicate()
	_append(result, intent, BattleV09Actions.command(session.context, actor.id, ability_id, targets, path), session.context)


static func choose(session: BattleDemoSession, actor: UnitState, policy: Policy = Policy.BALANCED,
		cancel: Semaphore = null) -> BattleAIIntent:
	if cancel != null and cancel.try_wait(): return null
	var best: BattleAIIntent = null
	var best_score: float = 0.0
	var options := candidates(session, actor)
	if cancel != null and cancel.try_wait(): return null
	# Ограничиваем число одновременно живущих клонов, но оцениваем все варианты.
	var share := options.size() > 1 and BattleExecutionWorker.can_transfer(session)
	var batch: Array[ForecastSimulation.Prepared] = []
	for index: int in options.size():
		if batch.is_empty():
			batch = _prepare_batch(session, options, index, share)
		# Отмена возможна только у фоновой подсказки. Частичный выбор не возвращаем.
		if cancel != null and cancel.try_wait():
			for unused: ForecastSimulation.Prepared in batch: ForecastSimulation.discard_prepared(unused)
			return null
		var candidate: Dictionary = options[index]
		var forecast := ForecastSimulation._run_for_ai(batch.pop_front())
		if forecast.status != ActionReceipt.APPLIED: continue
		var score: float = _score(session, actor, candidate.intent, forecast, policy)
		# Стабильный порядок кандидатов разрешает равенство без RNG и без runtime-ссылок в intent.
		if score > best_score:
			best_score = score
			best = candidate.intent
	return best


# В batch попадают только собственные команды candidates на штатном графе.
# До конца подготовки нет ни submit, ни оценки, ни выхода из вызова владельца.
static func _prepare_batch(session: BattleDemoSession, options: Array[Dictionary], start: int,
		share: bool) -> Array[ForecastSimulation.Prepared]:
	var first := ForecastSimulation.prepare(session.context, session._queue, options[start].command, true)
	var result: Array[ForecastSimulation.Prepared] = [first]
	if not share or first.reason != &"" or first.snapshot == null: return result
	for index: int in range(start + 1, mini(start + 8, options.size())):
		var command: Command = options[index].command
		if command.get_script() not in [AttackCommand, MoveCommand, GuardCommand, RaiseShieldsCommand,
				ClassV09SupportCommand, ClassV09EffectCommand]: break
		result.append(ForecastSimulation._prepare_captured(session.context, session._queue, command, first.snapshot, true))
	return result


static func _score(session: BattleDemoSession, actor: UnitState, intent: BattleAIIntent, forecast: ForecastSimulation, policy: Policy) -> float:
	var hp_weight: float = 14.0 if policy == Policy.AGGRESSIVE else 10.0
	var control_weight: float = 2.0 if policy == Policy.CONTROL else 1.0
	var defense_weight: float = 0.5 if policy == Policy.AGGRESSIVE else 1.0
	var score: float = 0.0
	for id: int in forecast.units_before:
		var unit: UnitState = session.board.get_unit_by_id(id)
		if unit == null: continue
		var before: Dictionary = forecast.units_before[id]
		var after: Dictionary = forecast.units_after.get(id, {"alive": false, "hp": 0})
		var enemy: bool = actor.is_hostile_to(unit)
		var sign_value: float = 1.0 if enemy else -1.0
		if bool(before.alive) and not bool(after.alive):
			score += 1000.0 if enemy else -1200.0
			score += sign_value * float(before.hp) * hp_weight
			continue
		if not bool(before.alive): continue
		score += sign_value * (float(before.hp) - float(after.hp)) * hp_weight
		score += sign_value * (float(before.get("armor_current", 0)) - float(after.get("armor_current", 0))) * 3.0
		# Поглощённый удар тоже продвигает бой: конечная защита и движение прикрывающего исчерпываются.
		score += sign_value * maxf(0.0, _barrier(before) - _barrier(after)) * 3.0
		if enemy: score += maxf(0.0, float(before.move - after.move))
		score += sign_value * (_harm(after) - _harm(before)) * control_weight
		score += sign_value * (_imbalance(after) - _imbalance(before)) * 5.0
		if not enemy and _threatened(session, unit):
			score += (_protection(after) - _protection(before)) * defense_weight
		if id == actor.id:
			score -= float(before.main - after.main)
			score -= maxf(0.0, float(before.move - after.move)) * 0.1
			if intent.ability_id == &"safe_retreat":
				score += float(_adjacent_threats(session, actor, before.cell) - _adjacent_threats(session, actor, after.cell)) * 8.0
	for event: Dictionary in forecast.events:
		if event.get("kind") != &"class_effects_changed": continue
		var unit: UnitState = session.board.get_unit_by_id(event.target_unit_id)
		if unit == null or not forecast.units_after.get(unit.id, {}).get("alive", false): continue
		if actor.is_hostile_to(unit):
			if MeleeThreat.has_reactions(unit) and not ClassV09Effects.blinded(event.before) and ClassV09Effects.blinded(event.after): score += 12.0 * control_weight
		elif _threatened(session, unit):
			score += float(ClassV09Effects.impact_reduction(event.after) - ClassV09Effects.impact_reduction(event.before)) * 5.0 * defense_weight
	if intent.ability_id == &"unit.cover" and not intent.target_ids.is_empty():
		var target: UnitState = session.board.get_unit_by_id(intent.target_ids[0])
		var before: Dictionary = forecast.units_before[actor.id]
		if target != null and _threatened(session, target) and int(before.combat_perks.mode) != CombatPerksState.Mode.COVER:
			score += floorf(float(before.move) / 2.0) * 12.0 * defense_weight
	# Защитные ходы не могут навсегда заменить наступление двух последних бойцов.
	if intent.ability_id in [&"unit.raise_shields", &"unit.cover", &"unit.fortify"] and session is BattleTacticalSession:
		if (session as BattleTacticalSession).round_number % 2 == 0: return 0.0
	return score


static func _harm(value: Dictionary) -> float:
	var elemental: Dictionary = value.get("elemental", {})
	var control: Dictionary = value.get("control", {})
	var bleeding: Dictionary = value.get("bleeding", {})
	var poison: float = 0.0
	for layer: Dictionary in elemental.get("poison_queue", []): poison += float(layer.get("numerator", 0))
	return (float(elemental.get("burning_stacks", 0)) * 8.0 + poison * 5.0
		+ float(bleeding.get("stacks", 0)) * 6.0
		+ minf(1.0, float(elemental.get("frozen_turns", 0))) * 30.0
		+ float(control.get("stunned_turns", 0)) * 30.0
		+ float(control.get("entangled_turns", 0)) * 12.0)


static func _protection(value: Dictionary) -> float:
	var protection: Dictionary = value.get("armor_state", {}).get("protection_v09", {})
	var result: float = 0.0
	if protection.get("raised", {}).get("active", false): result += 18.0
	return result


static func _imbalance(value: Dictionary) -> float:
	return float(value.get("balance", 0)) / maxf(1.0, float(value.get("balance_max", 1)))


static func _barrier(value: Dictionary) -> float:
	var protection: Dictionary = value.get("armor_state", {}).get("protection_v09", {})
	var result: float = 0.0
	for layer: Dictionary in protection.get("shield_layers", []): result += float(layer.remaining)
	# Остаток привязанной группы уже не защищает от следующей самостоятельной команды.
	var raised: Dictionary = protection.get("raised", {})
	if raised.get("active", false): result += float(raised.remaining)
	return result


static func _threatened(session: BattleDemoSession, unit: UnitState) -> bool:
	for other: UnitState in session.board.get_alive_units():
		if not unit.is_hostile_to(other): continue
		if AttackReachCheck.inspect_spatial_cells(session.board, other.cell, other.faction, unit.cell, other.get_stat(StatTypes.StatType.ATTACK_RANGE)) == &"": return true
	return false


static func _adjacent_threats(session: BattleDemoSession, actor: UnitState, cell: Vector2i) -> int:
	var result: int = 0
	for other: UnitState in session.board.get_alive_units():
		if actor.is_hostile_to(other) and absi(other.cell.x - cell.x) + absi(other.cell.y - cell.y) == 1: result += 1
	return result


static func _safe_cell(session: BattleDemoSession, from: Vector2i, destination: Vector2i) -> bool:
	if not session.board.is_in_bounds(destination) or not session.board.is_terrain_walkable(destination) or session.board.is_occupied(destination): return false
	if session.board.get_terrain(destination) in [TerrainType.Type.DEEP_ACID, TerrainType.Type.VOID]: return false
	if session.board.get_height_steps(from) - session.board.get_height_steps(destination) > 2: return false
	if session.state.environment != null:
		if session.state.environment.collapse.get("marked", []).has(destination) or not session.state.environment.fire_at(destination).is_empty(): return false
	return true
