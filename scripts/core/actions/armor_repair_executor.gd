extends RefCounted
class_name ArmorRepairExecutor

## Цена уже списана вызывающей командой; здесь проверяем и записываем только ремонт.
static func apply(context: ActionContext, unit: UnitState, plan: Dictionary, guard: SpatialRules.Guard, source: DamageSource, seal_check: Callable = Callable()) -> CommandStepResult:
	var step := CommandStepResult.faulted(&"armor/invalid_restore")
	if context == null or unit == null or guard == null or source == null or context.get_state() == null: return step
	var state := context.get_state()
	if state.get_board() == null or state.get_board().get_unit_by_id(unit.id) != unit or unit.armor == null: return step
	var owner := state.get_owner(unit.id)
	if owner == null or source.validate(context) != &"": return step
	var participants: Variant = guard.refs.get("participants")
	if guard.refs.get("context") != context or typeof(participants) != TYPE_DICTIONARY or not participants.has(unit.id): return step
	var refs: Variant = participants[unit.id]
	if typeof(refs) != TYPE_DICTIONARY or refs.get("unit") != unit or refs.get("owner") != owner or not refs.has("armor_refs"): return step
	if typeof(guard.values.get("participants")) != TYPE_DICTIONARY or not guard.values["participants"].has(unit.id): return step
	if typeof(plan.get("items")) != TYPE_ARRAY or typeof(plan.get("grant")) != TYPE_DICTIONARY or typeof(plan.get("after")) != TYPE_DICTIONARY: return step
	if not guard.check(context) or (seal_check.is_valid() and not seal_check.call()): return step
	var item_changes: Array[Dictionary] = []
	var grant_changes: Array[Dictionary] = []
	var event := {"kind": &"armor_changed", "actor_unit_id": source.instigator_unit_id, "target_unit_id": unit.id, "source": source.to_dict(), "items": item_changes, "grants": grant_changes}
	for delta: Dictionary in plan["items"]:
		var view: Dictionary = guard.values["participants"][unit.id]["armor"].duplicate(true)
		for item: Dictionary in view["items"]:
			if item["item_id"] == delta["id"]: item["remaining"] = delta["after"]
		guard = guard.armor_phase(unit.id, view)
		(owner._items[delta["id"]] as ItemInstance).armor_remaining = delta["after"]
		item_changes.append(delta.duplicate(true))
		step.state_changed = true
		if step.events.is_empty(): step.events.append(event)
		if not guard.check(context) or (seal_check.is_valid() and not seal_check.call()): return step
		unit.armor.changed.emit(&"item", delta["id"], delta["before"], delta["after"])
		if not guard.check(context) or (seal_check.is_valid() and not seal_check.call()): return step
	if not plan["grant"].is_empty():
		var grant: Dictionary = plan["grant"]
		var view: Dictionary = guard.values["participants"][unit.id]["armor"].duplicate(true)
		view["state"] = plan["after"]["state"].duplicate(true)
		guard = guard.armor_phase(unit.id, view)
		unit.armor.grants.append(grant.duplicate(true))
		unit.armor.next_grant_id += 1
		grant_changes.append({"id": grant["grant_id"], "before": 0, "after": grant["remaining"]})
		step.state_changed = true
		if step.events.is_empty(): step.events.append(event)
		if not guard.check(context) or (seal_check.is_valid() and not seal_check.call()): return step
		unit.armor.changed.emit(&"extra", grant["grant_id"], 0, grant["remaining"])
		if not guard.check(context) or (seal_check.is_valid() and not seal_check.call()): return step
	step.status = &"APPLIED"; step.reason = &""
	return step
