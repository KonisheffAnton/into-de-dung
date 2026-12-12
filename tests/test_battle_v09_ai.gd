extends "res://tests/test_battle_v09_session.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BATTLE V09 AI: " + label)


func _enemy_fixture(class_id: StringName, selected: StringName, seed_value: int) -> Dictionary:
	var source: HeroHubState = HeroHubState.create_v09(seed_value)
	if source == null: return {}
	var party: Array[int] = []
	for ally_class: StringName in [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]:
		if ally_class == class_id or party.size() == HeroHubState.MAX_PARTY: continue
		var hero: HeroProgression = _hero(source, ally_class)
		if hero != null: party.append(hero.id)
	if party.size() != HeroHubState.MAX_PARTY: return {}
	source.party.assign(party)
	source.mage_deck.host_hero_id = party[0]
	if HeroHubState.from_dict(source.to_dict()) == null: return {}
	var source_before: Dictionary = source.to_dict()
	var started: ExpeditionTransitionResult = ExpeditionTransitions.apply(source, "start")
	if not started.is_ok() or started.profile == null: return {}
	var bundle: Dictionary = HeroHubBattleFactory.create(started.profile)
	if bundle.is_empty(): return {}
	var session: BattleCoreReactionsSession = bundle.session
	var actor: UnitState = null
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.ENEMY and unit.archetype_id == class_id:
			actor = unit
			break
	if actor == null:
		session.close(); return {}
	actor.combat_perks = HeroV09BattleSetup.perks_for(class_id, selected)
	if actor.combat_perks == null:
		session.close(); return {}
	var clock: BattleAbilityState = session.state.abilities
	clock.serials = [1, 2]
	clock.ended = [1, 1]
	clock.team = Faction.Type.ENEMY
	clock.stage = "active"
	clock.mage_allowed = false
	session.state.deck.mulligan_done = true
	session.phase = BattleTacticalSession.Phase.ENEMY_TURN
	session._enemy_ids.assign([actor.id])
	session._enemy_index = 0
	session._enemy_actions = 0
	check(BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(),
		"enemy V9 factory graph has valid active clock and full snapshot: " + String(class_id))
	return {"session": session, "actor": actor, "source": source, "source_before": source_before}


func _player(session: BattleCoreReactionsSession) -> UnitState:
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.PLAYER and unit.is_alive(): return unit
	return null


func _attack_rules_copy_contract() -> void:
	var actor_id: int = 4000000000000000001
	var target_id: int = 7000000000000000001
	var source := AttackRules.new([actor_id], [{"actor_unit_id": actor_id, "target_unit_id": target_id}], [])
	var copied: AttackRules = source.copy()
	check(source.validate() == &"" and copied.validate() == &"" and source.allows(actor_id, target_id)
		and copied.allows(actor_id, target_id), "AttackRules preserves exact large integer ids and permits an unadmitted target")
	var duplicate := AttackRules.new([actor_id], [
		{"actor_unit_id": actor_id, "target_unit_id": target_id},
		{"actor_unit_id": actor_id, "target_unit_id": target_id}], [])
	check(duplicate.validate() == &"attack/invalid_rules", "AttackRules rejects duplicate pairs with large ids")
	if copied._pairs.size() == 1:
		copied._pairs[0]["target_unit_id"] = target_id - 1
	check(source.allows(actor_id, target_id) and not source.allows(actor_id, target_id - 1)
		and copied.allows(actor_id, target_id - 1), "AttackRules copy pair mutations stay independent")
	if source._pairs.size() == 1:
		source._pairs[0]["target_unit_id"] = float(target_id)
	var rejected_copy: AttackRules = source.copy()
	check(rejected_copy.validate() == &"attack/invalid_rules" and copied.validate() == &""
		and copied.allows(actor_id, target_id - 1), "AttackRules revalidates raw pair type corruption on copy")
	var string_name_key := AttackRules.new([actor_id], [{&"actor_unit_id": actor_id, "target_unit_id": target_id}], [])
	var float_id := AttackRules.new([actor_id], [{"actor_unit_id": actor_id, "target_unit_id": float(target_id)}], [])
	check(string_name_key.validate() == &"attack/invalid_rules" and float_id.validate() == &"attack/invalid_rules",
		"AttackRules rejects StringName keys and floating point ids")


