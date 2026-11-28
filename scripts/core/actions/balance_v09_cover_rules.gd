extends RefCounted
class_name BalanceV09CoverRules

static func definition() -> AbilityDefinition:
	var value := AbilityDefinition.new()
	value.ability_id = &"unit.cover"
	value.cooldown_turns = 1
	return value

static func owns(unit: UnitState) -> bool:
	return unit != null and unit.rules_version == 9 and unit.archetype_id == &"shieldbearer" and unit.combat_perks != null and BalanceV09Cover.valid(unit.combat_perks.cover_v09)

static func active(unit: UnitState) -> bool:
	return owns(unit) and unit.combat_perks.cover_v09.target_id > 0

static func activation_reason(context: ActionContext, actor: UnitState, target: UnitState) -> StringName:
	if not owns(actor): return &"cover/not_owned"
	var state := context.get_state()
	if state.abilities == null or not BattleAbilityState.valid(state.abilities.to_dict()): return &"cover/invalid_clock"
	var clock := state.abilities
	if clock.stage != "active" or clock.team != actor.faction or BattleAbilityState.battle_over(state): return &"cover/wrong_turn"
	var registered := clock.definition(&"unit.cover")
	if registered == null or registered.to_dict() != definition().to_dict(): return &"cover/not_registered"
	if state.is_summon_pending(actor.id) or target == null or target.rules_version != 9 or not MeleeThreat.cover_eligible(context, actor, target): return &"cover/invalid_target"
	if active(actor): return &"cover/already_active"
	if clock.serials[actor.faction] < int(actor.combat_perks.cover_v09.ready_turn): return &"cover/cooldown"
	if actor.action_resources == null or actor.action_resources.get_main_left() < 1: return &"guard/insufficient_main"
	return BalanceV09Cover.activate(actor.combat_perks.cover_v09, target.id, clock.serials[actor.faction]).reason

static func activate(context: ActionContext, actor: UnitState, target: UnitState) -> CommandStepResult:
	var reason := activation_reason(context, actor, target)
	if reason != &"": return CommandStepResult.faulted(reason)
	var serial: int = context.get_state().abilities.serials[actor.faction]
	var before := actor.combat_perks.cover_v09.duplicate(true)
	var after: Dictionary = BalanceV09Cover.activate(before, target.id, serial).after
	var guard := SpatialRules.capture_guard(context, [actor, target], [actor.cell, target.cell], {actor.id: [StatTypes.StatType.ATTACK_RANGE]})
	if guard == null: return CommandStepResult.faulted(&"cover/checkpoint")
	var main_before := actor.action_resources.get_main_left()
	var perks_after := actor.combat_perks.to_dict()
	perks_after.cover_v09 = after.duplicate(true)
	guard = guard.debit(actor.id, 1, 0.0).perks_phase(actor.id, actor.combat_perks, perks_after)
	if not actor.action_resources.try_spend_main(1): return CommandStepResult.faulted(&"cover/checkpoint")
	actor.combat_perks.cover_v09 = after
	var result := CommandStepResult.applied([{"kind": &"cover_v09_changed", "actor_unit_id": actor.id, "target_unit_id": target.id, "serial": serial, "before": before, "after": after.duplicate(true), "operation": &"activate", "main_before": main_before, "main_after": main_before - 1}], [], [], null, true)
	result.combat_perk_changes[actor.id] = CombatPerkGuard.record(actor, actor.combat_perks)
	if not guard.check(context): result.status = &"FAULTED"; result.reason = &"cover/checkpoint"
	return result

static func eligible(context: ActionContext, tank: UnitState, target: UnitState) -> bool:
	if not active(tank) or not tank.is_alive() or target == null or target.rules_version != 9 or tank.combat_perks.cover_v09.target_id != target.id: return false
	if ClassV09Effects.blinded(tank.class_effects_v09): return false
	if ControlRules.action_reason(tank) != &"" or context.get_state().is_summon_pending(tank.id): return false
	if not is_finite(tank.move_points_left) or tank.move_points_left < 2.0 or tank.move_points_left > ArmorRuntime.MAX_EXACT_HP: return false
	var clock := context.get_state().abilities
	if clock == null or clock.serials[tank.faction] >= int(tank.combat_perks.cover_v09.expires_turn): return false
	return MeleeThreat.cover_eligible(context, tank, target)

static func candidates(context: ActionContext, target: UnitState) -> Array[int]:
	var ids: Array[int] = []
	for unit: UnitState in context.get_state().get_board().get_all_units():
		if eligible(context, unit, target): ids.append(unit.id)
	ids.sort()
	return ids

