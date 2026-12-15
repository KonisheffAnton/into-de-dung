extends RefCounted
class_name BattleVitalsLayout

## Координаты в пикселях экрана. Размер полос и шрифта от масштаба не зависит.
# Дополнительное место нужно у нижних панелей, когда прогноз занимает две строки.
const MAX_SHIFT := 248
const ROW_STEP := 8
const LINE_GAP := 2.0
const LINE_WIDTH := 1.3
const MIN_GAP_SQUARED := LINE_WIDTH * LINE_WIDTH

class Placement:
	var offset := Vector2.ZERO
	var start: Vector2:
		set(value):
			start = value
			bounds = Rect2(start, end - start).abs()
	var bounds: Rect2
	var end: Vector2
	var body: Rect2
	var slot: Rect2
	var bias: int

	func can_shift(shift: Vector2) -> bool:
		return absf(shift.x) <= MAX_SHIFT and absf(shift.y - bias) <= MAX_SHIFT

	func initial_step() -> Vector2:
		var center := body.get_center()
		var radius := minf(center.distance_to(end) * 0.5, minf(body.size.x, body.size.y) * 0.42)
		return center.direction_to(end) * radius


static func arrange(bars: Array[Rect2], groups: Array[Rect2], bodies: Array[Rect2],
		hud: Array[Rect2], screen: Rect2) -> Array[Placement]:
	var obstacles := hud.duplicate()
	var result: Array[Placement] = []
	var moved: Array[Placement] = []
	var footprint := Rect2()
	# Свободные опоры не участвуют в перестановке. Резерв под броню нужен
	# только у выносок, которые могут обмениваться местами.
	for index: int in groups.size():
		var group := groups[index]
		var item := Placement.new()
		item.body = bodies[index]
		item.end = bars[index].get_center()
		item.slot = Rect2(group.position - item.end.round(), group.size)
		result.append(item)
		if _can_stay(index, group, bodies, obstacles, screen):
			obstacles.append(group.grow(2.0))
		else:
			moved.append(item)
			if group == bars[index]: footprint = footprint.merge(item.slot)
	if moved.is_empty(): return result
	var blocked := obstacles.duplicate()
	for body: Rect2 in bodies:
		if body.has_area(): blocked.append(body.grow(1.0))
	blocked.sort_custom(_left_first)
	# Идём от центра группы к краям, чтобы внешние выноски
	# не заняли ближайшие места перед бойцами в глубине.
	var middle := Vector2.ZERO
	for item: Placement in moved: middle += item.end
	middle /= float(moved.size())
	moved.sort_custom(func(a: Placement, b: Placement) -> bool:
		return a.end.distance_squared_to(middle) < b.end.distance_squared_to(middle))
	var links: Array[Placement] = []
	for item: Placement in moved:
		var original := item.slot
		if footprint.encloses(item.slot): item.slot = footprint
		var bar := Rect2(item.end.round() + item.slot.position, item.slot.size)
		# В плотной группе ищем от середины фигуры, иначе все подписи
		# скапливаются под ногами даже при свободном месте над головой.
		var bias := roundi(item.body.get_center().y - bar.get_center().y) if item.body.has_area() else 0
		item.bias = clampi(bias, -96, 0)
		var offset := _place(bar, blocked, screen, item.bias)
		if not offset.is_finite() and item.slot != original:
			item.slot = original
			bar = Rect2(item.end.round() + original.position, original.size)
			offset = _place(bar, blocked, screen, item.bias)
		if not offset.is_finite():
			# В тесном углу сначала сохраняем читаемость соседних групп.
			obstacles.sort_custom(_left_first)
			item.bias = 0
			offset = _place(bar, obstacles, screen, item.bias)
			if not offset.is_finite(): offset = Vector2.ZERO
		if offset != Vector2.ZERO:
			item.offset = offset
			item.end += offset
			links.append(item)
		var taken := Rect2(bar.position + offset, bar.size).grow(2.0)
		blocked.insert(blocked.bsearch_custom(taken, _left_first), taken)
		obstacles.append(taken)
	_untangle(links)
	_choose_starts(links, blocked, screen)
	return result


static func _untangle(links: Array[Placement]) -> void:
	# Переставляем только места одинаковой вместимости. Данные и узлы
	# остаются у своего бойца, занятые прямоугольники не меняются.
	for pass_index: int in links.size():
		var changed := false
		for i: int in links.size():
			var a := links[i]
			var start := a.body.get_center()
			for j: int in range(i + 1, links.size()):
				var b := links[j]
				if a.slot != b.slot: continue
				var other := b.body.get_center()
				if Geometry2D.segment_intersects_segment(start, a.end, other, b.end) == null: continue
				var delta := b.end.round() - a.end.round()
				if not a.can_shift(a.offset + delta) or not b.can_shift(b.offset - delta): continue
				a.end += delta
				b.end -= delta
				a.offset += delta
				b.offset -= delta
				changed = true
		if not changed: break


