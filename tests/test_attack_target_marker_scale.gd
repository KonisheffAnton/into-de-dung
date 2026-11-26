extends "res://tests/test_battle_soak_performance.gd"

const DEFAULT_REPORT_PATH: String = "user://attack-target-marker-scale.json"

func _run() -> void:
	requested_unit_count = 32
	demo = HERO_BATTLE_SCENE.instantiate() as HeroHubBattleView
	session = _make_stress_session()
	check(session != null, "production expedition fixture builds")
	if session == null:
		demo.free()
		_finish_scale_run()
		return
	var expansion_error := _expand_roster(session)
	check(expansion_error.is_empty(), "stress roster expands to 32: " + expansion_error)
	if not expansion_error.is_empty():
		session.close()
		demo.free()
		_finish_scale_run()
		return
	var balance_error := _rebalance_factions(session)
	check(balance_error.is_empty(), "32-unit roster is balanced: " + balance_error)
	if not balance_error.is_empty():
		session.close()
		demo.free()
		_finish_scale_run()
		return
	check(session.board.width == 24 and session.board.height == 16 and session.units.size() == 32,
		"benchmark uses the 24x16 32-unit stress fixture")
	check(session.state.deck != null and session.state.abilities != null and not session.actor_loadouts.is_empty()
		and not session.unit_visual_classes.is_empty(), "production deck, loadouts, and visual classes remain active")
	demo.supplied_session = session
	demo.expedition_battle = true
	root.add_child(demo)
	await process_frame
	check(demo.session == session and demo.board_view != null, "rendered battle view owns benchmark session")
	if demo.board_view == null:
		session.close()
		demo.queue_free()
		_finish_scale_run()
		return
	# Исключаем фоновую обработку сцены из короткого синхронного измерения.
	demo.set_process(false)
	var board := demo.board_view
	board.click_attack_preview_enabled = false
	var snapshot_before := ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict()
	var rng_before := session.context.get_rng().to_dict()
	var counters_before := session.context.simulation_counters()
	var baseline_started := Time.get_ticks_usec()
	board.prepare_refresh()
	var baseline_refresh_usec := Time.get_ticks_usec() - baseline_started
	var baseline_snapshot := ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict()
	var baseline_rng := session.context.get_rng().to_dict()
	var baseline_counters := session.context.simulation_counters()
	board.click_attack_preview_enabled = true
	var refresh_started := Time.get_ticks_usec()
	board.prepare_refresh()
	var refresh_with_map_usec := Time.get_ticks_usec() - refresh_started
	var route_map := board._click_attack_routes
	var capture_usec := route_map.capture_usec
	check(baseline_snapshot == snapshot_before and baseline_rng == rng_before and baseline_counters == counters_before,
		"baseline refresh preserves state, RNG, and simulation counters")
	check(ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict() == snapshot_before
		and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before,
		"route-map refresh preserves state, RNG, and simulation counters")
	var routes_match := true
	var compared := 0
	for target: UnitState in session.units:
		if not target.is_alive() or not session.selected_unit().is_hostile_to(target): continue
		var cached: Dictionary = route_map.routes.get(target.cell, {})
		if cached.is_empty(): continue
		compared += 1
		var path: Array[Vector2i] = []
		path.assign(cached.path)
		var actor := session.selected_unit()
		if path.is_empty():
			routes_match = routes_match and session._command_for(target.id).validate(session.context) == &""
		else:
			routes_match = routes_match and MoveCommand.new(actor.id, path, session.context.get_revision()).validate(session.context) == &""
			routes_match = routes_match and AttackReachCheck.inspect_spatial_cells(session.board, path[-1], actor.faction, target.cell, actor.get_stat(StatTypes.StatType.ATTACK_RANGE)) == &""
			routes_match = routes_match and not BattleClickAttackRouteMap._blocked_by_threat(session, actor, path, session.board.make_spatial_data_provider(actor))
	check(compared > 0 and routes_match, "cached intent has admitted geometry, budget, attack reach, no departure threat (%d targets)" % compared)
	check(capture_usec < 50000, "32-unit intent-map capture stays below 50ms")
	check(ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict() == snapshot_before
		and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before,
		"geometry checks leave state, RNG, and counters unchanged")
	metrics = {
		"scenario": "32-unit attack target marker route-map scale",
		"units": session.units.size(),
		"board": {"width": session.board.width, "height": session.board.height},
		"routes_cached": route_map.routes.size(),
		"routes_compared": compared,
		"baseline_refresh_usec": baseline_refresh_usec,
		"refresh_with_route_map_usec": refresh_with_map_usec,
		"capture_usec": capture_usec,
		"map_refresh_overhead_usec": refresh_with_map_usec - baseline_refresh_usec,
	}
	_write_scale_report()
	demo.queue_free()
	session.close()
	await process_frame
	_finish_scale_run()

func _finish_scale_run() -> void:
	print("ATTACK TARGET MARKER SCALE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _write_scale_report() -> void:
	var report_path := DEFAULT_REPORT_PATH
	var args := OS.get_cmdline_user_args()
	for index: int in args.size():
		if args[index] == "--captures" and index + 1 < args.size(): report_path = args[index + 1].path_join("attack-target-marker-scale.json")
		elif args[index].begins_with("--captures="): report_path = args[index].trim_prefix("--captures=").path_join("attack-target-marker-scale.json")
	DirAccess.make_dir_recursive_absolute(report_path.get_base_dir())
	var file := FileAccess.open(report_path, FileAccess.WRITE)
	check(file != null, "machine-readable scale report opens at " + report_path)
	if file == null: return
	metrics["passed"] = passed
	metrics["failed"] = failed
	file.store_string(JSON.stringify(metrics, "\t"))
	file.close()
	print("ATTACK TARGET MARKER SCALE " + JSON.stringify(metrics))
