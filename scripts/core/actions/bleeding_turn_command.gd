extends Command
class_name BleedingTurnCommand

var _faction: Faction.Type
var _revision: int

func _init(faction: Faction.Type = Faction.Type.PLAYER, revision: int = 0) -> void:
	_faction = faction; _revision = revision

func get_kind() -> StringName: return &"bleeding_turn"
func copy_for_queue() -> Command: return BleedingTurnCommand.new(_faction, _revision)

func validate(context: ActionContext) -> StringName:
	if context == null or context.get_state() == null or context.get_revision() != _revision: return &"bleeding/stale_turn"
	if _faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY]: return &"bleeding/invalid_team"
	for unit: UnitState in context.get_state().get_board().get_all_units():
		if not unit.class_effects_v09.is_empty():
			if not ClassV09EffectRules.valid_runtime(context.get_state(), unit) or not BalanceV09ProtectionExpiryCommand.clock_valid(context.get_state(), _faction): return &"class/invalid_expiry"
		if unit.bleeding != null and (unit.armor == null or not BleedingState.valid(unit.bleeding.to_dict())): return &"bleeding/invalid_state"
		if unit.faction == _faction and unit.rules_version == 9 and unit.armor != null and not unit.armor.protection_v09.is_empty():
			if not BalanceV09ProtectionExpiryCommand.clock_valid(context.get_state(), _faction): return &"balance/invalid_protection_clock"
		if unit.faction == _faction and BalanceV09CoverRules.owns(unit):
			if not BalanceV09ProtectionExpiryCommand.clock_valid(context.get_state(), _faction): return &"cover/invalid_clock"
	return &""

func execute(context: ActionContext) -> CommandStepResult:
	var reason := validate(context)
	if reason != &"": return CommandStepResult.faulted(reason)
	var units := context.get_state().get_board().get_all_units()
	units.sort_custom(func(a: UnitState, b: UnitState) -> bool: return a.id < b.id)
	var children: Array[Command] = []
	# Все истекающие защиты команды сняты до ловушек, клеток и тиков.
	for unit: UnitState in units:
		if not unit.class_effects_v09.is_empty():
			children.append(ClassV09EffectExpiryCommand.new(unit, _faction, context.get_state().abilities.serials[_faction] + 1))
		if unit.faction == _faction and BalanceV09CoverRules.owns(unit):
			children.append(BalanceV09CoverExpiryCommand.new(unit, context.get_state().abilities.serials[_faction] + 1))
		if unit.faction == _faction and unit.rules_version == 9 and unit.armor != null and not unit.armor.protection_v09.is_empty():
			children.append(BalanceV09ProtectionExpiryCommand.new(unit, context.get_state().abilities.serials[_faction] + 1))
	if context.get_state().environment != null and not context.get_state().environment.hazards.is_empty(): children.append(HazardTurnCommand.new(_faction))
	for unit: UnitState in units:
		if unit.faction == _faction and unit.is_alive() and unit.elemental != null:
			children.append(StatusTurnUnitCommand.new(unit))
		elif unit.faction == _faction and unit.is_alive() and unit.bleeding != null and unit.bleeding.ticks_left > 0:
			children.append(BleedingTickCommand.new(unit))
	if context.get_state().artifacts != null:
		children.append(ArtifactFormationCommand.new(_faction))
	return CommandStepResult.applied([], children)
