extends RefCounted
class_name BattleVitalsLayout

## Координаты в пикселях экрана. Размер полос и шрифта от масштаба не зависит.
# Дополнительное место нужно у нижних панелей, когда прогноз занимает две строки.
const MAX_SHIFT := 248
const ROW_STEP := 8
# Чуть больше полуширины линии, чтобы её край не попадал под рамку.
const LINK_MARGIN := 1.0
const MAX_CLEAR_PASSES := 8
const EXTRA_SHIFT := 80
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
	var group: Rect2

	func placed_group() -> Rect2:
		return Rect2(group.position + offset, group.size)

	func body_points() -> Array[Vector2]:
		var center := body.get_center()
		var step := body.size * 0.44
		return [center + step, center - step, center + Vector2(-step.x, step.y), center + Vector2(step.x, -step.y)]

	func can_shift(shift: Vector2) -> bool:
		return absf(shift.x) <= MAX_SHIFT and absf(shift.y - bias) <= MAX_SHIFT

	func initial_step() -> Vector2:
		var center := body.get_center()
		var radius := minf(center.distance_to(end) * 0.5, minf(body.size.x, body.size.y) * 0.42)
		return center.direction_to(end) * radius


static func arrange(bars: Array[Rect2], groups: Array[Rect2], bodies: Array[Rect2],
		hud: Array[Rect2], screen: Rect2) -> Array[Placement]:
	# В тесном строю тупик иногда задаётся порядком занятия мест. Пробуем
	# сначала обычный порядок, затем приоритет вдоль каждой оси экрана.
	var best: Array[Placement] = []
	var fewest := -1
	for weight: Vector2 in [Vector2.ONE, Vector2(2, 1), Vector2(1, 2), Vector2(4, 1), Vector2(1, 4)]:
		var result := _arrange(bars, groups, bodies, hud, screen, weight)
		if result.size() != bars.size(): continue
		var conflicts := _conflicts(result)
		if conflicts == 0: return result
		if fewest < 0 or conflicts < fewest:
			fewest = conflicts
			best = result
	return best


static func _arrange(bars: Array[Rect2], groups: Array[Rect2], bodies: Array[Rect2],
		hud: Array[Rect2], screen: Rect2, weight: Vector2) -> Array[Placement]:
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
		item.group = group
		item.end = bars[index].get_center()
		item.slot = Rect2(group.position - item.end.round(), group.size)
		result.append(item)
		# На повторном проходе крупные подписи тоже могут менять место.
		if (weight == Vector2.ONE or group == bars[index]) and _can_stay(index, group, bodies, obstacles, screen):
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
		return ((a.end - middle) * weight).length_squared() < ((b.end - middle) * weight).length_squared())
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
			# Повторный порядок не должен ухудшать видимость самих полос.
			if weight != Vector2.ONE: return []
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
	# У нижней панели первыми могут понадобиться места последнему ряду.
	# Меняем лишь обход, порядок выдачи остаётся привязан к бойцам.
	var order: Array[Placement] = result
	if weight.y > weight.x:
		order = result.duplicate()
		order.reverse()
	_free_links(order, links, bodies, hud, screen, weight != Vector2.ONE)
	return result


static func _free_links(items: Array[Placement], links: Array[Placement], bodies: Array[Rect2],
		hud: Array[Rect2], screen: Rect2, retry: bool) -> void:
	# После обмена местами нужен только фактический размер групп. Отрезки
	# соседей резервируем целиком, чтобы новое место не закрыло другой путь.
	var occupied: Array[Rect2] = []
	for pass_index: int in MAX_CLEAR_PASSES:
		var changed := false
		for item: Placement in items:
			var rect := item.placed_group().grow(LINK_MARGIN)
			for line: Placement in links:
				if item == line or not _hits(line, rect): continue
				if occupied.is_empty(): occupied = _obstacles(items, links, bodies, hud)
				# Если мешающую группу зажали соседи, меняем положение
				# группы, к которой ведёт сама закрытая линия.
				if _pivot(line, items, links, occupied):
					changed = true
				elif _adjust(item, links, occupied, screen, Rect2(), retry):
					if not links.has(item): links.append(item)
					changed = true
				elif _adjust(line, links, occupied, screen, rect, retry):
					changed = true
				break
		if not changed: break


static func _obstacles(items: Array[Placement], links: Array[Placement],
		bodies: Array[Rect2], hud: Array[Rect2]) -> Array[Rect2]:
	var occupied := hud.duplicate()
	for body: Rect2 in bodies:
		if body.has_area(): occupied.append(body.grow(1.0))
	for group: Placement in items: occupied.append(group.placed_group().grow(2.0))
	for link: Placement in links: occupied.append(link.bounds.grow(LINK_MARGIN))
	occupied.sort_custom(_left_first)
	return occupied


