extends RefCounted
class_name ClassV09Catalog

## Описание выбора для режима 9. Каталог не выдаёт способности юнитам сам по себе.
static func fixed(class_id: StringName) -> StringName:
	match class_id:
		&"shieldbearer": return &"unit.raise_shields"
		&"fighter": return &"attack:warrior_cleave"
		&"rogue": return &"safe_retreat"
		&"archer": return &"unit.root_shot"
		&"mage": return &"attack:v09_fire_arrow"
	return &""


static func random_pool(class_id: StringName) -> Array[StringName]:
	match class_id:
		&"shieldbearer": return [&"unit.cover", &"attack:v09_shield_bash", &"unit.fortify"]
		&"fighter": return [&"attack:warrior_kick", &"attack:v09_sweep", &"attack:v09_crush"]
		&"rogue": return [&"attack:v09_poison_blade", &"attack:v09_throw", &"unit.blind"]
		&"archer": return [&"attack:v09_long_shot", &"attack:v09_push_shot", &"attack:v09_volley"]
		&"mage": return [&"unit.wet", &"unit.freeze", &"unit.armor_restore"]
	return []


static func class_of(ability_id: StringName) -> StringName:
	for class_id: StringName in [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]:
		if fixed(class_id) == ability_id or random_pool(class_id).has(ability_id): return class_id
	return &""


static func cooldown(ability_id: StringName) -> int:
	match ability_id:
		&"unit.raise_shields", &"unit.cover", &"attack:v09_shield_bash", &"attack:warrior_cleave", &"attack:v09_crush", &"attack:v09_poison_blade", &"attack:v09_throw", &"attack:v09_long_shot", &"attack:v09_push_shot", &"attack:v09_fire_arrow": return 1
		&"unit.fortify", &"attack:v09_sweep", &"unit.blind", &"unit.root_shot", &"attack:v09_volley", &"unit.freeze", &"unit.armor_restore": return 2
		&"attack:warrior_kick", &"safe_retreat", &"unit.wet": return 0
	return -1


static func is_legacy_runtime(ability_id: StringName) -> bool:
	return ability_id in [&"unit.raise_shields", &"unit.cover", &"attack:warrior_cleave", &"attack:warrior_kick", &"safe_retreat"]


static func managed_cooldowns(class_id: StringName, random_id: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	if fixed(class_id) == &"" or not random_pool(class_id).has(random_id): return result
	for ability_id: StringName in [fixed(class_id), random_id]:
		if cooldown(ability_id) > 0 and not is_legacy_runtime(ability_id): result.append(ability_id)
	result.sort()
	return result
