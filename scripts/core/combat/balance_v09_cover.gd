extends RefCounted
class_name BalanceV09Cover

const _MAX_SERIAL: int = ArmorRuntime.MAX_EXACT_HP

static func make() -> Dictionary:
	return {"schema_version": 1, "target_id": 0, "expires_turn": 0, "ready_turn": 0}

static func valid(value: Variant) -> bool:
	if typeof(value) != TYPE_DICTIONARY: return false
	var state: Dictionary = value
	if state.size() != 4: return false
	for key: Variant in state.keys():
		if typeof(key) != TYPE_STRING or key not in ["schema_version", "target_id", "expires_turn", "ready_turn"]: return false
	for field: String in ["schema_version", "target_id", "expires_turn", "ready_turn"]:
		if typeof(state[field]) != TYPE_INT: return false
	if state["schema_version"] != 1: return false
	var target_id: int = state["target_id"]
	var expires_turn: int = state["expires_turn"]
	var ready_turn: int = state["ready_turn"]
	if target_id < 0 or target_id >= ActionContext.MAX_ID: return false
	if expires_turn < 0 or expires_turn > _MAX_SERIAL or ready_turn < 0 or ready_turn > _MAX_SERIAL: return false
	if target_id == 0:
		return expires_turn == 0 and (ready_turn == 0 or ready_turn >= 3)
	return expires_turn >= 2 and expires_turn < _MAX_SERIAL and ready_turn == expires_turn + 1

static func _failure(reason: StringName = &"balance/invalid_cover") -> Dictionary:
	return {"reason": reason}

static func activate(before: Dictionary, target_id: int, serial: int) -> Dictionary:
	if not valid(before) or target_id <= 0 or target_id >= ActionContext.MAX_ID or serial < 1: return _failure()
	if before["target_id"] != 0 or serial < int(before["ready_turn"]): return _failure()
	if serial > _MAX_SERIAL - 2: return _failure(&"balance/overflow")
	var after := before.duplicate(true)
	after["target_id"] = target_id
	after["expires_turn"] = serial + 1
	after["ready_turn"] = serial + 2
	return {"reason": &"", "after": after}

static func expire(before: Dictionary, incoming_serial: int) -> Dictionary:
	if not valid(before) or incoming_serial < 1 or incoming_serial > _MAX_SERIAL: return _failure()
	var after := before.duplicate(true)
	if after["target_id"] != 0 and int(after["expires_turn"]) <= incoming_serial:
		after["target_id"] = 0
		after["expires_turn"] = 0
	return {"reason": &"", "after": after}
