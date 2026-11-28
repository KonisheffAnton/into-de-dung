extends Command
class_name ClassV09SupportCommand

var _actor_id: int
var _target_id: int
var _ability_id: StringName
var _revision: int

func _init(actor: int = 0, target: int = 0, ability: StringName = &"", revision: int = 0) -> void:
	_actor_id = actor; _target_id = target; _ability_id = ability; _revision = revision

func get_kind() -> StringName: return &"class_v09_support"
func get_ability_id() -> StringName: return _ability_id
func copy_for_queue() -> Command: return ClassV09SupportCommand.new(_actor_id, _target_id, _ability_id, _revision)
func _values() -> Array: return [_actor_id, _target_id, _ability_id, _revision]
func validate(context: ActionContext) -> StringName: return _prepare(context).get("reason", &"")

func _prepare(context: ActionContext) -> Dictionary:
	if context == null or context.get_state() == null or context.get_state().get_board() == null: return {"reason": &"class/invalid_runtime"}
	if _revision < 0 or _revision > ActionContext.MAX_ID - 2 or _revision != context.get_revision(): return {"reason": &"class/stale_revision"}
	if not ClassV09Kit.is_support(_ability_id): return {"reason": &"class/unknown_ability"}
	var state := context.get_state()
	var board := state.get_board()
	var actor := board.get_unit_by_id(_actor_id)
	var target := board.get_unit_by_id(_target_id)
	if actor == null or target == null or not actor.is_alive() or not target.is_alive(): return {"reason": &"class/dead_target"}
	var reason := ClassV09Kit.support_admission(context, actor, _ability_id)
	if reason != &"": return {"reason": reason}
	var root_shot := _ability_id == &"unit.root_shot"
	if target.rules_version != 9 or (target.armor == null and not root_shot): return {"reason": &"class/invalid_target"}
	if state.is_summon_pending(actor.id): return {"reason": &"summon/pending"}
	reason = ControlRules.action_reason(actor)
	if reason != &"": return {"reason": reason}
	var rules := context.get_move_rules()
	if rules == null or rules.validate() != &"" or not rules.allows(actor.id): return {"reason": &"class/not_admitted"}
	if actor.action_resources == null or actor.action_resources.get_main_left() < 1: return {"reason": &"class/insufficient_main"}
	if _ability_id == &"unit.armor_restore" and not actor.is_friendly_to(target): return {"reason": &"class/friendly_required"}
	var reach := 3.0
	if root_shot:
		if not actor.is_hostile_to(target): return {"reason": &"class/enemy_required"}
		if actor.stats == null: return {"reason": &"class/invalid_runtime"}
		var stats := StatsBag.from_snapshot_dict(actor.stats.to_snapshot_dict())
		if stats == null or not stats.has_stat(StatTypes.StatType.ATTACK_RANGE): return {"reason": &"class/invalid_runtime"}
		reach = stats.get_value(StatTypes.StatType.ATTACK_RANGE)
	if actor != target:
		reason = AttackReachCheck.inspect_spatial_cells(board, actor.cell, actor.faction, target.cell, reach)
		if reason != &"": return {"reason": reason}
	var participants: Array[UnitState] = [actor]
	if actor != target: participants.append(target)
	var stat_types: Dictionary = {}
	# Дальность выстрела зависит от stat; callback не должен подменить вход admission.
	if root_shot: stat_types[actor.id] = [StatTypes.StatType.ATTACK_RANGE]
	var guard := SpatialRules.capture_guard(context, participants, [actor.cell, target.cell], stat_types)
	if guard == null: return {"reason": &"class/invalid_runtime"}
	var source := DamageSource.new(&"attack", 0, actor.cell, actor.id, actor.id)
	var view: Dictionary = guard.values.participants[target.id].get("armor", {})
	var plan: Dictionary
	var effect: StringName = &"wet" if _ability_id == &"unit.wet" else &"freeze"
	if _ability_id == &"unit.armor_restore":
		plan = BalanceV09ArmorRuntime.repair(view, WarriorKit.recovery_amount(target, 5.0), "attack")
	elif root_shot:
		if ControlRules.immune_to(target, &"entangle"): return {"reason": &"control/entangle_immune"}
		plan = BalanceV09Control.transition(target, "root")
		if plan.reason != &"": return plan
		var before := target.control.to_dict() if target.control != null else ControlState.new().to_dict()
		plan["after"] = BalanceV09Control.control_after(before, plan)
		effect = &"entangle"
	else:
		if not ElementalRules.valid_unit(target): return {"reason": &"status/invalid_state"}
		var freeze_allowed := ElementalRules.freeze_gate(view, true)
		if effect == &"freeze" and not freeze_allowed: return {"reason": &"status/armor_gate"}
		# Wet/freeze хранятся в ElementalState и не требуют optional ControlState.
		plan = ElementalRules.transition_for(target, effect, 1 if effect == &"freeze" else 3, source.to_dict(), freeze_allowed)
	if plan.get("reason", &"class/invalid_plan") != &"": return plan
	var perks_after := actor.combat_perks.to_dict()
	perks_after.class_v09 = ClassV09State.paid(perks_after.class_v09, _ability_id, state.abilities.serials[actor.faction])
	if perks_after.class_v09.is_empty(): return {"reason": &"class/cooldown"}
	return {"reason": &"", "actor": actor, "target": target, "guard": guard, "source": source, "plan": plan, "effect": effect, "perks_after": perks_after}

