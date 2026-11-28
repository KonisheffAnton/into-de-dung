extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 STATUSES: " + label)

func _fixture() -> BattleArmorSession:
	var session := BattleArmorSession.new()
	for y: int in session.board.height:
		for x: int in session.board.width:
			session.board.set_height_steps(Vector2i(x, y), 0)
			session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
	for unit: UnitState in session.units:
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
		unit.armor.natural = {"physical": 0, "fire": 0}
		unit.armor.perks.clear()
		for item: ItemInstance in session.state.get_owner(unit.id)._items.values():
			var definition := item.get_definition()
			if definition.id == &"demo_guard_amulet": session.state.get_inventory(unit.id).remove_item(item)
			if definition.id == &"armor_coat": definition.armor_max = 6
			elif definition.id == &"armor_bracer": definition.armor_max = 4
			item.armor_remaining = 0
	return session

func _source(id: int) -> DamageSource:
	return DamageSource.new(&"mage", id, Vector2i(-1, -1), 0, 0)

func _snapshot(session: BattleArmorSession) -> Dictionary:
	var capture := ItemSimulationSnapshot.capture(session.state, [])
	return capture.snapshot.to_dict() if capture.code == ItemSnapshotResult.Code.OK else {}

func _kind_steps(receipt: ActionReceipt) -> Array[StringName]:
	var kinds: Array[StringName] = []
	for step: Dictionary in receipt.get_steps():
		if step.get("kind") in [&"poison_tick", &"bleeding_tick", &"burning_tick", &"acid_tick"]: kinds.append(step["kind"])
	return kinds

func _turn(session: BattleArmorSession, faction: Faction.Type = Faction.Type.ENEMY) -> ActionReceipt:
	return session._queue.submit(BleedingTurnCommand.new(faction, session.context.get_revision()), session.context)

func _turn_parity(session: BattleArmorSession, label: String, faction: Faction.Type = Faction.Type.ENEMY) -> ActionReceipt:
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var command := BleedingTurnCommand.new(faction, session.context.get_revision())
	var forecast := ForecastSimulation.run(session.context, session._queue, command)
	check(forecast.status == ActionReceipt.APPLIED and not before.is_empty(), label + " forecast applies")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before, label + " forecast leaves live state RNG and counters")
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == forecast.status and receipt.reason == forecast.reason and receipt.get_events() == forecast.events and receipt.get_steps() == forecast.steps, label + " queue matches forecast events and steps")
	check(_snapshot(session) == forecast.snapshot_after and session.context.get_rng().to_dict() == forecast.rng_after and session.context.simulation_counters() == forecast.counters_after, label + " queue matches forecast snapshot RNG and counters")
	return receipt

func _elemental(session: BattleArmorSession, unit: UnitState, effect: StringName, source: DamageSource = null, strength: int = 1, count: int = 1) -> CommandStepResult:
	var source_data := source.to_dict() if source != null else {}
	var view := ArmorRuntime.capture(session.state.get_owner(unit.id))
	var planned := ElementalRules.transition_for(unit, effect, 1, source_data, ElementalRules.freeze_gate(view, true), 10.0, strength, count)
	if planned.get("reason", &"invalid") != &"": return CommandStepResult.faulted(planned["reason"])
	var guard := SpatialRules.capture_guard(session.context, [unit], [unit.cell], {})
	if guard == null: return CommandStepResult.faulted(&"status/guard_missing")
	var written := ElementalRules.write(unit, planned["after"], guard, session.context, effect)
	return written["result"]

func _mage_status(session: BattleArmorSession, unit: UnitState, effect: StringName, source: DamageSource) -> CommandStepResult:
	var prepared := MageStatusEffect.prepare(unit, effect, source, "status-v09", ArmorRuntime.capture(session.state.get_owner(unit.id)))
	if prepared.get("reason", &"invalid") != &"": return CommandStepResult.faulted(prepared["reason"])
	var guard := SpatialRules.capture_guard(session.context, [unit], [unit.cell], {})
	if guard == null: return CommandStepResult.faulted(&"status/guard_missing")
	return MageStatusEffect.apply(unit, effect, prepared["after"], guard, session.context, func() -> bool: return true)

func _poison(session: BattleArmorSession, unit: UnitState, strength: int = 1, count: int = 1) -> CommandStepResult:
	return _elemental(session, unit, &"poison", _source(26), strength, count)

