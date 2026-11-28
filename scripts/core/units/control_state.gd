extends RefCounted
class_name ControlState

var stunned_turns: int = 0
var entangled_turns: int = 0
var broken_while_entangled: bool = false

func to_dict() -> Dictionary:
	var result := {"schema_version": 1, "stunned_turns": stunned_turns, "entangled_turns": entangled_turns}
	if broken_while_entangled: result["broken_while_entangled"] = true
	return result

static func from_dict(value: Variant) -> ControlState:
	if not valid(value): return null
	var result := ControlState.new()
	result.stunned_turns = value["stunned_turns"]
	result.entangled_turns = value["entangled_turns"]
	result.broken_while_entangled = value.get("broken_while_entangled", false)
	return result

static func valid(value: Variant) -> bool:
	if typeof(value) != TYPE_DICTIONARY: return false
	var keys := ["schema_version", "stunned_turns", "entangled_turns"]
	if value.has("broken_while_entangled"):
		keys.append("broken_while_entangled")
		if typeof(value["broken_while_entangled"]) != TYPE_BOOL or value["broken_while_entangled"] != true or value.get("entangled_turns") != 1: return false
	if not UnitState._has_exact_string_keys(value, keys): return false
	for key: String in ["schema_version", "stunned_turns", "entangled_turns"]:
		if typeof(value[key]) != TYPE_INT: return false
	return value["schema_version"] == 1 and value["stunned_turns"] in [0, 1] and value["entangled_turns"] in [0, 1]