func execute(context: ActionContext) -> CommandStepResult:
	var prepared := _prepare(context)
	if prepared.reason != &"": return CommandStepResult.faulted(prepared.reason)
	var seal := _values()
	var actor: UnitState = prepared.actor
	var target: UnitState = prepared.target
	var guard: SpatialRules.Guard = prepared.guard
	var before := actor.action_resources.get_main_left()
	guard = guard.debit(actor.id, 1, 0.0).perks_phase(actor.id, actor.combat_perks, prepared.perks_after).stance(actor.id, false)
	if not actor.action_resources.try_spend_main(1): return CommandStepResult.faulted(&"class/invalid_runtime")
	actor.combat_perks.class_v09 = prepared.perks_after.class_v09.duplicate(true)
	actor.guard_stance = false
	actor.has_attacked = true
	var serial: int = context.get_state().abilities.serials[actor.faction]
	var event := {"kind": &"class_ability_used", "actor_unit_id": actor.id, "target_unit_id": target.id, "ability_id": _ability_id, "main_before": before, "main_after": before - 1, "serial": serial, "ready_turn": int(actor.combat_perks.class_v09.ready_turns.get(String(_ability_id), 0))}
	var result := CommandStepResult.applied([event], [], [], null, true)
	result.combat_perk_changes[actor.id] = CombatPerkGuard.record(actor, actor.combat_perks)
	if _values() != seal or not guard.check(context):
		result.status = CommandStepResult.FAULTED; result.reason = &"class/checkpoint"
		return result
	var applied: CommandStepResult
	if _ability_id == &"unit.armor_restore":
		applied = ArmorRepairExecutor.apply(context, target, prepared.plan, guard, prepared.source, func() -> bool: return _values() == seal)
	elif _ability_id == &"unit.root_shot":
		var reason: StringName = &"refreshed" if target.control != null and target.control.entangled_turns > 0 else &"entangled"
		var seal_check := func() -> bool: return _values() == seal
		applied = BalanceV09Control.write(target, prepared.plan.after, reason, guard, context, seal_check, true).result
	else:
		applied = ElementalRules.write(target, prepared.plan.after, guard, context, prepared.effect, actor.id, func() -> bool: return _values() == seal).result
	result.events.append_array(applied.events)
	result.status = applied.status; result.reason = applied.reason
	if _values() != seal:
		result.status = CommandStepResult.FAULTED; result.reason = &"class/checkpoint"
	return result
