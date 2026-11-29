class_name BattleCannibalismBlood
extends Node2D

const DROPLETS: Array[Vector2] = [
	Vector2(-26, -10), Vector2(-20, -21), Vector2(-12, -28), Vector2(3, -26),
	Vector2(18, -20), Vector2(27, -10), Vector2(-29, 1), Vector2(25, 3),
	Vector2(-17, 7), Vector2(13, 9), Vector2(-7, -16), Vector2(8, -12),
	Vector2(-32, -15), Vector2(32, -3), Vector2(-5, -32), Vector2(18, 13),
]
const COLORS: Array[Color] = [Color("741019"), Color("a21c25"), Color("bf3037"), Color("86131b")]

var _progress: float = 0.0

func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func sample(progress: float) -> void:
	_progress = clampf(progress, 0.0, 1.0)
	queue_redraw()

func _draw() -> void:
	# Фиксированные пиксельные капли дают кровавый контакт без случайности и RNG.
	var fade := 1.0 - smoothstep(0.45, 1.0, _progress)
	for index in DROPLETS.size():
		var start: Vector2 = DROPLETS[index]
		var drift := Vector2(start.x * 0.4, -float(6 + index % 5))
		var point := start + drift * _progress + Vector2(0, 18.0 * _progress * _progress)
		var color: Color = COLORS[index % COLORS.size()]
		color.a = fade
		draw_rect(Rect2(point.round(), Vector2(4, 3) if index % 4 == 0 else Vector2(3, 3)), color, true)
