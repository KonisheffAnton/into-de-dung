extends SceneTree

const AttackWorkerScript = preload("res://scripts/demo/attack_forecast_worker.gd")
const PlayerTurnFixture = preload("res://tests/fixtures/player_turn_fixture.gd")

var passed: int = 0
var failed: int = 0

class UnsupportedRng extends ActionRngPort:
	func clone() -> ActionRngPort: return UnsupportedRng.new()
	func to_dict() -> Dictionary: return {"unsupported": true}

func _initialize() -> void: call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL ATTACK FORECAST WORKER: " + label)

func _fixture(session: BattleDemoSession, actor_index: int, target_index: int) -> void:
	for y: int in session.board.height:
		for x: int in session.board.width:
			session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
			session.board.set_height_steps(Vector2i(x, y), 0)
	for i: int in session.units.size():
		if session.units[i].is_alive(): session.board.move_unit(session.units[i], Vector2i(i, 7))
	session.board.move_unit(session.units[actor_index], Vector2i(3, 3))
	session.board.move_unit(session.units[target_index], Vector2i(4, 3))
	session.select_unit(session.units[actor_index].id)
	if session.state.environment != null: session.state.environment.fires.clear()

func _snapshot(session: BattleDemoSession) -> Dictionary:
	var result := ItemSimulationSnapshot.capture(session.state, [])
	check(result.code == ItemSnapshotResult.Code.OK, "fixture snapshot: " + result.reason)
	return result.snapshot.to_dict() if result.snapshot != null else {}

func _same(a: AttackForecast, b: AttackForecast) -> bool:
	return a != null and b != null and a.status == b.status and a.reason == b.reason and a.units == b.units and a.events == b.events and a.steps == b.steps and a.snapshot_before == b.snapshot_before and a.snapshot_after == b.snapshot_after and a.rng_after == b.rng_after and a.counters_after == b.counters_after

func _run_worker(prepared: ForecastSimulation.Prepared) -> AttackForecast:
	var worker := AttackWorkerScript.new()
	worker.start(prepared)
	var result := await _take(worker, prepared)
	worker.close()
	check(not worker.is_started(), "close releases worker")
	check(AttackForecast.build_prepared(prepared).reason == &"preview/request_consumed", "prepared request is one-shot")
	return result

func _take(worker: Object, prepared: ForecastSimulation.Prepared) -> AttackForecast:
	var deadline := Time.get_ticks_msec() + 5000
	var result: AttackForecast
	while Time.get_ticks_msec() < deadline:
		result = worker.take_finished()
		if result != null: break
		await create_timer(0.005).timeout
	if result == null:
		worker.close()
		check(false, "worker completes within 5 seconds")
		return null
	check(worker.take_finished() == null, "worker result is single take")
	return result

func _parity(session: BattleDemoSession, actor_index: int, target_index: int, label: String) -> void:
	var actor := session.units[actor_index]
	var target := session.units[target_index]
	var expected := session.preview_attack(target.id)
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var prepared := session.prepare_attack_forecast(target.id)
	var forecast := await _run_worker(prepared)
	check(_same(expected, forecast), label + " exact sync parity")
	check(forecast.snapshot_before == before, label + " complete initial snapshot")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters, label + " worker leaves live state/RNG/counters unchanged")
	var actual := session.attack_unit(target.id)
	check(forecast.status == actual.status and forecast.reason == actual.reason and forecast.events == actual.get_events() and forecast.steps == actual.get_steps(), label + " full live receipt parity")
	check(forecast.snapshot_after == _snapshot(session) and forecast.rng_after == session.context.get_rng().to_dict() and forecast.counters_after == session.context.simulation_counters(), label + " resulting snapshot/RNG/counters")
	check(actor.id != target.id, label + " fixture uses distinct units")