static func _choose_starts(links: Array[Placement], blocked: Array[Rect2], screen: Rect2) -> void:
	for item: Placement in links:
		item.start = item.body.get_center()
	for item: Placement in links:
		var center := item.body.get_center()
		var step := item.initial_step()
		# На одной вертикали перестановка концов не разводит линии.
		# Сдвигаем начало вдоль границы своей фигуры, сохраняя конец по центру полос.
		var best := -1.0
		for angle: float in [0.0, 0.7, -0.7, 1.3, -1.3]:
			var point := center + step.rotated(angle)
			var gap := _clearance_squared(item, point, item.end, links, best)
			if gap > best:
				item.start = point
				best = gap
			if gap >= LINE_GAP * LINE_GAP: break
		# Подпись с прогнозом может не поместиться в чужой слот.
		# Для оставшегося пересечения ищем свободное место с прямой связью.
		if best < MIN_GAP_SQUARED:
			_relocate(item, links, blocked, screen)


static func _clearance_squared(item: Placement, point: Vector2, end: Vector2, links: Array[Placement], limit: float) -> float:
	var gap := LINE_GAP * LINE_GAP
	var bounds := Rect2(point, end - point).abs().grow(LINE_GAP)
	for other: Placement in links:
		if other == item: continue
		if not bounds.intersects(other.bounds, true): continue
		var pair := Geometry2D.get_closest_points_between_segments(point, end, other.start, other.end)
		gap = minf(gap, pair[0].distance_squared_to(pair[1]))
		if gap <= limit: break
	return gap


static func _relocate(item: Placement, links: Array[Placement], blocked: Array[Rect2], screen: Rect2) -> void:
	var origin := item.end - item.offset
	var bar := Rect2(origin.round() + item.slot.position, item.slot.size)
	var center := item.body.get_center()
	var clear := func(offset: Vector2) -> bool:
		return _clearance_squared(item, center, origin + offset, links, MIN_GAP_SQUARED) > MIN_GAP_SQUARED
	# Собственное место можно занять частично при сдвиге.
	var previous := Rect2(bar.position + item.offset, bar.size).grow(2.0)
	blocked.erase(previous)
	var offset := _place(bar, blocked, screen, item.bias, clear)
	if not offset.is_finite():
		blocked.insert(blocked.bsearch_custom(previous, _left_first), previous)
		return
	item.offset = offset
	item.end = origin + offset
	item.start = center + item.initial_step()
	var taken := Rect2(bar.position + offset, bar.size).grow(2.0)
	blocked.insert(blocked.bsearch_custom(taken, _left_first), taken)


static func _can_stay(index: int, bar: Rect2, bodies: Array[Rect2], obstacles: Array[Rect2], screen: Rect2) -> bool:
	if not screen.encloses(bar): return false
	for i: int in bodies.size():
		if i != index and bodies[i].has_area() and bar.intersects(bodies[i]): return false
	for rect: Rect2 in obstacles:
		if rect.intersects(bar): return false
	return true


static func _left_first(a: Rect2, b: Rect2) -> bool:
	return a.position.x < b.position.x


static func _place(bar: Rect2, blocked: Array[Rect2], screen: Rect2, bias: int,
		clear: Callable = Callable()) -> Vector2:
	# На каждой высоте идём слева направо по занятым интервалам. Проверяем
	# сразу весь свободный промежуток, а не каждый шаг по горизонтали.
	var left := maxf(-MAX_SHIFT, ceilf(screen.position.x - bar.position.x))
	var right := minf(MAX_SHIFT, floorf(screen.end.x - bar.end.x))
	if left > right: return Vector2.INF
	var best := Vector2.INF
	var distance := INF
	for row: int in 1 + 2 * (MAX_SHIFT / ROW_STEP):
		var delta := ((row + 1) >> 1) * ROW_STEP * (1 if row % 2 != 0 else -1)
		if delta * delta >= distance: break
		var dy := delta + bias
		var top := bar.position.y + dy
		var bottom := bar.end.y + dy
		if top < screen.position.y or bottom > screen.end.y: continue
		var start := left
		for rect: Rect2 in blocked:
			if rect.position.y >= bottom or rect.end.y <= top: continue
			if rect.end.x <= bar.position.x + start: continue
			var stop := floorf(rect.position.x - bar.end.x)
			if stop >= right: break
			if start <= stop:
				if stop >= 0.0 and clear.is_null(): break
				var dx := clampf(0.0, start, stop)
				if not clear.is_null() and dx * dx + delta * delta < distance:
					dx = _clear_x(start, stop, dy, clear)
				var cost := dx * dx + delta * delta
				if cost < distance:
					distance = cost
					best = Vector2(dx, dy)
			start = ceilf(rect.end.x - bar.position.x)
			if start > right: break
		if start > right: continue
		var dx := clampf(0.0, start, right)
		if not clear.is_null() and dx * dx + delta * delta < distance:
			dx = _clear_x(start, right, dy, clear)
		var cost := dx * dx + delta * delta
		if cost < distance:
			distance = cost
			best = Vector2(dx, dy)
	return best


static func _clear_x(left: float, right: float, y: float, clear: Callable) -> float:
	# Если ближайшая точка в просвете занята линией, пробуем соседние
	# с тем же шагом, что по вертикали, и обязательно обе границы.
	var x := clampf(0.0, left, right)
	if clear.call(Vector2(x, y)): return x
	var lower := x
	var upper := x
	while lower > left or upper < right:
		if lower > left:
			lower = maxf(left, lower - ROW_STEP)
			if clear.call(Vector2(lower, y)): return lower
		if upper < right:
			upper = minf(right, upper + ROW_STEP)
			if clear.call(Vector2(upper, y)): return upper
	return INF
