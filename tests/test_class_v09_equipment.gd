extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL CLASS V09 EQUIPMENT: " + label)


func _catalog() -> void:
	var expected_armor := {&"shieldbearer": 14, &"fighter": 10, &"rogue": 6, &"archer": 4, &"mage": 4}
	var weapon_names := {&"shieldbearer": "Меч", &"fighter": "Меч", &"rogue": "Парные кухонные ножи", &"archer": "Лук", &"mage": "Посох"}
	var seen: Dictionary = {}
	for class_id: StringName in expected_armor:
		var entries := ClassV09Equipment.definitions(class_id)
		var slots: Array[int] = []
		var armor_total := 0
		for entry: Dictionary in entries:
			var slot: int = entry["slot"]
			var item: ItemDef = entry["definition"]
			slots.append(slot)
			armor_total += item.armor_max
			var parsed := ClassV09Equipment.parse(item.id)
			check(ClassV09Equipment.is_intrinsic(item.id) and parsed == {"class_id": class_id, "slot": slot} and ClassV09Equipment.id_for(class_id, slot) == item.id, "canonical unique ID and exact parser: " + String(item.id))
			check(not seen.has(item.id) and ClassV09Equipment.valid_definition(item), "fresh definition is valid and globally unique: " + String(item.id))
			seen[item.id] = true
			check(item.effects.is_empty() and item.equipment_perks.is_empty() and item.max_charges == 0 and item.use_heal_amount == 0.0 and not item.use_summon and item.summon_definition == null and item.cooldown_turns == 0 and item.armor_resistances == {"physical": 0, "fire": 0}, "intrinsic gear has no perk, attribute, active, resistance or summon effect: " + String(item.id))
			if slot == EquipmentState.EquipSlot.WEAPON: check(item.display_name == weapon_names[class_id], "weapon uses class equipment name: " + String(class_id))
			elif slot == EquipmentState.EquipSlot.ARMOR: check(item.display_name == "Доспех", "body armor has canonical name")
			elif slot == EquipmentState.EquipSlot.SHIELD: check(item.display_name == "Щит", "intrinsic shield has canonical name")
			elif slot == EquipmentState.EquipSlot.HELMET: check(item.display_name == "Шлем", "intrinsic helmet has canonical name")
			elif slot == EquipmentState.EquipSlot.BOOTS: check(item.display_name == "Сапоги", "intrinsic boots have canonical name")
		var expected_slots: Array[int] = [EquipmentState.EquipSlot.WEAPON, EquipmentState.EquipSlot.ARMOR]
		if class_id == &"shieldbearer": expected_slots.append(EquipmentState.EquipSlot.SHIELD)
		expected_slots.append_array([EquipmentState.EquipSlot.HELMET, EquipmentState.EquipSlot.BOOTS])
		check(slots == expected_slots and armor_total == expected_armor[class_id], "canonical slot order and armor total for " + String(class_id))
		if class_id == &"shieldbearer":
			check(entries[1]["definition"].armor_max == 8 and entries[2]["definition"].armor_max == 6, "Shieldbearer body eight plus shield six equals fourteen")
		else:
			check(ClassV09Equipment.id_for(class_id, EquipmentState.EquipSlot.SHIELD) == &"" and ClassV09Equipment.definition(class_id, EquipmentState.EquipSlot.SHIELD) == null, "other classes cannot own intrinsic shield: " + String(class_id))
	check(seen.size() == 21, "five classes receive twenty-one distinct intrinsic definitions")


func _independence_and_validation() -> void:
	var first := ClassV09Equipment.definition(&"fighter", EquipmentState.EquipSlot.ARMOR)
	var second := ClassV09Equipment.definition(&"fighter", EquipmentState.EquipSlot.ARMOR)
	check(first != second and ClassV09Equipment.valid_definition(first) and ClassV09Equipment.valid_definition(second), "definition calls return independent resources")
	first.armor_max = 9
	check(not ClassV09Equipment.valid_definition(first) and second.armor_max == 10 and ClassV09Equipment.valid_definition(second), "tampered armor value is rejected without changing another definition")
	first.armor_resistances["fire"] = 2
	check(second.armor_resistances["fire"] == 0, "separate definitions do not share nested resistance dictionaries")
	first = ClassV09Equipment.definition(&"fighter", EquipmentState.EquipSlot.WEAPON)
	first.equipment_perks = [&"extra_attack"]
	check(not ClassV09Equipment.valid_definition(first), "intrinsic weapon cannot carry legacy extra attack")
	first = ClassV09Equipment.definition(&"rogue", EquipmentState.EquipSlot.WEAPON)
	first.effects.append(StatModifierEffect.new())
	check(not ClassV09Equipment.valid_definition(first), "intrinsic weapon cannot carry attribute or piercing effects")
	first = ClassV09Equipment.definition(&"mage", EquipmentState.EquipSlot.HELMET)
	first.armor_resistances["fire"] = 1
	check(not ClassV09Equipment.valid_definition(first), "intrinsic helmet cannot carry resistance")
	first = ClassV09Equipment.definition(&"archer", EquipmentState.EquipSlot.BOOTS)
	first.display_name = "Свои сапоги"
	first.description = "Только подпись"
	check(ClassV09Equipment.valid_definition(first), "pure presentation text does not change intrinsic mechanics")
	var copies := ClassV09Equipment.definitions(&"rogue")
	(copies[1]["definition"] as ItemDef).armor_max = 1
	check((ClassV09Equipment.definitions(&"rogue")[1]["definition"] as ItemDef).armor_max == 6, "definition arrays do not share mutable ItemDef resources")


func _invalid_ids() -> void:
	check(ClassV09Equipment.definitions(&"unknown").is_empty() and ClassV09Equipment.definition(&"unknown", EquipmentState.EquipSlot.WEAPON) == null and ClassV09Equipment.id_for(&"unknown", EquipmentState.EquipSlot.WEAPON) == &"", "unknown class fails closed")
	check(ClassV09Equipment.definition(&"mage", EquipmentState.EquipSlot.TRINKET) == null and ClassV09Equipment.id_for(&"mage", -1) == &"" and ClassV09Equipment.id_for(&"mage", 99) == &"", "unsupported slot fails closed")
	for bad: StringName in [&"intrinsic_v09:", &"intrinsic_v09:mage", &"intrinsic_v09:mage:shield", &"intrinsic_v09:unknown:weapon", &"intrinsic_v09:mage:trinket", &"intrinsic_v09:mage:boots:extra", &"intrinsic_v09::weapon"]:
		check(ClassV09Equipment.is_intrinsic(bad) and ClassV09Equipment.parse(bad).is_empty(), "reserved malformed intrinsic ID cannot be parsed: " + String(bad))
	check(not ClassV09Equipment.is_intrinsic(&"weapon:mage") and ClassV09Equipment.parse(&"weapon:mage").is_empty(), "old gear ID is not intrinsic")


func run() -> void:
	_catalog()
	_independence_and_validation()
	_invalid_ids()
	print("CLASS V09 EQUIPMENT RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
