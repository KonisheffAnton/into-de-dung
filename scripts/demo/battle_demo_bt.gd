extends RefCounted
class_name BattleDemoBT

## Малое дерево выбора держит порядок поведения явным, а команды остаются единственным исполнителем.
## Эвристика толчка намеренно не является полным preview: она только приоритизирует цель.

var _nodes: Array[Callable] = []
var _session: BattleDemoSession
var _actor: UnitState
var _troglodyte_target_id: int = 0
var _v09_policy: BattleV09BT.Policy = BattleV09BT.Policy.BALANCED


func _init(v09_policy: BattleV09BT.Policy = BattleV09BT.Policy.BALANCED) -> void:
	_v09_policy = v09_policy
	_nodes = [_escape_collapse, _class_guard, _reaction_guard, _attack, _summon, _advance, _wait]

func _class_loadout() -> Dictionary:
	if _actor == null or not _session is BattleCoreReactionsSession: return {}
	return (_session as BattleCoreReactionsSession).actor_loadouts.get(_actor.id, {})

func _class_guard() -> BattleAIIntent:
	if _class_loadout().get("class_id", &"") != &"shieldbearer": return null
	# Защита чередуется с наступлением, поэтому последний защитник не стоит бесконечно.
	if (_session as BattleTacticalSession).round_number % 2 == 0: return null
	var nearby := false
	for target: UnitState in _session.board.get_alive_units():
		if _actor.is_hostile_to(target) and MeleeThreat.threatens(_session.context, _actor, target): nearby = true
	if not nearby or RaiseShieldsCommand.new(_actor.id, _session.context.get_revision()).validate(_session.context) != &"": return null
	var result := BattleAIIntent.new()
	result.kind = BattleAIIntent.Kind.RAISE_SHIELDS
	result.actor_id = _actor.id
	return result

func _attack_ids(target: UnitState) -> Array[StringName]:
	var loadout := _class_loadout()
	var ordinary: StringName = loadout.get("attack_id", &"demo_strike")
	if _session.state.deck != null and _session.state.is_summon(_actor.id) and _actor.creature_kind == &"undead": ordinary = MageDeckRules.RAISED_ATTACK
	var result: Array[StringName] = []
	if loadout.get("class_id", &"") == &"fighter": result.append(WarriorKit.CLEAVE)
	if loadout.get("class_id", &"") == &"archer" and target.control != null and target.control.entangled_turns == 0 and not ControlRules.immune_to(target, &"entangle"):
		result.append(&"entangling_strike")
	if ControlRules.has_stunning_strike(_actor) and target.control != null and target.control.stunned_turns == 0 and not ControlRules.immune_to(target, &"stun"):
		result.append(&"stunning_strike")
		if loadout.is_empty() and _session.context.get_attack_rules().get_definition(&"stunning_strike") != null: return result
	result.append(ordinary)
	return result

func _collapse_danger(cell: Vector2i) -> bool:
	return _session != null and _session.state != null and _session.state.environment != null and _session.state.environment.collapse.get("marked", []).has(cell)

func _movement_provider(board: BattleBoard) -> GridDataProvider:
	var provider := board.make_spatial_data_provider(_actor)
	var traversable := provider.is_walkable
	# Игроку разрешён намеренный вход, но BT не выбирает самоубийство или транзит через жидкость.
	provider.is_walkable = func(cell: Vector2i) -> bool:
		return board.get_terrain(cell) != TerrainType.Type.DEEP_ACID and bool(traversable.call(cell))
	return provider

func _escape_collapse() -> BattleAIIntent:
	if _actor == null or not _collapse_danger(_actor.cell) or ControlRules.action_reason(_actor, true) != &"": return null
	var finder := GridPathfinder.new()
	var board := _session.board
	finder.configure(board.get_bounds(), _movement_provider(board), 1, &"spatial_move_v1")
	var best: Array[Vector2i] = []
	var best_cost := INF
	# Равная цена разрешается порядком y/x; BT не расходует RNG окружения.
	for y: int in board.height:
		for x: int in board.width:
			var cell := Vector2i(x, y)
			if _collapse_danger(cell) or board.is_occupied(cell) or not board.is_terrain_walkable(cell) or not _session.state.environment.fire_at(cell).is_empty(): continue
			var path := finder.find_path(_actor.cell, cell)
			if path.size() < 2 or _has_large_drop(board, path): continue
			var cost := _path_cost(board, path)
			if cost > _actor.move_points_left or cost >= best_cost: continue
			if MoveCommand.new(_actor.id, path, _session.context.get_revision()).validate(_session.context) != &"": continue
			best = path
			best_cost = cost
	if best.is_empty(): return null
	var result := BattleAIIntent.new()
	result.kind = BattleAIIntent.Kind.MOVE
	result.actor_id = _actor.id
	result.path = best
	return result

