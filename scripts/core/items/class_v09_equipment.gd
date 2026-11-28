extends RefCounted
class_name ClassV09Equipment

const PREFIX: String = "intrinsic_v09:"


static func is_intrinsic(id: StringName) -> bool:
	return String(id).begins_with(PREFIX)


static func _slot_word(slot: int) -> String:
	match slot:
		EquipmentState.EquipSlot.WEAPON: return "weapon"
		EquipmentState.EquipSlot.ARMOR: return "armor"
		EquipmentState.EquipSlot.SHIELD: return "shield"
		EquipmentState.EquipSlot.HELMET: return "helmet"
		EquipmentState.EquipSlot.BOOTS: return "boots"
	return ""


static func _word_slot(word: String) -> int:
	match word:
		"weapon": return EquipmentState.EquipSlot.WEAPON
		"armor": return EquipmentState.EquipSlot.ARMOR
		"shield": return EquipmentState.EquipSlot.SHIELD
		"helmet": return EquipmentState.EquipSlot.HELMET
		"boots": return EquipmentState.EquipSlot.BOOTS
	return -1


static func parse(id: StringName) -> Dictionary:
	if not is_intrinsic(id): return {}
	var parts := String(id).split(":", true)
	if parts.size() != 3 or parts[0] != "intrinsic_v09": return {}
	var class_id := StringName(parts[1])
	if BalanceV09Rules.class_base(class_id).is_empty(): return {}
	var slot := _word_slot(parts[2])
	if slot < 0 or (slot == EquipmentState.EquipSlot.SHIELD and class_id != &"shieldbearer"): return {}
	return {"class_id": class_id, "slot": slot}


static func id_for(class_id: StringName, slot: int) -> StringName:
	if BalanceV09Rules.class_base(class_id).is_empty(): return &""
	var word := _slot_word(slot)
	if word.is_empty() or (slot == EquipmentState.EquipSlot.SHIELD and class_id != &"shieldbearer"): return &""
	return StringName(PREFIX + String(class_id) + ":" + word)


static func definition(class_id: StringName, slot: int) -> ItemDef:
	var id := id_for(class_id, slot)
	if id == &"": return null
	var result := ItemDef.new()
	result.id = id
	result.armor_resistances = {"physical": 0, "fire": 0}
	match slot:
		EquipmentState.EquipSlot.WEAPON:
			match class_id:
				&"shieldbearer", &"fighter": result.display_name = "Меч"
				&"rogue": result.display_name = "Парные кухонные ножи"
				&"archer": result.display_name = "Лук"
				&"mage": result.display_name = "Посох"
		EquipmentState.EquipSlot.ARMOR:
			result.display_name = "Доспех"
			result.armor_max = int(BalanceV09Rules.class_base(class_id)["armor"]) - (6 if class_id == &"shieldbearer" else 0)
		EquipmentState.EquipSlot.SHIELD:
			result.display_name = "Щит"
			result.armor_max = 6
		EquipmentState.EquipSlot.HELMET: result.display_name = "Шлем"
		EquipmentState.EquipSlot.BOOTS: result.display_name = "Сапоги"
	return result


static func definitions(class_id: StringName) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if BalanceV09Rules.class_base(class_id).is_empty(): return result
	var slots: Array[int] = [EquipmentState.EquipSlot.WEAPON, EquipmentState.EquipSlot.ARMOR]
	if class_id == &"shieldbearer": slots.append(EquipmentState.EquipSlot.SHIELD)
	slots.append_array([EquipmentState.EquipSlot.HELMET, EquipmentState.EquipSlot.BOOTS])
	for slot: int in slots:
		result.append({"slot": slot, "definition": definition(class_id, slot)})
	return result


static func valid_definition(value: ItemDef) -> bool:
	if value == null or value.get_script() != ItemDef: return false
	var parsed := parse(value.id)
	if parsed.is_empty(): return false
	var maximum := 0
	if parsed.slot == EquipmentState.EquipSlot.SHIELD: maximum = 6
	elif parsed.slot == EquipmentState.EquipSlot.ARMOR: maximum = int(BalanceV09Rules.class_base(parsed.class_id).armor) - (6 if parsed.class_id == &"shieldbearer" else 0)
	return value.armor_max == maximum and value.armor_resistances == {"physical": 0, "fire": 0} and value.effects.is_empty() and value.equipment_perks.is_empty() and value.max_charges == 0 and value.use_heal_amount == 0.0 and not value.use_summon and value.summon_definition == null and value.cooldown_turns == 0
