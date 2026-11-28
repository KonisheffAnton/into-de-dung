extends RefCounted
class_name ClassV09Effects

const MAX_RECORDS: int = 4096
const MAX_ID: int = ActionContext.MAX_ID


static func valid(value: Variant) -> bool:
	if typeof(value) != TYPE_ARRAY or value.size() > MAX_RECORDS: return false
	for entry: Variant in value:
		if typeof(entry) != TYPE_DICTIONARY: return false
		var record: Dictionary = entry
		if record.size() != 4 or not record.has("kind") or not record.has("caster_id") or not record.has("team") or not record.has("expires_turn"): return false
		if typeof(record["kind"]) != TYPE_STRING or typeof(record["caster_id"]) != TYPE_INT or typeof(record["team"]) != TYPE_INT or typeof(record["expires_turn"]) != TYPE_INT: return false
		if record["kind"] not in ["blind", "fortify"] or record["caster_id"] < 1 or record["caster_id"] >= MAX_ID or record["team"] not in [0, 1] or record["expires_turn"] < 2 or record["expires_turn"] >= MAX_ID: return false
	return true


static func appended(value: Array, kind: String, caster_id: int, team: int, serial: int) -> Dictionary:
	if not valid(value) or kind not in ["blind", "fortify"] or caster_id < 1 or caster_id >= MAX_ID or team not in [0, 1] or serial < 1: return {"reason": &"class/invalid_effect"}
	if value.size() >= MAX_RECORDS or serial > MAX_ID - 2: return {"reason": &"class/effect_limit"}
	var after: Array[Dictionary] = []
	for record: Dictionary in value: after.append(record.duplicate(true))
	after.append({"kind": kind, "caster_id": caster_id, "team": team, "expires_turn": serial + 1})
	return {"reason": &"", "after": after}


static func expired(value: Array, team: int, incoming_serial: int) -> Dictionary:
	if not valid(value) or team not in [0, 1] or incoming_serial < 1 or incoming_serial >= MAX_ID: return {"reason": &"class/invalid_effect"}
	var after: Array[Dictionary] = []
	for record: Dictionary in value:
		if record["team"] == team and record["expires_turn"] <= incoming_serial: continue
		after.append(record.duplicate(true))
	return {"reason": &"", "after": after}


static func blinded(value: Array) -> bool:
	if not valid(value): return false
	for record: Dictionary in value:
		if record["kind"] == "blind": return true
	return false


static func impact_reduction(value: Array) -> int:
	if not valid(value): return 0
	var count := 0
	for record: Dictionary in value:
		if record["kind"] == "fortify": count += 1
	return count * 2


static func clock_valid(value: Variant, serials: Variant) -> bool:
	if not valid(value) or typeof(serials) != TYPE_ARRAY or serials.size() != 2: return false
	for serial: Variant in serials:
		if typeof(serial) != TYPE_INT or serial < 0 or serial >= MAX_ID: return false
	for record: Dictionary in value:
		var current: int = serials[record["team"]]
		if current < 1 or record["expires_turn"] - current != 1: return false
	return true
