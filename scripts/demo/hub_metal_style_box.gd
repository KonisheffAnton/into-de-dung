@tool
class_name HubMetalStyleBox
extends StyleBox

@export var face_color: Color = Color("#353b3e"):
	set(value):
		face_color = value
		emit_changed()

@export var rim_color: Color = Color("#747a78"):
	set(value):
		rim_color = value
		emit_changed()

@export var edge_color: Color = Color("#9a9b8c"):
	set(value):
		edge_color = value
		emit_changed()

@export var shadow_color: Color = Color("#101416"):
	set(value):
		shadow_color = value
		emit_changed()

@export var pressed: bool = false:
	set(value):
		pressed = value
		emit_changed()

@export var rivets: bool = true:
	set(value):
		rivets = value
		emit_changed()

const CUT: float = 6.0

func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var bounds := Rect2(Vector2(roundf(rect.position.x), roundf(rect.position.y)), Vector2(roundf(rect.size.x), roundf(rect.size.y)))
	if bounds.size.x < 18.0 or bounds.size.y < 18.0 or bounds.size.x < 32.0:
		_add_rect(to_canvas_item, bounds, shadow_color)
		var inner_size := Vector2(maxf(0.0, bounds.size.x - 2.0), maxf(0.0, bounds.size.y - 2.0))
		_add_rect(to_canvas_item, Rect2(bounds.position + Vector2.ONE, inner_size), face_color)
		return
	var shift: float = 2.0 if pressed else 0.0
	# Тёмная подложка создаёт читаемую толщину, не выходя за прямоугольник StyleBox.
	_add_polygon(to_canvas_item, _chamfered(bounds, _cut_for(bounds)), shadow_color)
	var face_plate := Rect2(bounds.position + Vector2(0.0, shift), bounds.size - Vector2(0.0, 3.0))
	var outer_rim := _inset(face_plate, 1.0, 0.0)
	_add_polygon(to_canvas_item, _chamfered(outer_rim, _cut_for(outer_rim)), rim_color)
	var face := _inset(face_plate, 3.0, 0.0)
	_add_polygon(to_canvas_item, _chamfered(face, _cut_for(face)), face_color)
	var cut: float = _cut_for(face)
	# Узкие фаски задают направление света без бликов и не забирают центр под текст.
	_add_polygon(to_canvas_item, PackedVector2Array([
		Vector2(face.position.x + cut, face.position.y),
		Vector2(face.end.x - cut, face.position.y),
		Vector2(face.end.x - cut - 1.0, face.position.y + 1.0),
		Vector2(face.position.x + cut + 1.0, face.position.y + 1.0),
	]), edge_color)
	_add_polygon(to_canvas_item, PackedVector2Array([
		Vector2(face.position.x, face.position.y + cut),
		Vector2(face.position.x + 1.0, face.position.y + cut + 1.0),
		Vector2(face.position.x + 1.0, face.end.y - cut - 1.0),
		Vector2(face.position.x, face.end.y - cut),
	]), rim_color.darkened(0.24))
	_add_polygon(to_canvas_item, PackedVector2Array([
		Vector2(face.position.x + cut + 1.0, face.end.y - 1.0),
		Vector2(face.end.x - cut - 1.0, face.end.y - 1.0),
		Vector2(face.end.x - cut, face.end.y),
		Vector2(face.position.x + cut, face.end.y),
	]), shadow_color.lightened(0.16))
	_add_polygon(to_canvas_item, PackedVector2Array([
		Vector2(face.end.x - 1.0, face.position.y + cut + 1.0),
		Vector2(face.end.x, face.position.y + cut),
		Vector2(face.end.x, face.end.y - cut),
		Vector2(face.end.x - 1.0, face.end.y - cut - 1.0),
	]), shadow_color)
	if rivets and bounds.size.x >= 90.0 and bounds.size.y >= 28.0:
		var rivet_y: float = roundf(face_plate.position.y + face_plate.size.y * 0.5)
		for rivet_x: float in [face_plate.position.x + cut + 3.0, face_plate.end.x - cut - 4.0]:
			var rivet := Rect2(Vector2(roundf(rivet_x), rivet_y - 1.0), Vector2(2.0, 2.0))
			_add_rect(to_canvas_item, rivet, shadow_color)
			_add_rect(to_canvas_item, Rect2(rivet.position, Vector2(1.0, 1.0)), edge_color)

func _get_draw_rect(rect: Rect2) -> Rect2:
	# Запас в пиксель покрывает округление координат внешней пластины.
	return rect.grow(1.0)

func _get_minimum_size() -> Vector2:
	return Vector2.ZERO

func _chamfered(rect: Rect2, cut: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(rect.position.x + cut, rect.position.y),
		Vector2(rect.end.x - cut, rect.position.y),
		Vector2(rect.end.x, rect.position.y + cut),
		Vector2(rect.end.x, rect.end.y - cut),
		Vector2(rect.end.x - cut, rect.end.y),
		Vector2(rect.position.x + cut, rect.end.y),
		Vector2(rect.position.x, rect.end.y - cut),
		Vector2(rect.position.x, rect.position.y + cut),
	])

func _cut_for(rect: Rect2) -> float:
	return minf(CUT, minf(rect.size.x, rect.size.y) * 0.25)

func _inset(rect: Rect2, amount: float, vertical_shift: float) -> Rect2:
	return Rect2(rect.position + Vector2(amount, amount + vertical_shift), rect.size - Vector2(amount * 2.0, amount * 2.0))

func _add_polygon(target: RID, points: PackedVector2Array, color: Color) -> void:
	if points.size() >= 3:
		RenderingServer.canvas_item_add_polygon(target, points, PackedColorArray([color]))

func _add_rect(target: RID, rect: Rect2, color: Color) -> void:
	RenderingServer.canvas_item_add_rect(target, rect, color)
