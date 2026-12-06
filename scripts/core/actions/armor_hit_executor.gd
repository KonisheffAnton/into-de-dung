extends RefCounted
class_name ArmorHitExecutor

static func prepare(request: DamageRequest, view: Dictionary, hp: float, maximum: float, rng: ActionRngPort, frozen: bool = false, context: ActionContext = null) -> Dictionary:
	if request == null or request.armor_mode != &"armor" or request.source == null: return {"reason": &"armor/invalid_hit"}
	if context != null:
		var recipient := context.get_state().get_board().get_unit_by_id(request.target_unit_id)
		if recipient != null and recipient.rules_version == 9:
			return _prepare_v09(request, view, hp, maximum, rng, frozen, recipient, context)
	var raw := request.armor_components
	var thick_skin := false
	if context != null and request.source.kind in [&"attack", &"mage"] and TroglodyteKit.has_direct_reduction(context.get_state().get_board().get_unit_by_id(request.target_unit_id)):
		var reduced := TroglodyteKit.mitigate(raw)
		if reduced.reason != &"": return reduced
		raw = reduced.raw
		thick_skin = true
	var raised: Dictionary = {}
	if view.get("state", {}).has("raised_shield") and request.source.kind in [&"attack", &"mage"] and request.attack_group_id > 0:
		if context == null: return {"reason": &"raise_shields/missing_context"}
		var root_id := context._current_root_id if context._current_root_id > 0 else context._next_root_id
		raised = RaisedShield.intercept(raw, view.state.raised_shield, root_id, request.attack_group_id)
		if raised.reason != &"": return raised
		raw = raised.raw
	var plan := ArmorRuntime.plan(view, raw, hp, maximum, rng)
	if plan.get("reason", &"") != &"": return plan
	# Поглощение сопротивлением тоже является полученным исцелением, внутри того же попадания.
	if context != null and view.get("state", {}).get("fractional", false):
		var recipient := context.get_state().get_board().get_unit_by_id(request.target_unit_id)
		var factor := WarriorKit.recovery_factor(recipient)
		if factor != 1.0 and plan.total_healing > 0.0:
			plan.total_healing *= factor
			var recovered_hp: float = hp - float(plan.total_damage) + float(plan.total_healing)
			if not is_finite(recovered_hp) or absf(recovered_hp) > ArmorRuntime.MAX_EXACT_HP: return {"reason": &"armor/overflow"}
			for row: Dictionary in plan.rows: row["healing"] *= factor
			plan.hp_after = clampf(recovered_hp, 0.0, maximum)
			plan.hp_loss = maxf(0.0, hp - plan.hp_after)
			plan.hp_gain = maxf(0.0, plan.hp_after - hp)
	if not raised.is_empty():
		plan["raised_shield"] = raised
		RaisedShield.write_state(plan.after.state, raised.after)
		# Binding проверяет исходный запрос; уменьшенные дроби остаются в объяснении слоя.
		plan.raw = request.armor_components.duplicate(true)
	if thick_skin:
		plan["thick_skin"] = {"reduction": 2, "raw_after": raw.duplicate(true)}
		plan.raw = request.armor_components.duplicate(true)
	return ElementalRules.shatter(plan, frozen)

static func _prepare_v09(request: DamageRequest, view: Dictionary, hp: float, maximum: float, rng: ActionRngPort, frozen: bool, recipient: UnitState, context: ActionContext) -> Dictionary:
	# Старые щиты имеют другую длительность и процентное поглощение: смешение
	# режимов не должно незаметно переносить их формулы в новую шкалу.
	var armor_value: Variant = view.get("state")
	if typeof(armor_value) != TYPE_DICTIONARY: return {"reason": &"armor/invalid_hit"}
	if armor_value.has("shield") or armor_value.has("raised_shield"):
		return {"reason": &"balance/legacy_protection"}
	var direct := request.source.kind in [&"attack", &"mage"]
	var reduction := 2 if direct and recipient.guard_stance else 0
	if direct and TroglodyteKit.has_direct_reduction(recipient): reduction += 2
	var options := {"common_reduction": reduction}
	# Сохраняем триггер Прикрытия от атаки; внешний маг и тики его не вызывают.
	if request.source.kind == &"attack": options["cover_ids"] = BalanceV09CoverRules.candidates(context, recipient)
	if typeof(armor_value.get("protection_v09", {})) != TYPE_DICTIONARY: return {"reason": &"balance/invalid_protection"}
	var protection: Dictionary = armor_value.get("protection_v09", {}).duplicate(true)
	var root_id := context._current_root_id if context._current_root_id > 0 else context._next_root_id
	var raised_parameters: Dictionary = {}
	if not protection.is_empty():
		if not BalanceV09Protection.valid(protection): return {"reason": &"balance/invalid_protection"}
		options["shield_layers"] = protection.shield_layers.duplicate(true)
		if direct and request.attack_group_id > 0:
			var positive := false
			for component: Dictionary in request.armor_components:
				if typeof(component.get("numerator")) == TYPE_INT and component.numerator > 0: positive = true
			var budget := BalanceV09Protection.hit_budget(protection, root_id, request.attack_group_id, positive)
			if budget.reason != &"": return budget
			options["raised_remaining"] = budget.budget
			raised_parameters = {"root_id": root_id, "group_id": request.attack_group_id, "positive_raw": positive, "spent": 0}
	var plan := BalanceV09ArmorRuntime.plan(view, request.armor_components, hp, maximum, rng, options)
	if plan.reason != &"": return plan
	if not plan.calculation.covers.is_empty(): plan["protection_covers"] = plan.calculation.covers.duplicate(true)
	if not protection.is_empty():
		if not raised_parameters.is_empty():
			raised_parameters.spent = plan.calculation.raised_absorbed
			var raised := BalanceV09ProtectionWriter.transition(protection, &"raised_hit", raised_parameters)
			if raised.reason != &"": return raised
			if raised.after != protection: plan["protection_raised"] = raised_parameters.duplicate(true)
			protection = raised.after
		var layer_parameters := {"layers": plan.calculation.shields_after.duplicate(true)}
		var shielded := BalanceV09ProtectionWriter.transition(protection, &"shield_hit", layer_parameters)
		if shielded.reason != &"": return shielded
		if shielded.after != protection: plan["protection_layers"] = layer_parameters
		plan.after.state["protection_v09"] = shielded.after.duplicate(true)
	return ElementalRules.shatter(plan, frozen)