func _two_players(session: BattleCoreReactionsSession) -> Array[UnitState]:
	var result: Array[UnitState] = []
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.PLAYER and unit.is_alive():
			result.append(unit)
			if result.size() == 2: break
	return result


func _place_line(session: BattleCoreReactionsSession, actor: UnitState, front: UnitState, rear: UnitState = null) -> bool:
	var board: BattleBoard = session.board
	for y: int in range(2, board.height - 2):
		for x: int in range(2, board.width - 4):
			var actor_cell := Vector2i(x, y)
			var front_cell := actor_cell + Vector2i.RIGHT
			var rear_cell := front_cell + Vector2i.RIGHT
			var escape_cell := actor_cell + Vector2i.LEFT
			var cells: Array[Vector2i] = [actor_cell, front_cell, rear_cell, escape_cell]
			var clear: bool = true
			for cell: Vector2i in cells:
				if board.get_terrain(cell) != TerrainType.Type.FLOOR or board.get_height_steps(cell) != 0 or board.occupant_at(cell) != null:
					clear = false
					break
			if not clear: continue
			if not session.state.environment.fire_at(escape_cell).is_empty() or session.state.environment.collapse.get("marked", []).has(escape_cell): continue
			if not board.move_unit(actor, actor_cell) or not board.move_unit(front, front_cell): return false
			return true if rear == null else board.move_unit(rear, rear_cell)
	return false


func _place_isolated_pair(session: BattleCoreReactionsSession, actor: UnitState, target: UnitState) -> bool:
	var board: BattleBoard = session.board
	for y: int in range(2, board.height - 2):
		for x: int in range(2, board.width - 3):
			var actor_cell := Vector2i(x, y)
			var target_cell := actor_cell + Vector2i.RIGHT
			if board.get_terrain(actor_cell) != TerrainType.Type.FLOOR or board.get_terrain(target_cell) != TerrainType.Type.FLOOR: continue
			if board.get_height_steps(actor_cell) != 0 or board.get_height_steps(target_cell) != 0: continue
			if board.occupant_at(actor_cell) != null or board.occupant_at(target_cell) != null: continue
			var isolated: bool = true
			for other: UnitState in session.units:
				if other == actor or other == target or other.faction != Faction.Type.PLAYER: continue
				if absi(other.cell.x - actor_cell.x) + absi(other.cell.y - actor_cell.y) <= 3:
					isolated = false
					break
			if not isolated: continue
			return board.move_unit(actor, actor_cell) and board.move_unit(target, target_cell)
	return false


func _candidate_legality() -> void:
	var classes: Array[StringName] = [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]
	var choices: int = 0
	for class_id: StringName in classes:
		for selected: StringName in ClassV09Catalog.random_pool(class_id):
			choices += 1
			var fixture: Dictionary = _enemy_fixture(class_id, selected, 91000 + choices)
			check(not fixture.is_empty(), "factory creates selected enemy " + String(selected))
			if fixture.is_empty(): continue
			var session: BattleCoreReactionsSession = fixture.session
			var actor: UnitState = fixture.actor
			var target: UnitState = _player(session)
			var placed: bool = target != null and _place_pair(session, actor, target)
			check(placed, "selected enemy can face a player on level floor: " + String(selected))
			if not placed:
				session.close(); continue
			var candidates: Array[Dictionary] = BattleV09BT.candidates(session, actor)
			_compare_targets(session, actor, candidates)
			check(not candidates.is_empty(), "selected enemy has at least an ordinary legal action: " + String(selected))
			var legal: bool = true
			for candidate: Dictionary in candidates:
				var intent: BattleAIIntent = candidate.get("intent")
				var command: Command = candidate.get("command")
				if intent == null or command == null or command.validate(session.context) != &"" or intent.actor_id != actor.id:
					legal = false
					break
				if intent.kind == BattleAIIntent.Kind.CLASS_ACTION and not BattleV09Actions.ids(actor).has(intent.ability_id):
					legal = false
					break
			check(legal, "all BT candidates are valid commands owned by the selected enemy: " + String(selected))
			check(fixture.source.to_dict() == fixture.source_before, "BT candidate enumeration leaves source profile untouched")
			session.close()
	check(choices == 15, "all fifteen random selections crossed the enemy factory and BT candidate boundary")


