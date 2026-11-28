extends RefCounted
class_name ElementalState

const MAX_VALUE: int = 9223372036854775807
const MAX_ID: int = 9223372036854775807

var burning_stacks: int = 0
var burning_ticks: int = 0
var burning_source: Dictionary = {}
var poison_stacks: int = 0
var poison_ticks: int = 0
var poison_source: Dictionary = {}
var poison_contributions: Array[Dictionary] = []
var poison_queue: Array[Dictionary] = []
var wet_turns: int = 0
var frozen_turns: int = 0
var freeze_immune: bool = false
var acid_ticks: int = 0
var authored: bool = false
var burning_contributions: Array[Dictionary] = []

signal changed()

func to_dict() -> Dictionary:
	var result := {
		"schema_version": 4,
		"poison_stacks": poison_stacks,
		"poison_ticks": poison_ticks,
		"poison_source": _copy_source(poison_source),
		"acid_ticks": acid_ticks,
		"burning_stacks": burning_stacks,
		"burning_ticks": burning_ticks,
		"burning_source": _copy_source(burning_source),
		"wet_turns": wet_turns,
		"frozen_turns": frozen_turns,
		"freeze_immune": freeze_immune,
	}
	if authored:
		result["burning_contributions"] = burning_contributions.duplicate(true)
		result["poison_contributions"] = poison_contributions.duplicate(true)
	if not poison_queue.is_empty(): result["poison_queue"] = poison_queue.duplicate(true)
	return result

static func valid(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var value: Dictionary = data
	var schema: Variant = value.get("schema_version")
	if typeof(schema) != TYPE_INT or schema != 4: return false
	var schema_one_keys: Array[String] = ["schema_version", "burning_stacks", "burning_ticks", "burning_source", "wet_turns", "frozen_turns", "freeze_immune", "acid_ticks", "poison_stacks", "poison_ticks", "poison_source"]
	var expected_keys: Array[String] = schema_one_keys.duplicate()
	if value.has("burning_contributions"):
		expected_keys.append_array(["burning_contributions", "poison_contributions"])
	if value.has("poison_queue"): expected_keys.append("poison_queue")
	if not _has_exact_keys(value, expected_keys):
		return false
	for key: String in ["schema_version", "burning_stacks", "burning_ticks", "wet_turns", "frozen_turns"]:
		if typeof(value[key]) != TYPE_INT:
			return false
	if value.has("burning_contributions") and not StatusContributions.valid(value["burning_contributions"], value["burning_stacks"]): return false
	if typeof(value["poison_stacks"]) != TYPE_INT or typeof(value["poison_ticks"]) != TYPE_INT or typeof(value["poison_source"]) != TYPE_DICTIONARY: return false
	if value["poison_stacks"] < 0 or value["poison_ticks"] < 0 or (value["poison_stacks"] == 0) != (value["poison_ticks"] == 0): return false
	if value["poison_stacks"] == 0:
		if not value["poison_source"].is_empty(): return false
	elif not valid_effect_source(value["poison_source"]): return false
	if value.has("poison_contributions") and not StatusContributions.valid(value["poison_contributions"], value["poison_stacks"]): return false
	if value.has("poison_queue"):
		if value.has("poison_contributions") or not BalanceV09Poison.valid(value["poison_queue"]) or value["poison_queue"].is_empty(): return false
		if value["poison_stacks"] != value["poison_queue"].size() or value["poison_ticks"] != value["poison_queue"].size(): return false
		if value["poison_source"] != value["poison_queue"][-1]["source"]: return false
	if typeof(value["freeze_immune"]) != TYPE_BOOL or typeof(value["burning_source"]) != TYPE_DICTIONARY:
		return false
	if typeof(value["acid_ticks"]) != TYPE_INT: return false
	var stacks: int = value["burning_stacks"]
	var ticks: int = value["burning_ticks"]
	var wet: int = value["wet_turns"]
	var frozen: int = value["frozen_turns"]
	var acid: int = int(value["acid_ticks"])
	if stacks < 0 or ticks < 0 or wet < 0 or wet > 3 or frozen < 0 or acid < 0:
		return false
	if (stacks == 0) != (ticks == 0):
		return false
	if stacks == 0:
		if not value["burning_source"].is_empty():
			return false
	else:
		if not valid_effect_source(value["burning_source"]):
			return false
		if wet > 0 or frozen > 0:
			return false
	return true

static func from_dict(data: Dictionary) -> ElementalState:
	if not valid(data):
		return null
	var result := ElementalState.new()
	result.burning_stacks = data["burning_stacks"]
	result.burning_ticks = data["burning_ticks"]
	result.burning_source = _copy_source(data["burning_source"])
	result.poison_stacks = data["poison_stacks"]
	result.poison_ticks = data["poison_ticks"]
	result.poison_source = _copy_source(data["poison_source"])
	result.poison_queue.assign(data.get("poison_queue", []).duplicate(true))
	result.wet_turns = data["wet_turns"]
	result.frozen_turns = data["frozen_turns"]
	result.freeze_immune = data["freeze_immune"]
	result.acid_ticks = int(data["acid_ticks"])
	result.authored = data.has("burning_contributions")
	if result.authored:
		result.burning_contributions.assign(data["burning_contributions"].duplicate(true))
		result.poison_contributions.assign(data["poison_contributions"].duplicate(true))
	return result

static func valid_effect_source(value: Variant) -> bool:
	if typeof(value) != TYPE_DICTIONARY:
		return false
	var source: Dictionary = value
	if not _has_exact_keys(source, ["kind", "source_instance_id", "origin_cell", "instigator_unit_id", "credit_unit_id"]):
		return false
	if typeof(source["kind"]) != TYPE_STRING_NAME or typeof(source["source_instance_id"]) != TYPE_INT or typeof(source["origin_cell"]) != TYPE_VECTOR2I:
		return false
	if typeof(source["instigator_unit_id"]) != TYPE_INT or typeof(source["credit_unit_id"]) != TYPE_INT:
		return false
	var source_id: int = source["source_instance_id"]
	var instigator: int = source["instigator_unit_id"]
	var credit: int = source["credit_unit_id"]
	if source["kind"] == &"mage":
		return source_id in [3, 8, 18, 23, 25, 26] and DamageSource.valid_mage(source)
	if source["kind"] == &"attack":
		return source_id == 0 and instigator == credit and credit > 0 and credit < MAX_ID
	if source["kind"] == &"cell":
		return source_id > 0 and source_id < MAX_ID and instigator == 0 and credit == 0
	return false

static func _copy_source(value: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key: Variant in value.keys():
		result[key] = value[key]
	return result

static func _has_exact_keys(value: Dictionary, required: Array) -> bool:
	if value.size() != required.size():
		return false
	for key: Variant in value.keys():
		if typeof(key) != TYPE_STRING or not required.has(key):
			return false
	return true
