extends "res://tests/test_balance_v09_equipment.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 EQUIPMENT EDGES: " + label)


func _enemy_hit_repair_and_bash() -> void:
	var session := _bash_fixture()
	var shieldbearer := session.units[0]
	var enemy := session.units[1]
	var mage := session.units[2]
	var owner := session.state.get_owner(shieldbearer.id)
	var equipment := session.state.get_equipment(shieldbearer.id)
	var shield := equipment.get_equipped(EquipmentState.EquipSlot.SHIELD)
	var body := equipment.get_equipped(EquipmentState.EquipSlot.ARMOR)
	check(session.board.move_unit(session.units[3], Vector2i(7, 3)), "incoming hit removes unrelated enemy surround bonus")
	enemy.archetype_id = &""
	enemy.stats.set_base_value(StatTypes.StatType.STRENGTH, 8.0)
	enemy.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
	enemy.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	enemy.action_resources._set_for_refill(1, 0)
	var clock := session.state.abilities
	clock.serials = [1, 2]; clock.ended = [1, 1]; clock.team = Faction.Type.ENEMY; clock.stage = "active"; clock.mage_allowed = false
	check(BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "enemy active clock and intrinsic gear form valid full snapshot")
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var incoming := _attack(session, enemy, shieldbearer)
	var hit := _parity(session, incoming, ActionReceipt.APPLIED, "actual incoming A8 spends intrinsic shield then body")
	check(hit.status == ActionReceipt.APPLIED and shield.armor_remaining == 0 and body.armor_remaining == 6 and shieldbearer.vitals.get_hp() == 50.0 and session.context.get_rng().to_dict() == rng_before, "real A8 drains shield six then body two without HP or RNG draw")
	clock.serials = [2, 2]; clock.ended = [1, 2]; clock.team = Faction.Type.PLAYER; clock.stage = "active"; clock.mage_allowed = true
	shieldbearer.action_resources._set_for_refill(1, 0)
	check(_bash(session).validate(session.context) == &"class/shield_broken", "empty intrinsic shield disables Bash before actor main payment")
	mage.archetype_id = &"mage"
	mage.combat_perks = CombatPerksState.new()
	mage.combat_perks.class_v09 = ClassV09State.make(&"mage", &"unit.armor_restore")
	mage.action_resources._set_for_refill(1, 0)
	var old_rules := session.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	definitions.append(ClassV09Kit.definition(ClassV09Kit.FIRE_ARROW))
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	clock = BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true, true))
	clock.serials = [2, 2]; clock.ended = [1, 2]; clock.team = Faction.Type.PLAYER; clock.stage = "active"; clock.mage_allowed = true
	session.state.abilities = clock
	check(ClassV09State.valid_for(&"mage", mage.combat_perks.class_v09) and BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "friendly Mage repair has valid class catalog and owner clock")
	var protection_before := shieldbearer.armor.protection_v09.duplicate(true)
	var repaired := _parity(session, ClassV09SupportCommand.new(mage.id, shieldbearer.id, &"unit.armor_restore", session.context.get_revision()), ActionReceipt.APPLIED, "Mage repairs worn intrinsic shieldbearer armor")
	var total := ArmorRuntime.totals(ArmorRuntime.capture(owner))
	check(repaired.status == ActionReceipt.APPLIED and total.get("current") == 11 and shield.armor_remaining > 0 and shieldbearer.armor.protection_v09 == protection_before, "ordinary repair adds five to current six, reopens shield and creates no magic layer")
	check(mage.action_resources.get_main_left() == 0 and mage.combat_perks.class_v09.ready_turns.get("unit.armor_restore", -1) == 5 and shieldbearer.action_resources.get_main_left() == 1, "repair charges only Mage main/CD, preserving Shieldbearer main")
	check(_bash(session).validate(session.context) == &"", "repaired intrinsic shield reopens Bash admission")
	var bash := _parity(session, _bash(session), ActionReceipt.APPLIED, "Shieldbearer Bash after friendly shield repair")
	check(bash.status == ActionReceipt.APPLIED and enemy.vitals.get_hp() == 44.0 and shieldbearer.action_resources.get_main_left() == 0 and shieldbearer.combat_perks.class_v09.ready_turns.get("attack:v09_shield_bash", -1) == 4, "repaired shield supports fixed Bash six, I3 and one paid CD")
	session.close()


