extends RefCounted
class_name MageEffectExecutor

## Единый исполнитель эффектов: оплата остаётся у команды, поэтому карта не проходит paid() K18.
static func prepare(context: ActionContext, target_id: int, target_cell: Vector2i, effect: StringName, amount: int, shield_hits: int, source: DamageSource, paid: Dictionary, spell_id: StringName, card_instance_id: int = 0, deck_after: Dictionary = {}, effects_after: Dictionary = {}) -> Dictionary:
	# Каталог K18 хранит короткий effect, каталог карт — имя обработчика.
	match effect:
		&"fire": effect = &"mage.fire"
		&"heal": effect = &"mage.heal"
		&"shield": effect = &"mage.shield"
		&"summon": effect = &"mage.test_summon"
		&"raise": effect = &"mage.test_raise"
	var state := context.get_state()
	var board := state.get_board()
	if effect == &"return_to_life":
		if state.deck != null and state.deck.catalog_version == 9: return {"reason": &"mage/unknown_spell"}
		return ReturnLifeEffect.prepare(context,target_cell,source,paid,deck_after,effects_after)
	if effect in [&"light_step", &"binding_thread"]:
		return HostCardEffect.prepare(context, target_id, effect, source, paid, effects_after)
	if effect in [&"mage.test_summon", &"mage.test_raise"]:
		var summon_id: StringName = spell_id
		var summon_plan := MageSummonEffect.prepare(context, target_id, target_cell, summon_id, paid, deck_after, effects_after)
		if summon_plan.get("reason", &"") != &"": return summon_plan
		return {"reason": &"", "target": summon_plan.target, "guard": summon_plan.guard, "source": source, "paid": paid, "summon_plan": summon_plan, "effect": effect, "spell_id": spell_id, "effects_after": summon_plan.effects_after}
	var target := board.get_unit_by_id(target_id)
	var corpse_buff: bool = (state.deck == null or state.deck.catalog_version != 9) and target != null and state.card_effects != null and target_id == state.card_effects.host_unit_id and not HostBinding.corpse(state,target_id).is_empty() and effect in [&"fire_imbue",&"mage.shield"]
	if target == null or (not target.is_alive() and not corpse_buff) or not board.is_in_bounds(target.cell) or state.is_summon_pending(target_id): return {"reason": &"mage/invalid_target"}
	if target.faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY]: return {"reason": &"mage/invalid_target"}
	if effect in [&"mage.fire", &"poison"] and target.faction != Faction.Type.ENEMY: return {"reason": &"mage/invalid_target"}
	if effect in [&"mage.heal", &"mage.test_heal", &"mage.shield", &"fire_imbue"] and target.faction != Faction.Type.PLAYER: return {"reason": &"mage/invalid_target"}
	var guard := SpatialRules.capture_guard(context, [target], [target.cell], {target_id: [StatTypes.StatType.HP_MAX]},corpse_buff)
	var pure_control: bool = target.rules_version == 9 and effect in [&"stun", &"entangle"]
	if guard == null or (target.armor == null and not pure_control): return {"reason": &"mage/invalid_runtime"}
	var request: DamageRequest = null
	var status_plan: Dictionary = {}
	var maximum := ActionHpExecutor._stat_value(target, StatTypes.StatType.HP_MAX)
	var recovery_volume := float(amount)
	if effect in [&"mage.heal", &"mage.test_heal"]:
		recovery_volume = ActionHpExecutor.recovery_amount(target, recovery_volume)
	var hp_after := minf(maximum, target.vitals.get_hp() + recovery_volume)
	if effect in [&"mage.heal", &"mage.test_heal"]:
		if target.vitals.get_hp() >= maximum or ActionHpExecutor.validate_heal(target_id, float(amount), source, context) != &"": return {"reason": &"mage/full_hp"}
	elif effect == &"mage.shield":
		if not target.armor.in_battle: return {"reason": &"mage/invalid_runtime"}
		if target.rules_version == 9:
			if state.abilities == null or not target.armor.shield.is_empty() or not target.armor.raised_shield.is_empty(): return {"reason": &"balance/legacy_protection"}
			var parameters := {"serial": state.abilities.serials[target.faction]}
			# В новой шкале один слой всегда имеет5; прежний лимит hits отменён.
			var added := BalanceV09ProtectionWriter.transition(target.armor.protection_v09, &"shield_apply", parameters)
			if added.reason != &"": return added
			status_plan = {"protection_parameters": parameters}
		else:
			status_plan = {"shield_after": SpellShield.make(spell_id, amount, shield_hits)}
			if status_plan.shield_after.is_empty(): return {"reason": &"mage/invalid_runtime"}
	elif effect in [&"mage.fire", &"poison"]:
		if effect == &"poison" and not ElementalRules.valid_unit(target): return {"reason": &"status/invalid_state"}
		var extras: Array[Dictionary] = [{"type": "physical" if effect == &"poison" else "fire", "policy": "standard", "source": String(spell_id), "numerator": amount, "denominator": 1, "factor_num": 1, "factor_den": 1}]
		var raw := ArmorAttack.components(0.0, 0.0, 0, target.guard_stance, extras, 0, 2 if ElementalRules.is_frozen(target) else 1)
		if not raw.is_empty(): raw.remove_at(0)
		if target.rules_version == 9:
			# Внешний маг не критует; снижение стойки принадлежит общему hit pipeline.
			raw = [{"type": "physical" if effect == &"poison" else "fire", "policy": "standard", "source": String(spell_id), "numerator": amount, "denominator": 1}]
		request = ArmorAttack.request(target_id, raw, source)
		request.attack_group_id = context.damage_attack_group()
		var plan := ArmorHitExecutor.prepare(request, guard.values["participants"][target_id]["armor"], target.vitals.get_hp(), maximum, context.get_rng(), ElementalRules.is_frozen(target), context)
		if plan.get("reason", &"") != &"": return plan
		if plan["hp_after"] == 0 and board.board_version >= ActionContext.MAX_ID: return {"reason": &"push/board_version_exhausted"}
		# Допуск берётся только из прямого hit до лечения; летальный hit не создаёт статус.
		if effect == &"poison" and float(plan.total_damage) > 0.0 and plan.hp_after > 0:
			status_plan = ElementalRules.transition_for(target, &"poison", 1, source.to_dict(), false, 10.0, 1, 2 if target.rules_version == 9 else 1)
			if status_plan.get("reason", &"") != &"": return status_plan
	elif effect == &"fire_imbue":
		if state.card_effects == null or card_instance_id <= 0: return {"reason": &"mage/invalid_runtime"}
		var imbue := state.card_effects.imbue(target.id, card_instance_id, state.abilities.serials[target.faction])
		if imbue.is_empty(): return {"reason": &"mage/imbue_overflow"}
		effects_after = imbue.after
	else:
		status_plan = MageStatusEffect.prepare(target, effect, source, "mage:%d:%d" % [source.source_instance_id, context.get_revision()], guard.values["participants"][target_id].get("armor", {}))
		if status_plan.get("reason", &"") != &"": return status_plan
	return {"reason": &"", "target": target, "guard": guard, "source": source, "request": request, "hp_after": hp_after, "paid": paid, "effect": effect, "status_plan": status_plan, "spell_id": spell_id, "effects_after": effects_after}

