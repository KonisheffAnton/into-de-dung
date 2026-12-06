extends RefCounted
class_name TrogKit

const ID: StringName = &"sick_hobgoblin"
const FORMS: Array[StringName] = [ID, &"trog_club", &"trog_warrior", &"trog_warhound"]
const NAMES: Array[String] = ["Трог", "Трог с дубиной", "Трог воин", "Трог пёс войны"]
const DIG_BONES: StringName = &"trog.dig_bones"
const DIG_CORPSES: StringName = &"trog.dig_corpses"
const SHELL: StringName = &"trog.bone_shell"
const ARMOR_IDS: Array[StringName] = [&"trog_bone_armor_15", &"trog_bone_armor_27"]

static func owns(unit: UnitState) -> bool:
	return unit != null and unit.archetype_id in FORMS

static func tier(unit: UnitState) -> int:
	return FORMS.find(unit.archetype_id) if unit != null else -1

static func skin_id(unit: UnitState) -> StringName:
	return unit.archetype_id if owns(unit) else &""

static func name_for_tier(value: int) -> String:
	return NAMES[value] if value >= 0 and value < NAMES.size() else ""

static func maximum_hp() -> float:
	var weakest := INF
	for id: StringName in [&"fighter", &"shieldbearer", &"rogue", &"archer", &"mage"]:
		weakest = minf(weakest, float(BalanceV09Rules.class_base(id).attack))
	# Целый HP сохраняет порог: слабый удар пережит, следующий по силе убивает.
	return ceilf(weakest * 1.1)

static func damage(value: int) -> float:
	match value:
		0: return 3.0
		1: return floorf(float(BalanceV09Rules.class_base(&"mage").hp) * 0.9)
		2: return floorf(float(BalanceV09Rules.class_base(&"fighter").hp) * 1.1)
		3: return floorf(float(BalanceV09Rules.class_base(&"fighter").hp) * 2.1)
	return 0.0

static func armor_max(value: int) -> int:
	return int(float(BalanceV09Rules.class_base(&"fighter").attack) * (2.5 if value == 2 else 4.5)) if value >= 2 else 0

static func armor_definition(value: int) -> ItemDef:
	if value not in [2, 3]: return null
	var definition := ItemDef.new()
	definition.id = ARMOR_IDS[value - 2]
	definition.display_name = "Костяной доспех" if value == 2 else "Костяной панцирь"
	definition.armor_max = armor_max(value)
	return definition

static func armor_item(owner: ItemOwnerState, value: int) -> ItemInstance:
	if owner == null or value not in [2, 3]: return null
	for item: ItemInstance in owner._items.values():
		if item.get_definition_id() == ARMOR_IDS[value - 2]: return item
	return null

## Оба определения присутствуют до первого preview; преобразование не создаёт IDs.
static func populate(owner: ItemOwnerState) -> bool:
	if owner == null or not owns(owner.get_owner()): return false
	for value: int in [2, 3]:
		if owner.create_item(armor_definition(value)) == null: return false
	return write_armor(owner, tier(owner.get_owner()), armor_max(tier(owner.get_owner())))

static func armor_ready(owner: ItemOwnerState) -> bool:
	if owner == null or owner.is_closed() or owner._guard or not owner._equipment_registered or not owns(owner.get_owner()): return false
	for value: int in [2, 3]:
		var item := armor_item(owner, value)
		if item == null or item.get_definition().get_script() != ItemDef: return false
		var matches := 0
		for candidate: ItemInstance in owner._items.values():
			if candidate.get_definition_id() == ARMOR_IDS[value - 2]: matches += 1
		if matches != 1: return false
		var definition := item.get_definition()
		if definition.armor_max != armor_max(value) or not definition.effects.is_empty() or not definition.equipment_perks.is_empty() or definition.armor_resistances != {"physical": 0, "fire": 0}: return false
		if item.armor_remaining < 0 or item.armor_remaining > definition.armor_max or float(item.armor_remaining) != floorf(float(item.armor_remaining)): return false
		var active := value == tier(owner.get_owner())
		var placement := ItemOwnerState.EQUIPMENT_BASE + EquipmentState.EquipSlot.ARMOR if active else 0
		if item._placement != placement or owner._placements.get(item.get_item_instance_id(), -1) != placement or item.is_active() != active: return false
	var equipped := owner.get_item_at(ItemOwnerState.EQUIPMENT_BASE + EquipmentState.EquipSlot.ARMOR)
	return equipped == armor_item(owner, tier(owner.get_owner()))

## Узкий runtime-переход только между заранее созданными доспехами без эффектов.
## Общий запрет equip в бою остаётся; ledger меняется через API его владельца.
static func write_armor(owner: ItemOwnerState, value: int, remaining: float) -> bool:
	if owner == null or value not in [0, 1, 2, 3] or not is_finite(remaining) or remaining != floorf(remaining) or remaining < 0.0 or remaining > armor_max(value) or not owner._begin_guard(): return false
	var old := owner.get_item_at(ItemOwnerState.EQUIPMENT_BASE + EquipmentState.EquipSlot.ARMOR)
	var item := armor_item(owner, value)
	if (value >= 2 and item == null) or (old != null and old.get_definition_id() not in ARMOR_IDS): owner._end_guard(); return false
	if old != item:
		# Preflight предшествует снятию прежней брони даже при прямом вызове helper.
		if item != null and (not owner._can_activate_detached(item) or not owner._placement_allowed(item.get_definition(), ItemOwnerState.EQUIPMENT_BASE + EquipmentState.EquipSlot.ARMOR)): owner._end_guard(); return false
		if old != null and not owner._detach_while_guard(old): owner._end_guard(); return false
		if item != null and not owner._place_while_guard(item, ItemOwnerState.EQUIPMENT_BASE + EquipmentState.EquipSlot.ARMOR): owner._end_guard(); return false
	if item != null: item.armor_remaining = remaining
	owner._end_guard()
	return true

static func current_armor(owner: ItemOwnerState) -> float:
	var item := armor_item(owner, tier(owner.get_owner())) if owner != null else null
	return float(item.armor_remaining) if item != null else 0.0

static func remains(state: ItemSimulationState, cell: Vector2i, kind: String) -> Array[int]:
	var ids: Array[int] = []
	if state != null and state.environment != null:
		for record: Dictionary in state.environment.corpses:
			if record.cell == cell and record.remains == kind: ids.append(int(record.id))
	ids.sort()
	return ids

static func bone_plan(owner: ItemOwnerState, count: int) -> Dictionary:
	var before := tier(owner.get_owner()) if owner != null else -1
	if before < 0 or count < 1: return {}
	var current := current_armor(owner)
	if before == 3:
		return {"tier": 3, "cost": 1, "armor": minf(armor_max(3), current + floorf(armor_max(3) * 0.5))} if current < armor_max(3) else {}
	var after := mini(3, before + count)
	var cost := after - before
	# Новая ступень добавляет ёмкость, но не стирает уже полученные повреждения.
	var armor := current + armor_max(after) - armor_max(before)
	if armor < armor_max(after) and count > cost:
		cost += 1
		armor = armor_max(after)
	return {"tier": after, "cost": cost, "armor": armor}