# Независимый полный перебор старого варианта проверяет и состав, и порядок для ничьих.
func _compare_targets(session: BattleCoreReactionsSession, actor: UnitState, candidates: Array[Dictionary]) -> void:
	var units := session.board.get_alive_units()
	units.sort_custom(func(a: UnitState, b: UnitState) -> bool: return a.id < b.id)
	var expected: Array = []
	var actual: Array = []
	var attack: StringName = session.actor_loadouts.get(actor.id, {}).get("attack_id", &"demo_strike")
	for target: UnitState in units:
		if not actor.is_hostile_to(target): continue
		var command := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, attack, session.context.get_revision())
		if command.validate(session.context) == &"": expected.append([attack, target.id])
	for ability: StringName in BattleV09Actions.ids(actor):
		if not String(ability).begins_with("attack:") and not ClassV09Kit.is_support(ability): continue
		for target: UnitState in units:
			var ids: Array[int] = [target.id]
			var single := BattleV09Actions.command(session.context, actor.id, ability, ids)
			if single != null and single.validate(session.context) == &"": expected.append([ability, ids])
			if ability not in [&"attack:v09_sweep", &"attack:v09_volley"] or not actor.is_hostile_to(target): continue
			for other: UnitState in units:
				if other == target or not actor.is_hostile_to(other): continue
				var pair: Array[int] = [target.id, other.id]
				var series := BattleV09Actions.command(session.context, actor.id, ability, pair)
				if series != null and series.validate(session.context) == &"": expected.append([ability, pair])
	for candidate: Dictionary in candidates:
		var intent: BattleAIIntent = candidate.intent
		if intent.kind == BattleAIIntent.Kind.ATTACK: actual.append([intent.attack_definition_id, intent.target_id])
		elif String(intent.ability_id).begins_with("attack:") or ClassV09Kit.is_support(intent.ability_id):
			actual.append([intent.ability_id, intent.target_ids])
	check(actual == expected, "ordered BT targets equal exhaustive command validation: " + String(actor.archetype_id))


func _compare_previews(session: BattleCoreReactionsSession, candidates: Array[Dictionary]) -> void:
	var supported := BattleExecutionWorker.can_transfer(session)
	var packets := BattleV09BT._prepare_batch(session, candidates, 0, supported)
	check(supported and packets.size() > 1, "production graph admits grouped preparation")
	if packets.size() > 1:
		check(packets[0].snapshot == packets[1].snapshot and packets[0].context != packets[1].context
			and packets[0].context.get_rng() != packets[1].context.get_rng() and packets[0].queue != packets[1].queue
			and packets[0].cloned_state != packets[1].cloned_state, "only input snapshot shared between prepared choices")
	for index: int in packets.size():
		var grouped := ForecastSimulation.run_prepared(packets[index])
		var single := ForecastSimulation.run_prepared(ForecastSimulation.prepare(session.context, session._queue, candidates[index].command, true))
		var ai_packet := ForecastSimulation.prepare(session.context, session._queue, candidates[index].command, true)
		var ai_result := ForecastSimulation._run_for_ai(ai_packet)
		check(grouped.status == single.status and grouped.reason == single.reason and grouped.events == single.events
			and grouped.units_before == single.units_before and grouped.units_after == single.units_after
			and grouped.rng_after == single.rng_after and grouped.counters_after == single.counters_after
			and grouped.snapshot_before == single.snapshot_before and grouped.snapshot_after == single.snapshot_after
			and grouped.admission_after == single.admission_after, "grouped choice equals individual submit %d" % index)
		check(ai_result.status == single.status and ai_result.reason == single.reason and ai_result.events == single.events
			and ai_result.units_before == single.units_before and ai_result.units_after == single.units_after
			and ai_result.items == single.items and ai_result.corpses_before == single.corpses_before
			and ai_result.corpses_after == single.corpses_after,
			"BT choice fields equal full preview %d" % index)
		check(ai_result.snapshot_before.is_empty() and ai_result.snapshot_after.is_empty()
			and ai_result.admission_before.is_empty() and ai_result.admission_after.is_empty()
			and ai_result.rng_after.is_empty() and ai_result.counters_after.is_empty()
			and ai_result.steps.is_empty(), "BT choice omits non-scoring DTOs %d" % index)
		check(ForecastSimulation._run_for_ai(ai_packet).reason == &"preview/request_consumed", "BT packet is single-use %d" % index)
		check(ForecastSimulation.run_prepared(packets[index]).reason == &"preview/request_consumed", "grouped packet is single-use")
	var fallback := BattleV09BT._prepare_batch(session, candidates, 0, false)
	check(fallback.size() == 1, "unsupported graph retains one capture per choice")
	for packet: ForecastSimulation.Prepared in fallback: ForecastSimulation.discard_prepared(packet)


