extends RefCounted
class_name ClassV09Catalog

## Описание выбора для режима 9. Каталог не выдаёт способности юнитам сам по себе.
# Первая способность фиксирована. Порядок трёх остальных участвует в выборе по seed.
# При проверке каждой записи каталога не создаём пять временных массивов.
const _BY_CLASS := {
	&"shieldbearer": [&"unit.raise_shields", &"unit.cover", &"attack:v09_shield_bash", &"unit.fortify"],
	&"fighter": [&"attack:warrior_cleave", &"attack:warrior_kick", &"attack:v09_sweep", &"attack:v09_crush"],
	&"rogue": [&"safe_retreat", &"attack:v09_poison_blade", &"attack:v09_throw", &"unit.blind"],
	&"archer": [&"unit.root_shot", &"attack:v09_long_shot", &"attack:v09_push_shot", &"attack:v09_volley"],
	&"mage": [&"attack:v09_fire_arrow", &"unit.wet", &"unit.freeze", &"unit.armor_restore"],
}


static func fixed(class_id: StringName) -> StringName:
	return _BY_CLASS[class_id][0] if _BY_CLASS.has(class_id) else &""


static func random_pool(class_id: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	if _BY_CLASS.has(class_id): result.assign(_BY_CLASS[class_id].slice(1))
	return result


static func class_of(ability_id: StringName) -> StringName:
	for class_id: StringName in _BY_CLASS:
		if _BY_CLASS[class_id].has(ability_id): return class_id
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
