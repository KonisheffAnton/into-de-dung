extends Node2D
## Пример курсора обычной атаки; к игровому вводу не подключён.
const INK := Color("272622")
const LIGHT := Color("fff7e2")

func _draw() -> void:
	var pointer := PackedVector2Array([Vector2(0, 0), Vector2(0, 20), Vector2(5, 15), Vector2(9, 24), Vector2(13, 22), Vector2(9, 14), Vector2(16, 14), Vector2(0, 0)])
	draw_colored_polygon(pointer, LIGHT)
	draw_polyline(pointer, INK, 2, false)
	# Один клинок означает обычную атаку; никакой рамки/жетона на маршруте.
	var blade := PackedVector2Array([Vector2(21, 18), Vector2(29, 7), Vector2(34, 4), Vector2(32, 10), Vector2(23, 20), Vector2(21, 18)])
	draw_colored_polygon(blade, LIGHT)
	draw_polyline(blade, INK, 2, false)
	draw_line(Vector2(19, 16), Vector2(26, 22), INK, 4)
	draw_line(Vector2(19, 16), Vector2(26, 22), Color("dfb46d"), 2)
	draw_line(Vector2(22, 20), Vector2(18, 25), INK, 5)
	draw_line(Vector2(22, 20), Vector2(18, 25), Color("b98c50"), 2)