func _volley_and_pure_choice() -> void:
	var fixture: Dictionary = _enemy_fixture(&"archer", &"attack:v09_volley", 92101)
	check(not fixture.is_empty(), "enemy Archer Volley fixture exists")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var players: Array[UnitState] = _two_players(session)
	var placed: bool = players.size() == 2 and _place_line(session, actor, players[0], players[1])
	check(placed, "Volley has a live front target and a rear target in the same line")
	if not placed:
		session.close(); return
	var before: Dictionary = _snapshot(session)
	var rng_before: Dictionary = session.context.get_rng().to_dict().duplicate(true)
	var counters_before: Dictionary = session.context.simulation_counters()
	var allocator_before: int = UnitId.get_counter()
	var found: bool = false
	var candidates := BattleV09BT.candidates(session, actor)
	_compare_targets(session, actor, candidates)
	_compare_previews(session, candidates)
	for candidate: Dictionary in candidates:
		var intent: BattleAIIntent = candidate.intent
		if intent.kind == BattleAIIntent.Kind.CLASS_ACTION and intent.ability_id == &"attack:v09_volley" and intent.target_ids == [players[0].id, players[1].id]:
			found = true
			break
	check(found, "Volley candidate targets the living front unit before the rear unit")
	var first: BattleAIIntent = BattleV09BT.choose(session, actor)
	var second: BattleAIIntent = BattleV09BT.choose(session, actor)
	check(first != null and second != null and first.kind == second.kind and first.ability_id == second.ability_id
		and first.target_id == second.target_id and first.target_ids == second.target_ids and first.path == second.path,
		"BT choice repeats deterministically on the same factory battle")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before
		and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator_before,
		"candidate generation and two choices preserve snapshot, RNG, counters and allocator")
	session.close()


