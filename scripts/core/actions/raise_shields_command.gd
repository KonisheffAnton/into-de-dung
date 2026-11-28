extends Command
class_name RaiseShieldsCommand

var _actor_id: int
var _revision: int

func _init(actor_id: int = 0, revision: int = 0) -> void:
	_actor_id = actor_id
	_revision = revision

func get_kind() -> StringName: return &"raise_shields"
func copy_for_queue() -> Command: return RaiseShieldsCommand.new(_actor_id, _revision)

static func definition() -> AbilityDefinition:
	var value := AbilityDefinition.new()
	value.ability_id = &"unit.raise_shields"
	value.cooldown_turns = 1
	return value

func validate(context: ActionContext) -> StringName:
	if context == null or context.get_state() == null or context.get_state().get_board() == null: return &"raise_shields/invalid_runtime"
	if _revision != context.get_revision() or _revision < 0 or _revision > ActionContext.MAX_ID - 2: return &"raise_shields/stale_revision"
	var state := context.get_state()
	var actor := state.get_board().get_unit_by_id(_actor_id)
	if actor == null or not actor.is_alive(): return &"raise_shields/no_actor"
	if actor.to_snapshot_dict().is_empty() or state.get_board().occupant_at(actor.cell) != actor: return &"raise_shields/invalid_runtime"
	if actor.rules_version == 9:
		if actor.armor == null or actor.archetype_id != &"shieldbearer": return &"raise_shields/not_owned"
		if not actor.armor.shield.is_empty() or not actor.armor.raised_shield.is_empty(): return &"balance/legacy_protection"
	elif actor.armor == null or not RaisedShield.valid(actor.armor.raised_shield): return &"raise_shields/not_owned"
	if not actor.armor.in_battle or state.abilities == null or not BattleAbilityState.valid(state.abilities.to_dict()): return &"raise_shields/invalid_runtime"
	var clock := state.abilities
	if clock.stage != "active" or clock.team != actor.faction or BattleAbilityState.battle_over(state): return &"raise_shields/wrong_turn"
	var registered := clock.definition(&"unit.raise_shields")
	if registered == null or registered.to_dict() != definition().to_dict(): return &"raise_shields/not_registered"
	var owner := state.get_owner(actor.id)
	if owner == null or owner.is_closed() or owner.get_owner() != actor: return &"raise_shields/invalid_runtime"
	var rules := context.get_move_rules()
	if state.is_summon_pending(actor.id) or rules == null or rules.validate() != &"" or not rules.allows(actor.id): return &"raise_shields/not_admitted"
	var reason := ControlRules.action_reason(actor)
	if reason != &"": return reason
	var raised: Dictionary = _v09_state(actor).raised if actor.rules_version == 9 else actor.armor.raised_shield
	if raised.active: return &"raise_shields/already_active"
	if clock.serials[actor.faction] < int(raised.ready_turn): return &"raise_shields/cooldown"
	if actor.action_resources == null or actor.action_resources.validate(actor.id) != &"": return &"raise_shields/invalid_runtime"
	if actor.action_resources.get_main_left() < 1: return &"raise_shields/insufficient_main"
	if actor.rules_version == 9:
		if BalanceV09Protection.activate(_v09_state(actor), clock.serials[actor.faction]).reason != &"": return &"raise_shields/clock_exhausted"
	elif RaisedShield.activated(actor.armor.raised_shield, clock.serials[actor.faction]).is_empty(): return &"raise_shields/clock_exhausted"
	return &""

func execute(context: ActionContext) -> CommandStepResult:
	var reason := validate(context)
	if reason != &"": return CommandStepResult.faulted(reason)
	var actor := context.get_state().get_board().get_unit_by_id(_actor_id)
	if actor.rules_version == 9: return _execute_v09(actor, context)
	var before := actor.armor.raised_shield.duplicate(true)
	var after := RaisedShield.activated(before, context.get_state().abilities.serials[actor.faction])
	var main_before := actor.action_resources.get_main_left()
	# Оба результата проверены до оплаты; между записями нет игровых callbacks.
	if not actor.action_resources.try_spend_main(1): return CommandStepResult.faulted(&"raise_shields/invalid_runtime")
	actor.armor.raised_shield = after
	return CommandStepResult.applied([{"kind": &"raised_shields", "actor_unit_id": actor.id, "target_unit_id": actor.id, "main_before": main_before, "main_after": main_before - 1, "before": before, "after": after}], [], [], null, true)

static func _v09_state(actor: UnitState) -> Dictionary:
	return BalanceV09Protection.make() if actor.armor.protection_v09.is_empty() else actor.armor.protection_v09.duplicate(true)

func _execute_v09(actor: UnitState, context: ActionContext) -> CommandStepResult:
	var guard := SpatialRules.capture_guard(context, [actor], [actor.cell], {})
	if guard == null: return CommandStepResult.faulted(&"raise_shields/invalid_runtime")
	var main_before := actor.action_resources.get_main_left()
	var serial: int = context.get_state().abilities.serials[actor.faction]
	var seal: Array = [_actor_id, _revision]
	guard = guard.debit(actor.id, 1, 0.0)
	if not actor.action_resources.try_spend_main(1): return CommandStepResult.faulted(&"raise_shields/invalid_runtime")
	var result := CommandStepResult.applied([{"kind": &"raise_shields_v09", "actor_unit_id": actor.id, "target_unit_id": actor.id, "main_before": main_before, "main_after": main_before - 1, "serial": serial}], [], [], null, true)
	var written := BalanceV09ProtectionWriter.write(actor, &"raise_activate", {"serial": serial}, guard, context, actor.id, func() -> bool: return [_actor_id, _revision] == seal)
	result.events.append_array(written.result.events)
	result.status = written.result.status; result.reason = written.result.reason
	return result