func _bleed(session: BattleArmorSession, unit: UnitState) -> CommandStepResult:
	return _mage_status(session, unit, &"bleeding", _source(8))

func _burn(session: BattleArmorSession, unit: UnitState) -> CommandStepResult:
	return _mage_status(session, unit, &"burning", _source(3))

func _poison_ticks() -> void:
	var session := _fixture()
	var target := session.units[1]
	check(_poison(session, target, 1, 3).status == ActionReceipt.APPLIED and target.elemental.poison_queue.size() == 3 and target.status_order == ["poison"], "three poison records apply through guarded status write")
	for index: int in 3:
		var receipt := _turn_parity(session, "poison tick %d" % index) if index == 0 else _turn(session)
		check(receipt.status == ActionReceipt.APPLIED and target.vitals.get_hp() == [47.0, 45.0, 44.0][index], "poison deals 3 2 1 HP across turns")
		check(target.elemental.poison_queue.size() == 2 - index and target.elemental.poison_stacks == 2 - index and target.elemental.poison_ticks == 2 - index, "poison consumes exactly oldest record per tick")
	check(target.status_order.is_empty() and target.elemental.poison_source.is_empty(), "last poison tick removes active order and source")
	session.close()

func _burning_and_bleeding() -> void:
	var burning := _fixture()
	var burn_target := burning.units[1]
	check(_burn(burning, burn_target).status == ActionReceipt.APPLIED and _burn(burning, burn_target).status == ActionReceipt.APPLIED, "two burning stacks apply")
	check(burn_target.elemental.burning_stacks == 2 and burn_target.elemental.burning_ticks == 2 and burn_target.status_order == ["burning"], "burn refresh keeps two ticks and one status order entry")
	for index: int in 2:
		var receipt := _turn(burning)
		check(receipt.status == ActionReceipt.APPLIED and burn_target.vitals.get_hp() == [46.0, 42.0][index], "two burning stacks deal four HP per tick")
	check(burn_target.elemental.burning_stacks == 0 and burn_target.elemental.burning_ticks == 0 and burn_target.status_order.is_empty(), "burning expires after second tick")
	burning.close()

	var bleeding := _fixture()
	var bleed_target := bleeding.units[1]
	for index: int in 3: check(_bleed(bleeding, bleed_target).status == ActionReceipt.APPLIED, "bleeding stack %d applies" % index)
	check(bleed_target.bleeding.stacks == 3 and bleed_target.bleeding.ticks_left == 3 and bleed_target.status_order == ["bleeding"], "three bleeding stacks keep three tick duration")
	for index: int in 3:
		var receipt := _turn(bleeding)
		check(receipt.status == ActionReceipt.APPLIED and bleed_target.vitals.get_hp() == [47.0, 44.0, 41.0][index], "three bleeding stacks deal three HP per turn")
	check(bleed_target.bleeding.stacks == 0 and bleed_target.bleeding.ticks_left == 0 and bleed_target.status_order.is_empty(), "bleeding clears on third tick")
	bleeding.close()

	var moving := _fixture()
	var mover := moving.units[0]
	check(_bleed(moving, mover).status == ActionReceipt.APPLIED, "bleeding applies to moving player")
	var path: Array[Vector2i] = [mover.cell, Vector2i(1, 2)]
	var moved := moving._queue.submit(MoveCommand.new(mover.id, path, moving.context.get_revision()), moving.context)
	check(moved.status == ActionReceipt.APPLIED and mover.cell == Vector2i(1, 2) and mover.vitals.get_hp() == 48.0, "one bleeding stack deals two HP on actual moved cell")
	check(mover.bleeding.ticks_left == 3 and mover.bleeding.stacks == 1, "movement damage leaves bleeding duration unchanged")
	moving.close()

