extends Command
class_name ClassV09EffectCommand

var _actor_id: int
var _target_id: int
var _ability_id: StringName
var _revision: int

func _init(actor: int = 0, target: int = 0, ability: StringName = &"", revision: int = 0) -> void:
	_actor_id = actor; _target_id = target; _ability_id = ability; _revision = revision
func get_kind() -> StringName: return &"class_v09_effect"
func get_ability_id() -> StringName: return _ability_id
func copy_for_queue() -> Command: return ClassV09EffectCommand.new(_actor_id, _target_id, _ability_id, _revision)
func _values() -> Array: return [_actor_id, _target_id, _ability_id, _revision]
func validate(context: ActionContext) -> StringName: return _prepare(context).get("reason", &"")

func _prepare(context: ActionContext) -> Dictionary:
	if context == null or context.get_state() == null or context.get_state().get_board() == null: return {"reason": &"class/invalid_runtime"}
	if _revision < 0 or _revision > ActionContext.MAX_ID - 2 or _revision != context.get_revision(): return {"reason": &"class/stale_revision"}
	var state := context.get_state()
	var board := state.get_board()
	var actor := board.get_unit_by_id(_actor_id)
	var target := board.get_unit_by_id(_target_id)
	if actor == null or target == null or not actor.is_alive() or not target.is_alive(): return {"reason": &"class/dead_target"}
	var reason := ClassV09Kit.effect_admission(context, actor, _ability_id)
	if reason != &"": return {"reason": reason}
	if state.is_summon_pending(actor.id): return {"reason": &"summon/pending"}
	reason = ControlRules.action_reason(actor)
	if reason != &"": return {"reason": reason}
	var rules := context.get_move_rules()
	if rules == null or rules.validate() != &"" or not rules.allows(actor.id): return {"reason": &"class/not_admitted"}
	if actor.action_resources == null or actor.action_resources.get_main_left() < 1: return {"reason": &"class/insufficient_main"}
	var targets: Array[UnitState] = []
	var cells: Array[Vector2i] = [actor.cell]
	if _ability_id == &"unit.blind":
		if target.rules_version != 9 or target.faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY] or actor.is_friendly_to(target): return {"reason": &"class/enemy_required"}
		reason = AttackReachCheck.inspect_spatial(board, actor, target, 1.0)
		if reason != &"": return {"reason": reason}
		targets.append(target); cells.append(target.cell)
	else:
		if target != actor: return {"reason": &"class/self_required"}
		for unit: UnitState in board.get_all_units():
			if unit.is_alive() and actor.is_friendly_to(unit) and absi(unit.cell.x - actor.cell.x) + absi(unit.cell.y - actor.cell.y) <= 1:
				if unit.rules_version != 9: return {"reason": &"balance/mixed_rules"}
				targets.append(unit)
		for direction: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if board.is_in_bounds(actor.cell + direction): cells.append(actor.cell + direction)
	targets.sort_custom(func(a: UnitState, b: UnitState) -> bool: return a.id < b.id)
	var participants: Array[UnitState] = targets.duplicate()
	if not participants.has(actor): participants.append(actor)
	var guard := SpatialRules.capture_guard(context, participants, cells, {})
	if guard == null: return {"reason": &"class/invalid_runtime"}
	var plans: Dictionary = {}
	for unit: UnitState in targets:
		var plan := ClassV09Effects.appended(unit.class_effects_v09, "blind" if _ability_id == &"unit.blind" else "fortify", actor.id, actor.faction, state.abilities.serials[actor.faction])
		if plan.reason != &"": return plan
		plans[unit.id] = plan.after
	var perks_after := actor.combat_perks.to_dict()
	perks_after.class_v09 = ClassV09State.paid(perks_after.class_v09, _ability_id, state.abilities.serials[actor.faction])
	if perks_after.class_v09.is_empty(): return {"reason": &"class/cooldown"}
	return {"reason": &"", "actor": actor, "target": target, "targets": targets, "guard": guard, "plans": plans, "perks_after": perks_after}

func execute(context: ActionContext) -> CommandStepResult:
	var prepared := _prepare(context)
	if prepared.reason != &"": return CommandStepResult.faulted(prepared.reason)
	var seal := _values()
	var actor: UnitState = prepared.actor
	var guard: SpatialRules.Guard = prepared.guard
	var before := actor.action_resources.get_main_left()
	guard = guard.debit(actor.id, 1, 0.0).perks_phase(actor.id, actor.combat_perks, prepared.perks_after).stance(actor.id, false)
	if not actor.action_resources.try_spend_main(1): return CommandStepResult.faulted(&"class/invalid_runtime")
	actor.combat_perks.class_v09 = prepared.perks_after.class_v09.duplicate(true)
	actor.guard_stance = false; actor.has_attacked = true
	var serial: int = context.get_state().abilities.serials[actor.faction]
	var event := {"kind": &"class_ability_used", "actor_unit_id": actor.id, "target_unit_id": _target_id, "ability_id": _ability_id, "main_before": before, "main_after": before - 1, "serial": serial, "ready_turn": actor.combat_perks.class_v09.ready_turns[String(_ability_id)]}
	var result := CommandStepResult.applied([event], [], [], null, true)
	result.combat_perk_changes[actor.id] = CombatPerkGuard.record(actor, actor.combat_perks)
	for target: UnitState in prepared.targets:
		var written := ClassV09EffectRules.write(context, target, prepared.plans[target.id], guard, actor.id, &"applied", func() -> bool: return _values() == seal)
		var applied: CommandStepResult = written.result
		guard = written.guard
		result.events.append_array(applied.events)
		if applied.status == CommandStepResult.FAULTED:
			result.status = applied.status; result.reason = applied.reason
			return result
	return result
