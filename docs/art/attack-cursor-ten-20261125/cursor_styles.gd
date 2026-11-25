extends Node2D
## Десять рисунков курсора атаки для сравнения; скрипт не меняет игровой ввод.

const INK: Color = Color("272622")
const IVORY: Color = Color("fff7e2")
const STEEL: Color = Color("aeb7bd")
const GOLD: Color = Color("dfb46d")
const BRONZE: Color = Color("b98c50")
const RED: Color = Color("a7473d")

const NAMES: Array[String] = [
	"Стрела и меч",
	"Широкая стрела",
	"Контурная стрела",
	"Курсор-меч",
	"Скрещённые мечи",
	"Тесак",
	"Латная перчатка",
	"Копьё с гардой",
	"Двойной шеврон",
	"Прицельные скобы",
]

const NOTES: Array[String] = [
	"Классическая стрела с малым мечом сбоку.",
	"Широкий золотой наконечник с клинком.",
	"Открытый контур стрелы с ударным штрихом.",
	"Один меч полностью заменяет стрелу.",
	"Два клинка пересекаются в форме X.",
	"Широкий асимметричный клинок с рукоятью.",
	"Палец задаёт направление, меч отмечает атаку.",
	"Гранёное копьё с отдельной гардой.",
	"Два открытых угла и малый меч сбоку.",
	"Скобы охватывают центр прицеливания.",
]

const HOTSPOTS: Array[Vector2] = [
	Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO,
	Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO,
]

var variant: int = 0


func _draw() -> void:
	match posmod(variant, 10):
		0:
			_draw_classic_arrow()
		1:
			_draw_broad_arrow()
		2:
			_draw_open_arrow()
		3:
			_draw_sword()
		4:
			_draw_crossed_swords()
		5:
			_draw_cleaver()
		6:
			_draw_gauntlet()
		7:
			_draw_lance()
		8:
			_draw_forked_chevron()
		9:
			_draw_reticle()


func _draw_classic_arrow() -> void:
	_polygon([Vector2(0, 0), Vector2(0, 23), Vector2(6, 17), Vector2(10, 27), Vector2(15, 25), Vector2(11, 15), Vector2(19, 15)], IVORY)
	_sword(Vector2(17, 20), Vector2(28, 9), IVORY, GOLD)


func _draw_broad_arrow() -> void:
	_polygon([Vector2(0, 0), Vector2(0, 29), Vector2(8, 22), Vector2(13, 31), Vector2(18, 28), Vector2(13, 19), Vector2(24, 18)], GOLD)
	_polygon([Vector2(5, 7), Vector2(17, 16), Vector2(7, 17)], IVORY, 1.0)
	_line(Vector2(6, 24), Vector2(12, 22), BRONZE, 1.5)
	_sword(Vector2(19, 21), Vector2(26, 14), STEEL, GOLD)


func _draw_open_arrow() -> void:
	_line(Vector2(1, 1), Vector2(3, 26), IVORY, 2.0)
	_line(Vector2(3, 26), Vector2(10, 19), IVORY, 2.0)
	_line(Vector2(10, 19), Vector2(15, 29), IVORY, 2.0)
	_line(Vector2(15, 29), Vector2(19, 26), IVORY, 2.0)
	_line(Vector2(19, 26), Vector2(14, 16), IVORY, 2.0)
	_line(Vector2(14, 16), Vector2(24, 16), IVORY, 2.0)
	_line(Vector2(1, 1), Vector2(18, 7), IVORY, 2.0)
	_line(Vector2(22, 4), Vector2(29, 1), GOLD, 2.0)
	_line(Vector2(24, 9), Vector2(31, 6), RED, 1.5)


func _draw_sword() -> void:
	# Здесь остриё клинка заменяет привычный кончик стрелки.
	_polygon([Vector2(0, 0), Vector2(3, 8), Vector2(13, 18), Vector2(18, 13), Vector2(8, 3)], STEEL)
	_polygon([Vector2(2, 4), Vector2(4, 9), Vector2(12, 17), Vector2(15, 14)], IVORY, 0.8)
	_line(Vector2(10, 21), Vector2(21, 10), GOLD, 2.5)
	_line(Vector2(17, 17), Vector2(25, 25), BRONZE, 3.0)
	_polygon([Vector2(24, 24), Vector2(27, 22), Vector2(28, 27), Vector2(25, 28)], GOLD, 1.0)


func _draw_crossed_swords() -> void:
	# Заполненные клинки и разнесённые рукояти сохраняют читаемую форму X.
	_polygon([Vector2(0, 0), Vector2(5, 9), Vector2(16, 19), Vector2(19, 16), Vector2(9, 5)], IVORY)
	_polygon([Vector2(25, 0), Vector2(20, 9), Vector2(9, 19), Vector2(6, 16), Vector2(16, 5)], STEEL)
	_line(Vector2(11, 22), Vector2(22, 11), GOLD, 2.5)
	_line(Vector2(3, 19), Vector2(10, 26), BRONZE, 2.5)
	_line(Vector2(16, 20), Vector2(23, 27), BRONZE, 2.5)
	_line(Vector2(7, 22), Vector2(11, 18), GOLD, 2.0)
	_line(Vector2(14, 17), Vector2(18, 21), GOLD, 2.0)


