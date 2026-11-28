class_name HeroDirectProgression
extends RefCounted

const SCHEMA_VERSION: int = 9
const _MAX_XP_TENTHS: int = 9223372036854775807

var choices: Array[StringName] = []
var pending_offer: Array[StringName] = []
var rng_state: int = 0

static func create(seed_value: int) -> HeroDirectProgression:
	var progression := HeroDirectProgression.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	progression.rng_state = rng.state
	return progression

static func from_dict(value: Variant, class_id: StringName, level: int) -> HeroDirectProgression:
	if typeof(value) != TYPE_DICTIONARY:
		return null
	var data: Dictionary = value
	if data.size() != 4 or not data.has("schema_version") or not data.has("choices") or not data.has("pending_offer") or not data.has("rng_state"):
		return null
	if typeof(data["schema_version"]) != TYPE_INT or data["schema_version"] != SCHEMA_VERSION:
		return null
	if typeof(data["rng_state"]) != TYPE_INT:
		return null
	if typeof(data["choices"]) != TYPE_ARRAY or typeof(data["pending_offer"]) != TYPE_ARRAY:
		return null
	var progression := HeroDirectProgression.new()
	progression.rng_state = data["rng_state"]
	for choice_value: Variant in data["choices"]:
		if typeof(choice_value) != TYPE_STRING:
			return null
		progression.choices.append(StringName(choice_value))
	for offer_value: Variant in data["pending_offer"]:
		if typeof(offer_value) != TYPE_STRING:
			return null
		progression.pending_offer.append(StringName(offer_value))
	return progression if progression.valid_for(class_id, level) else null

func to_dict() -> Dictionary:
	var choices_as_strings: Array[String] = []
	var offer_as_strings: Array[String] = []
	for choice: StringName in choices:
		choices_as_strings.append(String(choice))
	for parameter: StringName in pending_offer:
		offer_as_strings.append(String(parameter))
	return {
		"schema_version": SCHEMA_VERSION,
		"choices": choices_as_strings,
		"pending_offer": offer_as_strings,
		"rng_state": rng_state,
	}

func ensure_offer(level: int) -> bool:
	if not _valid_offer_state(level):
		return false
	if choices.size() == level - 1:
		return pending_offer.is_empty()
	if not pending_offer.is_empty():
		return true
	_draw_offer()
	return true

func choose(class_id: StringName, param: StringName, level: int) -> int:
	if not valid_for(class_id, level) or pending_offer.is_empty() or not pending_offer.has(param):
		return 0
	var delta: int = BalanceV09Rules.improvement(class_id, param)
	if delta <= 0:
		return 0
	choices.append(param)
	pending_offer.clear()
	if choices.size() < level - 1:
		_draw_offer()
	return delta

func values(class_id: StringName) -> Dictionary:
	var result: Dictionary = BalanceV09Rules.class_base(class_id)
	if result.is_empty():
		return {}
	for choice: StringName in choices:
		var delta: int = BalanceV09Rules.improvement(class_id, choice)
		if delta <= 0:
			return {}
		result[choice] = int(result[choice]) + delta
	return result

func valid_for(class_id: StringName, level: int) -> bool:
	if BalanceV09Rules.class_base(class_id).is_empty():
		return false
	return _valid_structure(level)

func _valid_structure(level: int) -> bool:
	if level < 1:
		return false
	var total_xp: int = BalanceV09Rules.xp_total(level)
	if total_xp < 0 or total_xp > _MAX_XP_TENTHS / 10 or choices.size() > level - 1:
		return false
	for choice: StringName in choices:
		if not BalanceV09Rules.PARAMETERS.has(choice):
			return false
	if choices.size() < level - 1:
		return _valid_offer(pending_offer)
	return pending_offer.is_empty()

func _valid_offer_state(level: int) -> bool:
	if level < 1:
		return false
	var total_xp: int = BalanceV09Rules.xp_total(level)
	if total_xp < 0 or total_xp > _MAX_XP_TENTHS / 10 or choices.size() > level - 1:
		return false
	for choice: StringName in choices:
		if not BalanceV09Rules.PARAMETERS.has(choice):
			return false
	if choices.size() == level - 1:
		return pending_offer.is_empty()
	return pending_offer.is_empty() or _valid_offer(pending_offer)

func _draw_offer() -> void:
	var rng := RandomNumberGenerator.new()
	rng.state = rng_state
	pending_offer = BalanceV09Rules.roll_offer(rng)
	rng_state = rng.state

func _valid_offer(offer: Array[StringName]) -> bool:
	if offer.size() != 3:
		return false
	var previous_index: int = -1
	for parameter: StringName in offer:
		var index: int = BalanceV09Rules.PARAMETERS.find(parameter)
		if index <= previous_index:
			return false
		previous_index = index
	return true
