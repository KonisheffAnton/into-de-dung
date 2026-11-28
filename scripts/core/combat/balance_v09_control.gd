extends RefCounted
class_name BalanceV09Control

## Формулы читают копию статов: прогноз не прогревает cache живого персонажа.
static func transition(unit: UnitState, operation: String, amount: float = 0.0) -> Dictionary:
	if unit == null or unit.rules_version != 9 or unit.stats == null or unit.vitals == null:
		return {"reason": &"balance/invalid_equilibrium"}
	var stats := StatsBag.from_snapshot_dict(unit.stats.to_snapshot_dict())
	if stats == null or not stats.has_stat(StatTypes.StatType.BALANCE_MAX): return {"reason": &"balance/invalid_equilibrium"}
	var maximum := stats.get_value(StatTypes.StatType.BALANCE_MAX)
	var before := unit.vitals.get_balance()
	for value: float in [maximum, before, amount]:
		if not whole(value): return {"reason": &"balance/invalid_equilibrium"}
	var control := unit.control.to_dict() if unit.control != null else {}
	if not control.is_empty() and not ControlState.valid(control): return {"reason": &"balance/invalid_equilibrium"}
	var plan := BalanceV09Equilibrium.transition(int(maximum), int(before), control.get("entangled_turns", 0) == 1, control.get("broken_while_entangled", false), operation, int(amount))
	if plan.reason == &"":
		plan["base_max"] = maximum
		plan["control_before"] = control
	return plan

static func whole(value: float) -> bool:
	return is_finite(value) and value >= 0.0 and value <= ArmorRuntime.MAX_EXACT_HP and value == floorf(value)

static func control_after(before: Dictionary, plan: Dictionary) -> Dictionary:
	var after := before.duplicate(true)
	if after.is_empty(): return after
	after.entangled_turns = 1 if plan.rooted_after else 0
	after.erase("broken_while_entangled")
	if plan.broken_after: after["broken_while_entangled"] = true
	return after

## История Пут записывается до сигнала равновесия вместе с ожидаемой дельтой guard.
static func impact(unit: UnitState, actor_id: int, amount: float, guard: SpatialRules.Guard, context: ActionContext, seal_check: Callable) -> Dictionary:
	var failed := {"result": CommandStepResult.faulted(&"balance/invalid_binding"), "guard": guard, "broke": false}
	if guard == null or not guard.check(context) or not seal_check.call(): return failed
	var plan := transition(unit, "impact", amount)
	if plan.reason != &"": return failed
	var before_control: Dictionary = plan.control_before
	var after_control := control_after(before_control, plan)
	var done := guard.balance_phase(unit.id, float(plan.balance_after))
	if unit.control != null: done = done.control_phase(unit.id, after_control)
	if unit.control != null: unit.control.broken_while_entangled = plan.broken_after
	var receipt := unit.vitals.add_spatial_impact(amount, func(_stage: StringName) -> StringName:
		return &"" if seal_check.call() and done.check(context) else &"balance/invalid_binding", 2 if before_control.get("entangled_turns", 0) == 1 else 1, true)
	var result := CommandStepResult.applied()
	result.state_changed = (receipt.balance_written and receipt.balance_before != receipt.balance_after) or before_control != after_control or receipt.broken_emitted
	var event := {"kind": &"balance_changed", "actor_unit_id": actor_id, "target_unit_id": unit.id, "balance_before": receipt.balance_before, "balance_after": receipt.balance_after, "balance_max": receipt.balance_max, "impact": receipt.impact, "broke": receipt.broke, "rules_version": 9, "base_max": plan.base_max, "control_before": before_control, "control_after": after_control}
	if receipt.balance_written and (receipt.balance_before != receipt.balance_after or before_control != after_control): result.events.append(event.duplicate(true))
	if receipt.broken_emitted:
		event.kind = &"balance_broken"
		result.events.append(event)
	if receipt.reason != &"" or not seal_check.call() or not done.check(context):
		result.status = &"FAULTED"; result.reason = &"balance/invalid_binding"
	return {"result": result, "guard": done, "broke": receipt.broken_emitted}

