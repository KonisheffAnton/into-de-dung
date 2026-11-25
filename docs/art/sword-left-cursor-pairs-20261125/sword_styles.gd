extends Node2D
## Только мечи; неизменный курсор рисует отдельный общий слой.
const INK := Color("272622")
const IVORY := Color("fff7e2")
const STEEL := Color("aeb7bd")
const GOLD := Color("dfb46d")
const RED := Color("a7473d")
var variant: int = 0

func p(u: float, v: float) -> Vector2:
	return (Vector2(3, 3) + Vector2(u - v, u + v) * 0.70710678).round()

func polygon(uv: Array[Vector2], fill: Color, outline: bool = true) -> void:
	var points := PackedVector2Array()
	for q: Vector2 in uv: points.append(p(q.x, q.y))
	draw_colored_polygon(points, fill)
	if outline:
		points.append(points[0])
		draw_polyline(points, INK, 1, false)

func line(uv: Array[Vector2], color: Color, width: float = 1.0) -> void:
	var points := PackedVector2Array()
	for q: Vector2 in uv: points.append(p(q.x, q.y))
	draw_polyline(points, color, width, false)

func blade(start: float, end: float, width: float, fill: Color) -> void:
	polygon([Vector2(start, 0), Vector2(start + 4, -width), Vector2(end, -width), Vector2(end, width), Vector2(start + 4, width)], fill)

func hilt(at: float = 22.0, guard: float = 5.0, grip: Color = GOLD, flat: bool = false) -> void:
	if not flat:
		line([Vector2(at, -guard), Vector2(at, guard)], INK, 4)
		line([Vector2(at + 1, 0), Vector2(30, 0)], INK, 4)
	line([Vector2(at, -guard), Vector2(at, guard)], IVORY if flat else GOLD, 2)
	line([Vector2(at + 1, 0), Vector2(30, 0)], IVORY if flat else grip, 2)
	draw_circle(p(31, 0), 1.5, IVORY if flat else grip)

func _draw() -> void:
	match variant:
		0:
			blade(0, 21, 2.0, STEEL)
			line([Vector2(1, 0), Vector2(5, -1), Vector2(20, -1)], IVORY)
			hilt()
		1:
			blade(4, 20, 4.0, STEEL)
			line([Vector2(6, 0), Vector2(10, -2), Vector2(19, -2)], IVORY)
			hilt(22, 5)
		2:
			blade(0, 22, 1.0, IVORY)
			hilt(23, 3, STEEL)
		3:
			blade(0, 21, 3.0, IVORY)
			polygon([Vector2(0, 0), Vector2(21, 0), Vector2(21, 3), Vector2(4, 3)], STEEL, false)
			hilt()
		4:
			var shape: Array[Vector2] = [Vector2(0, 0), Vector2(4, -3), Vector2(21, -3), Vector2(21, 3), Vector2(4, 3), Vector2(0, 0)]
			line(shape, INK, 3)
			line(shape, IVORY, 1)
			hilt(22, 5, IVORY)
		5:
			polygon([Vector2(0, 0), Vector2(3, -3), Vector2(6, -3), Vector2(6, -2), Vector2(18, -2), Vector2(18, -4), Vector2(21, -4), Vector2(21, 4), Vector2(18, 4), Vector2(18, 2), Vector2(6, 2), Vector2(6, 3), Vector2(3, 3)], STEEL)
			line([Vector2(3, -1), Vector2(18, -1)], IVORY, 1)
			hilt(23, 6)
		6:
			polygon([Vector2(0, 0), Vector2(6, -3), Vector2(13, -4), Vector2(20, -2), Vector2(21, 1), Vector2(14, -1), Vector2(8, 0), Vector2(3, 1)], STEEL)
			line([Vector2(1, 0), Vector2(7, -2), Vector2(14, -3), Vector2(20, -1)], IVORY)
			hilt(22, 4)
		7:
			blade(0, 21, 2.5, Color("53636d"))
			line([Vector2(0, 0), Vector2(4, -2), Vector2(20, -2)], IVORY, 1)
			hilt(22, 5, Color("a9804f"))
		8:
			polygon([Vector2(0, 0), Vector2(4, -2), Vector2(21, -2), Vector2(21, 2), Vector2(4, 2)], IVORY, false)
			hilt(22, 5, IVORY, true)
		9:
			blade(7, 21, 2.5, IVORY)
			hilt(22, 4, RED)
