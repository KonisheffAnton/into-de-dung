@tool
class_name HubMetalStyleBox
extends StyleBox

@export var face_color: Color = Color("#353b3e"):
	set(value):
		face_color = value
		emit_changed()

@export var surface_texture: Texture2D:
	set(value):
		surface_texture = value
		emit_changed()

@export_range(1.0, 8.0, 0.1) var surface_pixels_per_unit: float = 4.0:
	set(value):
		surface_pixels_per_unit = value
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

@export_range(0.0, 1.0, 0.05) var heat_amount: float = 0.0:
	set(value):
		heat_amount = clampf(value, 0.0, 1.0)
		emit_changed()

const CUT: float = 6.0
const MAX_HAMMER_MARKS: int = 96

func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var bounds := Rect2(Vector2(roundf(rect.position.x), roundf(rect.position.y)), Vector2(roundf(rect.size.x), roundf(rect.size.y)))
	var shift: float = 2.0 if pressed else 0.0
	if bounds.size.y < 18.0 or bounds.size.x < 32.0:
		# Компактным кнопкам хватает тёмной кромки; фактура и заклёпки там мешают подписи.
		_add_rect(to_canvas_item, bounds, shadow_color)
		var inner_size := Vector2(maxf(0.0, bounds.size.x - 2.0), maxf(0.0, bounds.size.y - 4.0))
		_add_rect(to_canvas_item, Rect2(bounds.position + Vector2(1.0, 1.0 + shift), inner_size), face_color)
		return
	# Основание остаётся на месте, чтобы при нажатии видимая нижняя грань становилась тоньше.
	_add_polygon(to_canvas_item, _chamfered(bounds, _cut_for(bounds)), shadow_color)
	var compact: bool = bounds.size.y < 36.0
	var depth: float = 3.0 if compact else 5.0
	var rim_width: float = 3.0 if compact else 5.0
	var plate := Rect2(bounds.position + Vector2(0.0, shift), bounds.size - Vector2(0.0, depth))
	var outer_rim := _inset(plate, 1.0, 0.0)
	_add_polygon(to_canvas_item, _chamfered(outer_rim, _cut_for(outer_rim)), rim_color.darkened(0.14))
	var bevel := _inset(plate, 2.0, 0.0)
	_add_polygon(to_canvas_item, _chamfered(bevel, _cut_for(bevel)), rim_color)
	var seam := _inset(plate, rim_width - 1.0, 0.0)
	_add_polygon(to_canvas_item, _chamfered(seam, _cut_for(seam)), shadow_color.lightened(0.12))
	var face := _inset(plate, rim_width, 0.0)
	var face_polygon := _chamfered(face, _cut_for(face))
	_add_polygon(to_canvas_item, face_polygon, face_color)
	if not _draw_surface_texture(to_canvas_item, face_polygon, face):
		_draw_forging(to_canvas_item, face)
	if heat_amount > 0.0:
		_draw_heat(to_canvas_item, face)
	_draw_bevels(to_canvas_item, face)
	if rivets and bounds.size.x >= 90.0 and bounds.size.y >= 36.0:
		_draw_rivets(to_canvas_item, plate, face)

func _draw_surface_texture(target: RID, face_polygon: PackedVector2Array, face: Rect2) -> bool:
	if surface_texture == null:
		return false
	var texture_size: Vector2i = surface_texture.get_size()
	if texture_size.x <= 0 or texture_size.y <= 0:
		return false
	var pixels_per_unit: float = clampf(surface_pixels_per_unit, 1.0, 8.0)
	var tile_size := Vector2(float(texture_size.x) / pixels_per_unit, float(texture_size.y) / pixels_per_unit)
	if tile_size.x <= 0.0 or tile_size.y <= 0.0:
		return false
	var columns: int = maxi(1, ceili(face.size.x / tile_size.x))
	var rows: int = maxi(1, ceili(face.size.y / tile_size.y))
	# Рендер сохраняет исходный масштаб; слишком большую поверхность отдаём ограниченной процедурной ковке.
	if columns * rows > 64:
		return false
	for row: int in range(rows):
		for column: int in range(columns):
			var tile_origin := face.position + Vector2(float(column) * tile_size.x, float(row) * tile_size.y)
			var tile_rect := Rect2(tile_origin, tile_size)
			var tile_polygon := PackedVector2Array([
				tile_rect.position,
				Vector2(tile_rect.end.x, tile_rect.position.y),
				tile_rect.end,
				Vector2(tile_rect.position.x, tile_rect.end.y),
			])
			var clipped_polygons: Array[PackedVector2Array] = Geometry2D.intersect_polygons(face_polygon, tile_polygon)
			for clipped: PackedVector2Array in clipped_polygons:
				if clipped.size() < 3:
					continue
				var uvs := PackedVector2Array()
				for point: Vector2 in clipped:
					uvs.append(Vector2((point.x - tile_origin.x) / tile_size.x, (point.y - tile_origin.y) / tile_size.y))
				var tint := Color(face_color.r * 2.0, face_color.g * 2.0, face_color.b * 2.0, face_color.a)
				RenderingServer.canvas_item_add_polygon(target, clipped, PackedColorArray([tint]), uvs, surface_texture.get_rid())
	return true