## Снятие/наложение меняет D и контроль до единственного callback. Событие хранит
## собственную запись, даже если подписчик затем повредил живое состояние.
static func write(unit: UnitState, requested: Dictionary, reason: StringName, guard: SpatialRules.Guard, context: ActionContext, seal_check: Callable, create_missing: bool = false) -> Dictionary:
	var failed := {"result": CommandStepResult.faulted(&"control/invalid_state"), "guard": guard}
	if guard == null or unit == null or (unit.control == null and not create_missing) or not guard.check(context) or not seal_check.call(): return failed
	var created: ControlState = ControlState.new() if unit.control == null else null
	var before := unit.control.to_dict() if unit.control != null else created.to_dict()
	var operation := "root" if requested.get("entangled_turns", 0) == 1 else "unroot"
	var plan := transition(unit, operation)
	if plan.reason != &"": return failed
	var after := control_after(requested, plan)
	if not ControlState.valid(after): return failed
	var done := guard.control_phase(unit.id, after, created).balance_phase(unit.id, float(plan.balance_after))
	# Отсутствующий optional компонент означает обычное состояние без контроля.
	# Новая ссылка и статус фиксируются guard до сигнала изменения равновесия.
	if created != null: unit.control = created
	unit.control.stunned_turns = after.stunned_turns
	unit.control.entangled_turns = after.entangled_turns
	unit.control.broken_while_entangled = after.get("broken_while_entangled", false)
	var receipt := unit.vitals.write_balance_checked(float(plan.balance_after), func(_stage: StringName) -> StringName:
		return &"" if seal_check.call() and done.check(context) else &"control/checkpoint")
	var event := {"kind": &"control_changed", "target_unit_id": unit.id, "before": before, "after": after, "reason": reason, "balance_v09": {"base_max": plan.base_max, "before": receipt.balance_before, "after": receipt.balance_after}}
	var result := CommandStepResult.applied([event], [], [], null, before != after or receipt.balance_before != receipt.balance_after)
	if receipt.reason != &"" or not done.check(context) or not seal_check.call():
		result.status = &"FAULTED"; result.reason = &"control/checkpoint"
	return {"result": result, "guard": done}

static func valid_balance_event(draft: Dictionary) -> bool:
	var shape := {"kind": TYPE_STRING_NAME, "actor_unit_id": TYPE_INT, "target_unit_id": TYPE_INT, "balance_before": TYPE_FLOAT, "balance_after": TYPE_FLOAT, "balance_max": TYPE_FLOAT, "impact": TYPE_FLOAT, "broke": TYPE_BOOL, "rules_version": TYPE_INT, "base_max": TYPE_FLOAT, "control_before": TYPE_DICTIONARY, "control_after": TYPE_DICTIONARY}
	if not ItemSimulationSnapshot._shape(draft, shape) or draft.rules_version != 9: return false
	if draft.actor_unit_id <= 0 or draft.actor_unit_id >= ActionContext.MAX_ID or draft.target_unit_id <= 0 or draft.target_unit_id >= ActionContext.MAX_ID or draft.actor_unit_id == draft.target_unit_id: return false
	for value: float in [draft.balance_before, draft.balance_after, draft.balance_max, draft.impact, draft.base_max]:
		if not whole(value): return false
	if draft.impact <= 0.0 or draft.balance_max <= 0.0: return false
	var before: Dictionary = draft.control_before
	if not before.is_empty() and not ControlState.valid(before): return false
	var plan := BalanceV09Equilibrium.transition(int(draft.base_max), int(draft.balance_before), before.get("entangled_turns", 0) == 1, before.get("broken_while_entangled", false), "impact", int(draft.impact))
	if plan.reason != &"" or draft.balance_max != float(plan.effective_max_before) or draft.balance_after != float(plan.balance_after) or draft.broke != plan.broke or draft.control_after != control_after(before, plan): return false
	return (draft.kind == &"balance_broken" and draft.broke) or (draft.kind == &"balance_changed" and (draft.balance_before != draft.balance_after or before != draft.control_after))

static func valid_control_delta(draft: Dictionary) -> bool:
	var value: Variant = draft.get("balance_v09")
	if not ItemSimulationSnapshot._shape(value, {"base_max": TYPE_FLOAT, "before": TYPE_FLOAT, "after": TYPE_FLOAT}): return false
	if not ControlState.valid(draft.get("before")) or not ControlState.valid(draft.get("after")): return false
	for number: float in [value.base_max, value.before, value.after]:
		if not whole(number): return false
	var before: Dictionary = draft.before
	var after: Dictionary = draft.after
	var plan := BalanceV09Equilibrium.transition(int(value.base_max), int(value.before), before.entangled_turns == 1, before.get("broken_while_entangled", false), "root" if after.entangled_turns == 1 else "unroot")
	return plan.reason == &"" and float(plan.balance_after) == value.after and control_after(after, plan) == after
