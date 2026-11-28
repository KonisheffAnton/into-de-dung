extends Command
class_name ClassV09HitEffectCommand

var _actor: UnitState
var _target: UnitState
var _attack: StringName
var _eligible: bool
var _source: DamageSource
var _hit_id: String
var _seal: Array

func _init(actor: UnitState = null, target: UnitState = null, attack: StringName = &"", eligible: bool = false, source: DamageSource = null, hit_id: String = "") -> void:
	_actor = actor; _target = target; _attack = attack; _eligible = eligible
	_source = source.copy() if source != null else null; _hit_id = hit_id
	_seal = _values().duplicate(true)

func _values() -> Array:
	return [_actor, _target, _attack, _eligible, _source.to_dict() if _source != null else {}, _hit_id]

func get_kind() -> StringName: return &"class_v09_hit_effect"

func copy_for_queue() -> Command:
	var result := ClassV09HitEffectCommand.new(_actor, _target, _attack, _eligible, _source, _hit_id)
	result._seal = _seal.duplicate(true)
	return result

func validate(context: ActionContext) -> StringName:
	if context == null or context.get_state() == null or _values() != _seal or _actor == null or _target == null or _source == null: return &"class/invalid_hit_effect"
	var board := context.get_state().get_board()
	if board == null or board.get_unit_by_id(_actor.id) != _actor or board.get_unit_by_id(_target.id) != _target or not ClassV09Kit.has_hit_effect(_attack): return &"class/invalid_hit_effect"
	if _actor.rules_version != 9 or _target.rules_version != 9 or _actor.archetype_id != ClassV09Catalog.class_of(ClassV09Kit.ability_id(_attack)) or _actor.combat_perks == null or not ClassV09State.valid_for(_actor.archetype_id, _actor.combat_perks.class_v09) or not ClassV09State.owns(_actor.combat_perks.class_v09, ClassV09Kit.ability_id(_attack)): return &"class/invalid_hit_effect"
	if _source.validate(context) != &"" or _source.kind != &"attack" or _source.instigator_unit_id != _actor.id or _source.credit_unit_id != _actor.id or _source.source_instance_id != 0 or _hit_id.is_empty(): return &"class/invalid_hit_effect"
	var rules := context.get_attack_rules()
	if rules == null or not ClassV09Kit.valid_definition(rules.get_definition(_attack)): return &"class/invalid_hit_effect"
	return &""

func execute(context: ActionContext) -> CommandStepResult:
	var reason := validate(context)
	if reason != &"": return CommandStepResult.faulted(reason)
	if not _eligible: return CommandStepResult.skipped(&"class/hp_gate")
	if not _target.is_alive(): return CommandStepResult.skipped(&"class/dead_target")
	if not ElementalRules.valid_unit(_target): return CommandStepResult.faulted(&"class/invalid_target")
	# Условие запомнено по прямому hit: последующее столкновение не даёт
	# права на эффект. Два стака яда — две FIFO-записи силы1, не одна силы2.
	var effect: StringName = &"poison" if _attack == ClassV09Kit.POISON_BLADE else &"burning"
	var transition := ElementalRules.transition_for(_target, effect, 1, _source.to_dict(), true, 10.0, 1, 2 if effect == &"poison" else 1)
	if transition.reason != &"": return CommandStepResult.faulted(transition.reason)
	var guard := SpatialRules.capture_guard(context, [_actor, _target], [_actor.cell, _target.cell], {})
	if guard == null: return CommandStepResult.faulted(&"class/invalid_target")
	var written := ElementalRules.write(_target, transition.after, guard, context, effect, _actor.id, func() -> bool: return validate(context) == &"")
	return written.result
