class_name BattleMovementPathStyle
extends RefCounted

const PATH_COLOR := Color("594936")
const PATH_WIDTH := 2.0
const BEAD_BACKING := Color("463b30")
const BEAD_CENTER := Color("ffcb70")
const BEAD_HIGHLIGHT := Color("fff3cf")
const END_CLEARANCE := 21.0
const NEAR_ZERO_SQUARED := 0.001
const BLOCKED_ROUTE := Color("cf8375", 0.95)
const STOP_RING := Color("d18c7c")
const BLOCKED_BACKING := Color("40302c")
const RING_BACKING := Color("403b34")
const RING_GOLD := Color("ffcb70")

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
	# Просвет отделяет последнюю бусину от наземного кольца цели.
	while distance < total_length - END_CLEARANCE:
		result.append(_rounded_point(_point_at_distance(clean, distance)))
		distance += 22.0
	return result

static func blocked_cells(requested: Array[Vector2i], traversed: Array[Vector2i]) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if requested.is_empty() or traversed.is_empty() or traversed.size() >= requested.size(): return result
	for index: int in traversed.size():
		if traversed[index] != requested[index]: return result
	for index: int in range(traversed.size() - 1, requested.size()): result.append(requested[index])
	return result

static func draw_path(target: Node2D, points: PackedVector2Array, projection_ratio: float = 0.5, draw_endpoint: bool = true) -> void:
	var clean := drawable_points(points)
	if clean.size() < 2: return
	# Длина всей ломаной удерживает ритм бусин непрерывным на изгибах.
	target.draw_polyline(clean, PATH_COLOR, PATH_WIDTH, false)
	for center: Vector2 in bead_centers(clean):
		target.draw_circle(center, 6.0, BEAD_BACKING, true, -1.0, false)
		target.draw_circle(center, 3.0, BEAD_CENTER, true, -1.0, false)
		target.draw_circle(_rounded_point(center + Vector2(-1, -1)), 1.0, BEAD_HIGHLIGHT, true, -1.0, false)
	if draw_endpoint: draw_endpoint_ring(target, clean[clean.size() - 1], projection_ratio, RING_GOLD)

static func draw_endpoint_ring(target: Node2D, center: Vector2, projection_ratio: float, color: Color) -> void:
	var ring := ellipse_polygon(center, 10.0, projection_ratio)
	target.draw_polyline(_closed_polygon(ring), RING_BACKING, 3.0, false)
	target.draw_polyline(_closed_polygon(ring), color, 1.25, false)

static func draw_blocked_path(target: Node2D, points: PackedVector2Array) -> void:
	var clean := drawable_points(points)
	if clean.size() < 2: return
	target.draw_polyline(clean, BLOCKED_BACKING, 3.0, false)
	target.draw_polyline(clean, BLOCKED_ROUTE, 1.25, false)
	for center: Vector2 in bead_centers(clean):
		target.draw_arc(center, 3.5, 0.0, TAU, 12, BLOCKED_BACKING, 3.0, false)
		target.draw_arc(center, 3.5, 0.0, TAU, 12, BLOCKED_ROUTE, 1.5, false)

static func draw_interrupted_markers(target: Node2D, stop: Vector2, requested: Vector2, blocked_points: PackedVector2Array, safe_points: PackedVector2Array, projection_ratio: float) -> void:
	draw_endpoint_ring(target, stop, projection_ratio, STOP_RING)
	var bar := stop_bar_points(stop, blocked_points, safe_points)
	if bar.size() == 2: target.draw_line(bar[0], bar[1], STOP_RING, 2.0, false)
	if requested != stop:
		var radius := 5.0
		target.draw_line(requested - Vector2.ONE * radius, requested + Vector2.ONE * radius, STOP_RING, 1.5, false)
		target.draw_line(requested + Vector2(radius, -radius), requested + Vector2(-radius, radius), STOP_RING, 1.5, false)

static func stop_bar_points(stop: Vector2, blocked_points: PackedVector2Array, safe_points: PackedVector2Array) -> PackedVector2Array:
	var direction := _first_direction(blocked_points)
	if direction == Vector2.ZERO: direction = last_nonzero_direction(safe_points)
	if direction == Vector2.ZERO: return PackedVector2Array()
	var perpendicular := Vector2(-direction.y, direction.x)
	return PackedVector2Array([
		_rounded_point(stop - perpendicular * 5.0),
		_rounded_point(stop + perpendicular * 5.0),
	])

static func ellipse_polygon(center: Vector2, radius_x: float, projection_ratio: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	var radius_y: float = radius_x * clampf(projection_ratio, 0.0, 1.0)
	for index: int in 24:
		var angle := TAU * float(index) / 24.0
		result.append(_rounded_point(center + Vector2(cos(angle) * radius_x, sin(angle) * radius_y)))
	return result

static func _first_direction(points: PackedVector2Array) -> Vector2:
	var clean := drawable_points(points)
	if clean.size() < 2: return Vector2.ZERO
	var first_segment := clean[1] - clean[0]
	return first_segment.normalized() if first_segment.length_squared() > NEAR_ZERO_SQUARED else Vector2.ZERO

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

static func _closed_polygon(points: PackedVector2Array) -> PackedVector2Array:
	var result := points.duplicate()
	if not result.is_empty(): result.append(result[0])
	return result

static func _rounded_point(point: Vector2) -> Vector2:
	return Vector2(roundf(point.x), roundf(point.y))
