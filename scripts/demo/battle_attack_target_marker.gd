class_name BattleAttackTargetMarker
extends Node2D

const RING_RADIUS := 29.0
const RING_COLOR := Color("e08c7c")
const OUTLINE_COLOR := Color("492f2c")
const SWORD_LIGHT := Color("fff3cf")
const SWORD_INK := Color("403b34")
const BADGE_SIZE := Vector2(14.0, 13.0)

var _projection_ratio: float = 0.5
var _hud_screen_rect: Rect2 = Rect2()
var _badge: Node2D

func _ready() -> void:
	_badge = Node2D.new()
	# Как линия пути: поверх тайлов, но ниже штатного VitalsHud. Наземный обод
	# остаётся ребёнком поверхности, поэтому тело цели естественно закрывает его.
	_badge.z_as_relative = false
	_badge.z_index = RenderLayers.z_index_for(RenderLayers.Layer.UI_PREVIEW)
	add_child(_badge)
	_badge.draw.connect(_draw_badge)

func configure(ratio: float, hud_screen_rect: Rect2) -> void:
	_projection_ratio = clampf(ratio, 0.0, 1.0)
	_hud_screen_rect = hud_screen_rect
	queue_redraw()
	if is_instance_valid(_badge): _badge.queue_redraw()

func badge_screen_rect() -> Rect2:
	var screen_transform := _screen_transform()
	if not _is_drawable_transform(screen_transform): return Rect2()
	var center := _badge_screen_center(screen_transform)
	return Rect2(center - BADGE_SIZE, BADGE_SIZE * 2.0)

func _draw() -> void:
	var screen_transform := _screen_transform()
	if not _is_drawable_transform(screen_transform): return
	var ring := BattleMovementPathStyle.ellipse_polygon(Vector2.ZERO, RING_RADIUS, _projection_ratio)
	var closed_ring := _closed_polygon(ring)
	draw_polyline(closed_ring, OUTLINE_COLOR, 5.0, false)
	draw_polyline(closed_ring, RING_COLOR, 2.5, false)

func _draw_badge() -> void:
	var screen_transform := _screen_transform()
	if not _is_drawable_transform(screen_transform): return
	var badge_screen_center := _badge_screen_center(screen_transform)
	var inverse := screen_transform.affine_inverse()
	var rim := screen_transform * Vector2(RING_RADIUS, 0)
	var neck := badge_screen_center - Vector2(8, 0)
	if neck.x > rim.x:
		_badge.draw_line(inverse * rim, inverse * neck, OUTLINE_COLOR, 3.0 / screen_transform.x.length(), false)
		_badge.draw_line(inverse * rim, inverse * neck, RING_COLOR, 1.0 / screen_transform.x.length(), false)
	# Мечи рисуются в экранных пикселях, чтобы масштаб камеры не делал знак нечитаемым.
	# Их вертикаль остаётся сплющенной по плоскости боя, как и наземное кольцо.
	var first_sword := _sword_screen_polygon(badge_screen_center + Vector2(-1.0, 0.0), -PI / 4.0)
	var second_sword := _sword_screen_polygon(badge_screen_center + Vector2(1.0, 0.0), PI / 4.0)
	_draw_screen_polygon(inverse, first_sword)
	_draw_screen_polygon(inverse, second_sword)

func _screen_transform() -> Transform2D:
	return get_viewport_transform() * get_global_transform()

func _is_drawable_transform(value: Transform2D) -> bool:
	return absf(value.determinant()) > 0.0001 and value.x.length_squared() > 0.0001 and value.y.length_squared() > 0.0001

func _badge_screen_center(screen_transform: Transform2D) -> Vector2:
	var center := screen_transform * Vector2.ZERO
	var scale_x := screen_transform.x.length()
	var scale_y := screen_transform.y.length()
	var candidate := center + Vector2(RING_RADIUS * scale_x, 7.0 * scale_y)
	# Витальные полосы должны оставаться на месте, поэтому знак атаки выносится вправо от их пиксельных границ.
	if not _hud_screen_rect.has_area(): return candidate
	candidate.x = maxf(candidate.x, _hud_screen_rect.end.x + 18.0)
	return candidate

func _sword_screen_polygon(center: Vector2, angle: float) -> PackedVector2Array:
	var profile: Array[Vector2] = [
		Vector2(0, -13), Vector2(2.4, -9), Vector2(2.4, 2), Vector2(5, 2),
		Vector2(5, 4.5), Vector2(1.7, 4.5), Vector2(1.7, 9), Vector2(2.2, 10),
		Vector2(-2.2, 10), Vector2(-1.7, 9), Vector2(-1.7, 4.5), Vector2(-5, 4.5),
		Vector2(-5, 2), Vector2(-2.4, 2), Vector2(-2.4, -9), Vector2(0, -13),
	]
	var points := PackedVector2Array()
	for point: Vector2 in profile:
		var projected := point.rotated(angle) * 1.1
		projected.y *= _projection_ratio
		points.append(center + projected)
	return points

func _draw_screen_polygon(inverse: Transform2D, screen_points: PackedVector2Array) -> void:
	var local_points := PackedVector2Array()
	for point: Vector2 in screen_points:
		local_points.append(inverse * point)
	_badge.draw_colored_polygon(local_points, SWORD_LIGHT)
	_badge.draw_polyline(_closed_polygon(local_points), SWORD_INK, inverse.x.length(), false)

func _closed_polygon(points: PackedVector2Array) -> PackedVector2Array:
	var result := points.duplicate()
	if not result.is_empty(): result.append(result[0])
	return result
