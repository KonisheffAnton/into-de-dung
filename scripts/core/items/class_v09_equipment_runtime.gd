extends RefCounted
class_name ClassV09EquipmentRuntime

## Только сборка нового графа вне боя: при ошибке caller освобождает весь граф.
static func populate(owner: ItemOwnerState, equipment: EquipmentState) -> bool:
	if owner == null or equipment == null or equipment._state != owner or owner.is_closed() or equipment.is_closed() or owner._guard: return false
	var unit := owner.get_owner()
	if unit == null or unit.rules_version != 9 or unit.armor == null or unit.armor.in_battle: return false
	var records := ClassV09Equipment.definitions(unit.archetype_id)
	if records.is_empty() or owner._next_item_id > ItemOwnerState.MAX_ID - records.size(): return false
	for record: Dictionary in records:
		if equipment.is_slot_occupied(record.slot) or owner._definitions.has(record.definition.id): return false
	for record: Dictionary in records:
		var item := owner.create_item(record.definition)
		if item == null or not equipment.equip(record.slot, item): return false
	return true

static func shield(owner: ItemOwnerState) -> Dictionary:
	var failed := {"reason": &"class/shield_required"}
	if owner == null or owner.is_closed(): return failed
	var unit := owner.get_owner()
	if unit == null or unit.rules_version != 9 or unit.archetype_id != &"shieldbearer": return failed
	var item := owner.get_item_at(ItemOwnerState.EQUIPMENT_BASE + EquipmentState.EquipSlot.SHIELD)
	if item == null or not item.is_active() or item.get_definition_id() != ClassV09Equipment.id_for(&"shieldbearer", EquipmentState.EquipSlot.SHIELD) or not ClassV09Equipment.valid_definition(item.get_definition()): return failed
	# Historical fractional marker допускает целую float-запись; значение не округляем.
	if typeof(item.armor_remaining) not in [TYPE_INT, TYPE_FLOAT] or not BalanceV09Control.whole(item.armor_remaining) or item.armor_remaining > item.get_definition().armor_max: return failed
	return {"reason": &"", "maximum": item.get_definition().armor_max, "remaining": int(item.armor_remaining), "instance_id": item.get_item_instance_id()}