func _burn_reactions() -> void:
	var session := _fixture()
	var target := session.units[1]
	check(_bleed(session, target).status == ActionReceipt.APPLIED, "bleeding present before elemental reactions")
	var freeze := _mage_status(session, target, &"freeze", _source(3))
	check(freeze.status == ActionReceipt.APPLIED and target.elemental.wet_turns == 3 and target.elemental.frozen_turns == 0, "first freeze attempt wets dry target")
	freeze = _mage_status(session, target, &"freeze", _source(3))
	check(freeze.status == ActionReceipt.APPLIED and target.elemental.frozen_turns == 1 and target.elemental.wet_turns == 0, "second freeze attempt lasts one turn in new rules")
	var first := _burn(session, target)
	check(first.status == ActionReceipt.APPLIED and target.elemental.frozen_turns == 0 and target.elemental.wet_turns == 3 and target.elemental.burning_stacks == 0 and target.bleeding.stacks == 1, "fire melts freeze and keeps bleeding")
	var second := _burn(session, target)
	check(second.status == ActionReceipt.APPLIED and target.elemental.wet_turns == 0 and target.elemental.burning_stacks == 0 and target.bleeding.stacks == 1, "fire dries wet target and keeps bleeding")
	var third := _burn(session, target)
	check(third.status == ActionReceipt.APPLIED and target.elemental.burning_stacks == 1 and target.bleeding.stacks == 0 and target.status_order == ["burning"], "only actual burn removes bleeding")
	session.close()

func _acid() -> void:
	for armor: int in [5, 2, 0]:
		var session := _fixture()
		var target := session.units[1]
		for item: ItemInstance in session.state.get_owner(target.id)._items.values():
			if item.get_definition().id == &"armor_coat": item.armor_remaining = armor
		var applied := _elemental(session, target, &"acid_apply")
		check(applied.status == ActionReceipt.APPLIED and target.elemental.acid_ticks == 1 and target.status_order == ["acid"], "acid status applies with armor %d" % armor)
		var receipt := _turn(session)
		var remaining: int = ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(target.id)))["current"]
		check(receipt.status == ActionReceipt.APPLIED and remaining == maxi(0, armor - 3) and target.vitals.get_hp() == 50.0, "acid spends at most three armor and no HP")
		check(target.elemental.acid_ticks == 0 and target.status_order.is_empty(), "acid expiry clears order")
		session.close()

	var standing := _fixture()
	var standing_target := standing.units[1]
	standing.state.environment = CombatEnvironmentState.new()
	standing.state.environment.status_effects = true
	standing.state.environment.collapse = {"turn": 0, "marked": []}
	standing.state.environment.hazards = BattleHazards.empty()
	standing.state.environment.hazards["acid"].append(standing_target.cell)
	var receipt := _turn(standing)
	check(receipt.status == ActionReceipt.APPLIED and standing_target.elemental.acid_ticks == 1, "standing acid applies once at turn start")
	check(_kind_steps(receipt).count(&"acid_tick") == 1 and standing_target.vitals.get_hp() == 50.0, "standing acid has one armor-only tick")
	standing.close()

func _status_order() -> void:
	var session := _fixture()
	var target := session.units[1]
	check(_poison(session, target, 1, 2).status == ActionReceipt.APPLIED and _bleed(session, target).status == ActionReceipt.APPLIED, "poison then bleeding apply")
	check(target.status_order == ["poison", "bleeding"], "first application order records poison before bleed")
	var first := _turn(session)
	check(first.status == ActionReceipt.APPLIED and _kind_steps(first) == [&"poison_tick", &"bleeding_tick"] and target.vitals.get_hp() == 47.0, "first turn damages in poison then bleeding order")
	check(_poison(session, target, 2, 1).status == ActionReceipt.APPLIED and target.status_order == ["bleeding", "poison"], "poison reapply moves status last")
	check(target.elemental.poison_queue.size() == 2 and target.elemental.poison_queue[0].numerator == 1 and target.elemental.poison_queue[1].numerator == 2, "poison reapply preserves surviving old record before new strength two")
	var second := _turn(session)
	check(second.status == ActionReceipt.APPLIED and _kind_steps(second) == [&"bleeding_tick", &"poison_tick"] and target.vitals.get_hp() == 43.0, "second turn damages in refreshed bleeding then poison order")
	session.close()

func _lethal_suppresses_later() -> void:
	var session := _fixture()
	var target := session.units[1]
	check(_poison(session, target, 1, 3).status == ActionReceipt.APPLIED and _bleed(session, target).status == ActionReceipt.APPLIED, "lethal poison and later bleed prepared")
	target.stats.set_base_value(StatTypes.StatType.RECOVERY, 20.0)
	target.vitals.set_hp(2.0)
	var turn := _turn(session)
	check(turn.status == ActionReceipt.APPLIED and not target.is_alive() and target.vitals.get_hp() == 0.0, "poison kills target before later status damage")
	check(target.elemental.poison_queue.size() == 2 and target.bleeding.ticks_left == 3 and target.bleeding.stacks == 1, "completed lethal tick consumes oldest poison and suppresses later bleeding tick")
	var refill := session._queue.submit(BattleTurnRefill.new(session.living_ids(Faction.Type.ENEMY), session.context.get_revision(), Faction.Type.ENEMY), session.context)
	check(refill.status == ActionReceipt.APPLIED and target.vitals.get_hp() == 0.0, "dead target receives no following recovery")
	session.close()

