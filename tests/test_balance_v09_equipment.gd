extends "res://tests/test_balance_v09_fire_arrow.gd"

const AttackWorker = preload("res://scripts/demo/attack_forecast_worker.gd")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 EQUIPMENT: " + label)


func _populate(session: BattleArmorSession, unit: UnitState) -> bool:
	var owner := session.state.get_owner(unit.id)
	var equipment := session.state.get_equipment(unit.id)
	unit.armor.in_battle = false
	equipment.clear()
	var populated := ClassV09EquipmentRuntime.populate(owner, equipment)
	unit.armor.in_battle = true
	return populated


func _bash_fixture(populate_gear: bool = true) -> BattleArmorSession:
	var session := _base(&"shieldbearer")
	var actor := session.units[0]
	if populate_gear: check(_populate(session, actor), "Shieldbearer fixture receives fixed intrinsic gear")
	actor.combat_perks.class_v09 = ClassV09State.make(&"shieldbearer", ClassV09Kit.ability_id(ClassV09Kit.SHIELD_BASH))
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 9.0)
	var old_rules := session.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	definitions.append(ClassV09Kit.definition(ClassV09Kit.SHIELD_BASH))
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true, true))
	clock.serials = [1, 1]; clock.ended = [0, 1]; clock.team = Faction.Type.PLAYER; clock.stage = "active"; clock.mage_allowed = true
	session.state.abilities = clock
	check(ClassV09State.valid_for(&"shieldbearer", actor.combat_perks.class_v09) and session.context.get_attack_rules().validate() == &"" and BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "Shield Bash fixture has valid selected class, registered definition, clock and snapshot")
	return session


func _bash(session: BattleArmorSession) -> AttackCommand:
	return _attack(session, session.units[0], session.units[1], ClassV09Kit.SHIELD_BASH)


func _equipment_setup_and_locks() -> void:
	var maxima := {&"shieldbearer": 14, &"fighter": 10, &"rogue": 6, &"archer": 4, &"mage": 4}
	for class_id: StringName in maxima:
		var session := _base(class_id)
		var actor := session.units[0]
		var owner := session.state.get_owner(actor.id)
		var equipment := session.state.get_equipment(actor.id)
		check(_populate(session, actor), "populate grants canonical intrinsic set for " + String(class_id))
		var expected_count := 5 if class_id == &"shieldbearer" else 4
		var view := ArmorRuntime.capture(owner)
		var totals := ArmorRuntime.totals(view)
		check(equipment.get_occupied_slots().size() == expected_count and totals.get("maximum") == maxima[class_id] and totals.get("current") == maxima[class_id], "equipped intrinsic armor maximum and remaining match class " + String(class_id))
		var armor_item := equipment.get_equipped(EquipmentState.EquipSlot.ARMOR)
		check(armor_item != null and equipment.get_equipped(EquipmentState.EquipSlot.WEAPON) != null and equipment.get_equipped(EquipmentState.EquipSlot.HELMET) != null and equipment.get_equipped(EquipmentState.EquipSlot.BOOTS) != null, "all fixed base slots are occupied: " + String(class_id))
		check(equipment.unequip(EquipmentState.EquipSlot.ARMOR) == null, "intrinsic body cannot be unequipped: " + String(class_id))
		actor.armor.in_battle = false
		equipment.clear()
		check(equipment.get_occupied_slots().size() == expected_count and equipment.get_equipped(EquipmentState.EquipSlot.ARMOR) == armor_item, "clear cannot remove intrinsic slots: " + String(class_id))
		var old_item: ItemInstance = null
		for candidate: ItemInstance in owner._items.values():
			if candidate.get_definition_id() == &"armor_coat": old_item = candidate
		check(old_item != null and not equipment.equip(EquipmentState.EquipSlot.ARMOR, old_item), "legacy gear cannot replace intrinsic body: " + String(class_id))
		check(not session.state.get_inventory(actor.id).add_item(armor_item), "intrinsic equipped item cannot enter inventory: " + String(class_id))
		check(not ClassV09EquipmentRuntime.populate(owner, equipment), "population is single-use and does not replace fixed gear: " + String(class_id))
		actor.armor.in_battle = true
		check(not _snapshot(session).is_empty(), "locked gear remains a valid full snapshot: " + String(class_id))
		if class_id == &"shieldbearer":
			var shield := ClassV09EquipmentRuntime.shield(owner)
			check(shield.get("reason", &"missing") == &"" and shield.get("maximum") == 6 and shield.get("remaining") == 6 and shield.get("instance_id") == equipment.get_equipped(EquipmentState.EquipSlot.SHIELD).get_item_instance_id(), "Shieldbearer owns active six-point intrinsic shield")
		else: check(ClassV09EquipmentRuntime.shield(owner).get("reason") == &"class/shield_required", "other classes have no Bash shield capability")
		if class_id == &"mage":
			equipment.close()
			check(equipment.is_closed() and not armor_item.is_active(), "close tears down fixed equipment as lifecycle operation")
		session.close()


