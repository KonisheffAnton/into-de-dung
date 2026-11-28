extends SceneTree

const Worker = preload("res://scripts/demo/action_forecast_worker.gd")
const PlayerTurnFixture = preload("res://tests/fixtures/player_turn_fixture.gd")
var passed: int = 0
var failed: int = 0

class UnsupportedRng extends ActionRngPort:
	func clone() -> ActionRngPort: return UnsupportedRng.new()
	func to_dict() -> Dictionary: return {"unsupported": true}

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL ACTION FORECAST WORKER: " + label)

func snapshot(s: BattleDemoSession) -> Dictionary:
	return ItemSimulationSnapshot.capture(s.state, []).snapshot.to_dict()

func take(worker: Object) -> ForecastSimulation:
	var deadline := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < deadline:
		var result: ForecastSimulation = worker.take_finished()
		if result != null: return result
		await create_timer(0.002).timeout
	worker.close()
	check(false, "worker deadline")
	return ForecastSimulation.rejected(&"timeout")

func parity(kind: String) -> void:
	var s := PlayerTurnFixture.create()
	var actor := s.selected_unit()
	var command: Command
	var prepared: ForecastSimulation.Prepared
	match kind:
		"guard", "opportunity", "cover":
			var mode := CombatPerksState.Mode.NONE
			var target := 0
			if kind == "opportunity": mode = CombatPerksState.Mode.OPPORTUNIST
			if kind == "cover":
				mode = CombatPerksState.Mode.COVER
				s.board.move_unit(s.units[2], Vector2i(1, 2))
				target = s.units[2].id
			command = GuardCommand.new(actor.id, s.context.get_revision(), -1 if mode == CombatPerksState.Mode.NONE else mode, target)
			prepared = s.prepare_guard_forecast(mode, target)
		"heal":
			actor.vitals.set_hp(10.0)
			command = s.item_command(actor.id, s.healing_item().get_item_instance_id())
			prepared = s.prepare_item_forecast(ItemUseAction.Kind.HEAL_SELF)
		"summon":
			command = s.item_command(actor.id, s.summoning_item().get_item_instance_id(), Vector2i(0, 1))
			prepared = s.prepare_item_forecast(ItemUseAction.Kind.SUMMON_ADJACENT, Vector2i(0, 1))
		"raise":
			command = s._raise_command(Vector2i(0, 3))
			prepared = s.prepare_raise_corpse_forecast(Vector2i(0, 3))
		"armor":
			for item: ItemInstance in s.state.get_owner(actor.id)._items.values():
				if item.get_definition().armor_max > 0: item.armor_remaining = 0
			command = RestoreArmorCommand.new(actor.id, 20, s.context.get_revision())
			prepared = s.prepare_restore_armor_forecast()
	var before := snapshot(s)
	var counters := s.context.simulation_counters()
	var rng := s.context.get_rng().to_dict().duplicate(true)
	var allocator := UnitId.get_counter()
	var expected := ForecastSimulation.run(s.context, s._queue, command)
	var worker := Worker.new()
	worker.start(prepared)
	var result := await take(worker)
	if OS.get_cmdline_user_args().has("--forecast-clone"):
		check(worker.get("last_preparation") == &"clone", kind + " actual clone worker path")
	if OS.get_cmdline_user_args().has("--emit-parity"):
		var probe := preload("res://tests/fixtures/forecast_result_probe.gd")
		print("ACTION_FORECAST_PARITY " + JSON.stringify({"label": kind, "digest": probe.digest(probe.values(result))}))
	check(result.status == ActionReceipt.APPLIED, kind + " applied fixture")
	check(result.status == expected.status and result.reason == expected.reason and result.events == expected.events and result.steps == expected.steps, kind + " sync receipt parity")
	check(result.snapshot_before == expected.snapshot_before and result.snapshot_after == expected.snapshot_after and result.units_before == expected.units_before and result.units_after == expected.units_after and result.items == expected.items and result.corpses_after == expected.corpses_after, kind + " complete values parity")
	check(result.admission_after == expected.admission_after and result.rng_after == expected.rng_after and result.counters_after == expected.counters_after, kind + " admission RNG counters parity")
	check(snapshot(s) == before and s.context.simulation_counters() == counters and s.context.get_rng().to_dict() == rng and UnitId.get_counter() == allocator, kind + " live isolation")
	check(worker.take_finished() == null and ForecastSimulation.run_prepared(prepared).reason == &"preview/request_consumed", kind + " one-shot")
	var live := s._queue.submit(command, s.context)
	check(result.events == live.get_events() and result.steps == live.get_steps() and result.snapshot_after == snapshot(s) and result.rng_after == s.context.get_rng().to_dict() and result.counters_after == s.context.simulation_counters(), kind + " live parity")
	worker.close()
	s.close()