func _draw_heat(target: RID, face: Rect2) -> void:
	# Жар остаётся внутри пластины: тёмная окалина под текстом и горячая кромка,
	# без внешнего ореола. Все точки привязаны к face, поэтому нажатие сдвигает и жар.
	var depth: float = minf(13.0, minf(face.size.x * 0.2, face.size.y * 0.42))
	if depth < 1.0:
		return
	var distances: Array[float] = [0.0, depth * 0.14, depth * 0.48, depth]
	var colors: Array[Color] = [
		Color(1.0, 0.48, 0.12, 0.78), Color(0.87, 0.22, 0.035, 0.38),
		Color(0.6, 0.105, 0.02, 0.14), Color(0.6, 0.105, 0.02, 0.0),
	]
	for band: int in range(distances.size() - 1):
		var outer: PackedVector2Array = _heat_contour(_inset(face, distances[band], 0.0))
		var inner: PackedVector2Array = _heat_contour(_inset(face, distances[band + 1], 0.0))
		for index: int in range(outer.size()):
			var next: int = (index + 1) % outer.size()
			var points := PackedVector2Array([outer[index], outer[next], inner[next], inner[index]])
			var shades := PackedColorArray([
				_heat_color(colors[band], outer[index], face),
				_heat_color(colors[band], outer[next], face),
				_heat_color(colors[band + 1], inner[next], face),
				_heat_color(colors[band + 1], inner[index], face),
			])
			RenderingServer.canvas_item_add_polygon(target, points, shades)

func _heat_contour(rect: Rect2) -> PackedVector2Array:
	var corners: PackedVector2Array = _chamfered(rect, _cut_for(rect))
	var points := PackedVector2Array()
	for index: int in range(corners.size()):
		# Четыре участка на длинной стороне дают неровный жар, без мелкого шума.
		var steps: int = 4 if index == 0 or index == 4 else 1
		for step: int in range(steps):
			points.append(corners[index].lerp(corners[(index + 1) % corners.size()], float(step) / float(steps)))
	return points

func _heat_color(color: Color, point: Vector2, face: Rect2) -> Color:
	var x: float = clampf((point.x - face.position.x) / face.size.x, 0.0, 1.0)
	var y: float = clampf((point.y - face.position.y) / face.size.y, 0.0, 1.0)
	var variation: float = 0.74 + 0.16 * sin(x * TAU + 0.65) + 0.1 * cos(x * PI * 3.0 - 0.4)
	color.a *= heat_amount * variation * (0.9 + y * 0.1)
	return color

func _draw_bevels(target: RID, face: Rect2) -> void:
	var cut: float = _cut_for(face)
	# Приглушённые верхняя и левая фаски читают кромку без лакированного блика.
	_add_polygon(target, PackedVector2Array([
		Vector2(face.position.x + cut, face.position.y),
		Vector2(face.end.x - cut, face.position.y),
		Vector2(face.end.x - cut - 1.0, face.position.y + 1.0),
		Vector2(face.position.x + cut + 1.0, face.position.y + 1.0),
	]), edge_color.darkened(0.28))
	_add_polygon(target, PackedVector2Array([
		Vector2(face.position.x, face.position.y + cut),
		Vector2(face.position.x + 1.0, face.position.y + cut + 1.0),
		Vector2(face.position.x + 1.0, face.end.y - cut - 1.0),
		Vector2(face.position.x, face.end.y - cut),
	]), rim_color.lightened(0.08))
	_add_polygon(target, PackedVector2Array([
		Vector2(face.position.x + cut + 1.0, face.end.y - 1.0),
		Vector2(face.end.x - cut - 1.0, face.end.y - 1.0),
		Vector2(face.end.x - cut, face.end.y),
		Vector2(face.position.x + cut, face.end.y),
	]), shadow_color.lightened(0.12))
	_add_polygon(target, PackedVector2Array([
		Vector2(face.end.x - 1.0, face.position.y + cut + 1.0),
		Vector2(face.end.x, face.position.y + cut),
		Vector2(face.end.x, face.end.y - cut),
		Vector2(face.end.x - 1.0, face.end.y - cut - 1.0),
	]), shadow_color)