func _armor_gate() -> void:
	var session := _fixture()
	var target := session.units[1]
	var coat: ItemInstance = null
	for item: ItemInstance in session.state.get_owner(target.id)._items.values():
		if item.get_definition().id == &"armor_coat": coat = item
	check(coat != null, "armor gate fixture has equipped coat")
	if coat != null:
		coat.armor_remaining = 5
		var view := ArmorRuntime.capture(session.state.get_owner(target.id))
		check(ArmorRuntime.totals(view).get("maximum") == 10 and MageStatusEffect.prepare(target, &"burning", _source(3), "gate", view).get("reason") == &"status/armor_gate" and MageStatusEffect.prepare(target, &"bleeding", _source(8), "gate", view).get("reason") == &"status/armor_gate", "armor exactly half blocks burn and bleed")
		coat.armor_remaining = 4
		view = ArmorRuntime.capture(session.state.get_owner(target.id))
		check(MageStatusEffect.prepare(target, &"burning", _source(3), "gate", view).get("reason") == &"" and MageStatusEffect.prepare(target, &"bleeding", _source(8), "gate", view).get("reason") == &"", "armor strictly below half admits burn and bleed")
	session.close()

	var naked := _fixture()
	var unarmored := naked.units[1]
	for unit: UnitState in naked.units:
		for item: ItemInstance in naked.state.get_owner(unit.id)._items.values():
			if item.get_definition().id in [&"armor_coat", &"armor_bracer"]: item.get_definition().armor_max = 0
	var empty_view := ArmorRuntime.capture(naked.state.get_owner(unarmored.id))
	check(ArmorRuntime.totals(empty_view).get("maximum") == 0 and MageStatusEffect.prepare(unarmored, &"burning", _source(3), "naked", empty_view).get("reason") == &"" and MageStatusEffect.prepare(unarmored, &"bleeding", _source(8), "naked", empty_view).get("reason") == &"", "zero armor maximum admits burn and bleed")
	naked.close()

func _snapshot_rules() -> void:
	var session := _fixture()
	var target := session.units[1]
	check(_poison(session, target, 2, 2).status == ActionReceipt.APPLIED and _bleed(session, target).status == ActionReceipt.APPLIED, "snapshot fixture has poison and bleeding")
	var unit_data := target.to_snapshot_dict()
	var full := _snapshot(session)
	var restored := UnitState.from_snapshot_dict(unit_data)
	check(not full.is_empty() and restored != null and restored.status_order == ["poison", "bleeding"] and restored.elemental.poison_queue.size() == 2, "unit and item snapshot roundtrip active FIFO and order")
	check(ItemSimulationSnapshot.from_dict(full).code == ItemSnapshotResult.Code.OK, "full status snapshot revalidates")
	var duplicate: Dictionary = unit_data.duplicate(true)
	duplicate["status_order"] = ["poison", "poison", "bleeding"]
	check(not UnitState.validate_snapshot_dict(duplicate), "duplicate status kind rejects")
	var missing: Dictionary = unit_data.duplicate(true)
	missing.erase("status_order")
	check(not UnitState.validate_snapshot_dict(missing), "missing active status order rejects")
	var fractional: Dictionary = unit_data.duplicate(true)
	fractional["elemental"]["poison_queue"][0]["denominator"] = 2
	check(not UnitState.validate_snapshot_dict(fractional), "fractional poison queue rejects")
	session.close()

func _event_metadata() -> void:
	var session := _fixture()
	var target := session.units[1]
	var applied := _poison(session, target)
	check(applied.status == ActionReceipt.APPLIED and applied.events.size() == 1, "poison application emits status event")
	if applied.events.size() == 1:
		var genuine: Dictionary = applied.events[0]
		check(ActionEventValidator.valid_draft(genuine, session.context) and genuine.get("rules_version") == 9 and genuine.get("status_order_after") == ["poison"], "new status event metadata validates")
		var stripped: Dictionary = genuine.duplicate(true)
		for key: String in ["rules_version", "status_order_before", "status_order_after"]: stripped.erase(key)
		check(not ActionEventValidator.valid_draft(stripped, session.context), "stripped status metadata rejects against new target")
		var forged: Dictionary = genuine.duplicate(true)
		forged["status_order_after"] = ["bleeding"]
		check(not ActionEventValidator.valid_draft(forged, session.context), "forged status order rejects")
	session.close()

