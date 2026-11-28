extends Command
class_name BalanceV09ProtectionExpiryCommand

var _unit: UnitState
var _serial: int
var _seal: Array

func _init(unit: UnitState = null, serial: int = 0) -> void:
	_unit = unit; _serial = serial; _seal = [unit, serial]
func get_kind() -> StringName: return &"protection_v09_expiry"
func copy_for_queue() -> Command:
	var copy := BalanceV09ProtectionExpiryCommand.new(_unit, _serial)
	copy._seal = _seal.duplicate()
	return copy

func validate(context: ActionContext) -> StringName:
	if context == null or context.get_state() == null or _unit == null or [_unit, _serial] != _seal: return &"balance/invalid_protection_expiry"
	var state := context.get_state()
	if state.get_board().get_unit_by_id(_unit.id) != _unit or _unit.rules_version != 9 or _unit.armor == null or not BalanceV09Protection.valid(_unit.armor.protection_v09): return &"balance/invalid_protection_expiry"
	if not clock_valid(state, _unit.faction) or _serial != state.abilities.serials[_unit.faction] + 1: return &"balance/invalid_protection_clock"
	return &""

static func clock_valid(state: ItemSimulationState, faction: int) -> bool:
	if faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY] or state.abilities == null or not BattleAbilityState.valid(state.abilities.to_dict()): return false
	var clock := state.abilities
	return clock.stage == "ended" and clock.team != faction and clock.serials[faction] < ArmorRuntime.MAX_EXACT_HP

func execute(context: ActionContext) -> CommandStepResult:
	var reason := validate(context)
	if reason != &"": return CommandStepResult.faulted(reason)
	var guard := SpatialRules.capture_guard(context, [_unit], [_unit.cell], {}, not _unit.is_alive())
	if guard == null: return CommandStepResult.faulted(&"balance/protection_checkpoint")
	var written := BalanceV09ProtectionWriter.write(_unit, &"expire", {"serial": _serial}, guard, context, 0, func() -> bool: return [_unit, _serial] == _seal)
	return written.result
