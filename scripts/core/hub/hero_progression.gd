extends RefCounted
class_name HeroProgression

const MAX_XP_TENTHS: int = 1000000000
const ATTRIBUTE_COUNT: int = 5
const MAX_DIRECT_XP_TENTHS: int = 9223372036854775807

var id: int = 0
var class_id: StringName = &""
var name: String = ""
var base_attributes: Array[int] = []
var allocated: Array[int] = []
var perk: StringName = &""
var xp_tenths: int = 0
var hp_current: float = 0.0
var direct: HeroDirectProgression = null
var random_active: StringName = &""

static func create_direct(hero_id: int, hero_class: StringName, hero_name: String, seed_value: int) -> HeroProgression:
	if hero_id < 1 or hero_id > MAX_XP_TENTHS or hero_name.is_empty() or hero_name.length() > 64 or BalanceV09Rules.class_base(hero_class).is_empty(): return null
	var hero := HeroProgression.new()
	hero.id = hero_id
	hero.class_id = hero_class
	hero.name = hero_name
	hero.direct = HeroDirectProgression.create(seed_value)
	# Отдельный поток не меняет предложения параметров при выборе классового приёма.
	var ability_rng := RandomNumberGenerator.new()
	ability_rng.seed = seed_value ^ 0x563039
	var pool := ClassV09Catalog.random_pool(hero_class)
	hero.random_active = pool[ability_rng.randi_range(0, pool.size() - 1)]
	hero.hp_current = hero.max_hp()
	return hero

## Ресурс списывает транзакция профиля; здесь только новый сохранённый выбор.
func reset_direct_improvements() -> bool:
	if direct == null or hp_current <= 0.0 or level() <= 1 or not direct.valid_for(class_id, level()): return false
	var replacement := HeroDirectProgression.new()
	replacement.rng_state = direct.rng_state
	if not replacement.ensure_offer(level()): return false
	direct = replacement
	hp_current = minf(hp_current, max_hp())
	return true

func combat_values() -> Dictionary:
	return direct.values(class_id) if direct != null else {}

func current_offer() -> Array[StringName]:
	return direct.pending_offer.duplicate() if direct != null else []

func choose_improvement(parameter: StringName, expected_choices: int) -> bool:
	if direct == null or hp_current <= 0.0 or expected_choices != direct.choices.size(): return false
	var delta := direct.choose(class_id, parameter, level())
	if delta <= 0: return false
	# Рост максимума не является лечением и не получает бонус классовой пассивки.
	if parameter == &"hp": hp_current = minf(max_hp(), hp_current + float(delta))
	return true

func level() -> int:
	if direct != null: return BalanceV09Rules.level_for_xp_tenths(xp_tenths)
	var remaining := xp_tenths
	var result := 1
	while remaining >= result * 1000:
		var cost := result * 1000
		remaining -= cost
		result += 1
	return result

func available_points() -> int:
	if direct != null: return level() - 1 - direct.choices.size()
	return level() - 1 - _sum(allocated)

func attributes() -> Array[int]:
	# Прямая модель не публикует отменённые пять атрибутов как действующие бонусы.
	if direct != null: return []
	var result: Array[int] = []
	for index: int in ATTRIBUTE_COUNT:
		result.append(base_attributes[index] + allocated[index])
	if perk == &"force":
		result[0] += 1
	return result

func max_hp() -> float:
	if direct != null: return float(combat_values()["hp"])
	var values := attributes()
	return CharacterAttributeRules.max_hp(float(values[2])) + (4.0 if perk == &"hardy" else 0.0)

func balance_max() -> int:
	if direct != null: return int(combat_values()["balance"])
	var values := attributes()
	return int(CharacterAttributeRules.balance_max(float(values[2]))) + (2 if perk == &"steady" else 0)

func move_max() -> float:
	if direct != null: return float(combat_values()["movement"])
	var values := attributes()
	return CharacterAttributeRules.move_max(float(values[1])) + (1.0 if perk == &"fleet" else 0.0)

func physical_resistance() -> float:
	if direct != null: return 0.0
	# Лимит применяется к ветви попадания после перков, а не к самому вкладу.
	return CharacterAttributeRules.resistance_contribution(float(attributes()[1]))

func fire_resistance() -> float:
	if direct != null: return 0.0
	return CharacterAttributeRules.resistance_contribution(float(attributes()[3]))

func award_experience_tenths(amount: int) -> bool:
	if direct != null:
		if amount < 0 or xp_tenths < 0 or xp_tenths > MAX_DIRECT_XP_TENTHS - amount: return false
		var candidate := HeroDirectProgression.from_dict(direct.to_dict(), class_id, level())
		if candidate == null or not candidate.ensure_offer(BalanceV09Rules.level_for_xp_tenths(xp_tenths + amount)): return false
		xp_tenths += amount
		direct = candidate
		return true
	if amount < 0 or xp_tenths > MAX_XP_TENTHS - amount:
		return false
	xp_tenths += amount
	return true

func apply_allocation(delta: Array[int]) -> bool:
	if direct != null: return false
	if delta.size() != ATTRIBUTE_COUNT or hp_current <= 0.0:
		return false
	var budget := available_points()
	var total := 0
	for value: int in delta:
		if value < 0 or value > budget - total: return false
		total += value
	if total <= 0: return false
	for index: int in ATTRIBUTE_COUNT:
		allocated[index] += delta[index]
	# HP прибавляется только за реально вложенную Выносливость и не лечит сверх максимума.
	hp_current = minf(max_hp(), hp_current + float(delta[2]))
	return true