func _class_series_worker_parity(id: StringName) -> void:
	var label := "class series " + String(id)
	var s := BattleArmorSession.new()
	_fixture(s, 0, 1)
	for unit: UnitState in s.units:
		unit.rules_version = 9
		unit.status_order.clear()
		unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
		unit.stats.set_base_value(StatTypes.StatType.HP_MAX, 50.0)
		unit.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 5.0)
		unit.stats.set_base_value(StatTypes.StatType.STRENGTH, 5.0)
		unit.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
		unit.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
		unit.vitals.set_hp(50.0)
		unit.vitals.set_balance(0.0)
		unit.control = ControlState.new()
		unit.elemental = ElementalState.new()
		unit.bleeding = BleedingState.new()
		unit.bleeding.stacked = true
		unit.combat_perks = CombatPerksState.new()
		unit.armor.natural = {"physical": 0, "fire": 0}
		unit.armor.perks.clear()
		unit.armor.shield.clear()
		unit.armor.raised_shield.clear()
		for item: ItemInstance in s.state.get_owner(unit.id)._items.values():
			if item.get_definition().id == &"demo_guard_amulet": s.state.get_inventory(unit.id).remove_item(item)
			item.armor_remaining = 0
		unit.try_refill_turn_resources()
	var actor := s.units[0]
	var first := s.units[1]
	var second := s.units[3]
	check(s.board.move_unit(second, Vector2i(3, 4) if id == ClassV09Kit.SWEEP else Vector2i(5, 3)), label + " places second target without surrounding ally")
	var class_id: StringName = &"fighter" if id == ClassV09Kit.SWEEP else &"archer"
	actor.archetype_id = class_id
	actor.has_moved = false
	actor.action_resources._set_for_refill(1, 0)
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 2.0)
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	actor.combat_perks.class_v09 = ClassV09State.make(class_id, ClassV09Kit.ability_id(id))
	if id == ClassV09Kit.SWEEP:
		actor.combat_perks.uses_bonus_actions = true
		actor.combat_perks.warrior = WarriorKit.make()
	var old_rules := s.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	definitions.append(ClassV09Kit.definition(id))
	s.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var item_definitions: Dictionary = {}
	for owner: ItemOwnerState in s.state.get_owners():
		for item_id: StringName in owner._definitions: item_definitions[item_id] = owner._definitions[item_id].duplicate(true)
	var clock := BattleAbilityState.create(AbilityCatalog.build(s.context.get_attack_rules(), item_definitions, true, true))
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	s.state.abilities = clock
	var targets: Array[UnitState] = [first, second]
	var command := AttackCommand.series(actor, targets, id, s.context.get_revision())
	var before := _snapshot(s)
	var rng := s.context.get_rng().to_dict().duplicate(true)
	var counters := s.context.simulation_counters()
	var allocator := UnitId.get_counter()
	check(not before.is_empty() and ClassV09State.valid_for(class_id, actor.combat_perks.class_v09) and BattleAbilityState.valid(clock.to_dict()) and command.get_series_target_ids() == [first.id, second.id], label + " valid full snapshot and selected target order")
	var expected := AttackForecast.build(s.context, s._queue, command)
	var prepared := ForecastSimulation.prepare(s.context, s._queue, command, true)
	check(prepared != null and prepared.reason == &"" and prepared.clone_requested and prepared.cloned_state != null, label + " prepares an actual checked clone")
	var forecast: AttackForecast = await _run_worker(prepared)
	check(_same(expected, forecast) and forecast.status == ActionReceipt.APPLIED, label + " actual Thread matches synchronous AttackForecast")
	check(forecast.snapshot_before == before and _snapshot(s) == before and s.context.get_rng().to_dict() == rng and s.context.simulation_counters() == counters and UnitId.get_counter() == allocator, label + " thread leaves original snapshot, RNG, counters and allocator untouched")
	var live := s._queue.submit(command, s.context)
	check(live.status == ActionReceipt.APPLIED and live.reason == forecast.reason and live.get_events() == forecast.events and live.get_steps() == forecast.steps and _snapshot(s) == forecast.snapshot_after and s.context.get_rng().to_dict() == forecast.rng_after and s.context.simulation_counters() == forecast.counters_after, label + " live queue matches Thread events, steps, snapshot, RNG and counters")
	var attacked: Array[Dictionary] = []
	for event: Dictionary in live.get_events():
		if event.get("kind") == &"attacked": attacked.append(event)
	check(attacked.size() == 2 and attacked[0].get("target_unit_id") == first.id and attacked[1].get("target_unit_id") == second.id and attacked[0].get("main_cost") == 1 and attacked[1].get("main_cost") == 0 and attacked[0].get("class_ready_turn") == 4 and not attacked[1].has("class_ready_turn"), label + " publishes two ordered hits with one main and CD2 payment")
	check(first.vitals.get_hp() == 47.0 and second.vitals.get_hp() == 47.0 and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get(String(ClassV09Kit.ability_id(id)), -1) == 4, label + " both hits use A5 minus two and store ready serial four")
	check(first.vitals.get_balance() == (1.0 if id == ClassV09Kit.SWEEP else 0.0) and second.vitals.get_balance() == (1.0 if id == ClassV09Kit.SWEEP else 0.0), label + " Sweep uses I1 and Volley I0")
	s.close()