func _reaction_guard() -> BattleAIIntent:
	if _session == null or not MeleeThreat.has_reactions(_actor) or not _actor.can_attack(): return null
	# Чередование с обычным BT не оставляет двух последних защитников в вечной стойке.
	if _session is BattleTacticalSession and (_session as BattleTacticalSession).round_number % 2 == 0: return null
	var ally: UnitState = null
	var enemy_near := false
	for unit: UnitState in _session.board.get_alive_units():
		if _actor.is_hostile_to(unit) and MeleeThreat.threatens(_session.context, _actor, unit): enemy_near = true
		if MeleeThreat.cover_eligible(_session.context, _actor, unit) and (ally == null or unit.id < ally.id): ally = unit
	if ally == null and not enemy_near: return null
	var mode := CombatPerksState.Mode.COVER if ally != null else CombatPerksState.Mode.OPPORTUNIST
	var target_id := ally.id if ally != null else 0
	if MeleeThreat.has_counterattack(_actor) and enemy_near and (not MeleeThreat.has_tank(_actor) or (_session is BattleTacticalSession and (_session as BattleTacticalSession).round_number % 4 == 3)):
		mode = CombatPerksState.Mode.COUNTERATTACK
		target_id = 0
	if GuardCommand.new(_actor.id, _session.context.get_revision(), mode, target_id).validate(_session.context) != &"": return null
	var result := BattleAIIntent.new()
	result.kind = BattleAIIntent.Kind.GUARD
	result.actor_id = _actor.id
	result.target_id = target_id
	result.reaction_mode = mode
	return result


func decide(session: BattleDemoSession, actor: UnitState, prepared: BattleAIIntent = null) -> BattleAIIntent:
	_session = session
	_actor = actor
	_troglodyte_target_id = _nearest_enemy_id() if TroglodyteKit.owns(actor) else 0
	var nodes: Array[Callable] = [_cannibalize, _attack, _advance, _wait]
	if not TroglodyteKit.owns(actor): nodes = _nodes
	if actor != null and actor.rules_version == 9 and not BattleV09Actions.ids(actor).is_empty():
		nodes = [_escape_collapse, _v09_action.bind(prepared), _summon, _advance, _wait]
	if TrogKit.owns(actor): nodes = [_escape_collapse, _trog_scavenge, _trog_remains, _trog_position, _attack, _trog_advance, _wait]
	for node in nodes:
		var candidate: BattleAIIntent = node.call()
		if candidate != null:
			_session = null
			_actor = null
			return candidate
	_session = null
	_actor = null
	return BattleAIIntent.new()


func _v09_action(prepared: BattleAIIntent) -> BattleAIIntent:
	# Только этот узел допускает результат преждевременной оценки. Приоритет
	# выхода из обрушения и порядок остальных ветвей остаются у живого BT.
	if prepared != null and prepared.actor_id == _actor.id and _v09_policy == BattleV09BT.Policy.BALANCED:
		return prepared
	return BattleV09BT.choose(_session, _actor, _v09_policy)

func _trog_scavenge() -> BattleAIIntent:
	for ability: StringName in [TrogKit.DIG_BONES, TrogKit.DIG_CORPSES]:
		if ability == TrogKit.DIG_CORPSES and not _trog_needs_fresh(): continue
		if TrogScavengeCommand.new(_actor.id, ability, _session.context.get_revision()).validate(_session.context) != &"": continue
		var result := BattleAIIntent.new()
		result.kind = BattleAIIntent.Kind.TROG_SCAVENGE
		result.actor_id = _actor.id
		result.ability_id = ability
		return result
	return null

func _trog_needs_fresh() -> bool:
	return TrogKit.tier(_actor) < 3 or _actor.vitals.get_hp() < _actor.get_stat(StatTypes.StatType.HP_MAX) or TrogKit.current_armor(_session.state.get_owner(_actor.id)) < TrogKit.armor_max(3)

