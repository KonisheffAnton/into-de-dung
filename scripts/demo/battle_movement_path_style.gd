class_name BattleMovementPathStyle
extends RefCounted

const PATH_COLOR := Color("594936")
const PATH_WIDTH := 2.0
const BEAD_BACKING := Color("463b30")
const BEAD_CENTER := Color("ffcb70")
const BEAD_HIGHLIGHT := Color("fff3cf")
const TIP_BODY := Color("98733f")
const TIP_OUTLINE := Color("403b34")
const TIP_FACE := Color("cca568")
const TIP_BEVEL := Color("e6c786")
const TIP_SCALE := 1.25
const END_CLEARANCE := 21.0
const NEAR_ZERO_SQUARED := 0.001

static func drawable_points(points: PackedVector2Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for point: Vector2 in points:
		if result.is_empty() or result[result.size() - 1].distance_squared_to(point) > NEAR_ZERO_SQUARED:
			result.append(point)
	return result

static func last_nonzero_direction(points: PackedVector2Array) -> Vector2:
	var clean := drawable_points(points)
	if clean.size() < 2: return Vector2.ZERO
	for index: int in range(clean.size() - 1, 0, -1):
		var segment := clean[index] - clean[index - 1]
		if segment.length_squared() > NEAR_ZERO_SQUARED: return segment.normalized()
	return Vector2.ZERO

static func bead_centers(points: PackedVector2Array) -> PackedVector2Array:
	var clean := drawable_points(points)
	var result := PackedVector2Array()
	if clean.size() < 2: return result
	var total_length := _length(clean)
	var distance := 20.0
	# Увеличенный ромб не должен касаться тёмного края последней бусины.
	while distance < total_length - END_CLEARANCE:
		result.append(_rounded_point(_point_at_distance(clean, distance)))
		distance += 22.0
	return result

static func tip_body_polygon(endpoint: Vector2, direction: Vector2) -> PackedVector2Array:
	return _tip_polygon(endpoint, direction, PackedVector2Array([
		Vector2(5, 0), Vector2(-4, -5), Vector2(-11, 0), Vector2(-4, 5),
	]))

static func tip_face_polygon(endpoint: Vector2, direction: Vector2) -> PackedVector2Array:
	return _tip_polygon(endpoint, direction, PackedVector2Array([
		Vector2(4, 0), Vector2(-4, -4), Vector2(-10, 0), Vector2(-4, 0),
	]))

static func tip_bevel(endpoint: Vector2, direction: Vector2) -> PackedVector2Array:
	return _tip_polygon(endpoint, direction, PackedVector2Array([Vector2(-9, 0), Vector2(-4, -3)]))

static func draw_path(target: Node2D, points: PackedVector2Array) -> void:
	var clean := drawable_points(points)
	if clean.size() < 2: return
	# Длина всей ломаной удерживает ритм бусин непрерывным на изгибах.
	target.draw_polyline(clean, PATH_COLOR, PATH_WIDTH, false)
	for center: Vector2 in bead_centers(clean):
		target.draw_circle(center, 6.0, BEAD_BACKING, true, -1.0, false)
		target.draw_circle(center, 3.0, BEAD_CENTER, true, -1.0, false)
		target.draw_circle(_rounded_point(center + Vector2(-1, -1)), 1.0, BEAD_HIGHLIGHT, true, -1.0, false)
	var endpoint := clean[clean.size() - 1]
	var direction := last_nonzero_direction(clean)
	if direction == Vector2.ZERO: return
	var body := tip_body_polygon(endpoint, direction)
	target.draw_colored_polygon(body, TIP_BODY)
	target.draw_polyline(_closed_polygon(body), TIP_OUTLINE, 1.0, false)
	target.draw_colored_polygon(tip_face_polygon(endpoint, direction), TIP_FACE)
	target.draw_polyline(tip_bevel(endpoint, direction), TIP_BEVEL, 1.0, false)

static func _length(points: PackedVector2Array) -> float:
	var total := 0.0
	for index: int in range(1, points.size()): total += points[index - 1].distance_to(points[index])
	return total

static func _point_at_distance(points: PackedVector2Array, distance: float) -> Vector2:
	var remaining := distance
	for index: int in range(1, points.size()):
		var start := points[index - 1]
		var finish := points[index]
		var segment_length := start.distance_to(finish)
		if segment_length <= 0.0: continue
		if remaining <= segment_length:
			return start.lerp(finish, remaining / segment_length)
		remaining -= segment_length
	return points[points.size() - 1]

static func _tip_polygon(endpoint: Vector2, direction: Vector2, local_points: PackedVector2Array) -> PackedVector2Array:
	var perpendicular := Vector2(-direction.y, direction.x)
	var result := PackedVector2Array()
	for local_point: Vector2 in local_points:
		var world_point := endpoint + (direction * local_point.x + perpendicular * local_point.y) * TIP_SCALE
		result.append(_rounded_point(world_point))
	return result

static func _closed_polygon(points: PackedVector2Array) -> PackedVector2Array:
	var result := points.duplicate()
	if not result.is_empty(): result.append(result[0])
	return result

static func _rounded_point(point: Vector2) -> Vector2:
	return Vector2(roundf(point.x), roundf(point.y))