func class_worker_parity(ability_id: StringName) -> void:
	var class_id: StringName = &"mage"
	if ability_id == &"unit.blind": class_id = &"rogue"
	elif ability_id == &"unit.fortify": class_id = &"shieldbearer"
	elif ability_id == &"unit.root_shot": class_id = &"archer"
	var label := "class " + String(ability_id)
	var s := BattleArmorSession.new()
	for y: int in s.board.height:
		for x: int in s.board.width:
			s.board.set_height_steps(Vector2i(x, y), 0)
			s.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
	for index: int in s.units.size():
		var unit := s.units[index]
		unit.rules_version = 9
		unit.status_order.clear()
		unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
		unit.stats.set_base_value(StatTypes.StatType.HP_MAX, 50.0)
		unit.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 5.0)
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
		check(s.board.move_unit(unit, Vector2i(index, 0)), label + " worker parks unit")
	var actor := s.units[0]
	var target := s.units[1]
	check(s.board.move_unit(actor, Vector2i(3, 3)) and s.board.move_unit(target, Vector2i(4, 3)), label + " worker places actor and enemy")
	actor.archetype_id = class_id
	actor.has_moved = false
	actor.action_resources._set_for_refill(1, 0)
	var selected: StringName = &"attack:v09_long_shot" if ability_id == &"unit.root_shot" else ability_id
	actor.combat_perks.class_v09 = ClassV09State.make(class_id, selected)
	if ability_id == &"unit.root_shot":
		actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 5.0)
		target.control = null
		target.vitals.set_balance(2.0)
	var old_rules := s.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	definitions[0].damage_components.clear()
	definitions.append(ClassV09Kit.definition(ClassV09Kit.FIRE_ARROW))
	s.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var item_definitions: Dictionary = {}
	for owner: ItemOwnerState in s.state.get_owners():
		for id: StringName in owner._definitions: item_definitions[id] = owner._definitions[id].duplicate(true)
	var clock := BattleAbilityState.create(AbilityCatalog.build(s.context.get_attack_rules(), item_definitions, true, true))
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	s.state.abilities = clock
	var command: Command
	if ability_id in [&"unit.wet", &"unit.root_shot"]: command = ClassV09SupportCommand.new(actor.id, target.id, ability_id, s.context.get_revision())
	else: command = ClassV09EffectCommand.new(actor.id, actor.id if ability_id == &"unit.fortify" else target.id, ability_id, s.context.get_revision())
	var before := snapshot(s)
	var mana_before: int = clock.mana
	check(not before.is_empty() and ClassV09State.valid_for(class_id, actor.combat_perks.class_v09) and BattleAbilityState.valid(clock.to_dict()), label + " worker fixture is a valid rules9 snapshot")
	var counters := s.context.simulation_counters()
	var rng := s.context.get_rng().to_dict().duplicate(true)
	var allocator := UnitId.get_counter()
	var expected := ForecastSimulation.run(s.context, s._queue, command)
	var prepared := ForecastSimulation.prepare(s.context, s._queue, command, true)
	check(prepared != null and prepared.reason == &"" and prepared.clone_requested and prepared.cloned_state != null, label + " prepares a checked clone before thread")
	var worker := Worker.new()
	worker.start(prepared)
	var result := await take(worker)
	check(worker.last_preparation == &"clone", label + " actual worker path uses clone without fallback")
	if OS.get_cmdline_user_args().has("--emit-parity"):
		var probe := preload("res://tests/fixtures/forecast_result_probe.gd")
		print("ACTION_FORECAST_PARITY " + JSON.stringify({"label": "class_" + String(ability_id).trim_prefix("unit."), "digest": probe.digest(probe.values(result))}))
	check(result.status == ActionReceipt.APPLIED and expected.status == ActionReceipt.APPLIED, label + " worker and sync forecast apply")
	check(result.status == expected.status and result.reason == expected.reason and result.events == expected.events and result.steps == expected.steps, label + " worker matches sync receipt")
	check(result.snapshot_before == expected.snapshot_before and result.snapshot_after == expected.snapshot_after and result.units_before == expected.units_before and result.units_after == expected.units_after and result.items == expected.items and result.corpses_after == expected.corpses_after, label + " worker matches complete sync values")
	check(result.admission_after == expected.admission_after and result.rng_after == expected.rng_after and result.counters_after == expected.counters_after, label + " worker matches admission RNG counters")
	check(snapshot(s) == before and s.context.simulation_counters() == counters and s.context.get_rng().to_dict() == rng and UnitId.get_counter() == allocator, label + " sync and thread leave live inputs untouched")
	check(worker.take_finished() == null and ForecastSimulation.run_prepared(prepared).reason == &"preview/request_consumed", label + " worker prepared request is one-shot")
	var live := s._queue.submit(command, s.context)
	check(live.status == ActionReceipt.APPLIED and live.get_events() == result.events and live.get_steps() == result.steps and snapshot(s) == result.snapshot_after and s.context.get_rng().to_dict() == result.rng_after and s.context.simulation_counters() == result.counters_after, label + " live queue matches thread result")
	if ability_id == &"unit.wet":
		check(target.elemental.wet_turns == 3 and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns == {"attack:v09_fire_arrow": 0}, label + " live state writes Wet and main with CD0")
	elif ability_id == &"unit.blind":
		check(ClassV09Effects.blinded(target.class_effects_v09) and target.class_effects_v09.size() == 1 and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns == {"unit.blind": 4}, label + " live state writes Blind and main with CD2")
	elif ability_id == &"unit.root_shot":
		check(target.control != null and target.control.entangled_turns == 1 and target.vitals.get_balance() == 4.0 and target.vitals.get_hp() == 50.0 and clock.mana == mana_before, label + " creates target ControlState and roots D2 to D4 without HP, attack impact or mana")
		check(actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns == {"attack:v09_long_shot": 0, "unit.root_shot": 4}, label + " owns fixed Archer Root Shot, pays main and CD2")
	else:
		check(ClassV09Effects.impact_reduction(actor.class_effects_v09) == 2 and actor.class_effects_v09.size() == 1 and target.class_effects_v09.is_empty() and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns == {"unit.fortify": 4}, label + " live state writes Fortify and main with CD2")
	worker.close()
	s.close()