func reset_allocations() -> bool:
	if direct != null: return false
	if _sum(allocated) <= 0 or hp_current <= 0.0:
		return false
	allocated = [0, 0, 0, 0, 0]
	hp_current = minf(hp_current, float(max_hp()))
	return true

func to_dict() -> Dictionary:
	if direct != null:
		return {"rules_version": BalanceV09Rules.VERSION, "id": id, "class_id": String(class_id), "name": name,
			"xp_tenths": xp_tenths, "hp_current": hp_current, "direct": direct.to_dict(), "random_active": String(random_active)}
	return {
		"id": id,
		"class_id": String(class_id),
		"name": name,
		"base_attributes": base_attributes.duplicate(),
		"allocated": allocated.duplicate(),
		"perk": String(perk),
		"xp_tenths": xp_tenths,
		"hp_current": hp_current,
	}

static func from_dict(value: Variant) -> HeroProgression:
	if typeof(value) != TYPE_DICTIONARY:
		return null
	var data: Dictionary = value
	if data.has("rules_version"): return _from_direct_dict(data)
	if data.size() != 8:
		return null
	var allowed: Array[String] = ["id", "class_id", "name", "base_attributes", "allocated", "perk", "xp_tenths", "hp_current"]
	for key: Variant in data:
		if typeof(key) != TYPE_STRING or not String(key) in allowed:
			return null
	if typeof(data["id"]) != TYPE_INT or typeof(data["class_id"]) != TYPE_STRING or typeof(data["name"]) != TYPE_STRING or typeof(data["base_attributes"]) != TYPE_ARRAY or typeof(data["allocated"]) != TYPE_ARRAY or typeof(data["perk"]) != TYPE_STRING or typeof(data["xp_tenths"]) != TYPE_INT or typeof(data["hp_current"]) not in [TYPE_FLOAT, TYPE_INT]:
		return null
	var parsed_class := StringName(data["class_id"])
	var parsed_perk := StringName(data["perk"])
	if HeroCatalog.class_definition(parsed_class) == null or parsed_perk not in HeroCatalog.perk_ids():
		return null
	var base: Array[int] = []
	var alloc: Array[int] = []
	var raw_base: Array = data["base_attributes"]
	var raw_alloc: Array = data["allocated"]
	if raw_base.size() != ATTRIBUTE_COUNT or raw_alloc.size() != ATTRIBUTE_COUNT:
		return null
	var base_total := 0
	for entry: Variant in raw_base:
		if typeof(entry) != TYPE_INT or entry < 3 or entry > 38:
			return null
		base.append(entry)
		base_total += entry
	if base_total != 50:
		return null
	for entry: Variant in raw_alloc:
		# Верхняя техническая граница исключает переполнение суммы до проверки уровня.
		if typeof(entry) != TYPE_INT or entry < 0 or entry > MAX_XP_TENTHS:
			return null
		alloc.append(entry)
	var parsed_id: int = data["id"]
	var parsed_name: String = data["name"]
	var parsed_xp: int = data["xp_tenths"]
	var parsed_hp: float = float(data["hp_current"])
	if parsed_id < 1 or parsed_id > MAX_XP_TENTHS or parsed_name.length() < 1 or parsed_name.length() > 64 or parsed_xp < 0 or parsed_xp > MAX_XP_TENTHS or not is_finite(parsed_hp):
		return null
	var result := HeroProgression.new()
	result.id = parsed_id
	result.class_id = parsed_class
	result.name = parsed_name
	result.base_attributes = base
	result.allocated = alloc
	result.perk = parsed_perk
	result.xp_tenths = parsed_xp
	result.hp_current = parsed_hp
	if _sum(alloc) > result.level() - 1 or parsed_hp <= 0.0 or parsed_hp > result.max_hp():
		return null
	return result

static func _from_direct_dict(data: Dictionary) -> HeroProgression:
	var keys: Array[String] = ["rules_version", "id", "class_id", "name", "xp_tenths", "hp_current", "direct", "random_active"]
	if data.size() != keys.size(): return null
	for key: Variant in data:
		if typeof(key) != TYPE_STRING or key not in keys: return null
	for key: String in ["rules_version", "id", "xp_tenths"]:
		if typeof(data[key]) != TYPE_INT: return null
	if data.rules_version != BalanceV09Rules.VERSION or data.id < 1 or data.id > MAX_XP_TENTHS or data.xp_tenths < 0: return null
	if typeof(data.class_id) != TYPE_STRING or typeof(data.name) != TYPE_STRING or typeof(data.hp_current) not in [TYPE_FLOAT, TYPE_INT]: return null
	if data.name.is_empty() or data.name.length() > 64: return null
	var class_key := StringName(data.class_id)
	if typeof(data.random_active) != TYPE_STRING or not ClassV09Catalog.random_pool(class_key).has(StringName(data.random_active)): return null
	var model := HeroDirectProgression.from_dict(data.direct, class_key, BalanceV09Rules.level_for_xp_tenths(data.xp_tenths))
	if model == null: return null
	var hp := float(data.hp_current)
	var values := model.values(class_key)
	if not is_finite(hp) or hp <= 0.0 or hp != floorf(hp) or hp > float(values["hp"]): return null
	var result := HeroProgression.new()
	result.id = data.id
	result.class_id = class_key
	result.name = data.name
	result.xp_tenths = data.xp_tenths
	result.hp_current = hp
	result.direct = model
	result.random_active = StringName(data.random_active)
	return result

static func _sum(values: Array[int]) -> int:
	var total := 0
	for value: int in values:
		total += value
	return total