static func spend(context: ActionContext, target: UnitState, covers: Array, guard: SpatialRules.Guard, outer_check: Callable) -> Dictionary:
	var result := CommandStepResult.applied()
	var out := {"result": result, "guard": guard}
	for cover: Dictionary in covers:
		var tank := context.get_state().get_board().get_unit_by_id(cover.unit_id)
		if guard == null or not guard.check(context) or not outer_check.call() or not guard.values.participants.has(cover.unit_id) or not eligible(context, tank, target):
			result.status = &"FAULTED"; result.reason = &"cover/checkpoint"
			return out
		var before := tank.move_points_left
		guard = guard.debit(tank.id, 0, 2.0)
		out.guard = guard
		tank.spend_move_points(2.0)
		result.state_changed = true
		result.events.append({"kind": &"cover_v09_used", "actor_unit_id": tank.id, "target_unit_id": target.id, "move_before": before, "move_after": before - 2.0, "absorbed": cover.absorbed})
		if not guard.check(context) or not outer_check.call():
			result.status = &"FAULTED"; result.reason = &"cover/checkpoint"
			return out
	return out

static func expire(context: ActionContext, unit: UnitState, serial: int) -> CommandStepResult:
	var before := unit.combat_perks.cover_v09.duplicate(true)
	var planned := BalanceV09Cover.expire(before, serial)
	if planned.reason != &"": return CommandStepResult.faulted(planned.reason)
	if planned.after == before: return CommandStepResult.applied()
	var guard := SpatialRules.capture_guard(context, [unit], [unit.cell], {}, not unit.is_alive())
	if guard == null: return CommandStepResult.faulted(&"cover/checkpoint")
	var perks_after := unit.combat_perks.to_dict()
	perks_after.cover_v09 = planned.after.duplicate(true)
	guard = guard.perks_phase(unit.id, unit.combat_perks, perks_after)
	unit.combat_perks.cover_v09 = planned.after.duplicate(true)
	var result := CommandStepResult.applied([{"kind": &"cover_v09_changed", "actor_unit_id": unit.id, "target_unit_id": before.target_id, "serial": serial, "before": before, "after": planned.after.duplicate(true), "operation": &"expire", "main_before": 0, "main_after": 0}], [], [], null, true)
	result.combat_perk_changes[unit.id] = CombatPerkGuard.record(unit, unit.combat_perks)
	if not guard.check(context): result.status = &"FAULTED"; result.reason = &"cover/checkpoint"
	return result

static func valid_event(event: Dictionary) -> bool:
	if event.get("kind") == &"cover_v09_used":
		if not ItemSimulationSnapshot._shape(event, {"kind": TYPE_STRING_NAME, "actor_unit_id": TYPE_INT, "target_unit_id": TYPE_INT, "move_before": TYPE_FLOAT, "move_after": TYPE_FLOAT, "absorbed": TYPE_INT}): return false
		return _ids(event) and is_finite(event.move_before) and event.move_before >= 2.0 and event.move_before <= ArmorRuntime.MAX_EXACT_HP and event.move_after == event.move_before - 2.0 and event.absorbed > 0 and event.absorbed <= 3
	if not ItemSimulationSnapshot._shape(event, {"kind": TYPE_STRING_NAME, "actor_unit_id": TYPE_INT, "target_unit_id": TYPE_INT, "serial": TYPE_INT, "before": TYPE_DICTIONARY, "after": TYPE_DICTIONARY, "operation": TYPE_STRING_NAME, "main_before": TYPE_INT, "main_after": TYPE_INT}): return false
	if event.kind != &"cover_v09_changed" or not _ids(event) or not BalanceV09Cover.valid(event.before) or not BalanceV09Cover.valid(event.after) or event.before == event.after: return false
	var planned: Dictionary
	if event.operation == &"activate":
		if event.main_before < 1 or event.main_before > 4096 or event.main_after != event.main_before - 1: return false
		planned = BalanceV09Cover.activate(event.before, event.target_unit_id, event.serial)
	elif event.operation == &"expire":
		if event.main_before != 0 or event.main_after != 0 or event.target_unit_id != event.before.target_id: return false
		planned = BalanceV09Cover.expire(event.before, event.serial)
	else: return false
	return planned.reason == &"" and planned.after == event.after

static func _ids(event: Dictionary) -> bool:
	return event.actor_unit_id > 0 and event.actor_unit_id < ActionContext.MAX_ID and event.target_unit_id > 0 and event.target_unit_id < ActionContext.MAX_ID and event.actor_unit_id != event.target_unit_id
