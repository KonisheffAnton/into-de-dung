extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL REACHABLE PATHS: " + label)

func _run() -> void:
	_test_grids()
	_test_validation_and_copy()
	_test_ally_transit()
	print("REACHABLE PATHS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _test_grids() -> void:
	for size: Vector2i in [Vector2i(8, 8), Vector2i(24, 16)]:
		var walls: Dictionary = {}
		var heights: Dictionary = {}
		var costs: Dictionary = {}
		for y in size.y:
			for x in size.x:
				var cell := Vector2i(x, y)
				if (x * 7 + y * 11) % 19 == 0 and cell != Vector2i.ZERO:
					walls[cell] = true
				if (x * 3 + y) % 23 == 0:
					heights[cell] = 2
				if (x + y * 5) % 13 == 0:
					costs[cell] = 2.0
		var provider := GridDataProvider.new(
			func(cell: Vector2i) -> bool: return not walls.has(cell),
			func(cell: Vector2i) -> int: return int(heights.get(cell, 0)),
			func(cell: Vector2i) -> float: return float(costs.get(cell, 1.0)),
			func(cell: Vector2i) -> int: return int(heights.get(cell, 0))
		)
		var finder := GridPathfinder.new()
		for profile: StringName in [&"legacy_move_v1", &"spatial_move_v1"]:
			finder.configure(Rect2i(Vector2i.ZERO, size), provider, 1, profile)
			_assert_all_paths_match(finder, Vector2i.ZERO, 8.0, "grid %s %s" % [str(size), profile])

func _assert_all_paths_match(finder: GridPathfinder, from: Vector2i, budget: float, label: String) -> void:
	var reachable := finder.get_reachable_cells(from, budget)
	var paths := finder.get_reachable_paths(from, budget)
	_check(paths.keys().size() == reachable.keys().size(), label + " key count matches legacy range")
	var same_keys := true
	for cell_variant in reachable.keys():
		var cell: Vector2i = cell_variant
		if not paths.has(cell):
			same_keys = false
			continue
		var path: Array[Vector2i] = paths[cell]
		if path.is_empty() or path[0] != from or path[path.size() - 1] != cell or path != finder.find_path(from, cell):
			_check(false, label + " path agrees with find_path for %s" % str(cell))
	_check(same_keys, label + " reachable keyset matches")

func _test_validation_and_copy() -> void:
	var provider := GridDataProvider.new(func(_cell: Vector2i) -> bool: return true)
	var finder := GridPathfinder.new()
	finder.configure(Rect2i(0, 0, 4, 4), provider)
	_check(finder.get_reachable_paths(Vector2i(-1, 0), 3.0).is_empty(), "out of bounds start returns no paths")
	_check(finder.get_reachable_paths(Vector2i.ZERO, -1.0).has(Vector2i.ZERO), "legacy negative budget preserves source behavior")
	var zero_budget_paths := finder.get_reachable_paths(Vector2i.ZERO, 0.0)
	_check(zero_budget_paths.keys() == [Vector2i.ZERO], "zero budget returns only the start path")
	_check(not finder.get_reachable_paths(Vector2i.ZERO, 2.0).is_empty(), "valid query returns paths")
	var paths := finder.get_reachable_paths(Vector2i.ZERO, 2.0)
	var neighbor: Vector2i = Vector2i(1, 0)
	var other: Vector2i = Vector2i(0, 1)
	var edited: Array[Vector2i] = paths[neighbor]
	edited.clear()
	var other_path: Array[Vector2i] = paths[other]
	var fresh_paths := finder.get_reachable_paths(Vector2i.ZERO, 2.0)
	var fresh_neighbor_path: Array[Vector2i] = fresh_paths[neighbor]
	_check(not other_path.is_empty() and not fresh_neighbor_path.is_empty(), "path arrays do not share state between results or queries")
	var spatial := GridPathfinder.new()
	spatial.configure(Rect2i(0, 0, 4, 4), provider, 1, &"spatial_move_v1")
	_check(spatial.get_reachable_paths(Vector2i.ZERO, -1.0).is_empty(), "spatial negative budget is rejected")
	_check(spatial.get_reachable_paths(Vector2i.ZERO, INF).is_empty(), "spatial non-finite budget is rejected")
	_check(spatial.get_reachable_paths(Vector2i(8, 8), 2.0).is_empty(), "spatial invalid start is rejected")

func _test_ally_transit() -> void:
	var session := BattleDemoSession.new()
	var board := session.board
	for y in board.height:
		for x in board.width:
			board.set_terrain(Vector2i(x, y), TerrainType.Type.WALL if y != 0 else TerrainType.Type.FLOOR)
			board.set_height_steps(Vector2i(x, y), 0)
	for index in session.units.size():
		board.move_unit(session.units[index], Vector2i(index, board.height - 1))
	board.move_unit(session.units[0], Vector2i(0, 0))
	board.move_unit(session.units[2], Vector2i(1, 0))
	board.move_unit(session.units[4], Vector2i(2, 0))
	board.set_height_steps(Vector2i(3, 0), 2)
	board.set_height_steps(Vector2i(4, 0), 4)
	var mover: UnitState = session.units[0]
	var finder := GridPathfinder.new()
	finder.configure(board.get_bounds(), board.make_spatial_data_provider(mover), 1, &"spatial_move_v1")
	var paths := finder.get_reachable_paths(mover.cell, 5.0)
	_check(paths.has(Vector2i(3, 0)), "free cell behind allied transit is a reachable endpoint")
	_check(not paths.has(Vector2i(1, 0)) and not paths.has(Vector2i(2, 0)), "allies are transit cells but not endpoints")
	var transit_path: Array[Vector2i] = paths[Vector2i(3, 0)]
	_check(transit_path == [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "route preserves allied transit cells")
	_assert_all_paths_match(finder, mover.cell, 5.0, "battle board ally transit")
	session.close()