func _callback_faults() -> void:
	var hp_session := _fixture()
	var hp_target := hp_session.units[1]
	check(_poison(hp_session, hp_target).status == ActionReceipt.APPLIED, "HP callback poison fixture applies")
	var poison_before := hp_target.elemental.poison_queue.duplicate(true)
	var mutate_hp := func(_old: float, _new: float) -> void: hp_target.status_order.append("acid")
	hp_target.vitals.hp_changed.connect(mutate_hp)
	var hp_fault := _turn(hp_session)
	hp_target.vitals.hp_changed.disconnect(mutate_hp)
	check(hp_fault.status == ActionReceipt.FAULTED and hp_target.vitals.get_hp() == 49.0, "HP callback changing order faults after actual poison damage")
	check(hp_target.elemental.poison_queue == poison_before and hp_target.elemental.poison_stacks == 1, "poison queue remains unpopped on HP callback fault")
	hp_session.close()

	var status_session := _fixture()
	var status_target := status_session.units[1]
	check(_poison(status_session, status_target).status == ActionReceipt.APPLIED and _bleed(status_session, status_target).status == ActionReceipt.APPLIED, "status callback fixture has two ordered effects")
	var mutate_status := func() -> void: status_target.status_order.reverse()
	status_target.elemental.changed.connect(mutate_status)
	var status_fault := _poison(status_session, status_target)
	status_target.elemental.changed.disconnect(mutate_status)
	check(status_fault.status == ActionReceipt.FAULTED and status_target.elemental.poison_queue.size() == 2, "status signal reordering faults after written poison prefix")
	status_session.close()

func _forced_bleeding_move() -> void:
	for blocked: bool in [false, true]:
		var session := _fixture()
		var actor := session.units[0]
		var target := session.units[1]
		check(session.board.move_unit(actor, Vector2i(3, 3)) and session.board.move_unit(target, Vector2i(4, 3)), "push bleeding fixture places adjacent units")
		actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 1.0)
		actor.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
		actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
		session.context._attack_rules._definitions[0].damage_components.clear()
		session.context._attack_rules._definitions[0].critical_on_control = false
		target.vitals.set_balance(3.0)
		check(_bleed(session, target).status == ActionReceipt.APPLIED, "push target has one bleeding stack")
		if blocked: session.board.set_terrain(Vector2i(5, 3), TerrainType.Type.WALL)
		var receipt := session.attack_unit(target.id)
		var move_hits: Array[Dictionary] = []
		for event: Dictionary in receipt.get_events():
			if event.get("kind") != &"hit_resolved": continue
			for raw: Dictionary in event.get("hit", {}).get("raw", []):
				if raw.get("source") == "bleeding_move": move_hits.append(raw)
		check(receipt.status == ActionReceipt.APPLIED and target.vitals.get_balance() == 2.0 and target.bleeding.ticks_left == 3, "forced push or wall resolves without consuming bleed duration")
		if blocked:
			check(target.cell == Vector2i(4, 3) and move_hits.is_empty() and receipt.get_events().any(func(event: Dictionary) -> bool: return event.get("kind") == &"push_blocked"), "wall collision damages without bleeding movement hit")
			check(target.vitals.get_hp() == 47.0, "wall damage two remains distinct from direct damage one")
		else:
			check(target.cell == Vector2i(5, 3) and target.vitals.get_hp() == 47.0, "one-cell push adds bleeding move damage two after direct one")
			check(move_hits.size() == 1 and move_hits[0].get("numerator") == 2 and move_hits[0].get("denominator") == 1, "forced move emits exact bleeding_move raw component")
		session.close()

