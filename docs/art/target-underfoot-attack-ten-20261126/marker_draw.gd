extends Node2D
## Только рисунки: опора всегда в центре клетки врага, плоскость совпадает с тайлом.
var variant: int = 0
const INK := Color("403b34")
const GOLD := Color("ffcb70")
const LIGHT := Color("fff3cf")
const MUTED := Color("a27b45")
const NAMES: Array[String] = ["Тонкое кольцо", "Широкий обод", "Двойное кольцо", "Четыре дуги", "Кольцо из точек", "Мечи по краям", "Разомкнутое кольцо", "Боковые скобки", "Только знак атаки", "Тёмная печать"]
const NOTES: Array[String] = ["Два меча на ближнем краю кольца под врагом", "Плотный обод сильнее подчёркивает цель", "Две тонкие линии вокруг опоры фигуры", "Разрывы облегчают контур под ногами", "Точки повторяют оформление дорожки", "Один меч слева, другой справа от ног", "Пара клинков замыкает передний просвет", "Только боковые дуги и знак под ногами", "Малое кольцо и два клинка без большого обода", "Тёмная плоская подложка повышает контраст"]

func _draw() -> void:
	match variant:
		0:
			ring(27.0)
			crossed(Vector2(0, 7))
		1:
			ring(29.0, 0.0, TAU, 2.5)
			crossed(Vector2(0, 7), 1.1)
		2:
			ring(31.0)
			ring(25.0, 0.0, TAU, 1.0, MUTED)
			crossed(Vector2(0, 7))
		3:
			for i: int in 4:
				ring(29.0, i * PI * 0.5 + 0.16, (i + 1) * PI * 0.5 - 0.16)
			crossed(Vector2(0, 7), 1.1)
		4:
			for i: int in 14:
				var angle := TAU * i / 14.0
				var p := Vector2(cos(angle) * 29, sin(angle) * 14.5).round()
				draw_circle(p, 2.7, INK, true, -1, false)
				draw_circle(p, 1.4, GOLD, true, -1, false)
			crossed(Vector2(0, 7))
		5:
			ring(29.0)
			sword(Vector2(-24, 3), -PI * 0.20, 1.05)
			sword(Vector2(24, 3), PI * 0.20, 1.05)
		6:
			ring(28.0, PI * 0.70, TAU + PI * 0.30)
			crossed(Vector2(0, 9), 1.15)
		7:
			ring(30.0, -0.65, 0.65, 2.0)
			ring(30.0, PI - 0.65, PI + 0.65, 2.0)
			crossed(Vector2(0, 7), 1.2)
		8:
			ring(10.0, 0.0, TAU, 1.0, MUTED)
			crossed(Vector2(0, 8), 1.2)
		9:
			var backing := BattleMovementPathStyle.ellipse_polygon(Vector2.ZERO, 29.0, 0.5)
			draw_colored_polygon(backing, Color("302d26", 0.84))
			ring(29.0)
			crossed(Vector2(0, 7), 1.1)

func ring(radius: float, start: float = 0.0, finish: float = TAU, width: float = 1.25, color: Color = GOLD) -> void:
	var points := PackedVector2Array()
	var count := maxi(8, ceili((finish - start) / TAU * 48))
	for i: int in range(count + 1):
		var angle := lerpf(start, finish, float(i) / count)
		points.append(Vector2(cos(angle) * radius, sin(angle) * radius * 0.5).round())
	draw_polyline(points, INK, width + 2.0, false)
	draw_polyline(points, color, width, false)

func crossed(pos: Vector2, amount: float = 1.0) -> void:
	sword(pos + Vector2(-1, 0), -PI / 4.0, amount)
	sword(pos + Vector2(1, 0), PI / 4.0, amount)

func sword(pos: Vector2, angle: float, amount: float) -> void:
	# Сначала вращаем рисунок на плоскости, затем сжимаем Y как у наземного кольца.
	var profile: Array[Vector2] = [Vector2(0, -13), Vector2(2.4, -9), Vector2(2.4, 2), Vector2(5, 2), Vector2(5, 4.5), Vector2(1.7, 4.5), Vector2(1.7, 9), Vector2(2.2, 10), Vector2(-2.2, 10), Vector2(-1.7, 9), Vector2(-1.7, 4.5), Vector2(-5, 4.5), Vector2(-5, 2), Vector2(-2.4, 2), Vector2(-2.4, -9), Vector2(0, -13)]
	var points := PackedVector2Array()
	for p: Vector2 in profile:
		var q := p.rotated(angle) * amount
		q.y *= 0.5
		points.append((pos + q).round())
	draw_colored_polygon(points, LIGHT)
	draw_polyline(points, INK, 1.0, false)
