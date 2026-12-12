extends Node2D

## Только подтверждение ввода. Цель может оказаться недопустимой при проверке команды.
var cell := Vector2i(-1, -1)
var _half_size := Vector2.ZERO
var _elapsed := 0.0
var _occupied := false

func _init() -> void:
	name = "PendingTarget"
	finish()

func begin(target: Vector2i, center: Vector2, tile_size: Vector2, occupied: bool) -> void:
	_occupied = occupied
	cell = target
	_elapsed = 0.0
	place(center, tile_size)
	show()
	set_process(true)

func place(center: Vector2, tile_size: Vector2) -> void:
	position = center
	_half_size = tile_size * 0.5
	queue_redraw()

func finish() -> void:
	set_process(false)
	hide()
	cell = Vector2i(-1, -1)

func _process(delta: float) -> void:
	_elapsed += delta
	queue_redraw()

func _draw() -> void:
	# Уголки сходятся к выбранной клетке. Нет попадания, расхода ресурса или смены позы.
	var settle := 1.0 - clampf(_elapsed / 0.15, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * cos(_elapsed * TAU / 0.85)
	var extent := _half_size * (0.82 + 0.14 * settle * settle + 0.035 * pulse)
	var points: Array[Vector2] = [Vector2(0, -extent.y), Vector2(extent.x, 0), Vector2(0, extent.y), Vector2(-extent.x, 0)]
	for index: int in 4:
		# Верх и низ ромба пересекают лицо и полосы стоящей на нём фигуры.
		if _occupied and index % 2 == 0: continue
		var tip: Vector2 = points[index]
		var bracket := PackedVector2Array([tip.lerp(points[(index + 3) % 4], 0.26), tip,
			tip.lerp(points[(index + 1) % 4], 0.26)])
		draw_polyline(bracket, Color("291e14", 0.88), 4.5, true)
		draw_polyline(bracket, Color("ffe29a", 0.68 + pulse * 0.32), 2.0, true)
