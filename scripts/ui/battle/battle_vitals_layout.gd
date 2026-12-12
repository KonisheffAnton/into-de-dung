extends RefCounted
class_name BattleVitalsLayout

## Смещения в пикселях только для общего плана. Ширину и цифры полос не меняем.
static var _offsets: Array[Vector2] = []

static func arrange(bars: Array[Rect2], feet: Array[Vector2], screen: Rect2, scale: float) -> Array[Vector2]:
	if _offsets.is_empty():
		for y: int in range(-12, 13):
			for x: int in range(-10, 11):
				_offsets.append(Vector2(x * 13, y * 10))
		_offsets.sort_custom(_nearer)
	var blocked: Array[Rect2] = []
	# Запас под фигуру зависит от камеры, но не от колебания силуэта в idle.
	var half_width := ceilf(34.0 * scale)
	var height := ceilf(68.0 * scale)
	for foot: Vector2 in feet:
		blocked.append(Rect2(foot - Vector2(half_width, height), Vector2(half_width * 2.0, height)))
	var offsets: Array[Vector2] = []
	for bar: Rect2 in bars:
		var offset := _place(bar, feet[offsets.size()], blocked, screen)
		offsets.append(offset)
		blocked.append(Rect2(bar.position + offset, bar.size).grow(2.0))
	return offsets


static func _nearer(a: Vector2, b: Vector2) -> bool:
	if a.length_squared() != b.length_squared(): return a.length_squared() < b.length_squared()
	if a.y != b.y: return a.y > b.y
	return a.x < b.x


static func _place(bar: Rect2, foot: Vector2, blocked: Array[Rect2], screen: Rect2) -> Vector2:
	var keep_visible := screen.encloses(bar)
	var fallback := Vector2.ZERO
	var found := false
	for index: int in _offsets.size() + 1:
		# В тесной группе ищем короткую выноску от самой фигуры.
		var offset := _offsets[index - 1] - Vector2(0, 20) if index > 0 else Vector2.ZERO
		var candidate := Rect2(bar.position + offset, bar.size)
		if keep_visible and not screen.encloses(candidate): continue
		var free := true
		for rect: Rect2 in blocked:
			if candidate.intersects(rect):
				free = false
				break
		if not free: continue
		if not found:
			fallback = offset
			found = true
		if offset == Vector2.ZERO: return offset
		if offset.length_squared() > fallback.length_squared() + 2500.0: break
		# По возможности не проводим линию за чужой полосой.
		var line := Rect2(foot, Vector2.ZERO).expand(candidate.get_center()).grow(0.5)
		for obstacle: Rect2 in blocked:
			if obstacle.intersects(line) and not obstacle.grow(1.0).has_point(foot):
				free = false
				break
		if free: return offset
	# В тесном окне не прячем данные и не уводим их на другой конец поля.
	return fallback
