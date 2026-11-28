extends RefCounted
class_name BalanceV09ProtectionWriter

## Событие содержит собственный переход: callback может уже изменить live marker.
static func transition(before: Dictionary, operation: StringName, parameters: Dictionary) -> Dictionary:
	if before.is_empty() and operation not in [&"shield_apply", &"raise_activate"]: return {"reason": &"balance/invalid_protection"}
	var base := BalanceV09Protection.make() if before.is_empty() else before.duplicate(true)
	if not BalanceV09Protection.valid(base): return {"reason": &"balance/invalid_protection"}
	match operation:
		&"shield_apply", &"raise_activate", &"expire":
			if not ItemSimulationSnapshot._shape(parameters, {"serial": TYPE_INT}): return {"reason": &"balance/invalid_protection"}
			if operation == &"shield_apply": return BalanceV09Protection.add_shield(base, parameters.serial)
			if operation == &"raise_activate": return BalanceV09Protection.activate(base, parameters.serial)
			return BalanceV09Protection.expire(base, parameters.serial)
		&"raised_hit":
			if not ItemSimulationSnapshot._shape(parameters, {"root_id": TYPE_INT, "group_id": TYPE_INT, "positive_raw": TYPE_BOOL, "spent": TYPE_INT}): return {"reason": &"balance/invalid_protection"}
			var budget := BalanceV09Protection.hit_budget(base, parameters.root_id, parameters.group_id, parameters.positive_raw)
			if budget.reason != &"": return budget
			if parameters.spent < 0 or parameters.spent > budget.budget: return {"reason": &"balance/invalid_protection"}
			return BalanceV09Protection.spend_raised(budget.after, parameters.root_id, parameters.group_id, parameters.spent)
		&"shield_hit":
			if not ItemSimulationSnapshot._shape(parameters, {"layers": TYPE_ARRAY}): return {"reason": &"balance/invalid_protection"}
			return BalanceV09Protection.apply_layers(base, parameters.layers)
	return {"reason": &"balance/invalid_protection"}

static func valid_event(event: Dictionary) -> bool:
	var shape := {"kind": TYPE_STRING_NAME, "actor_unit_id": TYPE_INT, "target_unit_id": TYPE_INT, "operation": TYPE_STRING_NAME, "parameters": TYPE_DICTIONARY, "before": TYPE_DICTIONARY, "after": TYPE_DICTIONARY}
	if not ItemSimulationSnapshot._shape(event, shape) or event.kind != &"protection_v09_changed": return false
	if event.actor_unit_id < 0 or event.actor_unit_id >= ActionContext.MAX_ID or event.target_unit_id <= 0 or event.target_unit_id >= ActionContext.MAX_ID: return false
	if event.before == event.after or not BalanceV09Protection.valid(event.after): return false
	var planned := transition(event.before, event.operation, event.parameters)
	return planned.reason == &"" and planned.after == event.after

static func total(value: Dictionary) -> int:
	if value.is_empty(): return 0
	var result: int = value.raised.remaining
	for layer: Dictionary in value.shield_layers: result += layer.remaining
	return result

static func write(unit: UnitState, operation: StringName, parameters: Dictionary, guard: SpatialRules.Guard, context: ActionContext, actor_id: int = 0, outer_check: Callable = Callable()) -> Dictionary:
	var result := CommandStepResult.faulted(&"balance/protection_checkpoint")
	var out := {"result": result, "guard": guard}
	if unit == null or unit.rules_version != 9 or unit.armor == null or guard == null or not guard.check(context) or (outer_check.is_valid() and not outer_check.call()): return out
	if not guard.values.participants.has(unit.id): return out
	var before := unit.armor.protection_v09.duplicate(true)
	var planned := transition(before, operation, parameters)
	if planned.reason != &"":
		result.reason = planned.reason
		return out
	if planned.after == before:
		result.status = &"APPLIED"; result.reason = &""
		return out
	var event := {"kind": &"protection_v09_changed", "actor_unit_id": actor_id, "target_unit_id": unit.id, "operation": operation, "parameters": parameters.duplicate(true), "before": before, "after": planned.after.duplicate(true)}
	if not valid_event(event): return out
	var view: Dictionary = guard.values.participants[unit.id].armor.duplicate(true)
	view.state["protection_v09"] = planned.after.duplicate(true)
	if not ArmorState.valid(view.state): return out
	guard = guard.armor_phase(unit.id, view)
	out.guard = guard
	unit.armor.protection_v09 = planned.after.duplicate(true)
	result.events.append(event); result.state_changed = true
	if not guard.check(context) or (outer_check.is_valid() and not outer_check.call()): return out
	unit.armor.changed.emit(&"protection_v09", 0, total(before), total(planned.after))
	if not guard.check(context) or (outer_check.is_valid() and not outer_check.call()): return out
	result.status = &"APPLIED"; result.reason = &""
	return out
