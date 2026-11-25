extends "res://tests/test_movement_path_style_ui.gd"

var _baseline: bool = false
var _input_us: Array[int] = []
var _samples: Array[Dictionary] = []

func _run() -> void:
	_baseline = OS.get_cmdline_user_args().has("--baseline")
	if not _captures.is_empty(): DirAccess.make_dir_recursive_absolute(_captures)
	var profile := HeroHubState.create(9404, 4)
	profile.enable_mage_deck()
	profile.select_mage_host(profile.party[0])
	profile = ExpeditionTransitions.apply(profile, "start").profile
	var session: BattleCoreReactionsSession = HeroHubBattleFactory.create(profile).session
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1280, 850)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	_demo = CURRENT_BATTLE.instantiate() as HeroHubBattleView
	_demo.expedition_battle = true
	_demo.supplied_session = session
	_viewport.add_child(_demo)
	_demo.set_process(false)
	_demo.end_turn()
	_demo._confirm_selected_mulligan()
	session._enemy_index = session._enemy_ids.size()
	session.step_enemy()
	session.selected_id = session.living_ids(Faction.Type.PLAYER)[0]
	_demo._refresh()
	var board := _demo.board_view
	var mover := session.selected_unit()
	var tank: UnitState
	for unit: UnitState in session.units:
		var visual := board._presentation_visual(unit.id) as BattleCharacterSkinVisual
		if visual != null and visual.visual_class_id == &"shieldbearer" and unit.faction == Faction.Type.ENEMY: tank = unit
	_check(tank != null, "approved roster supplies opportunist")
	if tank == null: quit(1); return
	for index: int in session.units.size(): session.board.move_unit(session.units[index], Vector2i(index, 0))
	for cell: Vector2i in [Vector2i(4, 1), Vector2i(3, 1), Vector2i(2, 1), Vector2i(1, 1), Vector2i(2, 2)]:
		session.board.set_terrain(cell, TerrainType.Type.FLOOR)
		session.board.set_height_steps(cell, 0)
	session.board.move_unit(mover, Vector2i(4, 1))
	session.board.move_unit(tank, Vector2i(2, 2))
	mover.height = 0
	tank.height = 0
	var refresh_started := Time.get_ticks_usec()
	_demo._refresh()
	var refresh_us := Time.get_ticks_usec() - refresh_started
	_frame_route(board, mover.cell, Vector2i(1, 1), 1.0)
	_viewport.notify_mouse_entered()
	await process_frame
	await process_frame
	var before := _snapshot(session)
	# Первый показ измеряется от реального события до первого GPU-кадра с правильным split.
	for index: int in 6:
		var target := Vector2i(1, 1) if index % 2 == 0 else Vector2i(3, 1)
		_demo.set_process(false)
		var start := Time.get_ticks_usec()
		var start_frame := Engine.get_process_frames()
		_send_route_hover(target)
		var handler_us := Time.get_ticks_usec() - start
		var immediate := _route_matches(target)
		if not _baseline: _check(immediate, "route split is published in the input call before any worker")
		_demo.set_process(true)
		var deadline := Time.get_ticks_msec() + 10000
		while Time.get_ticks_msec() < deadline:
			await RenderingServer.frame_post_draw
			if _route_matches(target): break
		_check(_route_matches(target), "first visible route has requested threat geometry")
		var visible_us := Time.get_ticks_usec() - start
		var visible_frames := Engine.get_process_frames() - start_frame
		if not _baseline: _check(visible_frames <= 1, "split reaches the first rendered frame without waiting for forecast")
		if index == 0 and not _captures.is_empty():
			_check(_viewport.get_texture().get_image().save_png(_captures.path_join("first-visible-split.png")) == OK, "capture first visible split")
		while _demo._move_forecast_pending and Time.get_ticks_msec() < deadline: await process_frame
		_check(not _demo._move_forecast_pending, "full forecast eventually completes")
		_samples.append({"handler_us": handler_us, "immediate": immediate, "visible_us": visible_us,
			"visible_frames": visible_frames, "full_forecast_us": Time.get_ticks_usec() - start})
	# Session уже отдана подготовке: новая геометрия обязана работать без live чтения.
	_demo.set_process(false)
	_send_route_hover(Vector2i(1, 1))
	_demo._process_move_forecast()
	_check(_demo._forecast_preparation_worker.is_started() and _demo.session == null, "real preparation owns session during hover burst")
	for index: int in 60:
		var target := Vector2i(3, 1) if index % 2 == 0 else Vector2i(1, 1)
		var start := Time.get_ticks_usec()
		_send_route_hover(target)
		_input_us.append(Time.get_ticks_usec() - start)
		if not _baseline: _check(_route_matches(target), "busy preparation still publishes latest split in the same input call")
		if index % 10 == 0:
			await process_frame
			await RenderingServer.frame_post_draw
	# Последняя цель отличается от цели занятого worker: проверяем также discard/recovery без мигания.
	_send_route_hover(Vector2i(3, 1))
	_demo.set_process(true)
	var end := Time.get_ticks_msec() + 10000
	var recovery_visible := _route_matches(Vector2i(3, 1))
	while (_demo.is_execution_pending() or _demo._move_forecast_pending) and Time.get_ticks_msec() < end:
		await process_frame
		recovery_visible = recovery_visible and _route_matches(Vector2i(3, 1))
	if not _baseline: _check(recovery_visible, "latest route survives every preparation discard/recovery frame")
	_demo.set_process(false)
	_check(_snapshot(session) == before, "timed hover leaves live state RNG revision counters unchanged")
	_input_us.sort()
	var p95: int = _input_us[ceili(_input_us.size() * 0.95) - 1]
	var maximum: int = _input_us[-1]
	if not _baseline:
		_check(p95 < 16000 and maximum < 32000, "whole input budget p95<16ms/max<32ms: %d/%d us" % [p95, maximum])
	var report := {"baseline": _baseline, "unit_count": session.units.size(), "board": [session.board.width, session.board.height],
		"refresh_us": refresh_us, "samples": _samples, "busy_hover_samples": _input_us.size(), "busy_hover_p95_us": p95,
		"busy_hover_max_us": maximum, "passed": _passed, "failed": _failed}
	if not _captures.is_empty():
		var file := FileAccess.open(_captures.path_join("latency.json"), FileAccess.WRITE)
		file.store_string(JSON.stringify(report, "\t"))
	print("ROUTE LATENCY " + JSON.stringify(report))
	_demo.queue_free()
	await process_frame
	print("MOVEMENT ROUTE LATENCY UI RESULTS: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

func _send_route_hover(cell: Vector2i) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = _demo.board_view.global_position + _demo.board_view.cell_center(cell)
	motion.global_position = motion.position
	_viewport.push_input(motion, true)

func _route_matches(target: Vector2i) -> bool:
	var board := _demo.board_view
	if target == Vector2i(1, 1):
		return board._path == [Vector2i(4, 1), Vector2i(3, 1), Vector2i(2, 1)] and board._blocked_path == [Vector2i(2, 1), target] and board._movement_stop_cell == Vector2i(2, 1)
	return board._path == [Vector2i(4, 1), target] and board._blocked_path.is_empty() and board._movement_stop_cell == Vector2i(-1, -1)
