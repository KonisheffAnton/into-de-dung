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
	_test_tip_geometry()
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
			var nose := BattleMovementPathStyle.tip_body_polygon(endpoint, expected)[0] - endpoint
			_check(nose.dot(expected) > 4.0 and absf(nose.cross(expected)) < 1.0, "rounded tip nose follows final projected segment")

func _test_tip_geometry() -> void:
	var endpoint := Vector2(20, 30)
	var body := BattleMovementPathStyle.tip_body_polygon(endpoint, Vector2.RIGHT)
	var face := BattleMovementPathStyle.tip_face_polygon(endpoint, Vector2.RIGHT)
	var bevel := BattleMovementPathStyle.tip_bevel(endpoint, Vector2.RIGHT)
	_check(body.size() == 4 and face.size() == 4 and bevel.size() == 2, "T04 produces closed fill shapes and one bevel segment")
	_check(body[0] == Vector2(26, 30) and body[1] == Vector2(15, 24), "T04 enlarged by one quarter keeps endpoint-local coordinates")
	var last_beads := BattleMovementPathStyle.bead_centers(PackedVector2Array([Vector2.ZERO, Vector2(84, 0)]))
	_check(last_beads == PackedVector2Array([Vector2(20, 0), Vector2(42, 0)]), "larger diamond reserves space before the final bead")