func _temporary_grant_gate() -> void:
	var session := _fixture()
	var target := session.units[1]
	for unit: UnitState in session.units:
		for item: ItemInstance in session.state.get_owner(unit.id)._items.values():
			if item.get_definition().id in [&"armor_coat", &"armor_bracer"]: item.get_definition().armor_max = 0
	target.armor.grants = [{"grant_id": 1, "source": "status-test", "remaining": 3, "expires": "battle", "battle_id": target.armor.battle_id}]
	target.armor.next_grant_id = 2
	var view := ArmorRuntime.capture(session.state.get_owner(target.id))
	var totals := ArmorRuntime.totals(view)
	check(totals.get("maximum") == 0 and totals.get("current") == 3 and not _snapshot(session).is_empty(), "temporary grant can exceed zero equipped maximum in valid snapshot")
	check(MageStatusEffect.prepare(target, &"burning", _source(3), "grant-gate", view).get("reason") == &"" and MageStatusEffect.prepare(target, &"bleeding", _source(8), "grant-gate", view).get("reason") == &"", "zero armor maximum admits burn and bleed despite positive grant")
	session.close()

func _invalid_v09_status_snapshots() -> void:
	var session := _fixture()
	var target := session.units[1]
	var original := target.to_snapshot_dict()
	check(not original.is_empty(), "malformed V09 status fixtures start from valid snapshot")
	var authored_burn: Dictionary = original.duplicate(true)
	authored_burn["armor"]["fractional"] = true
	authored_burn["elemental"]["burning_contributions"] = []
	authored_burn["elemental"]["poison_contributions"] = []
	check(not UnitState.validate_snapshot_dict(authored_burn), "V09 refuses legacy authored elemental even with fractional armor")
	var authored_bleed: Dictionary = original.duplicate(true)
	authored_bleed["armor"]["fractional"] = true
	authored_bleed["bleeding"]["contributions"] = []
	check(not UnitState.validate_snapshot_dict(authored_bleed), "V09 refuses legacy authored bleeding even with fractional armor")
	var huge_burn: Dictionary = original.duplicate(true)
	huge_burn["elemental"]["burning_stacks"] = ArmorRuntime.MAX_EXACT_HP / 2 + 1
	huge_burn["elemental"]["burning_ticks"] = 2
	huge_burn["elemental"]["burning_source"] = _source(3).to_dict()
	huge_burn["status_order"] = ["burning"]
	check(not UnitState.validate_snapshot_dict(huge_burn), "V09 rejects burn stacks whose double damage exceeds exact bound")
	var huge_bleed: Dictionary = original.duplicate(true)
	huge_bleed["bleeding"]["stacks"] = ArmorRuntime.MAX_EXACT_HP / 2 + 1
	huge_bleed["bleeding"]["ticks_left"] = 3
	huge_bleed["bleeding"]["source"] = _source(8).to_dict()
	huge_bleed["bleeding"]["hit_id"] = "oversized"
	huge_bleed["status_order"] = ["bleeding"]
	check(not UnitState.validate_snapshot_dict(huge_bleed), "V09 rejects bleed stack count above status bound")
	session.close()

func _thread_status_forecast() -> void:
	var session := _fixture()
	var target := session.units[1]
	check(_poison(session, target, 1, 2).status == ActionReceipt.APPLIED and _bleed(session, target).status == ActionReceipt.APPLIED, "thread forecast has two ordered statuses")
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var command := BleedingTurnCommand.new(Faction.Type.ENEMY, session.context.get_revision())
	var expected := ForecastSimulation.run(session.context, session._queue, command)
	var prepared := ForecastSimulation.prepare(session.context, session._queue, command)
	var owned := ForecastSimulation.take_prepared(prepared)
	check(owned != null and owned.reason == &"", "status forecast transfers detached prepared request")
	if owned != null:
		var thread := Thread.new()
		var started := thread.start(ForecastSimulation.run_prepared.bind(owned), Thread.PRIORITY_LOW)
		check(started == OK, "status forecast starts real worker thread")
		if started == OK:
			var deadline := Time.get_ticks_msec() + 5000
			while thread.is_alive() and Time.get_ticks_msec() < deadline: await create_timer(0.005).timeout
			check(not thread.is_alive(), "status forecast worker completes within deadline")
			var result := thread.wait_to_finish() as ForecastSimulation
			check(result != null and result.status == expected.status and result.events == expected.events and result.steps == expected.steps and result.snapshot_after == expected.snapshot_after and result.rng_after == expected.rng_after and result.counters_after == expected.counters_after, "thread forecast matches synchronous status forecast")
			check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator, "status worker leaves live state RNG counters and allocator untouched")
			var live := session._queue.submit(command, session.context)
			check(result != null and live.status == result.status and live.get_events() == result.events and live.get_steps() == result.steps and _snapshot(session) == result.snapshot_after and session.context.get_rng().to_dict() == result.rng_after and session.context.simulation_counters() == result.counters_after, "status worker forecast matches live queue")
		else:
			ForecastSimulation.discard_prepared(owned)
	session.close()

