extends RefCounted
class_name BalanceV09Protection

const _MAX: int = ArmorRuntime.MAX_EXACT_HP
const _MAX_LAYERS: int = 4096
const _SHIELD_STRENGTH: int = 5
const _RAISED_STRENGTH: int = 6

static func make() -> Dictionary:
	return {"schema_version": 1, "next_layer_id": 1, "shield_layers": [],
		"raised": {"active": false, "remaining": 0, "ready_turn": 0,
			"blocked_root": 0, "blocked_group": 0}}

static func _exact(value: Variant, keys: Array[String]) -> bool:
	if typeof(value) != TYPE_DICTIONARY: return false
	var data: Dictionary = value
	if data.size() != keys.size(): return false
	for key: Variant in data.keys():
		if typeof(key) != TYPE_STRING or not keys.has(key): return false
	return true

static func _number(value: Variant, minimum: int, maximum: int = _MAX) -> bool:
	return typeof(value) == TYPE_INT and value >= minimum and value <= maximum

static func valid(value: Variant) -> bool:
	if not _exact(value, ["schema_version", "next_layer_id", "shield_layers", "raised"]): return false
	var state: Dictionary = value
	if not _number(state["schema_version"], 1, 1) or not _number(state["next_layer_id"], 1): return false
	if typeof(state["shield_layers"]) != TYPE_ARRAY: return false
	var layers: Array = state["shield_layers"]
	if layers.size() > _MAX_LAYERS: return false
	var previous_id := 0
	for value_layer: Variant in layers:
		if not _exact(value_layer, ["id", "remaining", "expires_turn", "order"]): return false
		var layer: Dictionary = value_layer
		if not _number(layer["id"], 1) or not _number(layer["remaining"], 1, _SHIELD_STRENGTH): return false
		if not _number(layer["expires_turn"], 2) or not _number(layer["order"], 1): return false
		var layer_id: int = layer["id"]
		if layer_id <= previous_id or layer_id >= int(state["next_layer_id"]) or layer["order"] != layer_id: return false
		previous_id = layer_id
	if not _exact(state["raised"], ["active", "remaining", "ready_turn", "blocked_root", "blocked_group"]): return false
	var raised: Dictionary = state["raised"]
	if typeof(raised["active"]) != TYPE_BOOL: return false
	if not _number(raised["remaining"], 0, _RAISED_STRENGTH) or not _number(raised["ready_turn"], 0): return false
	if not _number(raised["blocked_root"], 0) or not _number(raised["blocked_group"], 0): return false
	var ready_turn: int = raised["ready_turn"]
	if ready_turn != 0 and ready_turn < 3: return false
	var bound: bool = int(raised["blocked_root"]) > 0
	if bound != (int(raised["blocked_group"]) > 0): return false
	if (raised["active"] or bound) and ready_turn < 3: return false
	if raised["active"]: return not bound and raised["remaining"] == _RAISED_STRENGTH
	if bound: return true
	return raised["remaining"] == 0

static func _failure(reason: StringName = &"balance/invalid_protection") -> Dictionary:
	return {"reason": reason}

static func add_shield(before: Dictionary, target_serial: int) -> Dictionary:
	if not valid(before) or target_serial < 0: return _failure()
	if target_serial > _MAX - 2 or int(before["next_layer_id"]) >= _MAX: return _failure(&"balance/overflow")
	var original_layers: Array = before["shield_layers"]
	if original_layers.size() >= _MAX_LAYERS: return _failure(&"balance/overflow")
	var after := before.duplicate(true)
	var layer_id: int = after["next_layer_id"]
	var layers: Array = after["shield_layers"]
	layers.append({"id": layer_id, "remaining": _SHIELD_STRENGTH,
		"expires_turn": target_serial + 2, "order": layer_id})
	after["next_layer_id"] = layer_id + 1
	return {"reason": &"", "after": after}

static func activate(before: Dictionary, serial: int) -> Dictionary:
	if not valid(before) or serial < 1: return _failure()
	var prior_raised: Dictionary = before["raised"]
	if prior_raised["active"] or serial < int(prior_raised["ready_turn"]): return _failure()
	if serial > _MAX - 2: return _failure(&"balance/overflow")
	var after := before.duplicate(true)
	var raised: Dictionary = after["raised"]
	raised["active"] = true
	raised["remaining"] = _RAISED_STRENGTH
	raised["ready_turn"] = serial + 2
	raised["blocked_root"] = 0
	raised["blocked_group"] = 0
	return {"reason": &"", "after": after}

static func expire(before: Dictionary, incoming_serial: int) -> Dictionary:
	if not valid(before) or not _number(incoming_serial, 1): return _failure()
	var after := before.duplicate(true)
	var retained: Array[Dictionary] = []
	var layers: Array = after["shield_layers"]
	for value_layer: Variant in layers:
		var layer: Dictionary = value_layer
		if int(layer["expires_turn"]) > incoming_serial: retained.append(layer)
	after["shield_layers"] = retained
	var raised: Dictionary = after["raised"]
	raised["active"] = false
	raised["remaining"] = 0
	raised["blocked_root"] = 0
	raised["blocked_group"] = 0
	return {"reason": &"", "after": after}

static func hit_budget(before: Dictionary, root_id: int, group_id: int, positive_raw: bool) -> Dictionary:
	if not valid(before) or not _number(root_id, 1) or not _number(group_id, 1): return _failure()
	var after := before.duplicate(true)
	var raised: Dictionary = after["raised"]
	if positive_raw and raised["active"]:
		raised["active"] = false
		raised["blocked_root"] = root_id
		raised["blocked_group"] = group_id
	var budget := 0
	if positive_raw and raised["blocked_root"] == root_id and raised["blocked_group"] == group_id:
		budget = int(raised["remaining"])
	return {"reason": &"", "after": after, "budget": budget}

static func spend_raised(before: Dictionary, root_id: int, group_id: int, spent: int) -> Dictionary:
	if not valid(before) or not _number(root_id, 1) or not _number(group_id, 1) or not _number(spent, 0): return _failure()
	var raised_before: Dictionary = before["raised"]
	if spent > 0 and (raised_before["blocked_root"] != root_id or raised_before["blocked_group"] != group_id): return _failure()
	if spent > int(raised_before["remaining"]): return _failure()
	var after := before.duplicate(true)
	var raised: Dictionary = after["raised"]
	raised["remaining"] = int(raised["remaining"]) - spent
	return {"reason": &"", "after": after}

static func apply_layers(before: Dictionary, layers: Array) -> Dictionary:
	if not valid(before): return _failure()
	var existing: Array = before["shield_layers"]
	if layers.size() != existing.size(): return _failure()
	var after := before.duplicate(true)
	var retained: Array[Dictionary] = []
	for index: int in layers.size():
		var value_layer: Variant = layers[index]
		if not _exact(value_layer, ["id", "remaining", "expires_turn", "order"]): return _failure()
		var layer: Dictionary = value_layer
		var original: Dictionary = existing[index]
		if not _number(layer["id"], 1) or not _number(layer["remaining"], 0, _SHIELD_STRENGTH): return _failure()
		if not _number(layer["expires_turn"], 2) or not _number(layer["order"], 1): return _failure()
		if layer["id"] != original["id"] or layer["order"] != original["order"] or layer["expires_turn"] != original["expires_turn"]: return _failure()
		if int(layer["remaining"]) > int(original["remaining"]): return _failure()
		if int(layer["remaining"]) > 0: retained.append(layer.duplicate(true))
	after["shield_layers"] = retained
	return {"reason": &"", "after": after}
