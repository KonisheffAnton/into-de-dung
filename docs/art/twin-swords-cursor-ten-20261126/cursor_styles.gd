extends Node2D
## Статические варианты показывают пару мечей поверх курсора, сохраняя читаемым его наконечник.

var variant: int = 0

const NAMES: Array[String] = [
	"Компактный крест",
	"Широкий крест",
	"Маленькая пара",
	"Параллельные диагонали",
	"Параллельные вертикали",
	"Раскрытая пара",
	"Смещённый крест",
	"Крест у основания",
	"Тонкий крест",
	"Клинки вниз",
]

const NOTES: Array[String] = [
	"Короткие мечи плотно лежат на теле стрелки.",
	"Широкая пара пересекается над телом стрелки.",
	"Небольшая пара перекрывает хвост стрелки.",
	"Два меча идут рядом по диагонали стрелки.",
	"Пара вертикальных клинков наложена на хвост стрелки.",
	"Клинки расходятся, оставляя просвет между ними.",
	"Перекрёстие сдвинуто к правому краю стрелки.",
	"Клинки сходятся над основанием наконечника.",
	"Тонкая пара с простыми рукоятями поверх стрелки.",
	"Два клинка направлены вниз, рукояти сверху.",
]

const IVORY := Color("fff7e2")
const DARK := Color("272622")

func _draw() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var arrow := PackedVector2Array([
		Vector2(0, 0), Vector2(0, 20), Vector2(5, 15), Vector2(9, 24),
		Vector2(13, 22), Vector2(9, 14), Vector2(16, 14), Vector2(0, 0),
	])
	draw_colored_polygon(arrow, IVORY)
	draw_polyline(arrow, DARK, 2.0, false)
	match posmod(variant, 10):
		0:
			_draw_sword(Vector2(7, 22), Vector2(19, 5), 2.2)
			_draw_sword(Vector2(19, 22), Vector2(5, 8), 2.2)
		1:
			_draw_sword(Vector2(8, 27), Vector2(24, 4), 3.0)
			_draw_sword(Vector2(23, 25), Vector2(4, 7), 3.0)
		2:
			_draw_sword(Vector2(12, 26), Vector2(20, 13), 2.0)
			_draw_sword(Vector2(23, 26), Vector2(10, 13), 2.0)
		3:
			_draw_sword(Vector2(7, 24), Vector2(17, 5), 1.8)
			_draw_sword(Vector2(12, 25), Vector2(22, 7), 1.8)
		4:
			_draw_sword(Vector2(7, 25), Vector2(8, 3), 2.0)
			_draw_sword(Vector2(15, 25), Vector2(15, 3), 2.0)
		5:
			_draw_sword(Vector2(13, 26), Vector2(4, 9), 2.2)
			_draw_sword(Vector2(18, 26), Vector2(29, 9), 2.2)
		6:
			_draw_sword(Vector2(9, 25), Vector2(24, 7), 2.3)
			_draw_sword(Vector2(21, 25), Vector2(7, 10), 2.3)
		7:
			_draw_sword(Vector2(8, 29), Vector2(17, 13), 2.1)
			_draw_sword(Vector2(19, 28), Vector2(7, 13), 2.1)
		8:
			_draw_sword(Vector2(7, 24), Vector2(19, 5), 1.4)
			_draw_sword(Vector2(17, 24), Vector2(7, 7), 1.4)
		9:
			_draw_sword(Vector2(22, 9), Vector2(7, 30), 2.8)
			_draw_sword(Vector2(8, 9), Vector2(26, 30), 2.8)

func _draw_sword(grip_end: Vector2, tip: Vector2, blade_half_width: float) -> void:
	# Единый контур не разрывает узкую рукоять отдельной обводкой гарды.
	var along := (grip_end - tip).normalized()
	var across := Vector2(-along.y, along.x)
	var length := grip_end.distance_to(tip)
	var guard := length - 4.0
	var width := maxf(1.8, blade_half_width)
	var side := width + 2.0
	var profile := [
		Vector2(0, 0), Vector2(3, width * 0.65),
		Vector2(guard - 2, width), Vector2(guard - 1, width),
		Vector2(guard - 1, side), Vector2(guard + 1.5, side),
		Vector2(guard + 1.5, 1.7), Vector2(length + 1, 1.7),
		Vector2(length + 2, 2.2), Vector2(length + 3, 1.7),
		Vector2(length + 3, -1.7), Vector2(length + 2, -2.2),
		Vector2(length + 1, -1.7), Vector2(guard + 1.5, -1.7),
		Vector2(guard + 1.5, -side), Vector2(guard - 1, -side),
		Vector2(guard - 1, -width), Vector2(guard - 2, -width),
		Vector2(3, -width * 0.65), Vector2(0, 0),
	]
	var silhouette := PackedVector2Array()
	for point: Vector2 in profile:
		silhouette.append((tip + along * point.x + across * point.y).round())
	draw_colored_polygon(silhouette, IVORY)
	draw_polyline(silhouette, DARK, 1.0, false)