func _burn_callback_atomic_clear() -> void:
	var session := _fixture()
	var target := session.units[1]
	check(_bleed(session, target).status == ActionReceipt.APPLIED, "atomic burn fixture starts with bleeding")
	var saw_cleared: Array[bool] = [false]
	var mutate := func() -> void:
		saw_cleared[0] = target.bleeding.stacks == 0 and target.bleeding.ticks_left == 0 and target.status_order == ["burning"]
		target.guard_stance = true
	target.elemental.changed.connect(mutate)
	var result := _burn(session, target)
	target.elemental.changed.disconnect(mutate)
	check(result.status == ActionReceipt.FAULTED and saw_cleared[0], "first elemental signal observes cleared bleed and hostile stance callback faults")
	check(target.elemental.burning_stacks == 1 and target.bleeding.stacks == 0 and target.status_order == ["burning"], "fault retains atomic burn and bleed-clear prefix")
	check(not target.to_snapshot_dict().is_empty() and not _snapshot(session).is_empty(), "callback prefix remains a valid unit and full snapshot")
	var kinds: Array[StringName] = []
	for event: Dictionary in result.events: kinds.append(event.get("kind", &""))
	check(kinds.has(&"elemental_changed") and kinds.has(&"bleeding_changed"), "both actual status events remain in fault receipt")
	session.close()

func _freeze_gate_cases() -> void:
	for mode: String in ["dry", "wet", "frozen"]:
		var session := _fixture()
		var target := session.units[1]
		if mode == "wet": target.elemental.wet_turns = 1
		elif mode == "frozen": target.elemental.frozen_turns = 1
		var coat: ItemInstance = null
		for item: ItemInstance in session.state.get_owner(target.id)._items.values():
			if item.get_definition().id == &"armor_coat": coat = item
		check(coat != null, "freeze gate %s fixture has coat" % mode)
		if coat != null:
			coat.armor_remaining = 5
			var view := ArmorRuntime.capture(session.state.get_owner(target.id))
			check(MageStatusEffect.prepare(target, &"freeze", _source(3), "freeze-gate", view).get("reason") == &"status/armor_gate", "half armor blocks freeze on %s target" % mode)
			coat.armor_remaining = 4
			view = ArmorRuntime.capture(session.state.get_owner(target.id))
			var allowed := MageStatusEffect.prepare(target, &"freeze", _source(3), "freeze-gate", view)
			check(allowed.get("reason") == &"", "below half armor admits freeze on %s target" % mode)
			if mode == "wet" and allowed.has("after"):
				check(allowed["after"].get("frozen_turns") == 1, "wet target gains canonical one-turn freeze")
		session.close()

func _public_cast_prepayment() -> void:
	var session := _fixture()
	var actor := session.units[0]
	var target := session.units[1]
	check(session.board.move_unit(actor, Vector2i(3, 3)) and session.board.move_unit(target, Vector2i(4, 3)), "public cast rejection fixture places adjacent units")
	var coat: ItemInstance = null
	for item: ItemInstance in session.state.get_owner(target.id)._items.values():
		if item.get_definition().id == &"armor_coat": coat = item
	check(coat != null, "public cast rejection fixture has coat")
	for case_name: String in ["duration", "armor", "burning"]:
		if coat != null: coat.armor_remaining = 5 if case_name == "armor" else 0
		var effect: StringName = &"burning" if case_name == "burning" else &"freeze"
		var ticks := 2 if case_name == "duration" else 1
		var expected: StringName = &"balance/legacy_ability"
		var before := _snapshot(session)
		var rng_before := session.context.get_rng().to_dict().duplicate(true)
		var counters_before := session.context.simulation_counters()
		var main_before := actor.action_resources.get_main_left()
		var move_before := actor.move_points_left
		var command := ElementalCastCommand.new(actor.id, target.id, effect, session.context.get_revision(), ticks)
		var receipt := session._queue.submit(command, session.context)
		check(receipt.status == ActionReceipt.REJECTED and receipt.reason == expected, "public V09 %s cast rejects before payment" % case_name)
		check(not before.is_empty() and _snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before and actor.action_resources.get_main_left() == main_before and actor.move_points_left == move_before and target.status_order.is_empty(), "rejected %s cast preserves status resources RNG and revision" % case_name)
	session.close()

