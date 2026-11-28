extends RefCounted
class_name BalanceV09Elemental

static func transition(before: Dictionary, effect: StringName, ticks: int, source: Dictionary, freeze_allowed: bool = false, poison_strength: int = 1, poison_count: int = 1) -> Dictionary:
	if not ElementalState.valid(before) or ticks < 1: return {"reason": &"status/invalid_state"}
	if before.has("burning_contributions"): return {"reason": &"balance/legacy_status"}
	if before.burning_stacks > ArmorRuntime.MAX_EXACT_HP / 2: return {"reason": &"balance/overflow"}
	if before.poison_stacks > 0 and not before.has("poison_queue"): return {"reason": &"balance/invalid_poison"}
	if effect not in [&"poison", &"poison_tick"]:
		var legacy := ElementalRules.transition(before, effect, ticks, source, freeze_allowed)
		if legacy.reason != &"": return legacy
		if legacy.after.burning_stacks > ArmorRuntime.MAX_EXACT_HP / 2: return {"reason": &"balance/overflow"}
		return legacy
	var records: Array = before.get("poison_queue", [])
	if effect == &"poison_tick" and records.is_empty(): return {"reason": &"", "after": before.duplicate(true)}
	var queue := BalanceV09Poison.append(records, source, poison_strength, poison_count) if effect == &"poison" else BalanceV09Poison.tick(records)
	if queue.reason != &"": return queue
	var after := before.duplicate(true)
	after.poison_stacks = queue.after.size()
	# Поле срока остаётся счётчиком записей для прежних читателей DTO/UI.
	after.poison_ticks = queue.after.size()
	after.erase("poison_queue")
	after.poison_source = {}
	if not queue.after.is_empty():
		after["poison_queue"] = queue.after.duplicate(true)
		after.poison_source = queue.after[-1].source.duplicate(true)
	return {"reason": &"", "after": after} if ElementalState.valid(after) else {"reason": &"balance/invalid_poison"}
