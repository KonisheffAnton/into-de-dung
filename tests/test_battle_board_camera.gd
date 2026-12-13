extends SceneTree

const CameraScript = preload("res://scripts/demo/battle_board_camera.gd")

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	call_deferred("_run")

func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BATTLE BOARD CAMERA: " + label)

func _run() -> void:
	_test_transform_roundtrip()
	_test_zoom_clamps_and_anchor()
	_test_pan_and_nonfinite_inputs()
	_test_reset_and_recenter()
	_test_wheel_zoom_progress_and_cancel()
	_test_wheel_direction_reversals()
	print("BATTLE BOARD CAMERA RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _test_transform_roundtrip() -> void:
	var camera: BattleBoardCamera = CameraScript.new()
	camera.zoom = 1.75
	camera.offset = Vector2(23.0, -41.0)
	var world_point: Vector2 = Vector2(-8.5, 102.25)
	var view_point: Vector2 = camera.world_to_view(world_point)
	check(camera.view_to_world(view_point).is_equal_approx(world_point), "world/view conversion roundtrip")
	check(camera.get_transform() * world_point == view_point, "transform matches conversion")

func _test_zoom_clamps_and_anchor() -> void:
	var camera: BattleBoardCamera = CameraScript.new()
	camera.zoom = 1.0
	camera.offset = Vector2(13.0, -7.0)
	var anchor: Vector2 = Vector2(120.0, 75.0)
	var world_anchor: Vector2 = camera.view_to_world(anchor)
	camera.zoom_at(0.1, anchor)
	check(is_equal_approx(camera.zoom, 0.75), "zoom clamps to minimum")
	check(camera.world_to_view(world_anchor).is_equal_approx(anchor), "minimum zoom preserves cursor world point")
	camera.zoom_at(9.0, anchor)
	check(is_equal_approx(camera.zoom, 2.5), "zoom clamps to maximum")
	check(camera.world_to_view(world_anchor).is_equal_approx(anchor), "maximum zoom preserves cursor world point")

func _test_pan_and_nonfinite_inputs() -> void:
	var camera: BattleBoardCamera = CameraScript.new()
	camera.pan(Vector2(4.0, -6.0))
	check(camera.offset == Vector2(4.0, -6.0), "pan applies finite delta")
	camera.zoom_at(2.0, Vector2(30.0, 40.0))
	var old_zoom: float = camera.zoom
	var old_offset: Vector2 = camera.offset
	camera.zoom_at(INF, Vector2.ZERO)
	camera.zoom_at(1.5, Vector2(NAN, 0.0))
	camera.pan(Vector2(INF, 0.0))
	camera.pan(Vector2(0.0, NAN))
	camera.recenter_after_resize(Vector2.ZERO, Vector2(INF, 0.0))
	check(camera.zoom == old_zoom and camera.offset == old_offset, "non-finite inputs ignored")

func _test_reset_and_recenter() -> void:
	var camera: BattleBoardCamera = CameraScript.new()
	camera.zoom = 2.0
	camera.offset = Vector2(10.0, 15.0)
	camera.recenter_after_resize(Vector2(20.0, 30.0), Vector2(60.0, 50.0))
	check(camera.offset.is_equal_approx(Vector2(-30.0, -5.0)), "resize recenters camera contribution")
	camera.reset()
	check(is_equal_approx(camera.zoom, 1.0) and camera.offset == Vector2.ZERO, "reset restores defaults")

func _test_wheel_zoom_progress_and_cancel() -> void:
	var camera: BattleBoardCamera = CameraScript.new()
	var anchor: Vector2 = Vector2(145.0, 83.0)
	var world_anchor: Vector2 = camera.view_to_world(anchor)
	camera.wheel_zoom_by(1.1, anchor)
	var first_zoom: float = camera.zoom
	var first_step_fraction: float = (first_zoom - 1.0) / 0.1
	check(first_step_fraction >= 0.25 and first_step_fraction <= 0.50, "first wheel step advances 25 to 50 percent immediately")
	check(camera.world_to_view(world_anchor).is_equal_approx(anchor), "intermediate wheel transform preserves anchor")
	var moved_anchor: Vector2 = Vector2(212.0, 49.0)
	camera.wheel_zoom_by(1.1, anchor)
	check(camera.zoom > first_zoom and camera.world_to_view(world_anchor).is_equal_approx(anchor), "rapid wheel accumulates target and retains anchor")
	var moved_world_anchor: Vector2 = camera.view_to_world(moved_anchor)
	camera.wheel_zoom_by(1.1, moved_anchor)
	check(camera.zoom > first_zoom and camera.world_to_view(moved_world_anchor).is_equal_approx(moved_anchor), "cursor change retargets the anchor while accumulating")
	var reverse_anchor: Vector2 = Vector2(90.0, 164.0)
	var reverse_world_anchor: Vector2 = camera.view_to_world(reverse_anchor)
	camera.wheel_zoom_by(1.0 / 1.1, reverse_anchor)
	check(camera.zoom < 1.331 and camera.world_to_view(reverse_world_anchor).is_equal_approx(reverse_anchor), "direction reversal follows the new cursor anchor")
	var reverse_zoom: float = camera.zoom
	check(reverse_zoom > first_zoom, "reverse wheel retains accumulated target")
	for index: int in 3: camera.advance_wheel_zoom(0.02)
	camera.advance_wheel_zoom(0.013)
	check(camera.is_wheel_zoom_active(), "wheel remains active before 0.09 second duration")
	camera.advance_wheel_zoom(0.002)
	check(not camera.is_wheel_zoom_active(), "wheel ends at 0.09 second duration")
	check(is_equal_approx(camera.zoom, 1.21), "wheel animation settles at accumulated reverse target")
	var settled_zoom: float = camera.zoom
	for index: int in 10: camera.advance_wheel_zoom(0.02)
	check(is_equal_approx(camera.zoom, settled_zoom), "settled wheel has no animation tail")
	camera.wheel_zoom_by(1.2, anchor)
	camera.pan(Vector2(5.0, 0.0))
	var panned_zoom: float = camera.zoom
	for index: int in 10: camera.advance_wheel_zoom(0.02)
	check(is_equal_approx(camera.zoom, panned_zoom), "pan cancels pending wheel zoom")
	camera.wheel_zoom_by(1.2, anchor)
	camera.reset()
	for index: int in 10: camera.advance_wheel_zoom(0.02)
	check(is_equal_approx(camera.zoom, 1.0) and camera.offset == Vector2.ZERO, "reset cancels pending wheel zoom")
	camera.minimum_zoom = 0.32
	camera.zoom_at(0.5, anchor)
	camera.wheel_zoom_by(1.5, anchor)
	check(is_equal_approx(camera.zoom, 0.75) and not camera.advance_wheel_zoom(0.02), "overview wheel reaches 75 percent immediately")
	camera.wheel_zoom_by(1.1, anchor)
	check(camera.zoom > 0.75 and camera.zoom < 0.825, "wheel interpolates from 75 percent in regular range")
	camera.wheel_zoom_by(0.8, anchor)
	check(is_equal_approx(camera.zoom, 0.66) and not camera.advance_wheel_zoom(0.02), "crossing into overview keeps accumulated target without a tail")
	check(camera.world_to_view(anchor).is_equal_approx(anchor), "overview crossing keeps the same world anchor")
	var active_before_invalid: bool = camera.is_wheel_zoom_active()
	var zoom_before_invalid: float = camera.zoom
	var offset_before_invalid: Vector2 = camera.offset
	camera.wheel_zoom_by(NAN, anchor)
	camera.wheel_zoom_by(INF, anchor)
	camera.wheel_zoom_by(0.0, anchor)
	camera.wheel_zoom_by(-1.0, anchor)
	camera.wheel_zoom_by(1.1, Vector2(NAN, 0.0))
	check(camera.is_wheel_zoom_active() == active_before_invalid and camera.zoom == zoom_before_invalid and camera.offset == offset_before_invalid, "invalid wheel values leave camera state unchanged")

func _test_wheel_direction_reversals() -> void:
	var camera: BattleBoardCamera = CameraScript.new()
	var anchor: Vector2 = Vector2(173.0, 96.0)
	var world_anchor: Vector2 = camera.view_to_world(anchor)
	var previous_zoom: float = camera.zoom
	for factor: float in [1.1, 1.1, 1.1, 1.0 / 1.1]:
		camera.wheel_zoom_by(factor, anchor)
		check((factor > 1.0 and camera.zoom > previous_zoom) or (factor < 1.0 and camera.zoom < previous_zoom), "rapid sequence advances immediately in requested direction")
		check(camera.world_to_view(world_anchor).is_equal_approx(anchor), "rapid up sequence keeps cursor world point fixed")
		previous_zoom = camera.zoom
	# Завершаем серию явно, чтобы проверять накопленную цель, а не время ОС.
	camera.advance_wheel_zoom(BattleBoardCamera.WHEEL_ZOOM_DURATION)
	check(is_equal_approx(camera.zoom, 1.21), "three up and one down settle at 1.21 without a tail")
	check(not camera.is_wheel_zoom_active(), "reversed rapid sequence has no animation tail")

	camera.zoom_at(1.5, anchor)
	previous_zoom = camera.zoom
	for factor: float in [1.0 / 1.1, 1.0 / 1.1, 1.0 / 1.1, 1.1]:
		camera.wheel_zoom_by(factor, anchor)
		check((factor > 1.0 and camera.zoom > previous_zoom) or (factor < 1.0 and camera.zoom < previous_zoom), "ordinary impulses immediately follow each requested direction from 1.5")
		check(camera.world_to_view(world_anchor).is_equal_approx(anchor), "ordinary direction reversal keeps cursor world point fixed")
		previous_zoom = camera.zoom
	camera.advance_wheel_zoom(BattleBoardCamera.WHEEL_ZOOM_DURATION)
	check(is_equal_approx(camera.zoom, 1.5 / 1.21) and not camera.is_wheel_zoom_active(), "ordinary reversed sequence settles without a tail")

	camera.reset()
	camera.wheel_zoom_by(1.8, anchor)
	var shown_before_reverse: float = camera.zoom
	camera.wheel_zoom_by(0.98, anchor)
	var shown_after_reverse: float = camera.zoom
	check(shown_after_reverse < shown_before_reverse, "fractional reverse immediately moves away from shown scale despite farther pending target")
	check(camera.world_to_view(world_anchor).is_equal_approx(anchor), "fractional reverse keeps cursor world point fixed")
	camera.advance_wheel_zoom(BattleBoardCamera.WHEEL_ZOOM_DURATION)
	check(is_equal_approx(camera.zoom, shown_before_reverse * 0.98), "fractional reverse settles at shown scale times 0.98 without changing direction")
	check(not camera.is_wheel_zoom_active(), "fractional reverse has no animation tail")