func _trog_move_to(goals: Array[Vector2i]) -> BattleAIIntent:
	if not _actor.can_attack() or _actor.move_points_left <= 0.0 or ControlRules.action_reason(_actor, true) != &"": return null
	var board := _session.board
	var finder := GridPathfinder.new()
	finder.configure(board.get_bounds(), _movement_provider(board), 1, &"spatial_move_v1")
	var best: Array[Vector2i] = []
	var best_cost := INF
	for goal: Vector2i in goals:
		if board.is_occupied(goal) or not board.is_terrain_walkable(goal) or _collapse_danger(goal): continue
		if _session.state.environment != null and not _session.state.environment.fire_at(goal).is_empty(): continue
		var full := finder.find_path(_actor.cell, goal)
		if full.size() < 2 or _has_large_drop(board, full): continue
		var cost := _path_cost(board, full)
		if cost >= best_cost: continue
		var path := _affordable_prefix(board, full, _actor.move_points_left)
		if path.size() < 2 or _collapse_danger(path[-1]): continue
		if MoveCommand.new(_actor.id, path, _session.context.get_revision()).validate(_session.context) != &"": continue
		best = path; best_cost = cost
	if best.is_empty(): return null
	var result := BattleAIIntent.new()
	result.kind = BattleAIIntent.Kind.MOVE; result.actor_id = _actor.id; result.path = best
	return result

func _trog_remains() -> BattleAIIntent:
	if _session.state.environment == null: return null
	var goals: Array[Vector2i] = []
	var records := _session.state.environment.corpses.duplicate(true)
	records.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.id) < int(b.id))
	for record: Dictionary in records:
		if record.remains == "fresh" and not _trog_needs_fresh(): continue
		if record.remains == "bones" and TrogKit.bone_plan(_session.state.get_owner(_actor.id), 1).is_empty(): continue
		if not goals.has(record.cell): goals.append(record.cell)
	return _trog_move_to(goals)

func _trog_position() -> BattleAIIntent:
	if TrogKit.tier(_actor) != 0: return null
	var nearest := _session.board.get_unit_by_id(_nearest_enemy_id())
	if nearest == null: return null
	var delta := nearest.cell - _actor.cell
	if absi(delta.x) + absi(delta.y) >= 2 and _attack() != null: return null
	var goals: Array[Vector2i] = []
	for y: int in _session.board.height:
		for x: int in _session.board.width:
			var cell := Vector2i(x, y)
			var distance := absi(cell.x - nearest.cell.x) + absi(cell.y - nearest.cell.y)
			if distance != 2 or AttackReachCheck.inspect_spatial_cells(_session.board, cell, _actor.faction, nearest.cell, 2.0) != &"": continue
			var threatened := false
			for enemy: UnitState in _session.board.get_alive_units():
				if _actor.is_hostile_to(enemy) and absi(cell.x - enemy.cell.x) + absi(cell.y - enemy.cell.y) < 2: threatened = true; break
			if not threatened: goals.append(cell)
	return _trog_move_to(goals)

func _trog_advance() -> BattleAIIntent:
	return _advance() if TrogKit.tier(_actor) > 0 else null


func _attack() -> BattleAIIntent:
	if _session == null or _actor == null or not _actor.can_attack():
		return null
	var context := _session.context
	if context == null or context.is_busy() or context.is_faulted():
		return null
	var board := _session.board
	var valid: Array[Dictionary] = []
	for target in board.get_alive_units():
		if target == null or not _actor.is_hostile_to(target) or (TroglodyteKit.owns(_actor) and target.id != _troglodyte_target_id):
			continue
		# Только команда решает доступность умения; cooldown оставляет обычную атаку запасным выбором.
		for definition_id: StringName in _attack_ids(target):
			if context.get_attack_rules().get_definition(definition_id) == null: continue
			var command := AttackCommand.new(_actor.id, target.id, _actor.cell, target.cell, definition_id, context.get_revision())
			if command.validate(context) != &"": continue
			valid.append({"target": target, "push": _push_toward_void(target), "hp": target.vitals.get_hp(), "definition_id": definition_id})
			break
	if valid.is_empty():
		return null
	valid.sort_custom(_attack_less)
	var chosen: UnitState = valid[0]["target"]
	var result := BattleAIIntent.new()
	result.kind = BattleAIIntent.Kind.ATTACK
	result.actor_id = _actor.id
	result.target_id = chosen.id
	result.attack_definition_id = valid[0]["definition_id"]
	return result