func _no_main_choices() -> void:
	var kick_fixture: Dictionary = _enemy_fixture(&"fighter", &"attack:warrior_kick", 92201)
	check(not kick_fixture.is_empty(), "enemy Fighter Kick fixture exists")
	if not kick_fixture.is_empty():
		var kick_session: BattleCoreReactionsSession = kick_fixture.session
		var fighter: UnitState = kick_fixture.actor
		var target: UnitState = _player(kick_session)
		var placed: bool = target != null and _place_pair(kick_session, fighter, target)
		check(placed, "Fighter faces a player before no-main Kick")
		if placed:
			fighter.action_resources._set_for_refill(0, 0)
			fighter.move_points_left = 2.0
			var intent: BattleAIIntent = BattleV09BT.choose(kick_session, fighter)
			check(intent != null and intent.kind == BattleAIIntent.Kind.CLASS_ACTION and intent.ability_id == &"attack:warrior_kick",
				"no-main Fighter chooses its movement-funded Kick")
		kick_session.close()
	var retreat_fixture: Dictionary = _enemy_fixture(&"rogue", &"attack:v09_throw", 92202)
	check(not retreat_fixture.is_empty(), "enemy Rogue Retreat fixture exists")
	if not retreat_fixture.is_empty():
		var retreat_session: BattleCoreReactionsSession = retreat_fixture.session
		var rogue: UnitState = retreat_fixture.actor
		var target: UnitState = _player(retreat_session)
		var placed: bool = target != null and _place_line(retreat_session, rogue, target)
		check(placed, "Rogue has an adjacent threat and a safe escape cell")
		if placed:
			rogue.action_resources._set_for_refill(0, 0)
			rogue.move_points_left = 3.0
			var intent: BattleAIIntent = BattleV09BT.choose(retreat_session, rogue)
			check(intent != null and intent.kind == BattleAIIntent.Kind.CLASS_ACTION and intent.ability_id == &"safe_retreat",
				"no-main Rogue chooses Safe Retreat from a neighboring threat")
		retreat_session.close()


func _finite_enemy_turn() -> void:
	var fixture: Dictionary = _enemy_fixture(&"fighter", &"attack:warrior_kick", 92301)
	check(not fixture.is_empty(), "finite enemy-turn Fighter fixture exists")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = _player(session)
	var placed: bool = target != null and _place_pair(session, actor, target)
	check(placed, "Fighter has an adjacent player for ordinary attack then Kick")
	if not placed:
		session.close(); return
	var applied: int = 0
	var kept_after_first: bool = false
	var calls: int = 0
	for call_index: int in 30:
		if session._enemy_index >= session._enemy_ids.size() or session.phase != BattleTacticalSession.Phase.ENEMY_TURN: break
		calls = call_index + 1
		var receipt: ActionReceipt = session.step_enemy()
		if receipt != null and receipt.status == ActionReceipt.APPLIED:
			applied += 1
			if applied == 1: kept_after_first = session._enemy_index == 0
	check(kept_after_first and applied >= 2, "successful V9 attack keeps the same actor for a second funded action")
	check(session._enemy_index >= session._enemy_ids.size() or session.phase != BattleTacticalSession.Phase.ENEMY_TURN,
		"enemy with ordinary attack and Kick terminates its actor turn within thirty calls (calls=%d)" % calls)
	check(fixture.source.to_dict() == fixture.source_before, "executed enemy turn leaves source hub profile untouched")
	session.close()


func _no_zero_benefit_wet() -> void:
	var fixture: Dictionary = _enemy_fixture(&"mage", &"unit.wet", 92401)
	check(not fixture.is_empty(), "enemy Mage Wet fixture exists")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = _player(session)
	var placed: bool = target != null and _place_pair(session, actor, target)
	check(placed, "Mage faces a fresh dry player")
	if placed:
		var intent: BattleAIIntent = BattleV09BT.choose(session, actor)
		check(intent != null and not (intent.kind == BattleAIIntent.Kind.CLASS_ACTION and intent.ability_id == &"unit.wet"),
			"Mage does not choose zero-benefit Wet over an available ordinary attack")
	session.close()