func _shield_first_and_snapshot() -> void:
	var session := _bash_fixture()
	var actor := session.units[0]
	var owner := session.state.get_owner(actor.id)
	var shield := session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.SHIELD)
	var body := session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.ARMOR)
	var before_rng := session.context.get_rng().to_dict().duplicate(true)
	var raw: Array[Dictionary] = [{"type": "physical", "policy": "standard", "numerator": 8, "denominator": 1, "source": "test"}]
	var plan := BalanceV09ArmorRuntime.plan(ArmorRuntime.capture(owner), raw, 50.0, 50.0, session.context.get_rng())
	var changes: Dictionary = {}
	for change: Dictionary in plan.get("item_changes", []): changes[change.id] = change
	check(plan.get("reason", &"invalid") == &"" and plan.get("draws", -1) == 0 and session.context.get_rng().to_dict() == before_rng, "shield-first incoming hit uses no RNG and does not change live state")
	check(changes.get(shield.get_item_instance_id(), {}).get("before") == 6 and changes.get(shield.get_item_instance_id(), {}).get("after") == 0 and changes.get(body.get_item_instance_id(), {}).get("before") == 8 and changes.get(body.get_item_instance_id(), {}).get("after") == 6, "eight damage drains shield six before body two")
	check(shield.armor_remaining == 6 and body.armor_remaining == 8 and plan.get("hp_after") == 50, "pure incoming plan leaves original item durability and HP unchanged")
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	check(captured.code == ItemSnapshotResult.Code.OK and captured.snapshot != null, "intrinsic equipment captures full snapshot")
	if captured.snapshot != null:
		var restored := captured.snapshot.instantiate(_definitions(session))
		check(restored.code == ItemSnapshotResult.Code.OK and restored.state != null, "intrinsic equipment restores with canonical definitions")
		if restored.state != null:
			var copy := ItemSimulationSnapshot.capture(restored.state, [])
			check(copy.code == ItemSnapshotResult.Code.OK and copy.snapshot.canonical_bytes() == captured.snapshot.canonical_bytes(), "intrinsic equipment snapshot roundtrips byte-exactly")
			for inventory: InventoryState in restored.state.get_inventories(): inventory.close()
			for equipment: EquipmentState in restored.state.get_equipment_facades(): equipment.close()
			for restored_owner: ItemOwnerState in restored.state.get_owners(): restored_owner.close()
			restored.state.get_board().resize(0, 0)
		var malformed := captured.snapshot.to_dict()
		for record: Dictionary in malformed["owners"]:
			if record["owner_unit_id"] != actor.id: continue
			for item: Dictionary in record["items"]:
				if item["definition_id"] == String(shield.get_definition_id()): item["placement"] = ItemOwnerState.INVENTORY_PLACEMENT
		check(ItemSimulationSnapshot.from_dict(malformed).code != ItemSnapshotResult.Code.OK, "intrinsic shield refuses inventory placement in snapshot")
		malformed = captured.snapshot.to_dict()
		for unit: Dictionary in malformed["board_snapshot"]["board"]["units"]:
			if unit["id"] == actor.id: unit["archetype_id"] = "fighter"
		check(ItemSimulationSnapshot.from_dict(malformed).code != ItemSnapshotResult.Code.OK, "intrinsic shieldbearer gear refuses mismatched class owner")
		malformed = captured.snapshot.to_dict()
		for record: Dictionary in malformed["owners"]:
			if record["owner_unit_id"] != actor.id: continue
			for definition: Dictionary in record["definitions"]:
				if definition["id"] == String(shield.get_definition_id()): definition["armor_max"] = 7
		check(ItemSimulationSnapshot.from_dict(malformed).code != ItemSnapshotResult.Code.OK, "intrinsic shield definition refuses noncanonical maximum")
	session.close()