func _run() -> void:
	var ordinary := PlayerTurnFixture.create()
	_fixture(ordinary, 2, 5)
	await _parity(ordinary, 2, 5, "ordinary core reaction attack")
	ordinary.close()

	var rune := BattleBleedingSession.new()
	_fixture(rune, 0, 1)
	rune.rune_selected = true
	var rune_prepared := rune.prepare_attack_forecast(rune.units[1].id)
	check((rune_prepared.command as AttackCommand).get_attack_definition_id() == &"blood_rune", "rune session prepares selected attack definition")
	await _parity(rune, 0, 1, "rune attack")
	rune.close()

	var k8 := BattleCoreCombinationSession.new()
	_fixture(k8, 2, 5)
	k8.entangle_selected = true
	var k8_prepared := k8.prepare_attack_forecast(k8.units[5].id)
	check((k8_prepared.command as AttackCommand).get_attack_definition_id() == &"entangling_strike", "K8 inherited override survives preparation")
	await _parity(k8, 2, 5, "K8 entangling attack")
	k8.close()

	for id: StringName in [ClassV09Kit.SWEEP, ClassV09Kit.VOLLEY]: await _class_series_worker_parity(id)

	var invalid := BattleDemoSession.new()
	_fixture(invalid, 0, 1)
	check(invalid.preview_attack(invalid.units[0].id).reason == invalid.prepare_attack_forecast(invalid.units[0].id).reason, "self-target rejection matches")
	check(invalid.preview_attack(999999).reason == invalid.prepare_attack_forecast(999999).reason, "missing-target rejection matches")
	var unsupported := invalid.prepare_attack_forecast(invalid.units[1].id)
	unsupported.context._rng = UnsupportedRng.new()
	var rejected_worker := AttackWorkerScript.new()
	rejected_worker.start(unsupported)
	check(rejected_worker._thread == null and rejected_worker.take_finished().reason == &"preview/unsupported_worker_rng", "unsupported RNG rejects immediately")
	check(not rejected_worker.is_started(), "immediate rejection clears on take")
	var consumed := AttackWorkerScript.new()
	consumed.start(null)
	check(consumed.take_finished().reason == &"preview/request_consumed", "null request rejects immediately")
	consumed.close()
	var reusable := AttackWorkerScript.new()
	var first := invalid.prepare_attack_forecast(invalid.units[1].id)
	var first_result := await _take_started(reusable, first)
	var second := invalid.prepare_attack_forecast(invalid.units[1].id)
	var second_result := await _take_started(reusable, second)
	check(first_result != null and second_result != null and first_result.events == second_result.events, "worker accepts a new prepared request after result is taken")
	reusable.close()
	var closing := AttackWorkerScript.new()
	closing.start(invalid.prepare_attack_forecast(invalid.units[1].id))
	closing.close()
	check(not closing.is_started(), "close joins and discards an outstanding calculation")
	invalid.close()

	print("ATTACK FORECAST WORKER RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _take_started(worker: Object, prepared: ForecastSimulation.Prepared) -> AttackForecast:
	worker.start(prepared)
	return await _take(worker, prepared)