func _fully_absorbed_attack_is_progress() -> void:
	var fixture: Dictionary = _enemy_fixture(&"mage", &"unit.wet", 92402)
	check(not fixture.is_empty(), "shield depletion Mage fixture exists")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = _player(session)
	var placed: bool = target != null and _place_isolated_pair(session, actor, target)
	check(placed, "shield depletion isolates one adjacent player within Mage range")
	if not placed:
		session.close(); return
	var shield: Dictionary = BalanceV09Protection.add_shield(target.armor.protection_v09, session.state.abilities.serials[Faction.Type.PLAYER])
	check(shield.get("reason") == &"", "selected player receives a valid five-point V9 protection layer")
	if shield.get("reason") != &"":
		session.close(); return
	target.armor.protection_v09 = shield.after
	var arrow_paid: Dictionary = ClassV09State.paid(actor.combat_perks.class_v09, &"attack:v09_fire_arrow", 1)
	check(not arrow_paid.is_empty(), "fixed Fire Arrow is cooling from the prior own serial")
	if arrow_paid.is_empty():
		session.close(); return
	actor.combat_perks.class_v09 = arrow_paid
	actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 1.0)
	actor.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	actor.move_points_left = 0.0
	var before: Dictionary = _snapshot(session)
	check(not before.is_empty() and BalanceV09ProtectionWriter.total(target.armor.protection_v09) == 5
		and ClassV09Kit.clock_valid(arrow_paid, session.state.abilities.serials[Faction.Type.ENEMY]),
		"full snapshot accepts a five-point shield and low-A Mage with Fire Arrow on valid cooldown")
	var rng_before: Dictionary = session.context.get_rng().to_dict().duplicate(true)
	var counters_before: Dictionary = session.context.simulation_counters()
	var allocator_before: int = UnitId.get_counter()
	var ordinary_command: Command = null
	var ordinary_count: int = 0
	for candidate: Dictionary in BattleV09BT.candidates(session, actor):
		var option: BattleAIIntent = candidate.intent
		if option.kind == BattleAIIntent.Kind.ATTACK:
			ordinary_count += 1
			if option.target_id == target.id: ordinary_command = candidate.command
	check(ordinary_count == 1 and ordinary_command != null,
		"only the one shielded player is in ordinary Mage range")
	if ordinary_command == null:
		session.close(); return
	var ordinary_forecast: ForecastSimulation = ForecastSimulation.run(session.context, session._queue, ordinary_command)
	var target_before: Dictionary = ordinary_forecast.units_before.get(target.id, {})
	var target_after: Dictionary = ordinary_forecast.units_after.get(target.id, {})
	var only_shield_changed: bool = false
	for event: Dictionary in ordinary_forecast.events:
		if event.get("kind") == &"protection_v09_changed" and event.get("operation") == &"shield_hit" and event.get("target_unit_id") == target.id:
			only_shield_changed = BalanceV09ProtectionWriter.total(event.after) < BalanceV09ProtectionWriter.total(event.before)
			break
	check(ordinary_forecast.status == ActionReceipt.APPLIED and not target_before.is_empty() and not target_after.is_empty()
		and target_after.hp == target_before.hp and target_after.armor_current == target_before.armor_current
		and target_after.balance == target_before.balance and target_after.cell == target_before.cell
		and target_after.elemental == target_before.elemental and target_after.bleeding == target_before.bleeding
		and target_after.control == target_before.control and only_shield_changed,
		"reference ordinary hit has zero HP, ordinary armor, balance and status effect; only shield depletes")
	var chosen: BattleAIIntent = BattleV09BT.choose(session, actor)
	var attack_chosen: bool = chosen != null and chosen.kind == BattleAIIntent.Kind.ATTACK and chosen.target_id == target.id
	check(attack_chosen, "BT chooses the only ordinary fire attack that consumes finite shield")
	if not attack_chosen:
		session.close(); return
	var command: Command = AttackCommand.new(actor.id, target.id, actor.cell, target.cell,
		chosen.attack_definition_id, session.context.get_revision())
	check(command != null, "chosen shield-consuming attack maps to its real command")
	if command == null:
		session.close(); return
	var forecast: ForecastSimulation = ForecastSimulation.run(session.context, session._queue, command)
	var shield_spent: bool = false
	for event: Dictionary in forecast.events:
		if event.get("kind") == &"protection_v09_changed" and event.get("operation") == &"shield_hit" and event.get("target_unit_id") == target.id:
			shield_spent = BalanceV09ProtectionWriter.total(event.after) < BalanceV09ProtectionWriter.total(event.before)
			break
	check(forecast.status == ActionReceipt.APPLIED and shield_spent,
		"chosen attack's real forecast applies and decreases the target shield")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before
		and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator_before,
		"shield-progress choice and forecast preserve live snapshot, RNG, counters and allocator")
	session.close()