func _bash_damage_and_admission() -> void:
	for case_name: String in ["full", "worn", "fractional_marker", "critical", "exhausted", "range", "missing"]:
		var session := _bash_fixture(case_name != "missing")
		var actor := session.units[0]
		var target := session.units[1]
		var owner := session.state.get_owner(actor.id)
		var shield: ItemInstance = session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.SHIELD)
		if case_name == "worn": shield.armor_remaining = 1
		if case_name == "fractional_marker":
			actor.armor.fractional = true
			shield.armor_remaining = 6.0
			check(not _snapshot(session).is_empty(), "historical fractional marker with whole shield durability is a valid snapshot")
		if case_name == "exhausted": shield.armor_remaining = 0
		if case_name == "critical": target.control.entangled_turns = 1
		if case_name == "range": check(session.board.move_unit(target, Vector2i(5, 3)), "Bash range fixture places target two cells away")
		actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 0.0 if case_name == "full" else 20.0)
		var before := _snapshot(session)
		var expected := ActionReceipt.REJECTED if case_name in ["exhausted", "range", "missing"] else ActionReceipt.APPLIED
		var receipt := _parity(session, _bash(session), expected, "Shield Bash " + case_name)
		if expected == ActionReceipt.APPLIED:
			var attacked := _events(receipt, &"attacked")
			var critical := case_name == "critical"
			check(target.vitals.get_hp() == (38.0 if critical else 44.0) and target.vitals.get_balance() == (6.0 if critical else 3.0), "Bash %s uses shield max six and I3 independent of A and current shield durability" % case_name)
			check(attacked.size() == 1 and attacked[0].get("class_ready_turn") == 3 and attacked[0].get("modifiers", {}).get("critical") == critical and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get("attack:v09_shield_bash", -1) == 3, "Bash %s pays one main/CD1 and reports critical correctly" % case_name)
			check(ClassV09EquipmentRuntime.shield(owner).get("remaining") == (1 if case_name == "worn" else 6), "Bash itself does not consume shield durability")
		else:
			check(receipt.status == ActionReceipt.REJECTED and _snapshot(session) == before and actor.action_resources.get_main_left() == 1 and actor.combat_perks.class_v09.ready_turns.get("attack:v09_shield_bash", -1) == 0, "Bash refuses %s before main and CD" % case_name)
			if case_name == "exhausted": check(receipt.reason == &"class/shield_broken", "empty shield gives explicit capability reason")
		session.close()

	var wrong := _base(&"fighter")
	var actor := wrong.units[0]
	actor.combat_perks.uses_bonus_actions = true
	actor.combat_perks.warrior = WarriorKit.make()
	actor.combat_perks.class_v09 = ClassV09State.make(&"fighter", &"attack:v09_crush")
	var old_rules := wrong.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	definitions.append(ClassV09Kit.definition(ClassV09Kit.SHIELD_BASH))
	wrong.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var clock := BattleAbilityState.create(AbilityCatalog.build(wrong.context.get_attack_rules(), _definitions(wrong), true, true))
	clock.serials = [1, 1]; clock.ended = [0, 1]; clock.team = Faction.Type.PLAYER; clock.stage = "active"; clock.mage_allowed = true
	wrong.state.abilities = clock
	var before := _snapshot(wrong)
	var refused := _parity(wrong, _bash(wrong), ActionReceipt.REJECTED, "wrong class cannot use Shield Bash")
	check(refused.status == ActionReceipt.REJECTED and _snapshot(wrong) == before and actor.action_resources.get_main_left() == 1, "fighter cannot borrow selected Shieldbearer Bash")
	wrong.close()