func run() -> void:
	for kind: String in ["guard", "opportunity", "cover", "heal", "summon", "raise", "armor"]: await parity(kind)
	for ability_id: StringName in [&"unit.wet", &"unit.blind", &"unit.fortify", &"unit.root_shot"]: await class_worker_parity(ability_id)
	var s := PlayerTurnFixture.create()
	s.selected_unit().vitals.set_hp(10.0)
	check(s.healing_hint_reason() == s.healing_reason() and s.summoning_hint_reason() == s.summoning_reason() and s.raise_hint_cells() == s.raise_cells(), "valid hints match strict checks")
	var before := snapshot(s)
	s.context._unsupported_runtime_ids.append(&"test_unknown")
	check(s.healing_hint_reason() == &"" and s.summoning_hint_reason() == &"" and s.raise_hint_reason() == &"", "hints do not certify full runtime")
	check(s.healing_reason() == &"item/invalid_runtime" and s.summoning_reason() == &"item/invalid_runtime", "strict validation still inspects full runtime")
	check(s.use_healing_item().status == ActionReceipt.REJECTED and s.use_summoning_item(Vector2i(0, 1)).status == ActionReceipt.REJECTED and s.raise_corpse(Vector2i(0, 3)).status == ActionReceipt.REJECTED, "fresh commands refuse despite valid hints")
	s.context._unsupported_runtime_ids.clear()
	check(snapshot(s) == before, "refused hints spend nothing")
	var worker := Worker.new()
	worker.start(null)
	check(worker.take_finished().reason == &"preview/request_consumed", "null request")
	var prepared := s.prepare_guard_forecast()
	prepared.context._rng = UnsupportedRng.new()
	worker.start(prepared)
	check(worker._thread == null and worker.take_finished().reason == &"preview/unsupported_worker_rng", "unknown RNG never starts thread")
	worker.start(s.prepare_attack_forecast(s.units[3].id))
	check(worker.take_finished().reason == &"preview/unsupported_command", "different command rejected")
	worker.start(s.prepare_guard_forecast())
	worker.close()
	check(not worker.is_started(), "close joins pending calculation")
	s.close()
	print("ACTION FORECAST WORKER RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