func _draw_forging(target: RID, face: Rect2) -> void:
	# Локальные ячейки и целочисленный хэш сохраняют одинаковую ковку при каждом кадре.
	var columns: int = maxi(1, int(floor(face.size.x / 11.0)))
	var rows: int = maxi(1, int(floor(face.size.y / 8.0)))
	var cell_total: int = columns * rows
	var stride: int = maxi(1, ceili(float(cell_total) / float(MAX_HAMMER_MARKS)))
	# Перебираем только выбранные ячейки: работа ограничена и у очень широкой кнопки.
	for cell_index: int in range(0, cell_total, stride):
		var row: int = floori(float(cell_index) / float(columns))
		var column: int = cell_index % columns
		var hash: int = _cell_hash(cell_index)
		if hash % 4 == 0:
			continue
		var stagger: int = 4 if row % 2 == 1 else 0
		var center_x: int = int(face.position.x) + column * 11 + stagger + 4 + hash % 3
		var center_y: int = int(face.position.y) + row * 8 + 3 + int(hash / 7) % 3
		var width: int = 5 + int(hash / 13) % 5
		var height: int = 2 + int(hash / 31) % 3
		if hash % 2 == 1:
			var old_width: int = width
			width = height
			height = old_width
		var half_width: int = floori(float(width) * 0.5)
		var half_height: int = floori(float(height) * 0.5)
		if center_x - half_width < face.position.x + 2.0 or center_x + half_width > face.end.x - 2.0:
			continue
		if center_y - half_height < face.position.y + 2.0 or center_y + half_height > face.end.y - 2.0:
			continue
		var mark_rect := Rect2(Vector2(center_x - half_width, center_y - half_height), Vector2(width, height))
		var dent := PackedVector2Array([
			Vector2(center_x - half_width, center_y - half_height),
			Vector2(center_x + half_width, center_y - half_height + hash % 2),
			Vector2(center_x + half_width - 1, center_y + half_height),
			Vector2(center_x - half_width + hash % 2, center_y + half_height - 1),
		])
		var surface_color: Color = face_color.darkened(0.12 if _near_frame(mark_rect, face) else 0.055)
		var facet_color: Color = face_color.lightened(0.08 if _near_frame(mark_rect, face) else 0.035)
		# Смещённая пара граней даёт вмятине рельеф, а низкий контраст бережёт текст.
		_add_polygon(target, dent, surface_color)
		_add_polygon(target, PackedVector2Array([
			Vector2(center_x - half_width + 1, center_y - half_height),
			Vector2(center_x + half_width, center_y - half_height + hash % 2),
			Vector2(center_x, center_y),
		]), facet_color)

func _draw_rivets(target: RID, plate: Rect2, face: Rect2) -> void:
	var rivet_y: int = int(roundf(plate.position.y + plate.size.y * 0.5))
	var rivet_xs: Array[int] = [int(face.position.x + 2.0), int(face.end.x - 3.0)]
	for rivet_x: int in rivet_xs:
		# Гнездо и скошенная головка выглядят как вбитый металл, оставаясь в полях.
		_add_rect(target, Rect2(Vector2(rivet_x - 3, rivet_y - 3), Vector2(6, 6)), shadow_color)
		_add_polygon(target, PackedVector2Array([
			Vector2(rivet_x - 2, rivet_y - 2), Vector2(rivet_x + 1, rivet_y - 2),
			Vector2(rivet_x + 2, rivet_y - 1), Vector2(rivet_x + 2, rivet_y + 1),
			Vector2(rivet_x + 1, rivet_y + 2), Vector2(rivet_x - 2, rivet_y + 2),
		]), rim_color.darkened(0.12))
		_add_polygon(target, PackedVector2Array([
			Vector2(rivet_x - 2, rivet_y - 2), Vector2(rivet_x + 1, rivet_y - 2),
			Vector2(rivet_x, rivet_y - 1), Vector2(rivet_x - 2, rivet_y - 1),
		]), edge_color.darkened(0.36))

func _near_frame(mark: Rect2, face: Rect2) -> bool:
	return mark.position.x < face.position.x + face.size.x * 0.22 or mark.position.x > face.end.x - face.size.x * 0.22 or mark.position.y < face.position.y + face.size.y * 0.25 or mark.position.y > face.end.y - face.size.y * 0.25

func _cell_hash(index: int) -> int:
	var value: int = (index * 1664525 + 1013904223) & 0x7fffffff
	value = ((value ^ (value >> 13)) * 1103515245 + 12345) & 0x7fffffff
	return value ^ (value >> 15)

func _get_draw_rect(rect: Rect2) -> Rect2:
	# Запас покрывает округление координат, но не создаёт внешний ореол.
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