func _callback_fault() -> void:
	var session := _bash_fixture()
	var actor := session.units[0]
	var target := session.units[1]
	var shield := session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.SHIELD)
	var flip := func(_before: float, _after: float) -> void: shield.armor_remaining = 0
	target.vitals.hp_changed.connect(flip)
	var receipt := session._queue.submit(_bash(session), session.context)
	target.vitals.hp_changed.disconnect(flip)
	check(receipt.status == ActionReceipt.FAULTED and shield.armor_remaining == 0 and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get("attack:v09_shield_bash", -1) == 3, "hostile HP callback mutating shield durability faults after paid actual prefix")
	check(target.vitals.get_hp() == 44.0 and target.vitals.get_balance() == 0.0 and _events(receipt, &"attacked").size() == 1, "fault preserves Bash HP write but stops before impact")
	session.close()


func _worker_bash() -> void:
	var session := _bash_fixture()
	var actor := session.units[0]
	var target := session.units[1]
	var equipment := session.state.get_equipment(actor.id)
	check(equipment.get_equipped(EquipmentState.EquipSlot.SHIELD) != null and equipment.get_equipped(EquipmentState.EquipSlot.HELMET) != null and equipment.get_equipped(EquipmentState.EquipSlot.BOOTS) != null, "Bash worker includes the three new equipment slots")
	var command := _bash(session)
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var expected := AttackForecast.build(session.context, session._queue, command)
	var prepared := ForecastSimulation.prepare(session.context, session._queue, command, true)
	check(prepared != null and prepared.reason == &"" and prepared.clone_requested and prepared.cloned_state != null, "Bash worker prepares a real checked clone with new equipment slots")
	var worker := AttackWorker.new()
	worker.start(prepared)
	var result: AttackForecast = null
	var deadline := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < deadline:
		result = worker.take_finished()
		if result != null: break
		await create_timer(0.005).timeout
	if result == null:
		worker.close()
		check(false, "Bash AttackForecastWorker completes within five seconds")
		session.close()
		return
	check(worker.take_finished() == null and AttackForecast.build_prepared(prepared).reason == &"preview/request_consumed", "Bash Thread request is single take and one-shot")
	check(result.status == ActionReceipt.APPLIED and expected.status == ActionReceipt.APPLIED and result.reason == expected.reason and result.units == expected.units and result.events == expected.events and result.steps == expected.steps, "Bash Thread matches synchronous AttackForecast receipt and units")
	check(result.snapshot_before == expected.snapshot_before and result.snapshot_after == expected.snapshot_after and result.rng_after == expected.rng_after and result.counters_after == expected.counters_after, "Bash Thread matches sync full snapshots, RNG and counters")
	check(result.snapshot_before == before and _snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and UnitId.get_counter() == allocator, "Bash forecasts leave live intrinsic gear and runtime unchanged")
	var live := session._queue.submit(command, session.context)
	check(live.status == result.status and live.reason == result.reason and live.get_events() == result.events and live.get_steps() == result.steps and _snapshot(session) == result.snapshot_after and session.context.get_rng().to_dict() == result.rng_after and session.context.simulation_counters() == result.counters_after, "Bash live queue matches actual Thread")
	check(target.vitals.get_hp() == 44.0 and actor.action_resources.get_main_left() == 0 and ClassV09EquipmentRuntime.shield(session.state.get_owner(actor.id)).get("remaining") == 6, "Bash worker leaves shield durability and applies fixed six damage")
	worker.close()
	session.close()


func run() -> void:
	_equipment_setup_and_locks()
	_shield_first_and_snapshot()
	_bash_damage_and_admission()
	_callback_fault()
	await _worker_bash()
	print("BALANCE V09 EQUIPMENT RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
