extends RefCounted
class_name ClassV09EffectRules

static func valid_values(state: ItemSimulationState, value: Array) -> bool:
	if not ClassV09Effects.valid(value): return false
	if value.is_empty(): return true
	if state == null or state.get_board() == null or state.abilities == null or not BattleAbilityState.valid(state.abilities.to_dict()) or not ClassV09Effects.clock_valid(value, state.abilities.serials): return false
	for record: Dictionary in value:
		var caster := state.get_board().get_unit_by_id(record.caster_id)
		if caster == null or caster.rules_version != 9 or caster.faction != record.team or caster.archetype_id != (&"rogue" if record.kind == "blind" else &"shieldbearer"): return false
	return true

static func valid_runtime(state: ItemSimulationState, unit: UnitState) -> bool:
	if unit == null: return false
	if not unit.class_effects_v09.is_empty() and (unit.rules_version != 9 or unit.faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY]): return false
	return valid_values(state, unit.class_effects_v09)

static func write(context: ActionContext, unit: UnitState, after: Array, guard: SpatialRules.Guard, actor_id: int, reason: StringName, seal_check: Callable) -> Dictionary:
	var result := CommandStepResult.faulted(&"class/effect_checkpoint")
	var out := {"result": result, "guard": guard}
	if context == null or unit == null or guard == null or not seal_check.is_valid() or not seal_check.call() or not guard.check(context): return out
	if not valid_runtime(context.get_state(), unit) or not valid_values(context.get_state(), after): return out
	var event := {"kind": &"class_effects_changed", "actor_unit_id": actor_id, "target_unit_id": unit.id, "before": unit.class_effects_v09.duplicate(true), "after": after.duplicate(true), "reason": reason}
	if not valid_event(event): return out
	if event.before == event.after:
		result.status = CommandStepResult.SKIPPED; result.reason = &"class/no_expired_effects"
		return out
	guard = guard.class_effects_phase(unit.id, after)
	out.guard = guard
	unit.class_effects_v09.assign(after.duplicate(true))
	result.state_changed = true; result.events.append(event)
	if guard.check(context) and seal_check.call(): unit.class_effects_changed.emit()
	if not guard.check(context) or not seal_check.call(): return out
	result.status = CommandStepResult.APPLIED; result.reason = &""
	return out

static func valid_event(event: Dictionary) -> bool:
	if not ItemSimulationSnapshot._shape(event, {"kind": TYPE_STRING_NAME, "actor_unit_id": TYPE_INT, "target_unit_id": TYPE_INT, "before": TYPE_ARRAY, "after": TYPE_ARRAY, "reason": TYPE_STRING_NAME}): return false
	if event.kind != &"class_effects_changed" or event.target_unit_id < 1 or event.target_unit_id >= ActionContext.MAX_ID or not ClassV09Effects.valid(event.before) or not ClassV09Effects.valid(event.after): return false
	if event.reason == &"expired":
		if event.actor_unit_id != 0 or event.after.size() > event.before.size(): return false
		var index := 0
		for record: Dictionary in event.before:
			if index < event.after.size() and record == event.after[index]: index += 1
		return index == event.after.size()
	return event.reason == &"applied" and event.actor_unit_id > 0 and event.actor_unit_id < ActionContext.MAX_ID and event.after.size() == event.before.size() + 1 and event.after[-1].caster_id == event.actor_unit_id and event.after.slice(0, event.before.size()) == event.before
