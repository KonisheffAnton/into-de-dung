class_name BattleBoardCamera
extends RefCounted

const MIN_ZOOM: float = 0.75
const MAX_ZOOM: float = 2.5
const WHEEL_ZOOM_DURATION: float = 0.09

var minimum_zoom: float = MIN_ZOOM
var zoom: float = 1.0
var offset: Vector2 = Vector2.ZERO
var _wheel_target_zoom: float = 1.0
var _wheel_start_zoom: float = 1.0
var _wheel_elapsed: float = 0.0
var _wheel_anchor: Vector2 = Vector2.ZERO
var _wheel_world_anchor: Vector2 = Vector2.ZERO
var _wheel_active: bool = false

func get_transform() -> Transform2D:
	return Transform2D(Vector2(zoom, 0.0), Vector2(0.0, zoom), offset)

func world_to_view(point: Vector2) -> Vector2:
	return point * zoom + offset

func view_to_world(point: Vector2) -> Vector2:
	return (point - offset) / zoom

func zoom_at(value: float, anchor: Vector2) -> void:
	# Нефинитные входы отравили бы все последующие координаты камеры.
	if not is_finite(value) or not _is_finite_vector(anchor):
		return
	cancel_wheel_zoom()
	var world_anchor: Vector2 = view_to_world(anchor)
	zoom = clampf(value, minimum_zoom, MAX_ZOOM)
	# Смещение пересчитывается так, чтобы выбранная точка мира оставалась под курсором.
	offset = anchor - world_anchor * zoom

func wheel_zoom_by(factor: float, anchor: Vector2) -> void:
	if not is_finite(factor) or factor <= 0.0 or factor == 1.0 or not _is_finite_vector(anchor):
		return
	var previous_target := _wheel_target_zoom if _wheel_active else zoom
	var next_target := clampf(previous_target * factor, minimum_zoom, MAX_ZOOM)
	# После крупного шага слабый обратный импульс может оставить цель
	# по прежнюю сторону от видимого масштаба. Начинаем разворот от него.
	if (next_target - zoom) * (factor - 1.0) <= 0.0:
		next_target = clampf(zoom * factor, minimum_zoom, MAX_ZOOM)
	# На общем плане большой карты перерасчёт сотен стыков в каждом промежуточном
	# кадре дороже шага колеса. При пересечении границы сохраняем всю накопленную цель.
	if zoom < MIN_ZOOM or next_target < MIN_ZOOM or zoom == next_target or previous_target == next_target:
		zoom_at(next_target, anchor)
		return
	var world_anchor: Vector2 = view_to_world(anchor)
	# В серии в одну сторону не копим отставание за несколько делений.
	# Точку под новым курсором берём до шага, из показанного преобразования.
	var continuing := (previous_target - zoom) * (factor - 1.0) > 0.0
	_wheel_start_zoom = previous_target if continuing else zoom
	_wheel_target_zoom = next_target
	_wheel_elapsed = 0.0
	_wheel_anchor = anchor
	_wheel_world_anchor = world_anchor
	_wheel_active = true
	# Первый короткий шаг даёт заметный отклик сразу, сохраняя колесо временным переходом.
	advance_wheel_zoom(1.0 / 60.0)

func advance_wheel_zoom(delta: float) -> bool:
	if not _wheel_active or not is_finite(delta) or delta <= 0.0:
		return false
	_wheel_elapsed = minf(_wheel_elapsed + delta, WHEEL_ZOOM_DURATION)
	var progress: float = _wheel_elapsed / WHEEL_ZOOM_DURATION
	# Квадратичный выход быстрее доводит короткий шаг колеса до цели без резкого старта.
	var eased: float = 1.0 - (1.0 - progress) * (1.0 - progress)
	zoom = lerpf(_wheel_start_zoom, _wheel_target_zoom, eased)
	offset = _wheel_anchor - _wheel_world_anchor * zoom
	if _wheel_elapsed >= WHEEL_ZOOM_DURATION:
		zoom = _wheel_target_zoom
		cancel_wheel_zoom()
	return true

func cancel_wheel_zoom() -> void:
	_wheel_active = false
	_wheel_elapsed = 0.0
	_wheel_target_zoom = zoom

func is_wheel_zoom_active() -> bool:
	return _wheel_active

func pan(delta: Vector2) -> void:
	# Отбрасываем некорректный жест, чтобы смещение оставалось пригодным для преобразований.
	if not _is_finite_vector(delta):
		return
	cancel_wheel_zoom()
	offset += delta

func reset() -> void:
	cancel_wheel_zoom()
	zoom = 1.0
	offset = Vector2.ZERO

func recenter_after_resize(old_center: Vector2, new_center: Vector2) -> void:
	# Центры задаются полем; некорректный размер не должен портить runtime-состояние.
	if not _is_finite_vector(old_center) or not _is_finite_vector(new_center):
		return
	# Перенос центра доски уже выполняет поле; камера компенсирует свою долю смещения.
	offset += (new_center - old_center) * (1.0 - zoom)

func _is_finite_vector(value: Vector2) -> bool:
	return is_finite(value.x) and is_finite(value.y)
