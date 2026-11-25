extends Node2D
## Один неизменный курсор для обоих авторов; рисунок меча остаётся отдельной текстурой.
var sword_texture: Texture2D
var sword_region := Rect2i()
var sword_rect := Rect2()

func set_sword(value: Image) -> void:
	sword_texture = ImageTexture.create_from_image(value)
	sword_region = value.get_used_rect()
	var dimensions := Vector2(sword_region.size)
	var amount := minf(1.0, 22.0 / maxf(dimensions.x, dimensions.y))
	var drawn := (dimensions * amount).round()
	sword_rect = Rect2(Vector2(-5.0 - drawn.x, roundf(12.0 - drawn.y * 0.5)), drawn)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func _draw() -> void:
	if sword_texture != null and sword_region.has_area():
		draw_texture_rect_region(sword_texture, sword_rect, Rect2(sword_region))
	var arrow := PackedVector2Array([Vector2(0, 0), Vector2(0, 20), Vector2(5, 15), Vector2(9, 24), Vector2(13, 22), Vector2(9, 14), Vector2(16, 14), Vector2(0, 0)])
	draw_colored_polygon(arrow, Color("fff7e2"))
	draw_polyline(arrow, Color("272622"), 2, false)
