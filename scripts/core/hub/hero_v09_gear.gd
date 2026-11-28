extends RefCounted
class_name HeroV09Gear

const MAX_ITEM_ID: int = 1000000000


static func create_for(hero: HeroProgression, next_item_id: int) -> Dictionary:
	if not _valid_hero(hero): return {}
	var definitions: Array[Dictionary] = ClassV09Equipment.definitions(hero.class_id)
	if definitions.is_empty() or next_item_id < 1 or next_item_id > MAX_ITEM_ID - definitions.size(): return {}
	var rows: Array[Dictionary] = []
	for entry: Dictionary in definitions:
		var definition: ItemDef = entry.definition
		rows.append({"id": next_item_id + rows.size(), "definition": String(definition.id),
			"hero_id": hero.id, "remaining": definition.armor_max})
	return {"items": rows, "next_item_id": next_item_id + rows.size()}


static func valid_rows(rows: Variant, heroes: Dictionary, next_item_id: int) -> bool:
	if typeof(rows) != TYPE_ARRAY or rows.size() > HeroHubState.MAX_ITEMS or next_item_id < 1 or next_item_id > MAX_ITEM_ID: return false
	var expected: Dictionary = {}
	var required_count: int = 0
	for key: Variant in heroes:
		if typeof(key) != TYPE_INT: return false
		var hero: Variant = heroes[key]
		if not _valid_hero(hero) or hero.id != key: return false
		var class_rows: Dictionary = {}
		for entry: Dictionary in ClassV09Equipment.definitions(hero.class_id):
			var definition: ItemDef = entry.definition
			class_rows[String(definition.id)] = definition.armor_max
			required_count += 1
		expected[key] = class_rows
	if rows.size() != required_count: return false
	var previous_id: int = 0
	var seen: Dictionary = {}
	for value: Variant in rows:
		if not ItemSimulationSnapshot._shape(value, {"id": TYPE_INT, "definition": TYPE_STRING,
			"hero_id": TYPE_INT, "remaining": TYPE_INT}): return false
		var row: Dictionary = value
		var item_id: int = row.id
		var hero_id: int = row.hero_id
		var definition_id: String = row.definition
		if item_id <= previous_id or item_id >= next_item_id or not expected.has(hero_id): return false
		var class_rows: Dictionary = expected[hero_id]
		var hero_seen: Dictionary = seen.get(hero_id, {})
		if not class_rows.has(definition_id) or hero_seen.has(definition_id): return false
		var parsed: Dictionary = ClassV09Equipment.parse(StringName(definition_id))
		if parsed.is_empty() or parsed.class_id != heroes[hero_id].class_id: return false
		if row.remaining < 0 or row.remaining > class_rows[definition_id]: return false
		hero_seen[definition_id] = true
		seen[hero_id] = hero_seen
		previous_id = item_id
	return true


static func _valid_hero(value: Variant) -> bool:
	if not value is HeroProgression: return false
	var hero: HeroProgression = value
	if hero.get_script() != HeroProgression or hero.direct == null or BalanceV09Rules.class_base(hero.class_id).is_empty(): return false
	return HeroProgression.from_dict(hero.to_dict()) != null
