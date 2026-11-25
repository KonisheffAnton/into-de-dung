extends Node2D
## Только сравнение оформления. Этот файл не подключён к боевой сцене.
var variant: int = 0
var include_ring: bool = false
const INK := Color("342e28")
const GOLD := Color("dfb46d")
const LIGHT := Color("fff0c7")
const MUTED := Color("a27b45")
const ACCENT := Color("e8a16e")

func _draw() -> void:
	if include_ring: BattleMovementPathStyle.draw_endpoint_ring(self, Vector2.ZERO, 0.5, Color("ffcb70"))
	match variant:
		0: sword(Vector2(0, -14), PI / 4.0)
		1:
			sword(Vector2(-2, -14), -PI / 4.0, 0.9, GOLD)
			sword(Vector2(2, -14), PI / 4.0, 0.9)
		2:
			# Вдавленная эмблема следует той же плоскости 2:1, что и кольцо.
			sword(Vector2.ZERO, PI / 4.0, 0.9, LIGHT, 0.5)
		3:
			draw_circle(Vector2(12, -8), 8, INK)
			draw_arc(Vector2(12, -8), 7.0, 0, TAU, 16, GOLD, 1.0)
			sword(Vector2(12, -8), PI / 4.0, 0.58)
		4:
			draw_line(Vector2(0, -4), Vector2(0, -8), INK, 3)
			draw_circle(Vector2(0, -17), 10, INK)
			draw_arc(Vector2(0, -17), 9, 0, TAU, 20, GOLD, 1)
			sword(Vector2(0, -17), PI / 4.0, 0.78)
		5:
			line([Vector2(-9, -23), Vector2(-2, -27), Vector2(8, -24), Vector2(12, -17), Vector2(10, -10)], GOLD, 2)
			sword(Vector2(0, -15), PI / 4.0, 0.82)
		6:
			for side: float in [-1.0, 1.0]:
				line([Vector2(side * 6, -25), Vector2(side * 10, -25), Vector2(side * 10, -21)], MUTED, 1)
				line([Vector2(side * 10, -12), Vector2(side * 10, -8), Vector2(side * 6, -8)], MUTED, 1)
			sword(Vector2(0, -16), PI / 4.0, 0.82)
		7:
			line([Vector2(-15, -14), Vector2(-7, -14)], GOLD, 1)
			line([Vector2(-12, -9), Vector2(-6, -9)], MUTED, 1)
			sword(Vector2(3, -15), PI / 4.0, 0.95)
		8:
			line([Vector2(-4, -3), Vector2(-4, -29)], GOLD, 1)
			polygon([Vector2(-4, -29), Vector2(14, -29), Vector2(11, -15), Vector2(-4, -15)], INK)
			line([Vector2(-4, -29), Vector2(14, -29), Vector2(11, -15), Vector2(-4, -15)], MUTED, 1)
			sword(Vector2(4, -22), PI / 4.0, 0.52)
		9:
			polygon([Vector2(0, -29), Vector2(3, -21), Vector2(11, -18), Vector2(4, -14), Vector2(0, -6), Vector2(-3, -13), Vector2(-11, -17), Vector2(-4, -21)], INK)
			line([Vector2(-10, -17), Vector2(-5, -19), Vector2(-3, -25)], ACCENT, 1)
			line([Vector2(3, -10), Vector2(6, -15), Vector2(10, -17)], ACCENT, 1)
			sword(Vector2(0, -17), PI / 4.0, 0.84)

func mapped(points: Array[Vector2], pos: Vector2, angle: float, amount: float, squash: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for p: Vector2 in points:
		var q := p.rotated(angle) * amount
		q.y *= squash
		result.append((pos + q).round())
	return result

func sword(pos: Vector2, angle: float, amount: float = 1.0, blade: Color = LIGHT, squash: float = 1.0) -> void:
	var points := mapped([Vector2(-1, 3), Vector2(-2, -6), Vector2(0, -11), Vector2(2, -6), Vector2(1, 3)], pos, angle, amount, squash)
	draw_colored_polygon(points, blade)
	points.append(points[0])
	draw_polyline(points, INK, 1, false)
	var guard := mapped([Vector2(-5, 3), Vector2(5, 3)], pos, angle, amount, squash)
	draw_polyline(guard, INK, 3, false)
	draw_polyline(guard, GOLD, 1, false)
	var handle := mapped([Vector2(0, 4), Vector2(0, 9)], pos, angle, amount, squash)
	draw_polyline(handle, INK, 4, false)
	draw_polyline(handle, MUTED, 2, false)
	draw_circle(handle[-1], maxf(1.0, amount), GOLD)

func polygon(points: Array[Vector2], fill: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), fill)

func line(points: Array[Vector2], color: Color, width: float) -> void:
	draw_polyline(PackedVector2Array(points), INK, width + 2, false)
	draw_polyline(PackedVector2Array(points), color, width, false)