func _cooling_selected_attack() -> void:
	var fixture: Dictionary = _enemy_fixture(&"archer", &"attack:v09_push_shot", 92501)
	check(not fixture.is_empty(), "enemy Archer cooldown fixture exists")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = _player(session)
	var placed: bool = target != null and _place_pair(session, actor, target)
	check(placed, "cooling Archer has a legal ordinary target")
	if not placed:
		session.close(); return
	var paid: Dictionary = ClassV09State.paid(actor.combat_perks.class_v09, &"attack:v09_push_shot", 1)
	check(not paid.is_empty(), "selected Push Shot stores cooldown after prior own serial")
	if paid.is_empty():
		session.close(); return
	actor.combat_perks.class_v09 = paid
	check(actor.action_resources.get_main_left() == 1 and ClassV09Kit.clock_valid(paid, session.state.abilities.serials[Faction.Type.ENEMY])
		and not _snapshot(session).is_empty(), "next own serial has fresh main and valid cooling class DTO")
	var ordinary: bool = false
	var selected_attack: bool = false
	for candidate: Dictionary in BattleV09BT.candidates(session, actor):
		var intent: BattleAIIntent = candidate.intent
		if intent.kind == BattleAIIntent.Kind.ATTACK and intent.target_id == target.id: ordinary = true
		if intent.kind == BattleAIIntent.Kind.CLASS_ACTION and intent.ability_id == &"attack:v09_push_shot": selected_attack = true
	check(ordinary and not selected_attack, "cooling selected attack disappears while ordinary attack remains legal")
	session.close()


func _execution_worker_parity() -> void:
	var fixture: Dictionary = _enemy_fixture(&"fighter", &"attack:warrior_kick", 92502)
	check(not fixture.is_empty(), "enemy worker Fighter fixture exists")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = _player(session)
	var placed: bool = target != null and _place_pair(session, actor, target)
	check(placed, "worker Fighter faces a player on open level floor")
	if not placed:
		session.close(); return
	actor.action_resources._set_for_refill(0, 0)
	actor.move_points_left = 2.0
	session.state.environment.collapse = {"turn":0,"marked":[]}
	var before: Dictionary = _snapshot(session)
	var rng_before: Dictionary = session.context.get_rng().to_dict().duplicate(true)
	var counters_before: Dictionary = session.context.simulation_counters()
	var allocator_before: int = UnitId.get_counter()
	var intent: BattleAIIntent = BattleDemoBT.new().decide(session, actor)
	check(intent != null and intent.kind == BattleAIIntent.Kind.CLASS_ACTION and intent.ability_id == &"attack:warrior_kick",
		"same-state BT selects movement-funded Kick for worker parity")
	if intent == null or intent.kind != BattleAIIntent.Kind.CLASS_ACTION:
		session.close(); return
	var command: Command = BattleV09Actions.command(session.context, actor.id, intent.ability_id, intent.target_ids, intent.path)
	check(command != null and command.validate(session.context) == &"", "BT decision builds a valid canonical Kick command")
	if command == null:
		session.close(); return
	var forecast: ForecastSimulation = ForecastSimulation.run(session.context, session._queue, command)
	check(forecast.status == ActionReceipt.APPLIED, "worker reference forecast applies: " + String(forecast.reason))
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before
		and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator_before,
		"BT choice and isolated reference forecast leave live graph unchanged")
	var worker := BattleExecutionWorker.new()
	var started: bool = worker.start(session, &"step_enemy", [])
	check(started and worker.is_started(), "actual BattleExecutionWorker starts step_enemy on owned V9 graph")
	if not started:
		session.close(); return
	var completed: Dictionary = worker.take_finished(true)
	var receipt: ActionReceipt = completed.get("result")
	check(not completed.is_empty() and not completed.get("sync_fallback", false) and completed.get("session") == session
		and receipt != null and receipt.status == ActionReceipt.APPLIED,
		"worker joins a real thread with an applied enemy action and no fallback")
	if receipt != null:
		check(receipt.status == forecast.status and receipt.reason == forecast.reason
			and receipt.get_events() == forecast.events and receipt.get_steps() == forecast.steps,
			"worker receipt, events and steps match the same-state BT forecast")
	check(_snapshot(session) == forecast.snapshot_after and session.context.get_rng().to_dict() == forecast.rng_after
		and session.context.simulation_counters() == forecast.counters_after and UnitId.get_counter() == allocator_before,
		"worker full snapshot, RNG, counters and allocator match the isolated forecast")
	check(not worker.is_started() and worker.take_finished().is_empty(), "worker completion transfers exactly once")
	session.close()


