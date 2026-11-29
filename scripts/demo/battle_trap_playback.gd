extends RefCounted
class_name BattleTrapPlayback

## Хранит только отделённую позу ловушки и её часы, чтобы показ не удерживал очередь.
const HOLD_SECONDS: float = 0.90
const RETRACT_SECONDS: float = 0.10

var _tails: Dictionary[Vector2i, Dictionary] = {}

func start(event: Dictionary, speed: float = 1.0) -> void:
	var cell: Vector2i = event.get("cell", Vector2i(-1, -1))
	if cell.x < 0: return
	# Повторное срабатывание той же клетки полностью заменяет старые часы.
	_tails[cell] = {"trap_kind": String(event.get("trap_kind", "floor")),
		"direction": event.get("direction", Vector2i.ZERO), "hold": HOLD_SECONDS,
		"retract": 0.0, "progress": 1.0, "speed": maxf(0.01, speed)}

func cancel(cell: Vector2i) -> void:
	_tails.erase(cell)

func set_speed(speed: float) -> void:
	for cell: Vector2i in _tails:
		var tail: Dictionary = _tails[cell]
		tail.speed = maxf(0.01, speed)

func clear() -> void:
	_tails.clear()

func restore() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for cell: Vector2i in _tails:
		var tail: Dictionary = _tails[cell]
		result.append({"cell": cell, "progress": float(tail.progress),
			"trap_kind": String(tail.trap_kind), "direction": tail.direction})
	return result

func advance(delta: float) -> Array[Dictionary]:
	var updates: Array[Dictionary] = []
	var elapsed := maxf(0.0, delta)
	for cell: Vector2i in _tails.keys():
		var tail: Dictionary = _tails[cell]
		var cell_elapsed := elapsed * float(tail.speed)
		var progress := float(tail.progress)
		if float(tail.hold) > 0.0:
			var held := minf(float(tail.hold), cell_elapsed)
			tail.hold = float(tail.hold) - held
			cell_elapsed -= held
		if float(tail.hold) <= 0.0 and cell_elapsed > 0.0:
			tail.retract = minf(RETRACT_SECONDS, float(tail.retract) + cell_elapsed)
			progress = 1.0 - float(tail.retract) / RETRACT_SECONDS
			tail.progress = progress
		var done := progress <= 0.0
		updates.append({"cell": cell, "progress": 0.0 if done else progress,
			"trap_kind": String(tail.trap_kind), "direction": tail.direction, "done": done})
		if done: _tails.erase(cell)
	return updates
