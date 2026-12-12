extends "res://tests/test_battle_v09_pacing.gd"

## Один ракурс на процесс. Контроль и копия с таймерами проходят один и тот же бой.
var _steps: Array[Dictionary] = []

func _run() -> void:
	_windowed = DisplayServer.get_name() != "headless"
	if not _windowed:
		printerr("First frame requires a window")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var shallow := args.has("--shallow")
	root.focus_entered.connect(_focus_changed)
	root.focus_exited.connect(_focus_changed)
	if args.has("--request-focus") and not root.has_focus(): root.grab_focus()
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	RenderingServer.frame_post_draw.connect(_on_draw)
	for stress: bool in [false, true]:
		session = _fixture(stress)
		check(session != null, "seeded expedition")
		if session == null: break
		demo = HERO_BATTLE_SCENE.instantiate() as HeroHubBattleView
		demo.supplied_session = session
		demo.expedition_battle = true
		root.add_child(demo)
		demo._presentation_player.frame_started.connect(_on_presented)
		demo._presentation_player.frame_started.connect(_observe_step)
		for warmup: int in 24: await process_frame
		var before := _outcome()
		for mode: bool in [false, true, false, shallow]:
			check(demo.board_view.set_shallow_projection(mode), "projection switch allowed")
			for settle: int in 6: await process_frame
			check(demo.board_view.shallow_projection == mode, "requested projection active")
		check(_outcome() == before, "projection changes preserve state, RNG and counters")
		var row := {"units": session.units.size(), "projection": "2x1" if shallow else "4x3",
			"display_start": _display_metadata()}
		check(row.units == (32 if stress else 10), "fixture size")
		_results.append(row)
		demo._action_bar_requested(&"attack:v09_volley")
		demo.handle_cell(_targets[0].cell)
		check(session.series_targets == [_targets[0].id], "first target selected")
		row.volley = await _measure(demo.handle_cell.bind(_targets[1].cell))
		if demo.is_execution_pending():
			_abort_pending()
			return
		check(session.last_receipt != null and session.last_receipt.status == ActionReceipt.APPLIED
			and _actor.action_resources.get_main_left() == 0 and row.volley.kinds.count("attack") == 2,
			"two live attacks consume main")
		for settle: int in 6: await process_frame
		row.end_turn = await _measure(demo.end_turn)
		if demo.is_execution_pending():
			_abort_pending()
			return
		check(session.phase == BattleTacticalSession.Phase.ENEMY_TURN and demo._execution_worker.has_enemy_plan(),
			"enemy phase with prepared plan")
		check(demo.board_view.shallow_projection == shallow, "projection preserved during playback")
		row.display_end = _display_metadata()
		demo.queue_free()
		await process_frame
		_targets.clear()
	var file := FileAccess.open("user://first-frame.json", FileAccess.WRITE)
	check(file != null, "timing report")
	if file != null:
		file.store_string(JSON.stringify({"runtime": _runtime_metadata(), "runs": _results,
			"failed": failed, "clock": _clock}, "\t", true, true))
		file.close()
	print("FIRST FRAME RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _observe_step(frame: Dictionary) -> void:
	_steps.append({"step": frame.step, "events": frame.events})

func _measure(action: Callable) -> Dictionary:
	_steps.clear()
	_sync_clock()
	var start := Time.get_ticks_usec()
	action.call()
	var returned := Time.get_ticks_usec()
	var data := await _await_action(start)
	if demo.is_execution_pending(): return {}
	_sync_clock()
	check(start <= _started_frame and _started_frame <= _drawn_frame, "observed playback and draw")
	data.start_us = start
	data.returned_us = returned
	data.playback_us = _started_frame
	data.draw_us = _drawn_frame
	data.kinds = _steps.map(func(entry: Dictionary) -> StringName: return entry.step.kind)
	data.outcome = _outcome()
	# Никаких ссылок на живой граф во время работы потока. Метки доступны после join.
	data.phases = demo._execution_worker.get_meta(&"first_frame", {})
	return data

func _outcome() -> String:
	var result := ItemSimulationSnapshot.capture(session.state, [])
	check(result.code == ItemSnapshotResult.Code.OK, "valid live state")
	if result.snapshot == null: return ""
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	digest.update(var_to_bytes([result.snapshot.canonical_values(), session.selected_id, session.phase,
		session.round_number, session._enemy_ids, session._enemy_index, session._enemy_actions,
		session.context.get_rng().to_dict(), session.context.simulation_counters(), _steps]))
	return digest.finish().hex_encode()
