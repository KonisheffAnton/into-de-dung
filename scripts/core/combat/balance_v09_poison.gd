extends RefCounted
class_name BalanceV09Poison

const MAX_TOTAL: int = ArmorRuntime.MAX_EXACT_HP

static func _reason(records: Variant) -> StringName:
	if typeof(records) != TYPE_ARRAY: return &"balance/invalid_poison"
	var values: Array = records
	if not StatusContributions.valid(values, values.size()): return &"balance/invalid_poison"
	var total := 0
	for record_value: Variant in values:
		var record: Dictionary = record_value
		if record["denominator"] != 1: return &"balance/invalid_poison"
		var strength: int = record["numerator"]
		if strength > MAX_TOTAL or strength > MAX_TOTAL - total: return &"balance/overflow"
		total += strength
	return &""

static func valid(records: Variant) -> bool:
	return _reason(records) == &""

static func append(records: Array, source: Dictionary, strength: int = 1, count: int = 1) -> Dictionary:
	var reason := _reason(records)
	if reason != &"": return {"reason": reason}
	if strength <= 0 or strength > MAX_TOTAL or count <= 0: return {"reason": &"balance/invalid_poison"}
	var candidate := {"source": source, "numerator": 1, "denominator": 1}
	if not StatusContributions.valid([candidate], 1): return {"reason": &"balance/invalid_poison"}
	if count > StatusContributions.MAX_RECORDS - records.size(): return {"reason": &"balance/overflow"}
	var total := 0
	for record: Dictionary in records: total += record["numerator"]
	@warning_ignore("integer_division")
	if strength > (MAX_TOTAL - total) / count: return {"reason": &"balance/overflow"}
	# Каждая новая запись владеет своей копией источника, даже при общем авторе.
	var after: Array[Dictionary] = []
	for record: Dictionary in records: after.append(record.duplicate(true))
	for _index: int in count:
		after.append({"source": source.duplicate(true), "numerator": strength, "denominator": 1})
	return {"reason": &"", "after": after}

static func tick(records: Array) -> Dictionary:
	var reason := _reason(records)
	if reason != &"" or records.is_empty(): return {"reason": reason if reason != &"" else &"balance/invalid_poison"}
	var damage := 0
	for record: Dictionary in records: damage += record["numerator"]
	var source := StatusContributions.credited_source(records)
	if source.is_empty(): return {"reason": &"balance/invalid_poison"}
	# Тик снимает самую раннюю запись; остальные сохраняют порядок и силу.
	var after: Array[Dictionary] = []
	for index: int in range(1, records.size()):
		var record: Dictionary = records[index]
		after.append(record.duplicate(true))
	return {"reason": &"", "damage": damage, "source": source, "after": after}