static func execute(request: DamageRequest, guard: SpatialRules.Guard, context: ActionContext, outer_check: Callable = Callable()) -> Dictionary:
	var step := CommandStepResult.faulted(&"armor/invalid_hit")
	var out := {"result": step, "guard": guard}
	if guard == null or not guard.check(context) or request == null or not guard.values["participants"].has(request.target_unit_id): return out
	var id := request.target_unit_id
	var values: Dictionary = guard.values["participants"][id]
	var refs: Dictionary = guard.refs["participants"][id]
	if not values.has("armor") or not values["alive"] or request.source.validate(context) != &"": return out
	var unit: UnitState = refs["unit"]
	var maximum := ActionHpExecutor._stat_value(unit, StatTypes.StatType.HP_MAX)
	var plan := prepare(request, values["armor"], values["hp"], maximum, context.get_rng(), ElementalRules.is_frozen(unit), context)
	if plan.get("reason", &"") != &"":
		step.reason = plan["reason"]
		return out
	var seal := request.copy()
	var pinned_source := request.source.copy()
	var state: ArmorState = unit.armor
	var owner: ItemOwnerState = refs["owner"]
	var rng := context.get_rng()
	var root_id := context._current_root_id
	var current: Array[SpatialRules.Guard] = [guard.copy()]
	var binding_check := func() -> bool:
		return context._current_root_id == root_id and BalancePushRules._same_request(request, seal) and (not outer_check.is_valid() or bool(outer_check.call()))
	var check := func() -> bool:
		return binding_check.call() and current[0].check(context)
	if not check.call(): return out
	if plan["hp_after"] == 0 and context.get_state().get_board().board_version >= ActionContext.MAX_ID:
		step.reason = &"push/board_version_exhausted"
		return out
	# Бюджет применения и слои имеют отдельные фазы; Прикрытие включается
	# между ними и не сможет потратить нижележащий щит при отказе оплаты.
	for pair: Array in [["protection_raised", &"raised_hit"], ["protection_covers", &"cover_hit"], ["protection_layers", &"shield_hit"]]:
		if not plan.has(pair[0]): continue
		var written_protection: Dictionary
		if pair[1] == &"cover_hit":
			written_protection = BalanceV09CoverRules.spend(context, unit, plan[pair[0]], current[0], binding_check)
		else:
			written_protection = BalanceV09ProtectionWriter.write(unit, pair[1], plan[pair[0]], current[0], context, pinned_source.instigator_unit_id, binding_check)
		var protection_step: CommandStepResult = written_protection.result
		current[0] = written_protection.guard
		step.events.append_array(protection_step.events)
		step.state_changed = step.state_changed or protection_step.state_changed
		out.guard = current[0]
		if protection_step.status != &"APPLIED":
			step.reason = protection_step.reason
			return out
	if plan.has("raised_shield") and plan.raised_shield.before != plan.raised_shield.after:
		var next_view: Dictionary = current[0].values["participants"][id]["armor"].duplicate(true)
		RaisedShield.write_state(next_view.state, plan.raised_shield.after)
		current[0] = current[0].armor_phase(id, next_view)
		state.raised_shield = plan.raised_shield.after.duplicate(true)
		step.events.append({"kind": &"raised_shield_used", "actor_unit_id": pinned_source.instigator_unit_id, "target_unit_id": id, "before": plan.raised_shield.before, "after": plan.raised_shield.after})
		step.state_changed = true
		if not check.call(): return out
	if plan.has("shield") and plan.shield.absorbed > 0:
		var next_view: Dictionary = current[0].values["participants"][id]["armor"].duplicate(true)
		SpellShield.write_state(next_view.state, plan.shield.after)
		current[0] = current[0].armor_phase(id, next_view)
		state.shield = plan.shield.after.duplicate(true)
		step.events.append({"kind": &"shield_changed", "actor_unit_id": pinned_source.instigator_unit_id, "target_unit_id": id, "source": pinned_source.to_dict(), "before": plan.shield.before, "after": plan.shield.after, "absorbed": plan.shield.absorbed, "reason": "absorbed"})
		step.state_changed = true
		if not check.call(): return out
		state.changed.emit(&"shield", 0, plan.shield.before.hp, plan.shield.after.get("hp", 0))
		if not check.call(): return out
	var changed_grants: Array[Dictionary] = []
	var changed_items: Array[Dictionary] = []
	var armor_event := {"kind": &"armor_changed", "actor_unit_id": pinned_source.instigator_unit_id, "target_unit_id": id, "source": pinned_source.to_dict(), "grants": changed_grants, "items": changed_items}
	for delta: Dictionary in plan["grant_changes"]:
		var next_view: Dictionary = current[0].values["participants"][id]["armor"].duplicate(true)
		for grant: Dictionary in next_view["state"]["grants"]:
			if grant["grant_id"] == delta["id"]: grant["remaining"] = delta["after"]
		current[0] = current[0].armor_phase(id, next_view)
		for grant: Dictionary in state.grants:
			if grant["grant_id"] == delta["id"]: grant["remaining"] = delta["after"]
		changed_grants.append(delta.duplicate(true))
		step.state_changed = true
		if not step.events.has(armor_event): step.events.append(armor_event)
		if not check.call(): return out
		state.changed.emit(&"extra", delta["id"], delta["before"], delta["after"])
		if not check.call(): return out
	if plan["draws"] > 0:
		current[0] = current[0].rng_phase(plan["rng_after"])
		var committed := rng.from_dict(plan["rng_after"].duplicate(true))
		step.state_changed = step.state_changed or rng.to_dict() != plan["rng_before"]
		if not committed or not check.call(): return out
	for delta: Dictionary in plan["item_changes"]:
		var next_view: Dictionary = current[0].values["participants"][id]["armor"].duplicate(true)
		for item: Dictionary in next_view["items"]:
			if item["item_id"] == delta["id"]: item["remaining"] = delta["after"]
		current[0] = current[0].armor_phase(id, next_view)
		(owner._items[delta["id"]] as ItemInstance).armor_remaining = delta["after"]
		changed_items.append(delta.duplicate(true))
		step.state_changed = true
		if not step.events.has(armor_event): step.events.append(armor_event)
		if not check.call(): return out
		state.changed.emit(&"item", delta["id"], delta["before"], delta["after"])
		if not check.call(): return out
	var written := current[0].hit_hp_phase(id, float(plan["hp_after"]), false)
	var done := current[0].hit_hp_phase(id, float(plan["hp_after"]), plan["hp_after"] == 0)
	var checkpoint := func(stage: StringName) -> StringName:
		current[0] = written if stage == &"hp_written" else done
		return &"" if check.call() else &"armor/invalid_hit"
	var receipt := (refs["vitals"] as Vitals).apply_hit_hp(float(plan["hp_after"]), checkpoint)
	step.state_changed = step.state_changed or receipt.hp_written or receipt.death_written
	if receipt.hp_written and receipt.hp_before != receipt.hp_after:
		var kind: StringName = &"damaged" if receipt.hp_before > receipt.hp_after else &"healed"
		step.events.append(ActionHpExecutor._draft(kind, id, pinned_source, receipt.hp_before, receipt.hp_after, absf(receipt.hp_after - receipt.hp_before), receipt.alive_before, receipt.alive_after))
	if receipt.death_written: step.events.append(ActionHpExecutor._draft(&"died", id, pinned_source, receipt.hp_before, receipt.hp_after, 0.0, receipt.alive_before, receipt.alive_after))
	if receipt.reason != &"" or not check.call(): return out
	var explanation := plan.duplicate(true)
	explanation.erase("reason")
	# Sequence + target различает обе жертвы collision внутри одного шага.
	step.events.append({"kind": &"hit_resolved", "actor_unit_id": pinned_source.instigator_unit_id, "target_unit_id": id, "source": pinned_source.to_dict(), "hit_id": "%d:%d" % [context._next_command_seq - 1, id], "hit": explanation})
	step.status = &"APPLIED"; step.reason = &""
	out["guard"] = done
	return out
