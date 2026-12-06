class_name BattlePresentationProjectile
extends Node2D

var _stone_mode: bool = false
@onready var _arrow: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D

func configure_stone(enabled: bool) -> void:
	_stone_mode = enabled
	if is_node_ready() and _arrow != null: _arrow.visible = not enabled
	queue_redraw()

func _ready() -> void:
	if _arrow != null: _arrow.visible = not _stone_mode

func _draw() -> void:
	if not _stone_mode: return
	# У базовой формы метательный камень читается без чужого арта или влияния на попадание.
	var outline := PackedVector2Array([
		Vector2(-6, -2), Vector2(-4, -5), Vector2(2, -5), Vector2(6, -2),
		Vector2(5, 2), Vector2(2, 5), Vector2(-3, 4), Vector2(-6, 1),
	])
	draw_colored_polygon(outline, Color("302a27"))
	var face := PackedVector2Array([
		Vector2(-4, -2), Vector2(-3, -4), Vector2(1, -4), Vector2(4, -2),
		Vector2(3, 1), Vector2(1, 3), Vector2(-2, 3), Vector2(-4, 1),
	])
	draw_colored_polygon(face, Color("aaa091"))
	draw_line(Vector2(-2, -2), Vector2(1, -3), Color("d5c9b0"), 1.0, false)


func sample(
	from: Vector2,
	to: Vector2,
	progress: float,
	art_scale: float,
	arc_height: float = 0.0
) -> void:
	var t: float = clampf(progress, 0.0, 1.0)
	var height: float = maxf(arc_height, 0.0)
	position = from.lerp(to, t) + Vector2(0.0, -4.0 * height * t * (1.0 - t))
	var tangent: Vector2 = (to - from) + Vector2(0.0, -4.0 * height * (1.0 - 2.0 * t))
	# Поворот по касательной сохраняет ориентацию снаряда вдоль дуги на подъёме и спуске.
	rotation = 0.0 if tangent.is_zero_approx() else tangent.angle()
	scale = Vector2.ONE * art_scale