func _attack_less(a: Dictionary, b: Dictionary) -> bool:
	if bool(a["push"]) != bool(b["push"]):
		return bool(a["push"])
	if float(a["hp"]) != float(b["hp"]):
		return float(a["hp"]) < float(b["hp"])
	var ac: UnitState = a["target"]
	var bc: UnitState = b["target"]
	if ac.cell.y != bc.cell.y:
		return ac.cell.y < bc.cell.y
	if ac.cell.x != bc.cell.x:
		return ac.cell.x < bc.cell.x
	return ac.id < bc.id


func _push_toward_void(target: UnitState) -> bool:
	var balance := target.vitals.get_balance() + _actor.get_stat(StatTypes.StatType.IMPACT_POWER)
	var maximum := target.get_stat(StatTypes.StatType.BALANCE_MAX)
	if not is_finite(balance) or not is_finite(maximum) or balance < maximum:
		return false
	var direction := target.cell - _actor.cell
	if direction.x != 0:
		direction = Vector2i(signi(direction.x), 0)
	else:
		direction = Vector2i(0, signi(direction.y))
	var landing := target.cell + direction
	return not _session.board.is_in_bounds(landing) or _session.board.get_terrain(landing) in [TerrainType.Type.VOID, TerrainType.Type.DEEP_ACID] or _collapse_danger(landing)


func _advance() -> BattleAIIntent:
	if _session == null or _actor == null or not _actor.can_attack():
		return null
	var context := _session.context
	var board := _session.board
	if context == null or board == null or context.is_busy() or context.is_faulted() or _actor.move_points_left <= 0.0:
		return null
	var finder := GridPathfinder.new()
	finder.configure(board.get_bounds(), _movement_provider(board), 1, &"spatial_move_v1")
	var candidates: Array[Dictionary] = []
	for target in board.get_alive_units():
		if target == null or not _actor.is_hostile_to(target) or (TroglodyteKit.owns(_actor) and target.id != _troglodyte_target_id):
			continue
		for offset in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var goal: Vector2i = target.cell + offset
			if not board.is_in_bounds(goal) or board.occupant_at(goal) != null or not _attack_height_eligible(board, goal, target.cell):
				continue
			var full_path := finder.find_path(_actor.cell, goal)
			if full_path.size() < 2 or _has_large_drop(board, full_path):
				continue
			var affordable := _affordable_prefix(board, full_path, _actor.move_points_left)
			if affordable.size() < 2:
				continue
			var endpoint: Vector2i = affordable[affordable.size() - 1]
			# Прогресс измеряется по найденному пути: обход стены может временно удалять от цели.
			if endpoint == _actor.cell: continue
			if _collapse_danger(endpoint): continue
			candidates.append({"path": affordable, "cost": _path_cost(board, full_path), "goal": goal, "target_id": target.id})
	if candidates.is_empty():
		return null
	candidates.sort_custom(_advance_less)
	var chosen: Array[Vector2i] = candidates[0]["path"]
	var command := MoveCommand.new(_actor.id, chosen, context.get_revision())
	if command.validate(context) != &"":
		return null
	var result := BattleAIIntent.new()
	result.kind = BattleAIIntent.Kind.MOVE
	result.actor_id = _actor.id
	result.path = chosen.duplicate()
	return result


func _advance_less(a: Dictionary, b: Dictionary) -> bool:
	if float(a["cost"]) != float(b["cost"]):
		return float(a["cost"]) < float(b["cost"])
	var ac: Vector2i = a["goal"]
	var bc: Vector2i = b["goal"]
	if ac.y != bc.y:
		return ac.y < bc.y
	if ac.x != bc.x:
		return ac.x < bc.x
	return int(a["target_id"]) < int(b["target_id"])


func _attack_height_eligible(board: BattleBoard, from: Vector2i, target: Vector2i) -> bool:
	return absi(board.get_height_steps(from) - board.get_height_steps(target)) < 2