func _duplicate_intrinsic_rejected() -> void:
	var session := _bash_fixture()
	var actor := session.units[0]
	var owner := session.state.get_owner(actor.id)
	var shield := session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.SHIELD)
	var before_id: int = owner._next_item_id
	var before_count: int = owner._items.size()
	var duplicate := owner.create_item(ClassV09Equipment.definition(&"shieldbearer", EquipmentState.EquipSlot.SHIELD))
	check(duplicate == null and owner._next_item_id == before_id and owner._items.size() == before_count and ClassV09EquipmentRuntime.shield(owner).get("instance_id") == shield.get_item_instance_id(), "duplicate intrinsic creation rejects before item ID allocation or owner mutation")
	var malformed := _snapshot(session)
	for record: Dictionary in malformed["owners"]:
		if record["owner_unit_id"] != actor.id: continue
		for item: Dictionary in record["items"]:
			if item["definition_id"] != String(shield.get_definition_id()): continue
			var extra := item.duplicate(true)
			extra["item_instance_id"] = before_id
			extra["armor_origin_owner"] = actor.id
			extra["armor_origin_item"] = before_id
			extra["placement"] = 0
			extra["active"] = false
			record["items"].append(extra)
			record["next_item_id"] = before_id + 1
			break
	check(ItemSimulationSnapshot.from_dict(malformed).code != ItemSnapshotResult.Code.OK, "snapshot rejects second intrinsic item with same definition and distinct IDs")
	check(not _snapshot(session).is_empty(), "duplicate refusal leaves original snapshot valid")
	session.close()


func _definition_callback_fault() -> void:
	for changed: String in ["id", "perks"]:
		var session := _bash_fixture()
		var actor := session.units[0]
		var target := session.units[1]
		var shield := session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.SHIELD)
		var definition := shield.get_definition()
		var flip := func(_old: float, _new: float) -> void:
			if changed == "id": definition.id = &"hostile_changed"
			else: definition.equipment_perks = [&"extra_attack"]
		target.vitals.hp_changed.connect(flip)
		var receipt := session._queue.submit(_bash(session), session.context)
		target.vitals.hp_changed.disconnect(flip)
		check(receipt.status == ActionReceipt.FAULTED and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get("attack:v09_shield_bash", -1) == 3, "hostile intrinsic definition %s mutation faults after Bash main/CD prefix" % changed)
		check(target.vitals.get_hp() == 44.0 and target.vitals.get_balance() == 0.0 and _events(receipt, &"attacked").size() == 1, "definition callback keeps actual first six HP loss and stops before impact: " + changed)
		session.close()


func _malformed_durability() -> void:
	var values: Array = ["6", {}, []]
	for value: Variant in values:
		var session := _bash_fixture()
		var actor := session.units[0]
		var shield := session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.SHIELD)
		shield.armor_remaining = value
		var counters := session.context.simulation_counters()
		check(ClassV09EquipmentRuntime.shield(session.state.get_owner(actor.id)).reason == &"class/shield_required" and _bash(session).validate(session.context) == &"class/shield_required", "nonnumeric durability is refused safely by direct UI admission")
		var receipt := session._queue.submit(_bash(session), session.context)
		check(receipt.status == ActionReceipt.REJECTED and receipt.get_events().is_empty() and session.context.simulation_counters() == counters and actor.action_resources.get_main_left() == 1 and actor.combat_perks.class_v09.ready_turns["attack:v09_shield_bash"] == 0, "malformed durability root refusal spends no action, cooldown or IDs")
		shield.armor_remaining = 6
		session.close()

func run() -> void:
	_enemy_hit_repair_and_bash()
	_duplicate_intrinsic_rejected()
	_definition_callback_fault()
	_malformed_durability()
	print("BALANCE V09 EQUIPMENT EDGES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
