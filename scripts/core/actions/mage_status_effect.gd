extends RefCounted
class_name MageStatusEffect

## Тестовые заклинания проходят обычную оплату мага и проверяемые границы записи.
static func prepare(target: UnitState, effect: StringName, source: DamageSource, hit_id: String, armor: Dictionary) -> Dictionary:
	var pure_control: bool = target != null and target.rules_version == 9 and effect in [&"stun", &"entangle"]
	if not pure_control and not ElementalRules.valid_unit(target): return {"reason": &"status/invalid_state"}
	if target.control == null and target.rules_version != 9: return {"reason": &"status/invalid_state"}
	if target.control != null and not ControlState.valid(target.control.to_dict()): return {"reason": &"status/invalid_state"}
	if target.rules_version == 9 and effect in [&"burning", &"bleeding", &"freeze"] and not ElementalRules.freeze_gate(armor, true): return {"reason": &"status/armor_gate"}
	if effect in [&"burning", &"wet", &"freeze"]:
		return ElementalRules.transition_for(target, effect, (1 if target.rules_version == 9 else 2) if effect == &"freeze" else 3, source.to_dict(), ElementalRules.freeze_gate(armor, target.rules_version == 9))
	if effect in [&"stun", &"entangle"]:
		if ControlRules.immune_to(target, effect): return {"reason": &"control/stun_immune" if effect == &"stun" else &"control/entangle_immune"}
		var after := target.control.to_dict() if target.control != null else ControlState.new().to_dict()
		after["stunned_turns" if effect == &"stun" else "entangled_turns"] = 1
		if target.rules_version == 9:
			var plan := BalanceV09Control.transition(target, "root" if after.entangled_turns == 1 else "unroot")
			if plan.reason != &"": return plan
			after = BalanceV09Control.control_after(after, plan)
		return {"reason": &"", "after": after}
	if effect != &"bleeding": return {"reason": &"mage/unknown_spell"}
	if target.bleeding.immune: return {"reason": &"bleeding/immune"}
	if ElementalRules.burning(target): return {"reason": &"bleeding/burning"}
	if target.rules_version == 9 and target.bleeding.stacks >= ArmorRuntime.MAX_EXACT_HP / 2: return {"reason": &"bleeding/damage_exhausted"}
	if target.bleeding.stacks == BleedingState.MAX_STACKS: return {"reason": &"bleeding/duration_exhausted"}
	var after := target.bleeding.to_dict()
	after.stacks += 1; after.ticks_left = BleedingState.STACK_DURATION
	after.source = source.to_dict(); after.hit_id = hit_id
	if target.bleeding.authored:
		var contribution := StatusContributions.make(source.to_dict())
		if contribution.is_empty() or after.contributions.size() >= StatusContributions.MAX_RECORDS: return {"reason": &"status/contribution_limit"}
		after.contributions.append(contribution)
	return {"reason": &"", "after": after} if BleedingState.valid(after) else {"reason": &"bleeding/invalid_state"}

static func apply(target: UnitState, effect: StringName, after: Dictionary, guard: SpatialRules.Guard, context: ActionContext, seal_check: Callable) -> CommandStepResult:
	if effect in [&"burning", &"wet", &"freeze"]:
		var written := ElementalRules.write(target, after, guard, context, effect, 0, seal_check)
		var result: CommandStepResult = written.result
		if not seal_check.call(): result.status = &"FAULTED"; result.reason = &"mage/checkpoint"
		return result
	var result := CommandStepResult.applied([], [], [], null, true)
	if effect in [&"stun", &"entangle"]:
		var before := target.control.to_dict() if target.control != null else ControlState.new().to_dict()
		if target.rules_version == 9:
			var field := "stunned_turns" if effect == &"stun" else "entangled_turns"
			var reason: StringName = (&"stunned" if before[field] == 0 else &"stun_refreshed") if effect == &"stun" else (&"entangled" if before[field] == 0 else &"refreshed")
			return BalanceV09Control.write(target, after, reason, guard, context, seal_check, true).result
		guard = guard.control_phase(target.id, after)
		target.control.stunned_turns = after.stunned_turns
		target.control.entangled_turns = after.entangled_turns
		var field := "stunned_turns" if effect == &"stun" else "entangled_turns"
		var reason: StringName = (&"stunned" if before[field] == 0 else &"stun_refreshed") if effect == &"stun" else (&"entangled" if before[field] == 0 else &"refreshed")
		result.events.append({"kind": &"control_changed", "target_unit_id": target.id, "before": before, "after": after, "reason": reason})
	else:
		var before := target.bleeding.to_dict()
		var order_before := target.status_order.duplicate()
		if target.rules_version == 9:
			var order_after := BalanceV09StatusOrder.bleeding(order_before, after, &"applied")
			guard = guard.status_order_phase(target.id, order_after)
			target.status_order.assign(order_after)
		guard = guard.bleeding_phase(target.id, after)
		target.bleeding.stacks = after.stacks; target.bleeding.ticks_left = after.ticks_left
		target.bleeding.source = after.source.duplicate(true); target.bleeding.hit_id = after.hit_id
		if target.bleeding.authored: target.bleeding.contributions.assign(after.contributions.duplicate(true))
		result.events.append({"kind": &"bleeding_changed", "actor_unit_id": 0, "target_unit_id": target.id, "before": before, "after": after, "reason": &"applied" if before.ticks_left == 0 else &"refreshed"})
		if target.rules_version == 9: BalanceV09StatusOrder.annotate(result.events[-1], order_before, target.status_order)
		if guard.check(context) and seal_check.call(): target.bleeding.changed.emit()
	if not guard.check(context) or not seal_check.call(): result.status = &"FAULTED"; result.reason = &"mage/checkpoint"
	return result
