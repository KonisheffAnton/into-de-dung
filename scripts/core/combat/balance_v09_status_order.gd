extends RefCounted
class_name BalanceV09StatusOrder

const KINDS: Array[String] = ["burning", "bleeding", "acid", "poison"]

static func valid(order: Variant) -> bool:
	if typeof(order) != TYPE_ARRAY or order.size() > KINDS.size(): return false
	var seen: Array[String] = []
	for value: Variant in order:
		if typeof(value) != TYPE_STRING or not KINDS.has(value) or seen.has(value): return false
		seen.append(value)
	return true

static func matches(order: Variant, elemental: Dictionary, bleeding: Dictionary) -> bool:
	if not valid(order): return false
	if not valid_values(elemental, bleeding): return false
	var active: Array[String] = []
	if elemental.get("burning_stacks", 0) > 0: active.append("burning")
	if bleeding.get("ticks_left", 0) > 0: active.append("bleeding")
	if elemental.get("acid_ticks", 0) > 0: active.append("acid")
	if elemental.get("poison_stacks", 0) > 0: active.append("poison")
	if active.size() != order.size(): return false
	for kind: String in active:
		if not order.has(kind): return false
	return true

## Старые коэффициенты атрибутов не должны попадать в целочисленный режим.
static func valid_values(elemental: Dictionary, bleeding: Dictionary) -> bool:
	if elemental.has("burning_contributions") or elemental.has("poison_contributions") or bleeding.has("contributions"): return false
	for field: String in ["burning_stacks", "poison_stacks", "acid_ticks"]:
		if typeof(elemental.get(field, 0)) != TYPE_INT or elemental.get(field, 0) < 0: return false
	for field: String in ["stacks", "ticks_left"]:
		if typeof(bleeding.get(field, 0)) != TYPE_INT or bleeding.get(field, 0) < 0: return false
	if elemental.get("burning_stacks", 0) > ArmorRuntime.MAX_EXACT_HP / 2 or bleeding.get("stacks", 0) > ArmorRuntime.MAX_EXACT_HP / 2: return false
	if elemental.get("poison_stacks", 0) > 0 and not elemental.has("poison_queue"): return false
	return true

## Перестановка состояния не касается очереди его стаков.
static func changed(order: Array, kind: String, active: bool, refreshed: bool) -> Array[String]:
	var after: Array[String] = []
	after.assign(order)
	if not active:
		after.erase(kind)
	elif refreshed or not after.has(kind):
		after.erase(kind)
		after.append(kind)
	return after

static func elemental(order: Array, after: Dictionary, effect: StringName) -> Array[String]:
	var result: Array[String] = []
	result.assign(order)
	result = changed(result, "burning", after.burning_stacks > 0, effect == &"burning" and after.burning_stacks > 0)
	result = changed(result, "acid", after.acid_ticks > 0, effect == &"acid_apply")
	result = changed(result, "poison", after.poison_stacks > 0, effect == &"poison")
	return result

static func bleeding(order: Array, after: Dictionary, reason: StringName) -> Array[String]:
	return changed(order, "bleeding", after.ticks_left > 0, reason in [&"applied", &"refreshed"])

static func annotate(event: Dictionary, before: Array, after: Array) -> void:
	event["rules_version"] = 9
	event["status_order_before"] = before.duplicate()
	event["status_order_after"] = after.duplicate()