func _prepared_enemy_choice() -> void:
	var fixture := _enemy_fixture(&"archer", &"attack:v09_volley", 92101)
	check(not fixture.is_empty(), "enemy planning fixture")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var players := _two_players(session)
	if players.size() != 2 or not _place_line(session, actor, players[0], players[1]):
		check(false, "planning line")
		session.close()
		return
	session.state.environment.collapse = {"turn": 0, "marked": []}
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var expected := BattleDemoBT.new().decide(session, actor)
	check(expected != null and expected.kind == BattleAIIntent.Kind.CLASS_ACTION, "ordinary BT has a candidate")
	var command := BattleV09Actions.command(session.context, actor.id, expected.ability_id, expected.target_ids, expected.path)
	var reference := ForecastSimulation.run(session.context, session._queue, command)
	check(reference.status == ActionReceipt.APPLIED, "ordinary isolated choice applies")
	session.begin_presentation_capture()
	var stop := Semaphore.new()
	stop.post()
	check(BattleV09BT.choose(session, actor, BattleV09BT.Policy.BALANCED, stop) == null,
		"cancelled evaluation returns no partial intent")
	var abandoned := BattleExecutionWorker.EnemyPlan.new()
	check(abandoned.prepare(session) and abandoned.start(), "exit during isolated choice")
	abandoned.discard()
	check(abandoned.take(session) == null and abandoned._thread == null and abandoned._copy == null,
		"discard joins and releases any pending score")
	var stale := BattleExecutionWorker.EnemyPlan.new()
	check(stale.prepare(session) and stale.start(), "independent score thread starts")
	var old_height := session.board._heights[0]
	session.board._heights[0] += 1
	check(stale.take(session) == null, "same-revision raw mutation discards prepared score")
	session.board._heights[0] = old_height
	stale.discard()
	var worker := BattleExecutionWorker.new()
	worker.enemy_planning_enabled = true
	var plan := BattleExecutionWorker.EnemyPlan.new()
	check(plan.prepare(session) and plan.start(), "next action can be prepared again")
	worker._enemy_plan = plan
	session.take_presentation_capture()
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng
		and session.context.simulation_counters() == counters and UnitId.get_counter() == allocator,
		"preparation never executes the live step")
	check(worker.start(session, &"step_enemy", [], false, true, true, true), "worker accepts real step")
	var finished := worker.take_finished(true)
	var receipt: ActionReceipt = finished.get("result")
	var roots := session.take_presentation_capture()
	check(worker.last_enemy_plan_used and not worker.has_enemy_plan() and plan.take(session) == null,
		"fresh decision consumed once by worker")
	check(roots.size() == 1 and not roots[0].frames.is_empty() and receipt != null
		and receipt.status == reference.status and receipt.get_events() == reference.events
		and receipt.get_steps() == reference.steps, "planned execution retains real capture, events and steps")
	check(_snapshot(session) == reference.snapshot_after and session.context.get_rng().to_dict() == reference.rng_after
		and session.context.simulation_counters() == reference.counters_after and UnitId.get_counter() == allocator,
		"planning preserves full result, RNG, counters and allocator")
	session.close()


func run() -> void:
	_prepared_enemy_choice()
	_attack_rules_copy_contract()
	_candidate_legality()
	_volley_and_pure_choice()
	_no_main_choices()
	_finite_enemy_turn()
	_no_zero_benefit_wet()
	_fully_absorbed_attack_is_progress()
	_cooling_selected_attack()
	_execution_worker_parity()
	print("BATTLE V09 AI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
