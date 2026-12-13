extends RefCounted
class_name BattleVitalsLayout

## Координаты в пикселях экрана. Размер полос и шрифта от масштаба не зависит.
const MAX_SHIFT := 184
const ROW_STEP := 8

static func arrange(bars: Array[Rect2], bodies: Array[Rect2], hud: Array[Rect2], screen: Rect2) -> Array[Vector2]:
	var obstacles := hud.duplicate()
	var offsets: Array[Vector2] = []
	# Сначала закрепляем все свободные опоры. Иначе чужая выноска может
	# занять место бойца, которому сдвиг вообще не требовался.
	for index: int in bars.size():
		var bar := bars[index]
		if _can_stay(index, bar, bodies, obstacles, screen):
			offsets.append(Vector2.ZERO)
			obstacles.append(bar.grow(2.0))
		else:
			offsets.append(Vector2.INF)
	var blocked := obstacles.duplicate()
	for body: Rect2 in bodies:
		if body.has_area(): blocked.append(body.grow(1.0))
	blocked.sort_custom(_left_first)
	for index: int in bars.size():
		if offsets[index] == Vector2.ZERO: continue
		var bar := bars[index]
		# В плотной группе ищем от середины фигуры, иначе все подписи
		# скапливаются под ногами даже при свободном месте над головой.
		var bias := roundi(bodies[index].get_center().y - bar.get_center().y) if bodies[index].has_area() else 0
		var offset := _place(bar, blocked, screen, clampi(bias, -96, 0))
		if not offset.is_finite():
			# В тесном углу сначала сохраняем читаемость соседних групп.
			obstacles.sort_custom(_left_first)
			offset = _place(bar, obstacles, screen, 0)
			if not offset.is_finite(): offset = Vector2.ZERO
		offsets[index] = offset
		var taken := Rect2(bar.position + offset, bar.size).grow(2.0)
		blocked.insert(blocked.bsearch_custom(taken, _left_first), taken)
		obstacles.append(taken)
	return offsets


static func _can_stay(index: int, bar: Rect2, bodies: Array[Rect2], obstacles: Array[Rect2], screen: Rect2) -> bool:
	if not screen.encloses(bar): return false
	for i: int in bodies.size():
		if i != index and bodies[i].has_area() and bar.intersects(bodies[i]): return false
	for rect: Rect2 in obstacles:
		if rect.intersects(bar): return false
	return true


static func _left_first(a: Rect2, b: Rect2) -> bool:
	return a.position.x < b.position.x


static func _place(bar: Rect2, blocked: Array[Rect2], screen: Rect2, bias: int) -> Vector2:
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
				if stop >= 0.0: break
				var cost := stop * stop + delta * delta
				if cost < distance:
					distance = cost
					best = Vector2(stop, dy)
			start = ceilf(rect.end.x - bar.position.x)
			if start > right: break
		if start > right: continue
		var dx := clampf(0.0, start, right)
		var cost := dx * dx + delta * delta
		if cost < distance:
			distance = cost
			best = Vector2(dx, dy)
	return best
