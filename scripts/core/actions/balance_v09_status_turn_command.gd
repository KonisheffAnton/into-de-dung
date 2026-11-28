extends Command
class_name BalanceV09StatusTurnCommand

var _unit: UnitState
var _phase: int
var _order: Array[String] = []
var _index: int
var _acid_cell: bool
var _seal: Array

func _init(unit: UnitState = null, phase: int = 0, order: Array[String] = [], index: int = 0, acid_cell: bool = false) -> void:
	_unit = unit; _phase = phase; _order.assign(order); _index = index; _acid_cell = acid_cell
	_seal = _values()

func _values() -> Array: return [_unit, _phase, _order.duplicate(), _index, _acid_cell]
func get_kind() -> StringName: return &"status_turn_v09"
func copy_for_queue() -> Command:
	var result := BalanceV09StatusTurnCommand.new(_unit, _phase, _order, _index, _acid_cell)
	result._seal = _seal.duplicate(true)
	return result

func validate(context: ActionContext) -> StringName:
	if context == null or context.get_state() == null or _values() != _seal or _unit == null or _unit.rules_version != 9: return &"status/invalid_turn"
	if context.get_state().get_board().get_unit_by_id(_unit.id) != _unit or not ElementalRules.valid_unit(_unit): return &"status/invalid_turn"
	if not BalanceV09StatusOrder.matches(_unit.status_order, _unit.elemental.to_dict(), _unit.bleeding.to_dict()): return &"status/invalid_order"
	if _phase not in [0, 1, 2] or not BalanceV09StatusOrder.valid(_order): return &"status/invalid_turn"
	if _phase < 2 and (not _order.is_empty() or _index != 0): return &"status/invalid_turn"
	if _phase == 2 and (_index < 0 or _index >= _order.size()): return &"status/invalid_turn"
	return &""

func execute(context: ActionContext) -> CommandStepResult:
	var reason := validate(context)
	if reason != &"": return CommandStepResult.faulted(reason)
	if not _unit.is_alive(): return CommandStepResult.skipped(&"status/dead_target")
	var children: Array[Command] = []
	if _phase == 0:
		var environment := context.get_state().environment
		var acid_cell := false
		if environment != null:
			if environment.fire_at(_unit.cell).get("effect", "") == "burning": children.append(EnvironmentCommand.for_entry(_unit.id, _unit.cell, context))
			acid_cell = _unit.cell in environment.hazards.get("acid", [])
			# Стояние уже наносит один тик коррозии и добавляет срок по контракту лужи.
			# Повторный кислотный тик в очереди состояний удвоил бы этот урон.
			if acid_cell: children.append(AcidCommand.new(_unit, true, true))
		return CommandStepResult.applied([], children, [], BalanceV09StatusTurnCommand.new(_unit, 1, [], 0, acid_cell))
	if _phase == 1:
		var order: Array[String] = _unit.status_order.duplicate()
		if _acid_cell: order.erase("acid")
		if not order.is_empty(): children.append(BalanceV09StatusTurnCommand.new(_unit, 2, order))
		return CommandStepResult.applied([], children)
	var kind := _order[_index]
	# Список фиксируется после клетки. Удалённое состояние пропускается, новые
	# наложения не вызывают повторного тика уже обработанного состояния.
	if _unit.status_order.has(kind):
		match kind:
			"burning": children.append(ElementalTickCommand.new(_unit))
			"bleeding": children.append(BleedingTickCommand.new(_unit))
			"acid": children.append(AcidCommand.new(_unit, true))
			"poison": children.append(ElementalTickCommand.new(_unit, false, true))
	var continuation: Command = null
	if _index + 1 < _order.size(): continuation = BalanceV09StatusTurnCommand.new(_unit, 2, _order, _index + 1)
	return CommandStepResult.applied([], children, [], continuation)
