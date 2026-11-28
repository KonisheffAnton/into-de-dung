extends Command
class_name ClassV09EffectExpiryCommand

var _unit: UnitState
var _team: int
var _serial: int
var _seal: Array

func _init(unit: UnitState = null, team: int = 0, serial: int = 0) -> void:
	_unit = unit; _team = team; _serial = serial; _seal = [unit, team, serial]
func get_kind() -> StringName: return &"class_v09_effect_expiry"
func copy_for_queue() -> Command:
	var result := ClassV09EffectExpiryCommand.new(_unit, _team, _serial)
	result._seal = _seal.duplicate()
	return result
func validate(context: ActionContext) -> StringName:
	if context == null or context.get_state() == null or _unit == null or [_unit, _team, _serial] != _seal: return &"class/invalid_expiry"
	var state := context.get_state()
	if state.get_board().get_unit_by_id(_unit.id) != _unit or not ClassV09EffectRules.valid_runtime(state, _unit): return &"class/invalid_expiry"
	if not BalanceV09ProtectionExpiryCommand.clock_valid(state, _team) or _serial != state.abilities.serials[_team] + 1: return &"class/invalid_expiry"
	return &""
func execute(context: ActionContext) -> CommandStepResult:
	var reason := validate(context)
	if reason != &"": return CommandStepResult.faulted(reason)
	var plan := ClassV09Effects.expired(_unit.class_effects_v09, _team, _serial)
	if plan.reason != &"": return CommandStepResult.faulted(plan.reason)
	var guard := SpatialRules.capture_guard(context, [_unit], [_unit.cell], {}, not _unit.is_alive())
	if guard == null: return CommandStepResult.faulted(&"class/effect_checkpoint")
	return ClassV09EffectRules.write(context, _unit, plan.after, guard, 0, &"expired", func() -> bool: return validate(context) == &"").result