func _has_large_drop(board: BattleBoard, path: Array[Vector2i]) -> bool:
	for index in range(1, path.size()):
		if board.get_height_steps(path[index - 1]) - board.get_height_steps(path[index]) > 2:
			return true
	return false


func _affordable_prefix(board: BattleBoard, full_path: Array[Vector2i], budget: float) -> Array[Vector2i]:
	var result: Array[Vector2i] = [full_path[0]]
	var spent := 0.0
	var provider := board.make_spatial_data_provider(_actor)
	for index in range(1, mini(full_path.size(), MoveCommand.MAX_PATH_CELLS)):
		var edge := SpatialRules.inspect_edge(provider, full_path[index - 1], full_path[index])
		if edge.reason != &"": break
		var cost := edge.cost
		if spent + cost > budget:
			break
		spent += cost
		result.append(full_path[index])
	# Недостаток ресурса может оставить хвост на союзнике-транзите; такой
	# endpoint нельзя передать команде как остановку.
	while result.size() > 1 and not provider.cell_can_stop(result[result.size() - 1]):
		result.pop_back()
	return result


func _path_cost(board: BattleBoard, path: Array[Vector2i]) -> float:
	var total := 0.0
	var provider := board.make_spatial_data_provider(_actor)
	for i in range(1, path.size()):
		var edge := SpatialRules.inspect_edge(provider, path[i - 1], path[i])
		if edge.reason != &"": return INF
		total += edge.cost
	return total


func _wait() -> BattleAIIntent:
	var result := BattleAIIntent.new()
	result.actor_id = _actor.id if _actor != null else UnitId.NONE
	return result

func _summon() -> BattleAIIntent:
	var battle := _session as BattleTacticalSession
	if battle == null or _actor == null or battle.context == null: return null
	var item := battle.summoning_item(_actor.id)
	if item == null: return null
	var action := item.get_use_action()
	if action == null or action.get_kind() != ItemUseAction.Kind.SUMMON_ADJACENT: return null
	for cell in battle.summoning_cells(_actor.id):
		if _collapse_danger(cell): continue
		# Сначала дешёвый отказ: при исчерпанном main не снимаем весь мир для каждой клетки.
		if action.hint_reason(battle.context, _actor.id, item.get_item_instance_id(), cell) != &"": continue
		# Подходящего кандидата подтверждаем, сохраняя выбор BT при повреждённом runtime.
		if action.availability_reason(battle.context, _actor.id, item.get_item_instance_id(), cell) != &"": continue
		var intent := BattleAIIntent.new()
		intent.kind = BattleAIIntent.Kind.SUMMON
		intent.actor_id = _actor.id
		intent.item_id = item.get_item_instance_id()
		intent.cell = cell
		return intent
	return null

func _nearest_enemy_id() -> int:
	var targets: Array[UnitState] = []
	for unit: UnitState in _session.board.get_alive_units():
		if _actor.is_hostile_to(unit): targets.append(unit)
	targets.sort_custom(func(a: UnitState, b: UnitState) -> bool:
		var da := absi(a.cell.x - _actor.cell.x) + absi(a.cell.y - _actor.cell.y)
		var db := absi(b.cell.x - _actor.cell.x) + absi(b.cell.y - _actor.cell.y)
		if da != db: return da < db
		if a.vitals.get_hp() != b.vitals.get_hp(): return a.vitals.get_hp() < b.vitals.get_hp()
		return a.id < b.id)
	return targets[0].id if not targets.is_empty() else 0

func _cannibalize() -> BattleAIIntent:
	if _session.state.environment == null or not _actor.can_attack() or _actor.vitals.get_hp() >= _actor.get_stat(StatTypes.StatType.HP_MAX): return null
	var corpses := _session.state.environment.corpses.duplicate(true)
	corpses.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.id < b.id)
	for corpse: Dictionary in corpses:
		var delta: Vector2i = corpse.cell - _actor.cell
		if corpse.remains != "fresh" or absi(delta.x) + absi(delta.y) > 1: continue
		if CannibalizeCommand.new(_actor.id, corpse.id, _session.context.get_revision()).validate(_session.context) != &"": continue
		var result := BattleAIIntent.new()
		result.kind = BattleAIIntent.Kind.CANNIBALIZE
		result.actor_id = _actor.id; result.corpse_id = corpse.id
		return result
	return null