func _malformed_bleeding_events() -> void:
	var session := _fixture()
	var target := session.units[1]
	var applied := _bleed(session, target)
	check(applied.status == ActionReceipt.APPLIED and applied.events.size() == 1, "malformed event fixture has genuine bleeding draft")
	if applied.events.size() == 1:
		var genuine: Dictionary = applied.events[0]
		check(ActionEventValidator.valid_draft(genuine, session.context), "genuine V09 bleeding draft validates")
		for bad: Variant in ["3", [], true]:
			var malformed: Dictionary = genuine.duplicate(true)
			malformed["before"]["stacks"] = bad
			malformed["after"]["stacks"] = bad
			check(not ActionEventValidator.valid_draft(malformed, session.context), "malformed bleeding stacks %s rejects without exception" % str(bad))
	session.close()

func _wet_marker_callback_prefix() -> void:
	for legacy: bool in [false, true]:
		var session := _fixture()
		var actor := session.units[0]
		var target := session.units[1]
		check(session.board.move_unit(actor, Vector2i(3, 3)) and session.board.move_unit(target, Vector2i(4, 3)), "wet marker callback fixture places adjacent units")
		if legacy:
			actor.rules_version = 0
			target.rules_version = 0
			actor.has_moved = false
			target.has_moved = false
		else:
			actor.archetype_id = &"mage"
			actor.combat_perks = CombatPerksState.new()
			actor.combat_perks.class_v09 = ClassV09State.make(&"mage", &"unit.wet")
			var item_definitions: Dictionary = {}
			for owner: ItemOwnerState in session.state.get_owners():
				for item_id: StringName in owner._definitions: item_definitions[item_id] = owner._definitions[item_id].duplicate(true)
			var ability := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), item_definitions, true, true))
			ability.serials = [1, 1]; ability.ended = [0, 1]; ability.team = Faction.Type.PLAYER; ability.stage = "active"; ability.mage_allowed = true
			session.state.abilities = ability
			check(ClassV09State.valid_for(&"mage", actor.combat_perks.class_v09) and BattleAbilityState.valid(ability.to_dict()) and not _snapshot(session).is_empty(), "new wet callback fixture has selected Mage support and active ability clock")
		var flip := func() -> void: target.rules_version = 9 if legacy else 0
		target.elemental.changed.connect(flip)
		var command: Command = ElementalCastCommand.new(actor.id, target.id, &"wet", session.context.get_revision()) if legacy else ClassV09SupportCommand.new(actor.id, target.id, &"unit.wet", session.context.get_revision())
		var receipt := session._queue.submit(command, session.context)
		target.elemental.changed.disconnect(flip)
		check(receipt.status == ActionReceipt.FAULTED and receipt.reason == &"status/checkpoint" and target.elemental.wet_turns == 3, "wet marker callback faults after actual status write in %s mode" % ("legacy" if legacy else "V09"))
		var cast_seen := false
		var status_event: Dictionary = {}
		for event: Dictionary in receipt.get_events():
			if event.get("kind") == (&"elemental_cast" if legacy else &"class_ability_used"): cast_seen = true
			if event.get("kind") == &"elemental_changed": status_event = event
		check(cast_seen and not status_event.is_empty(), "wet fault preserves cast and elemental status events")
		if not status_event.is_empty():
			if legacy:
				check(not status_event.has("rules_version") and not status_event.has("status_order_before") and not status_event.has("status_order_after"), "legacy fault retains its own unmarked status event")
			else:
				check(status_event.get("rules_version") == 9 and status_event.get("status_order_before") == [] and status_event.get("status_order_after") == [], "V09 fault retains its own marked status event")
		session.close()

func run() -> void:
	_poison_ticks()
	_burning_and_bleeding()
	_burn_reactions()
	_acid()
	_status_order()
	_lethal_suppresses_later()
	_armor_gate()
	_snapshot_rules()
	_event_metadata()
	_callback_faults()
	_forced_bleeding_move()
	_temporary_grant_gate()
	_invalid_v09_status_snapshots()
	await _thread_status_forecast()
	_burn_callback_atomic_clear()
	_freeze_gate_cases()
	_public_cast_prepayment()
	_malformed_bleeding_events()
	_wet_marker_callback_prefix()
	print("BALANCE V09 STATUSES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
