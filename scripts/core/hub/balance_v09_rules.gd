class_name BalanceV09Rules
extends RefCounted

const VERSION: int = 9
const PARAMETERS: Array[StringName] = [&"hp", &"attack", &"movement", &"impact", &"balance", &"recovery"]
const INITIAL_RESERVE_CAPACITY: int = 5
const CANDIDATE_REFRESH_COST: int = 40
const RETURN_GOLD: int = 100

const _MAX_INT: int = 9223372036854775807

const _CLASS_BASES: Dictionary = {
	&"shieldbearer": {"hp": 18, "attack": 6, "armor": 14, "balance": 6, "movement": 4, "recovery": 2, "impact": 2, "attack_range": 1, "damage_type": &"physical"},
	&"fighter": {"hp": 15, "attack": 6, "armor": 10, "balance": 5, "movement": 4, "recovery": 2, "impact": 2, "attack_range": 1, "damage_type": &"physical"},
	&"rogue": {"hp": 11, "attack": 5, "armor": 6, "balance": 4, "movement": 4, "recovery": 2, "impact": 1, "attack_range": 1, "damage_type": &"physical"},
	&"archer": {"hp": 11, "attack": 5, "armor": 4, "balance": 4, "movement": 4, "recovery": 2, "impact": 1, "attack_range": 4, "damage_type": &"physical"},
	&"mage": {"hp": 10, "attack": 5, "armor": 4, "balance": 4, "movement": 4, "recovery": 2, "impact": 1, "attack_range": 3, "damage_type": &"fire"},
}

# Порядок индексов фиксирует соответствие каждого номера одному набору из трёх параметров.
const _OFFER_TRIPLES: Array[Array] = [
	[&"hp", &"attack", &"movement"], [ &"hp", &"attack", &"impact" ], [ &"hp", &"attack", &"balance" ], [ &"hp", &"attack", &"recovery" ],
	[ &"hp", &"movement", &"impact" ], [ &"hp", &"movement", &"balance" ], [ &"hp", &"movement", &"recovery" ], [ &"hp", &"impact", &"balance" ],
	[ &"hp", &"impact", &"recovery" ], [ &"hp", &"balance", &"recovery" ], [ &"attack", &"movement", &"impact" ], [ &"attack", &"movement", &"balance" ],
	[ &"attack", &"movement", &"recovery" ], [ &"attack", &"impact", &"balance" ], [ &"attack", &"impact", &"recovery" ], [ &"attack", &"balance", &"recovery" ],
	[ &"movement", &"impact", &"balance" ], [ &"movement", &"impact", &"recovery" ], [ &"movement", &"balance", &"recovery" ], [ &"impact", &"balance", &"recovery" ],
]

static func class_base(class_id: StringName) -> Dictionary:
	if not _CLASS_BASES.has(class_id):
		return {}
	return (_CLASS_BASES[class_id] as Dictionary).duplicate(true)

static func improvement(class_id: StringName, param: StringName) -> int:
	if not _CLASS_BASES.has(class_id) or not PARAMETERS.has(param):
		return 0
	if param == &"hp":
		if class_id == &"shieldbearer":
			return 4
		if class_id == &"fighter":
			return 3
		return 2
	if param == &"attack":
		return 2 if class_id == &"fighter" else 1
	return 1

static func xp_next(level: int) -> int:
	if level < 1:
		return -1
	if level > _MAX_INT / 50 - 1:
		return -1
	var base: int = 50 * (level + 1)
	if level <= 10:
		return base
	var excess: int = level - 10
	if excess > 429496729:
		return -1
	var square: int = excess * excess
	if square > (_MAX_INT - base) / 50:
		return -1
	return base + 50 * square

static func xp_total(level: int) -> int:
	if level < 1 or level > _MAX_INT - 2:
		return -1
	var base := _product_divided([25, level - 1, level + 2], 1)
	if base < 0: return -1
	var m := maxi(0, level - 11)
	if m > (_MAX_INT - 1) / 2: return -1
	var extra := _product_divided([50, m, m + 1, 2 * m + 1], 6)
	if extra < 0 or extra > _MAX_INT - base: return -1
	return base + extra

static func level_for_xp_tenths(xp: int) -> int:
	if xp < 0:
		return 0
	var whole_xp: int = xp / 10
	var low := 1
	var high := 2
	while xp_total(high) >= 0 and xp_total(high) <= whole_xp:
		low = high
		high *= 2
	while low + 1 < high:
		var middle: int = low + (high - low) / 2
		var total := xp_total(middle)
		if total >= 0 and total <= whole_xp: low = middle
		else: high = middle
	return low

static func hire_cost(level: int) -> int:
	var total: int = xp_total(level)
	return total / 2 if total >= 0 else -1

static func upkeep(level: int) -> int:
	if level < 1 or level > (_MAX_INT - 3) / 2:
		return -1
	return 5 + 2 * (level - 1)

static func reserve_slot_cost(slot_index: int) -> int:
	if slot_index < 1 or slot_index > (_MAX_INT - 25) / 25:
		return -1
	return 50 + 25 * (slot_index - 1)

static func reserve_slots_total(count: int) -> int:
	if count < 0 or count > (_MAX_INT - 75) / 25:
		return -1
	return _product_divided([count, 25 * count + 75], 2)

# Делим множители до умножения: промежуточное переполнение не вводит лимит уровня.
static func _product_divided(factors: Array[int], divisor: int) -> int:
	var remaining := divisor
	for index: int in factors.size():
		if factors[index] == 0: return 0
		var a := factors[index]
		var b := remaining
		while b != 0:
			var rest := a % b
			a = b
			b = rest
		factors[index] /= a
		remaining /= a
	if remaining != 1: return -1
	var result := 1
	for factor: int in factors:
		if factor > _MAX_INT / result: return -1
		result *= factor
	return result

static func reward_xp(kind: StringName) -> int:
	match kind:
		&"normal": return 100
		&"elite": return 150
		&"boss": return 200
		_: return 0

static func reward_gold(kind: StringName) -> int:
	match kind:
		&"normal": return 40
		&"elite": return 60
		&"boss": return 80
		_: return 0

static func roll_offer(rng: RandomNumberGenerator) -> Array[StringName]:
	if rng == null:
		return []
	var selected: Array[StringName] = []
	for parameter: Variant in _OFFER_TRIPLES[rng.randi_range(0, _OFFER_TRIPLES.size() - 1)]:
		selected.append(StringName(parameter))
	return selected
