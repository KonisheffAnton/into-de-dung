extends Command
class_name BalanceV09CoverExpiryCommand

var _unit: UnitState
var _serial: int
var _seal: Array

func _init(unit: UnitState = null, serial: int = 0) -> void:
	_unit = unit; _serial = serial; _seal = [unit, serial]
func get_kind() -> StringName: return &"cover_v09_expiry"
func copy_for_queue() -> Command:
	var result := BalanceV09CoverExpiryCommand.new(_unit, _serial)
	result._seal = _seal.duplicate()
	return result
func validate(context: ActionContext) -> StringName:
	if context == null or context.get_state() == null or [_unit, _serial] != _seal or not BalanceV09CoverRules.owns(_unit): return &"cover/invalid_expiry"
	var state := context.get_state()
	if state.get_board().get_unit_by_id(_unit.id) != _unit or not BalanceV09ProtectionExpiryCommand.clock_valid(state, _unit.faction) or _serial != state.abilities.serials[_unit.faction] + 1: return &"cover/invalid_expiry"
	return &""
func execute(context: ActionContext) -> CommandStepResult:
	var reason := validate(context)
	return BalanceV09CoverRules.expire(context, _unit, _serial) if reason == &"" else CommandStepResult.faulted(reason)