static func _pivot(line: Placement, items: Array[Placement], links: Array[Placement], occupied: Array[Rect2]) -> bool:
	for point: Vector2 in line.body_points():
		var allowed := true
		for other: Placement in items:
			if other != line and _through(point, line.end, other.placed_group().grow(LINK_MARGIN)):
				allowed = false
				break
		if not allowed or _clearance_squared(line, point, line.end, links, MIN_GAP_SQUARED) <= MIN_GAP_SQUARED: continue
		occupied.erase(line.bounds.grow(LINK_MARGIN))
		line.start = point
		var area := line.bounds.grow(LINK_MARGIN)
		occupied.insert(occupied.bsearch_custom(area, _left_first), area)
		return true
	return false


static func _adjust(item: Placement, links: Array[Placement], occupied: Array[Rect2],
		screen: Rect2, avoid: Rect2, retry: bool) -> bool:
	var original := item.placed_group()
	occupied.erase(original.grow(2.0))
	if item.offset != Vector2.ZERO: occupied.erase(item.bounds.grow(LINK_MARGIN))
	var local := item.group.grow(MAX_SHIFT + (EXTRA_SHIFT if retry else 0))
	local.position.y += item.bias
	var points := item.body_points()
	points.push_front(item.start if item.offset != Vector2.ZERO else item.body.get_center())
	var clear := func(off: Vector2) -> bool:
		if off == Vector2.ZERO or item.offset + off == Vector2.ZERO: return false
		return _anchor(item, item.end + off, links, points, avoid).is_finite()
	var delta := _place(original, occupied, local.intersection(screen), 0, clear, true)
	if delta.is_finite():
		item.offset += delta
		item.end += delta
		item.start = _anchor(item, item.end, links, points, avoid)
	if item.offset != Vector2.ZERO:
		var bounds := item.bounds.grow(LINK_MARGIN)
		occupied.insert(occupied.bsearch_custom(bounds, _left_first), bounds)
	var taken := item.placed_group().grow(2.0)
	occupied.insert(occupied.bsearch_custom(taken, _left_first), taken)
	return delta.is_finite()


static func _anchor(item: Placement, target: Vector2, links: Array[Placement],
		points: Array[Vector2], avoid: Rect2) -> Vector2:
	for point: Vector2 in points:
		if avoid.has_area() and _through(point, target, avoid): continue
		if _clearance_squared(item, point, target, links, MIN_GAP_SQUARED) > MIN_GAP_SQUARED:
			return point
	return Vector2.INF


static func _conflicts(items: Array[Placement]) -> int:
	var count := 0
	for item: Placement in items:
		var rect := item.placed_group().grow(LINK_MARGIN)
		for line: Placement in items:
			if item == line or line.offset == Vector2.ZERO: continue
			if _hits(line, rect): count += 1
			if item.offset != Vector2.ZERO and item.bounds.intersects(line.bounds, true):
				var pair := Geometry2D.get_closest_points_between_segments(item.start, item.end, line.start, line.end)
				# При нехватке места в первую очередь сохраняем разделение самих линий.
				if pair[0].distance_squared_to(pair[1]) < MIN_GAP_SQUARED: count += items.size() * items.size()
	return count


static func _hits(line: Placement, rect: Rect2) -> bool:
	return line.bounds.intersects(rect, true) and _through(line.start, line.end, rect)


static func _through(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	# После проверки по X и Y остаётся разделяющая ось поперёк линии.
	if not Rect2(a, b - a).abs().intersects(rect, true): return false
	var normal := (b - a).orthogonal()
	return absf((a + b - rect.position - rect.end).dot(normal)) <= rect.size.dot(normal.abs())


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
		clear: Callable = Callable(), quick: bool = false) -> Vector2:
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
					dx = _clear_x(start, stop, dy, clear, quick)
				var cost := dx * dx + delta * delta
				if cost < distance:
					distance = cost
					best = Vector2(dx, dy)
			start = ceilf(rect.end.x - bar.position.x)
			if start > right: break
		if start > right: continue
		var dx := clampf(0.0, start, right)
		if not clear.is_null() and dx * dx + delta * delta < distance:
			dx = _clear_x(start, right, dy, clear, quick)
		var cost := dx * dx + delta * delta
		if cost < distance:
			distance = cost
			best = Vector2(dx, dy)
	return best


static func _clear_x(left: float, right: float, y: float, clear: Callable, quick: bool) -> float:
	# Если ближайшая точка в просвете занята линией, пробуем соседние
	# с тем же шагом, что по вертикали, и обязательно обе границы.
	var x := clampf(0.0, left, right)
	if clear.call(Vector2(x, y)): return x
	# При переносе из-за перекрытия ищем среди ближайшей точки и краёв,
	# иначе в плотной группе пришлось бы перебирать сотни смещений.
	if quick:
		if left != x and clear.call(Vector2(left, y)): return left
		if right != x and clear.call(Vector2(right, y)): return right
		return INF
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
