extends "res://tests/test_movement_path_style_ui.gd"

var _actor: UnitState
var _target: UnitState
var _session: BattleCoreReactionsSession
var _hover_times: Array[int] = []
var _refresh_times: Array[int] = []
var _capture_times: Array[int] = []

func _run() -> void:
	if not _captures.is_empty(): DirAccess.make_dir_recursive_absolute(_captures)
	var profile := HeroHubState.create(9404, 4)
	profile.enable_mage_deck()
	profile.select_mage_host(profile.party[0])
	profile = ExpeditionTransitions.apply(profile, "start").profile
	_session = HeroHubBattleFactory.create(profile).session
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1280, 850)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	_demo = CURRENT_BATTLE.instantiate() as HeroHubBattleView
	_demo.expedition_battle = true
	_demo.supplied_session = _session
	_viewport.add_child(_demo)
	_demo.set_process(false)
	_demo.end_turn()
	_demo._confirm_selected_mulligan()
	_session._enemy_index = _session._enemy_ids.size()
	_session.step_enemy()
	_session.selected_id = _session.living_ids(Faction.Type.PLAYER)[0]
	_demo._refresh()
	_actor = _session.selected_unit()
	for unit: UnitState in _session.units:
		var visual := _demo.board_view._presentation_visual(unit.id)
		if unit.faction == Faction.Type.ENEMY and visual is BattleCharacterSkinVisual and unit.is_alive(): _target = unit; break
	_check(_target != null, "approved roster has living skinned target")
	if _target == null: quit(1); return
	_session.state.environment.fires.clear()
	_session.state.environment.hazards.clear()
	for y: int in _session.board.height:
		for x: int in _session.board.width:
			_session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
			_session.board.set_height_steps(Vector2i(x, y), 0)
	for i: int in _session.units.size():
		_session.board.move_unit(_session.units[i], Vector2i(i, 0))
		_session.units[i].height = 0
	_session.board.move_unit(_actor, Vector2i(2, 3))
	_session.board.move_unit(_target, Vector2i(6, 3))
	var before := _snapshot(_session)
	_refresh()
	_check(_snapshot(_session) == before, "published attack plans do not mutate live state RNG counters")
	var board := _demo.board_view
	var plan: Dictionary = board._click_attack_routes.routes.get(_target.cell, {})
	_check(not plan.is_empty() and plan.path.size() > 1 and plan.path[-1] != _target.cell, "cached exact plan stops on attack position, not occupied target")
	if plan.is_empty(): quit(1); return
	_viewport.notify_mouse_entered()
	await process_frame
	await process_frame
	for zoom: float in [0.5, 0.75, 1.0, 1.4]: await _check_zoom(zoom, "2x1")
	board.set_shallow_projection(false)
	await _check_zoom(1.0, "4x3")
	board.set_shallow_projection(true)
	_frame_route(board, _actor.cell, _target.cell, 1.0)
	# Во время lease разрешена только уже опубликованная геометрия.
	_demo.session = null
	board.session = null
	board.execution_pending = true
	board.forecast_preparation_pending = true
	_demo._forecast_preparation_recovering = true
	for i: int in 60:
		var cell := _target.cell if i % 2 == 0 else _actor.cell
		var started := Time.get_ticks_usec()
		_hover_at(cell)
		_hover_times.append(Time.get_ticks_usec() - started)
		_check((board._attack_target_id == _target.id) == (cell == _target.cell), "detached busy hover updates or clears target synchronously")
	_demo._forecast_preparation_recovering = false
	board.forecast_preparation_pending = false
	board.execution_pending = false
	_demo.session = _session
	board.session = _session
	_hover_times.sort()
	var p95 := _hover_times[ceili(_hover_times.size() * 0.95) - 1]
	_check(p95 < 16000 and _hover_times[-1] < 32000, "attack hover input p95<16ms max<32ms")
	_check(_snapshot(_session) == before, "all hover camera projection and lease checks leave state RNG untouched")
	# Подпорка маркера должна быть поверхностью возвышения, а не только FLOOR.
	_session.board.set_height_steps(_target.cell, 1)
	_refresh()
	await _check_zoom(1.0, "raised")
	_check(board._attack_target_marker.get_parent().role == BattleDemoIsoVisual.Role.PLATFORM, "raised target marker attaches to platform top")
	_session.board.set_height_steps(_target.cell, 0)
	# Перечитывание вне revision также обязано убрать уже недопустимую атаку.
	var main := _actor.action_resources.get_main_left()
	var bonus := _actor.action_resources.get_bonus_left()
	_actor.action_resources._set_for_refill(0, bonus)
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == UnitId.NONE and board._path.is_empty(), "no main action clears attack marker without revision bump")
	_actor.action_resources._set_for_refill(main, bonus)
	var move_rules := _session.context._move_rules
	_session.context._move_rules = MoveRules.new([], 1, &"spatial_move_v1")
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == UnitId.NONE, "move allowlist refusal hides approach intent")
	_session.board.move_unit(_target, _actor.cell + Vector2i.RIGHT)
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == _target.id and board._path.is_empty(), "move allowlist refusal still permits in-place attack intent")
	_session.board.move_unit(_target, Vector2i(6, 3))
	_session.context._move_rules = move_rules
	var movement := _actor.move_points_left
	_actor.move_points_left = 0
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == UnitId.NONE, "unreachable target has no attack promise")
	_actor.move_points_left = movement
	_actor.control.entangled_turns = 1
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == UnitId.NONE, "entangled distant approach has no attack promise")
	_session.board.move_unit(_target, _actor.cell + Vector2i.RIGHT)
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == _target.id and board._path.is_empty(), "entangled adjacent attack shows marker without movement path")
	_actor.control.entangled_turns = 0
	_session.board.move_unit(_target, Vector2i(6, 3))
	_demo.retreat_mode = true
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == UnitId.NONE, "safe retreat does not turn enemy hover into attack")
	_demo.retreat_mode = false
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == _target.id, "normal mode restores attack intent")
	board.invalidate_movement_routes()
	_check(board._attack_target_id == UnitId.NONE and not board._attack_target_marker.visible, "execution or mode invalidation clears marker and cached routes")
	_refresh()
	var final_plan: Dictionary = board._click_attack_routes.routes[_target.cell]
	var receipt := _session.click_attack(_target.id)
	_check(receipt.status == ActionReceipt.APPLIED and _actor.cell == final_plan.path[-1] and _actor.cell != _target.cell, "real click attack agrees with shown approach endpoint")
	_refresh()
	board.show_immediate_movement_route(_target.cell)
	_check(board._attack_target_id == UnitId.NONE, "spent main after live attack clears promise")
	var report := {"passed": _passed, "failed": _failed, "hover_samples": _hover_times.size(), "hover_p95_us": p95, "hover_max_us": _hover_times[-1], "refresh_us": _refresh_times, "attack_capture_us": _capture_times, "vitals_position_changed": false}
	if not _captures.is_empty():
		var file := FileAccess.open(_captures.path_join("attack-target-marker-latency.json"), FileAccess.WRITE)
		file.store_string(JSON.stringify(report, "\t"))
	print("ATTACK TARGET MARKER LATENCY " + JSON.stringify(report))
	_demo.queue_free()
	await process_frame
	print("ATTACK TARGET MARKER UI RESULTS: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

func _refresh() -> void:
	var started := Time.get_ticks_usec()
	_demo._refresh()
	_refresh_times.append(Time.get_ticks_usec() - started)
	_capture_times.append(_demo.board_view._click_attack_routes.capture_usec)
	for visual: BattleDemoIsoVisual in _demo.board_view._entity_visuals:
		if visual is BattleCharacterSkinVisual: (visual as BattleCharacterSkinVisual).ambient_animation_paused = true

func _hover_at(cell: Vector2i) -> void:
	var board := _demo.board_view
	var motion := InputEventMouseMotion.new()
	motion.position = board.global_position + board.cell_center(cell) + Vector2(0, -28 * board.camera_view.zoom)
	motion.global_position = motion.position
	_viewport.push_input(motion, true)

func _check_zoom(zoom: float, projection: String) -> void:
	var board := _demo.board_view
	_frame_route(board, _actor.cell, _target.cell, zoom)
	board._clear_hover()
	await process_frame
	await RenderingServer.frame_post_draw
	var target_visual := board._presentation_visual(_target.id)
	var hud := target_visual.vitals_screen_bounds()
	var baseline := _viewport.get_texture().get_image()
	var first_frame := Engine.get_process_frames()
	_hover_at(_target.cell)
	_check(board._attack_target_id == _target.id and is_instance_valid(board._attack_target_marker), "target marker published in actual input callback")
	_check(not board._path.is_empty() and board._path[-1] == _target.cell, "display connection reaches target itself")
	if not is_instance_valid(board._attack_target_marker): return
	var badge := board._attack_target_marker.badge_screen_rect()
	_check(not badge.intersects(hud) and badge.position.x >= hud.end.x + 3.9, "swords clear unchanged HUD at zoom " + str(zoom))
	_check(target_visual._vitals_hud.position == Vector2.ZERO, "vitals remain at original authored position")
	await RenderingServer.frame_post_draw
	_check(Engine.get_process_frames() - first_frame <= 1, "first GPU frame has target marker without forecast wait")
	var drawn := _viewport.get_texture().get_image()
	var bars_unchanged := true
	# Между полосами виден пол: там кольцо вправе менять пиксели, сами полосы нет.
	for band: Vector2i in [Vector2i(0, 11), Vector2i(13, 11), Vector2i(26, 4)]:
		var rect := Rect2i(Vector2i(hud.position) + Vector2i(0, band.x), Vector2i(int(hud.size.x), band.y))
		bars_unchanged = bars_unchanged and drawn.get_region(rect).get_data() == baseline.get_region(rect).get_data()
	_check(bars_unchanged, "armor HP balance pixels unchanged by marker")
	var visible_pixels := 0
	var sword_pixels := 0
	var bounds := Rect2i(badge).intersection(Rect2i(Vector2i.ZERO, drawn.get_size()))
	for y: int in range(bounds.position.y, bounds.end.y):
		for x: int in range(bounds.position.x, bounds.end.x):
			if drawn.get_pixel(x, y) != baseline.get_pixel(x, y): visible_pixels += 1
			var color := drawn.get_pixel(x, y)
			if color.r > 0.95 and color.g > 0.90 and color.b > 0.70: sword_pixels += 1
	_check(visible_pixels > 12, "attack sword pixels remain visible on field at zoom " + str(zoom))
	_check(sword_pixels >= 30, "both ivory sword silhouettes survive terrain ordering at zoom " + str(zoom))
	if not _captures.is_empty():
		drawn.save_png(_captures.path_join("attack-target-marker-%s-%03d.png" % [projection, roundi(zoom * 100)]))
		if projection == "2x1" and is_equal_approx(zoom, 1.0):
			var detail := drawn.get_region(Rect2i(Vector2i(hud.position) + Vector2i(-28, -90), Vector2i(145, 145)))
			detail.resize(435, 435, Image.INTERPOLATE_NEAREST)
			detail.save_png(_captures.path_join("attack-target-marker-detail-3x.png"))