static func apply(context: ActionContext, plan: Dictionary, guard: SpatialRules.Guard, seal_check: Callable) -> CommandStepResult:
	if plan.has("host_requests"): return HostCardEffect.apply(context, plan, guard, seal_check)
	if plan.has("return_plan"): return ReturnLifeEffect.apply(context,plan.return_plan,plan.source,seal_check)
	var result := CommandStepResult.applied([], [], [], null, true)
	var target: UnitState = plan.target
	var source: DamageSource = plan.source
	var target_id: int = target.id
	if plan.has("summon_plan"):
		var summoned := MageSummonEffect.apply(context, plan.summon_plan, plan.spell_id, source, seal_check)
		result.combat_perk_changes = summoned.combat_perk_changes
		result.events.append_array(summoned.events); result.status = summoned.status; result.reason = summoned.reason
		return result
	if plan.request != null:
		var hit := ArmorHitExecutor.execute(plan.request, guard, context, seal_check)
		var hit_result: CommandStepResult = hit.result
		result.events.append_array(hit_result.events); result.status = hit_result.status; result.reason = hit_result.reason
		if result.status == &"APPLIED" and plan.effect == &"poison" and not plan.status_plan.is_empty():
			var written := ElementalRules.write(target, plan.status_plan.after, hit.guard, context, &"poison", 0, seal_check)
			var status_result: CommandStepResult = written.result
			result.events.append_array(status_result.events); result.status = status_result.status; result.reason = status_result.reason
	elif plan.status_plan.has("protection_parameters"):
		var written := BalanceV09ProtectionWriter.write(target, &"shield_apply", plan.status_plan.protection_parameters, guard, context, source.instigator_unit_id, seal_check)
		result.events.append_array(written.result.events)
		result.status = written.result.status; result.reason = written.result.reason
	elif plan.status_plan.has("shield_after"):
		var before_shield := target.armor.shield.duplicate(true)
		var after_shield: Dictionary = plan.status_plan.shield_after
		var view: Dictionary = guard.values.participants[target_id].armor.duplicate(true)
		SpellShield.write_state(view.state, after_shield)
		var expected := guard.armor_phase(target_id, view)
		target.armor.shield = after_shield.duplicate(true)
		result.events.append({"kind": &"shield_changed", "actor_unit_id": 0, "target_unit_id": target_id, "source": source.to_dict(), "before": before_shield, "after": after_shield, "absorbed": 0, "reason": "applied" if before_shield.is_empty() else "refreshed" if before_shield.spell_id == after_shield.spell_id else "replaced"})
		target.armor.changed.emit(&"shield", 0, before_shield.get("hp", 0), after_shield.hp)
		if not expected.check(context) or not seal_check.call():
			result.status = &"FAULTED"; result.reason = &"mage/shield_checkpoint"
	elif not plan.status_plan.is_empty():
		var status_result := MageStatusEffect.apply(target, plan.effect, plan.status_plan.after, guard, context, seal_check)
		result.events.append_array(status_result.events); result.status = status_result.status; result.reason = status_result.reason
	elif plan.effect == &"fire_imbue":
		if not guard.check(context) or not seal_check.call(): result.status = &"FAULTED"; result.reason = &"mage/checkpoint"
	else:
		var expected := guard.hit_hp_phase(target_id, plan.hp_after, false)
		var receipt := target.vitals.heal_checked(plan.hp_after - target.vitals.get_hp(), func() -> StringName: return &"" if expected.check(context) and seal_check.call() else &"mage/checkpoint")
		if receipt.hp_written: result.events.append(ActionHpExecutor._draft(&"healed", target_id, source, receipt.hp_before, receipt.hp_after, receipt.hp_after - receipt.hp_before, true, true))
		if receipt.reason != &"": result.status = &"FAULTED"; result.reason = receipt.reason
	return result