func _draw_cleaver() -> void:
	_polygon([Vector2(0, 0), Vector2(8, 2), Vector2(18, 10), Vector2(16, 16), Vector2(7, 13), Vector2(2, 7)], STEEL)
	_line(Vector2(0, 0), Vector2(8, 2), IVORY, 1.5)
	_line(Vector2(8, 2), Vector2(18, 10), IVORY, 1.5)
	_line(Vector2(16, 16), Vector2(24, 24), BRONZE, 4.0)
	_polygon([Vector2(22, 22), Vector2(25, 20), Vector2(29, 24), Vector2(26, 28)], GOLD, 1.0)


func _draw_gauntlet() -> void:
	_polygon([Vector2(0, 0), Vector2(4, 0), Vector2(12, 10), Vector2(14, 7), Vector2(18, 8), Vector2(20, 11), Vector2(23, 12), Vector2(24, 17), Vector2(21, 24), Vector2(15, 28), Vector2(9, 25), Vector2(5, 19), Vector2(2, 15), Vector2(3, 12), Vector2(7, 15), Vector2(8, 12), Vector2(0, 4)], STEEL)
	_polygon([Vector2(0, 0), Vector2(4, 0), Vector2(12, 10), Vector2(8, 12), Vector2(0, 4)], IVORY, 0.8)
	_line(Vector2(11, 17), Vector2(19, 19), INK, 1.5)
	_line(Vector2(14, 12), Vector2(19, 14), IVORY, 1.2)
	_line(Vector2(18, 25), Vector2(23, 30), BRONZE, 4.0)
	_line(Vector2(20, 20), Vector2(28, 12), GOLD, 2.0)
	_sword(Vector2(23, 20), Vector2(30, 13), STEEL, GOLD)


func _draw_lance() -> void:
	_polygon([Vector2(0, 0), Vector2(11, 6), Vector2(14, 14), Vector2(6, 11)], STEEL)
	_polygon([Vector2(0, 0), Vector2(6, 11), Vector2(14, 14), Vector2(8, 5)], IVORY, 0.8)
	_line(Vector2(14, 14), Vector2(24, 24), BRONZE, 2.5)
	_line(Vector2(10, 10), Vector2(16, 4), GOLD, 2.5)
	_line(Vector2(12, 12), Vector2(18, 6), INK, 4.0)
	_line(Vector2(12, 12), Vector2(18, 6), GOLD, 2.0)


func _draw_forked_chevron() -> void:
	_line(Vector2(0, 15), Vector2(0, 0), IVORY, 2.0)
	_line(Vector2(0, 0), Vector2(15, 0), IVORY, 2.0)
	_line(Vector2(7, 22), Vector2(7, 7), GOLD, 2.0)
	_line(Vector2(7, 7), Vector2(22, 7), GOLD, 2.0)
	_sword(Vector2(23, 20), Vector2(31, 12), STEEL, GOLD)


func _draw_reticle() -> void:
	# Прицел центрирован вокруг нуля, поэтому здесь смысловая точка лежит в центре.
	var center: Vector2 = Vector2.ZERO
	_line(center + Vector2(-8, -3), center + Vector2(-8, -8), GOLD, 2.0)
	_line(center + Vector2(-8, -8), center + Vector2(-3, -8), GOLD, 2.0)
	_line(center + Vector2(3, -8), center + Vector2(8, -8), GOLD, 2.0)
	_line(center + Vector2(8, -8), center + Vector2(8, -3), GOLD, 2.0)
	_line(center + Vector2(-8, 3), center + Vector2(-8, 8), GOLD, 2.0)
	_line(center + Vector2(-8, 8), center + Vector2(-3, 8), GOLD, 2.0)
	_line(center + Vector2(3, 8), center + Vector2(8, 8), GOLD, 2.0)
	_line(center + Vector2(8, 8), center + Vector2(8, 3), GOLD, 2.0)
	_sword(center + Vector2(2, 2), center + Vector2(11, 11), IVORY, GOLD)
	_line(Vector2(7, -1), Vector2(9, 1), RED, 1.5)


func _sword(tip: Vector2, base: Vector2, blade_color: Color, hilt_color: Color) -> void:
	var axis: Vector2 = (base - tip).normalized()
	var across: Vector2 = Vector2(-axis.y, axis.x)
	var blade_end: Vector2 = tip + axis * (tip.distance_to(base) * 0.68)
	var blade: Array[Vector2] = [
		tip, blade_end + across * 1.8, base - axis * 2.0,
		blade_end - across * 1.8,
	]
	_polygon(blade, blade_color)
	_line(blade_end - across * 2.4, blade_end + across * 2.4, hilt_color, 2.0)
	_line(base - axis * 1.0, base + axis * 5.0, hilt_color, 2.5)
	_polygon([base + axis * 4.0, base + axis * 5.0 + across * 1.4, base + axis * 7.0, base + axis * 5.0 - across * 1.4], hilt_color, 0.8)


func _polygon(points: Array[Vector2], fill: Color, outline_width: float = 1.5) -> void:
	var packed: PackedVector2Array = PackedVector2Array(points)
	draw_colored_polygon(packed, fill)
	var closed: PackedVector2Array = packed.duplicate()
	closed.append(packed[0])
	draw_polyline(closed, INK, outline_width, false)


func _line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	draw_line(from, to, INK, width + 1.0, false)
	draw_line(from, to, color, width, false)
