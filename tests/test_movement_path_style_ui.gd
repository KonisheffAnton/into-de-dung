extends SceneTree

const CURRENT_BATTLE: PackedScene = preload("res://scenes/demo/battle/hero_hub_battle.tscn")
var _passed: int = 0
var _failed: int = 0
var _captures: String = ""
var _viewport: SubViewport
var _demo: HeroHubBattleView

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): _captures = argument.trim_prefix("--captures=")
	call_deferred("_run")

func _check(value: bool, label: String) -> void:
	if value: _passed += 1
	else:
		_failed += 1
		printerr("FAIL MOVEMENT PATH STYLE UI: " + label)

func _run() -> void:
	if not _captures.is_empty(): DirAccess.make_dir_recursive_absolute(_captures)
	var profile := HeroHubState.create(9404, 4)
	profile.enable_mage_deck()
	profile.select_mage_host(profile.party[0])
	profile = ExpeditionTransitions.apply(profile, "start").profile
	var bundle := HeroHubBattleFactory.create(profile)
	if not bundle.has("session"):
		_check(false, "current expedition factory creates session")
		quit(1)
		return
	var session := bundle.session as BattleCoreReactionsSession
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1280, 850)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	_demo = CURRENT_BATTLE.instantiate() as HeroHubBattleView
	_demo.expedition_battle = true
	_demo.supplied_session = session
	_viewport.add_child(_demo)
	_demo.set_process(false)
	# Штатная подготовка колоды сохраняет abilities; упрощённый fixture старого боя
	# обнуляет их и несовместим со снимком текущего похода.
	_demo.end_turn()
	_demo._confirm_selected_mulligan()
	session._enemy_index = session._enemy_ids.size()
	session.step_enemy()
	session.selected_id = session.living_ids(Faction.Type.PLAYER)[0]
	_demo._refresh()
	_viewport.notify_mouse_entered()
	await process_frame
	await process_frame
	var board := _demo.board_view
	_check(board.dotted_movement_path, "current expedition enables dotted route")
	_check(board.unit_visual_scene.resource_path == "res://scenes/demo/visuals/art_trial_unit.tscn", "approved unit scene retained")
	var expected_skins: Dictionary = {&"fighter": &"red_bastion", &"shieldbearer": &"watch_shield",
		&"archer": &"silver_ranger", &"mage": &"star_hood", &"rogue": &"short_cape"}
	var seen: Dictionary = {}
	for unit: UnitState in session.units:
		var visual := board._presentation_visual(unit.id) as BattleCharacterSkinVisual
		if visual == null or not expected_skins.has(visual.visual_class_id): continue
		seen[visual.visual_class_id] = true
		_check(visual.skin_definition != null and visual.skin_definition.id == expected_skins[visual.visual_class_id], "approved class skin " + String(visual.visual_class_id))
	_check(seen.size() == 5, "catalog4 shows the five approved class models")
	var target := Vector2i(-1, -1)
	var longest: int = 1
	for cell: Vector2i in session.reachable_cells():
		var path := session.path_to(cell)
		if path.size() > longest:
			longest = path.size()
			target = cell
	_check(target != Vector2i(-1, -1), "current expedition has a reachable movement target")
	_frame_route(board, session.selected_unit().cell, target, 1.0)
	await process_frame
	var before := _snapshot(session)
	if before.is_empty() or target == Vector2i(-1, -1):
		quit(1)
		return
	var motion := InputEventMouseMotion.new()
	motion.position = board.global_position + board.cell_center(target)
	motion.global_position = motion.position
	_viewport.push_input(motion, true)
	_check(_demo._move_forecast_pending and board.pending_move_path == session.path_to(target) and board._path.is_empty() and board._blocked_path.is_empty() and board._movement_stop_cell == Vector2i(-1, -1), "real hover retains requested geometry only as pending metadata")
	await _capture("route-pending")
	_check(_demo._move_forecast_pending and board._path.is_empty() and board._blocked_path.is_empty(), "pending render frames show no complete route before exact forecast")
	_demo.set_process(true)
	var deadline := Time.get_ticks_msec() + 5000
	while _demo._move_forecast_pending and Time.get_ticks_msec() < deadline:
		await create_timer(0.005).timeout
	_demo.set_process(false)
	_check(not _demo._move_forecast_pending and _demo._move_forecast != null, "real movement forecast completes")
	if _demo._move_forecast_pending or _demo._move_forecast == null:
		quit(1)
		return
	_check(board._path.size() > 1 and board._path == _demo._move_forecast.traversed_path, "ready style uses exact published route")
	# Пауза рисунков делает сравнение двух оформлений воспроизводимым.
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual is BattleCharacterSkinVisual:
			(visual as BattleCharacterSkinVisual).ambient_animation_paused = true
	var published: Array[Vector2i] = board._path.duplicate()
	await _capture("route-ground-ring-100")
	board.dotted_movement_path = false
	await _capture("route-legacy-100")
	_check(board._path == published, "fallback switch preserves published route")
	board.dotted_movement_path = true
	for zoom: float in [0.75, 1.4]:
		_frame_route(board, published[0], published[-1], zoom)
		await _capture("route-ground-ring-%d" % roundi(zoom * 100.0))
		_check(board._path == published, "camera zoom preserves route")
	board.reset_camera()
	board._clear_hover()
	_demo._clear_forecast()
	# Только геометрическая проба: четыре направления и короткий путь без изменения боя.
	var origin := session.selected_unit().cell
	for shallow: bool in [true, false]:
		board.set_shallow_projection(shallow)
		_frame_route(board, origin, origin, 1.0)
		for direction: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			board._path.assign([origin, origin + direction])
			board._overlay.queue_redraw()
			await _capture("route-short-%s-%s" % ["2x1" if shallow else "4x3", str(direction).replace(" ", "")])
	_check(_snapshot(session) == before, "styles/camera/projection leave state RNG revision counters unchanged")
	await _threat_stop_scenario(session)
	_demo.queue_free()
	await process_frame
	print("MOVEMENT PATH STYLE UI RESULTS: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

func _threat_stop_scenario(session: BattleCoreReactionsSession) -> void:
	var board := _demo.board_view
	board._clear_hover()
	_demo._clear_forecast()
	board.set_shallow_projection(true)
	var mover := session.selected_unit()
	var tank: UnitState
	for unit: UnitState in session.units:
		var visual := board._presentation_visual(unit.id) as BattleCharacterSkinVisual
		if visual != null and visual.visual_class_id == &"shieldbearer" and unit.faction == Faction.Type.ENEMY:
			tank = unit
	_check(tank != null, "current roster supplies opposing shieldbearer for threat fixture")
	if tank == null: return
	for index: int in session.units.size():
		session.board.move_unit(session.units[index], Vector2i(index, 0))
	for cell: Vector2i in [Vector2i(4, 1), Vector2i(3, 1), Vector2i(2, 1), Vector2i(1, 1), Vector2i(2, 2)]:
		session.board.set_terrain(cell, TerrainType.Type.FLOOR)
		session.board.set_height_steps(cell, 0)
	session.board.move_unit(mover, Vector2i(4, 1))
	session.board.move_unit(tank, Vector2i(2, 2))
	mover.height = 0
	tank.height = 0
	_check(MeleeThreat.reaction_ready_state(session.state, tank, CombatPerksState.Mode.OPPORTUNIST), "current shieldbearer has its passive opportunity reaction ready")
	_demo._refresh()
	var target := Vector2i(1, 1)
	_frame_route(board, mover.cell, target, 1.0)
	await process_frame
	var before := _snapshot(session)
	var motion := InputEventMouseMotion.new()
	motion.position = board.global_position + board.cell_center(target)
	motion.global_position = motion.position
	_viewport.push_input(motion, true)
	_check(board.move_forecast_pending and board.pending_move_path == session.path_to(target) and board._path.is_empty() and board._blocked_path.is_empty() and board._movement_stop_cell == Vector2i(-1, -1) and board._movement_requested_cell == Vector2i(-1, -1), "pending threat geometry draws no route or stop markers")
	await _capture("route-threat-pending")
	_check(board.move_forecast_pending and board._path.is_empty() and board._blocked_path.is_empty(), "threat pending frames remain route-free until exact result")
	var deadline := Time.get_ticks_msec() + 5000
	while _demo._move_forecast_pending and Time.get_ticks_msec() < deadline:
		_demo._process_move_forecast()
		await preload("res://tests/fixtures/forecast_preparation_wait.gd").settle(self, _demo)
		await create_timer(0.005).timeout
	var forecast := _demo._move_forecast
	_check(forecast != null and forecast.status == ActionReceipt.INTERRUPTED and forecast.reason == &"perks/opportunist_stopped", "current scene forecasts nonlethal threat interruption")
	if forecast == null: return
	_check(forecast.traversed_path == [Vector2i(4, 1), Vector2i(3, 1), Vector2i(2, 1)] and board._path == forecast.traversed_path, "first published threat route is the exact traversed prefix")
	_check(board._blocked_path == [Vector2i(2, 1), target] and board._movement_stop_cell == Vector2i(2, 1), "blocked suffix starts at actual stop")
	_check(bool(forecast.units[mover.id].after.alive), "interception does not imply death")
	_check(board.compact_forecast.label.text.contains("Остановка на C2 вместо B2") and board.compact_forecast.label.text.contains("Оппортунист"), "compact card explains stop and requested target")
	_check(_snapshot(session) == before, "split route does not mutate live combat or RNG")
	await _capture("route-threat-stop-100")
	_frame_route(board, mover.cell, target, 0.75)
	await _capture("route-threat-stop-75")
	_frame_route(board, mover.cell, target, 1.4)
	await _capture("route-threat-stop-140")
	var published_forecast := board.move_forecast
	board.move_forecast = null
	board.refresh_forecast()
	_check(board.hover_cell == target and board._path.is_empty() and board._blocked_path.is_empty() and board._movement_stop_cell == Vector2i(-1, -1) and board._movement_requested_cell == Vector2i(-1, -1), "valid hover without exact DTO has no fallback gold path or markers")
	board.move_forecast = published_forecast
	board.refresh_forecast()
	var latest_target := Vector2i(3, 1)
	var rehover := InputEventMouseMotion.new()
	rehover.position = board.global_position + board.cell_center(latest_target)
	rehover.global_position = rehover.position
	_viewport.push_input(rehover, true)
	_check(board.move_forecast_pending and board.pending_move_path == session.path_to(latest_target) and board._path.is_empty() and board._blocked_path.is_empty() and board._movement_stop_cell == Vector2i(-1, -1) and board._movement_requested_cell == Vector2i(-1, -1), "rapid rehover clears the old exact prefix and blocked stop markers")
	var rehover_deadline := Time.get_ticks_msec() + 5000
	while _demo._move_forecast_pending and Time.get_ticks_msec() < rehover_deadline:
		_demo._process_move_forecast()
		await preload("res://tests/fixtures/forecast_preparation_wait.gd").settle(self, _demo)
		await create_timer(0.005).timeout
	_check(_demo._move_forecast != null and _demo._move_forecast.requested_path[-1] == latest_target and board._path == _demo._move_forecast.traversed_path, "first route after rehover belongs to the latest requested goal")

func _frame_route(board: BattleDemoBoard, start: Vector2i, finish: Vector2i, zoom: float) -> void:
	board.zoom_camera(zoom, board.size * 0.5)
	var midpoint := (board._world_cell_center(start) + board._world_cell_center(finish)) * 0.5
	board.pan_camera(board.size * Vector2(0.5, 0.55) - board.world_to_view(midpoint))
	_check(is_equal_approx(board.camera_view.zoom, zoom), "capture uses requested absolute camera zoom")

func _snapshot(session: BattleCoreReactionsSession) -> Dictionary:
	var result := ItemSimulationSnapshot.capture(session.state, [])
	_check(result.snapshot != null, "full snapshot available: " + result.reason)
	if result.snapshot == null: return {}
	return {"state": result.snapshot.to_dict(),
		"rng": session.context.get_rng().to_dict(), "revision": session.context.get_revision(),
		"counters": session.context.simulation_counters()}

func _capture(label: String) -> void:
	if _captures.is_empty(): return
	await process_frame
	await RenderingServer.frame_post_draw
	_check(_viewport.get_texture().get_image().save_png(_captures.path_join(label + ".png")) == OK, "capture " + label)
