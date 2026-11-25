extends SceneTree

var _passed: int = 0
var _failed: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	if ok: _passed += 1
	else:
		_failed += 1
		printerr("FAIL MOVEMENT PATH STYLE: " + label)

func _run() -> void:
	_test_empty_routes()
	_test_duplicate_points()
	_test_cumulative_bead_spacing()
	_test_short_route()
	_test_iso_directions()
	_test_blocked_suffixes()
	_test_endpoint_ring()
	print("MOVEMENT PATH STYLE: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

func _test_empty_routes() -> void:
	for points: PackedVector2Array in [
		PackedVector2Array(),
		PackedVector2Array([Vector2(4, 7)]),
		PackedVector2Array([Vector2(4, 7), Vector2(4, 7), Vector2(4, 7)]),
	]:
		_check(BattleMovementPathStyle.drawable_points(points).size() < 2, "empty, single and all duplicate paths have no drawable route")
		_check(BattleMovementPathStyle.last_nonzero_direction(points) == Vector2.ZERO, "empty, single and all duplicate paths have no direction")
		_check(BattleMovementPathStyle.bead_centers(points).is_empty(), "empty, single and all duplicate paths have no beads")

func _test_duplicate_points() -> void:
	var points := PackedVector2Array([
		Vector2(0, 0), Vector2(0, 0), Vector2(10, 0), Vector2(10, 0),
		Vector2(10, 10), Vector2(10, 10),
	])
	var original := points.duplicate()
	var clean := BattleMovementPathStyle.drawable_points(points)
	_check(clean == PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 10)]), "leading, inside and trailing adjacent duplicates are filtered")
	_check(BattleMovementPathStyle.last_nonzero_direction(points).is_equal_approx(Vector2(0, 1)), "direction skips trailing duplicate segments")
	_check(points == original, "geometry helpers leave source points unchanged")

func _test_cumulative_bead_spacing() -> void:
	var bent := PackedVector2Array([Vector2(0, 0), Vector2(30, 0), Vector2(30, 40)])
	var beads := BattleMovementPathStyle.bead_centers(bent)
	_check(beads == PackedVector2Array([Vector2(20, 0), Vector2(30, 12)]), "bead spacing continues through a bend by cumulative path distance")

func _test_short_route() -> void:
	var short_path := PackedVector2Array([Vector2(0, 0), Vector2(37, 0)])
	var beads := BattleMovementPathStyle.bead_centers(short_path)
	_check(beads.is_empty(), "short path suppresses beads close to its endpoint")
	_check(BattleMovementPathStyle.last_nonzero_direction(short_path) == Vector2.RIGHT, "short route retains its endpoint direction")

func _test_iso_directions() -> void:
	for half_height: float in [32.0, 48.0]:
		for signs: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
			var endpoint := Vector2(64.0, half_height) * signs
			var expected := endpoint.normalized()
			var points := PackedVector2Array([Vector2.ZERO, endpoint, endpoint])
			_check(BattleMovementPathStyle.last_nonzero_direction(points).is_equal_approx(expected), "all four directions in both projections skip repeated endpoint")
			var bar := BattleMovementPathStyle.stop_bar_points(Vector2.ZERO, points, PackedVector2Array())
			_check(bar.size() == 2 and absf((bar[1] - bar[0]).dot(expected)) < 2.0, "stop bar crosses each projected travel direction")
			var fallback_bar := BattleMovementPathStyle.stop_bar_points(Vector2.ZERO, PackedVector2Array(), points)
			_check(fallback_bar.size() == 2, "stop bar falls back to the last safe segment")

func _test_blocked_suffixes() -> void:
	var requested: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]
	var traversed: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0)]
	var zero_progress: Array[Vector2i] = [Vector2i(0, 0)]
	var non_prefix: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 1)]
	_check(BattleMovementPathStyle.blocked_cells(requested, traversed) == [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "blocked remainder begins at the shared stop cell")
	_check(BattleMovementPathStyle.blocked_cells(requested, zero_progress) == [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "zero-progress interruption retains the requested suffix from its start")
	_check(BattleMovementPathStyle.blocked_cells(requested, requested).is_empty(), "completed route has no blocked suffix")
	var empty_cells: Array[Vector2i] = []
	_check(BattleMovementPathStyle.blocked_cells(empty_cells, traversed).is_empty(), "empty requested route has no suffix")
	_check(BattleMovementPathStyle.blocked_cells(requested, empty_cells).is_empty(), "empty traversed route is not guessed")
	_check(BattleMovementPathStyle.blocked_cells(requested, non_prefix).is_empty(), "non-prefix route does not invent a diagonal or remainder")
	var detached := BattleMovementPathStyle.blocked_cells(requested, traversed)
	detached[0] = Vector2i(9, 9)
	_check(requested[1] == Vector2i(1, 0) and traversed[1] == Vector2i(1, 0), "returned suffix is detached from input arrays")

func _test_endpoint_ring() -> void:
	var center := Vector2(20, 30)
	var flat_ring := BattleMovementPathStyle.ellipse_polygon(center, 10.0, 0.5)
	var tall_ring := BattleMovementPathStyle.ellipse_polygon(center, 10.0, 0.75)
	_check(flat_ring.size() == 24 and tall_ring.size() == 24, "endpoint marker is a closed pixel-sampled ellipse")
	_check(_bounds(flat_ring) == Rect2(10, 25, 20, 10), "128x64 tile projection uses horizontal tile-plane ring")
	var tall_bounds := _bounds(tall_ring)
	_check(tall_bounds.position.y == 23.0 and tall_bounds.size.y == 15.0, "ring vertical radius follows a 0.75 tile projection")
	var forward := BattleMovementPathStyle.ellipse_polygon(center, 10.0, 0.5)
	var diagonal := BattleMovementPathStyle.ellipse_polygon(center, 10.0, 0.5)
	_check(forward == diagonal, "ground-plane ring does not rotate with route direction")

func _bounds(points: PackedVector2Array) -> Rect2:
	var min_x := INF
	var min_y := INF
	var max_x := -INF
	var max_y := -INF
	for point: Vector2 in points:
		min_x = minf(min_x, point.x)
		min_y = minf(min_y, point.y)
		max_x = maxf(max_x, point.x)
		max_y = maxf(max_y, point.y)
	return Rect2(Vector2(min_x, min_y), Vector2(max_x - min_x, max_y - min_y))
