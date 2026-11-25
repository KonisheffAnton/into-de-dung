extends SceneTree

var _passed: int = 0
var _failed: int = 0
var _demo: BattleDemo
var _viewport: SubViewport
var _captures: String = ""

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): _captures = argument.trim_prefix("--captures=")
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	if ok: _passed += 1
	else:
		_failed += 1
		printerr("FAIL MOVE FORECAST UI: " + label)

func _run() -> void:
	_demo = (load("res://scenes/demo/core_combination_battle.tscn") as PackedScene).instantiate() as BattleDemo
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1280, 850)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	# Адресная регрессия начинается после расстановки; полный вход проверяет core_batch.
	_demo.deployment_enabled = false
	_viewport.add_child(_demo)
	_viewport.notify_mouse_entered()
	await process_frame
	await process_frame
	var s := _demo.session as BattleCoreCombinationSession
	var actor := s.selected_unit()
	s.board.move_unit(actor, Vector2i(0, 1))
	for item: ItemInstance in s.state.get_owner(actor.id)._items.values(): item.armor_remaining = 0
	_demo._refresh()
	var target := Vector2i(2, 1)
	var before := ItemSimulationSnapshot.capture(s.state, []).snapshot.to_dict()
	var counters := s.context.simulation_counters()
	var last := s.last_receipt
	_demo.set_process(false)
	_push_hover(target)
	_check(_demo._move_forecast_pending and _demo._move_forecast == null and not _demo._move_forecast_worker.is_started() and _demo.board_view.pending_move_path == s.path_to(target), "requested route remains metadata before exact simulation")
	_check(_demo.board_view._path.is_empty() and _demo.board_view._blocked_path.is_empty() and _demo.board_view._movement_stop_cell == Vector2i(-1, -1) and _demo.board_view._movement_requested_cell == Vector2i(-1, -1), "pending hover draws no route or stop markers")
	_check(_demo.board_view._forecast_entry(actor.id).is_empty(), "provisional path does not invent health outcome")
	await _capture("move-route-pending")
	_check(_demo._move_forecast_pending and _demo.board_view._path.is_empty() and _demo.board_view._blocked_path.is_empty(), "pending frames remain route-free until exact forecast publication")
	_demo.set_process(true)
	await _settle_forecast()
	var f := _demo._move_forecast
	_check(f != null and f.status == ActionReceipt.APPLIED and f.units[actor.id]["after"]["hp"] == 24, "hover predicts spike damage")
	_check(_demo._forecast_panel.is_visible_in_tree() and _demo._forecast_panel.text.contains("расход 2.0 ОД") and _demo._forecast_panel.text.contains("32.0 → 24.0"), "visible final health and cost")
	_check(ItemSimulationSnapshot.capture(s.state, []).snapshot.to_dict() == before and s.context.simulation_counters() == counters and s.last_receipt == last, "hover isolates full live state")
	_check(_demo.board_view.move_forecast == f and _demo.board_view._forecast_entry(actor.id)["after"]["hp"] == 24 and _demo.board_view._path == f.traversed_path, "board shows health and actual route")
	_check(_demo.board_view._blocked_path.is_empty() and _demo.board_view._movement_stop_cell == Vector2i(-1, -1), "nonlethal hazard remains traversable without blocked tail")
	var tile_ids := _visual_ids(_demo.board_view._tile_visuals)
	var entity_ids := _visual_ids(_demo.board_view._entity_visuals)
	await _hover(Vector2i(3, 1))
	var next_forecast := _demo._move_forecast
	_check(_visual_ids(_demo.board_view._tile_visuals) == tile_ids and _visual_ids(_demo.board_view._entity_visuals) == entity_ids, "forecast transition preserves board node identities")
	_check(next_forecast != null and _demo.board_view._path == next_forecast.traversed_path and _demo.board_view._forecast_entry(actor.id)["after"]["hp"] == next_forecast.units[actor.id]["after"]["hp"], "forecast transition refreshes path and health")
	await _hover(target)
	f = _demo._move_forecast
	_check(f != null and f != next_forecast, "returning after target change builds current forecast")
	await _hover(target)
	_check(_demo._move_forecast == f, "same hover reuses forecast")
	_check(_demo._action_bar.get_global_rect().end.y <= _viewport.size.y, "forecast keeps controls inside viewport")
	await _capture("move-forecast-spikes")
	await _wheel(target)
	_check(_demo._move_forecast == f and _demo._forecast_panel.get_v_scroll_bar().value > 0, "target wheel scrolls without execution")
	await _motion(_demo._forecast_panel.global_position + Vector2(20, 20))
	_check(_demo._move_forecast == f, "panel transition retains movement result")
	await _motion(Vector2(4, 4))
	_check(_demo._move_forecast == null and _demo.board_view.move_forecast == null, "outside clears result and health overlay")
	_check(_visual_ids(_demo.board_view._tile_visuals) == tile_ids and _visual_ids(_demo.board_view._entity_visuals) == entity_ids, "forecast exit preserves board node identities")
	await _hover(target)
	f = _demo._move_forecast
	await _click(target)
	_check(actor.cell == target and s.last_receipt.get_events() == f.events and ItemSimulationSnapshot.capture(s.state, []).snapshot.to_dict() == f.snapshot_after, "click submits matching fresh movement")
	_check(_demo._move_forecast != f, "receipt invalidates old forecast")
	await _key(KEY_R)
	s = _demo.session as BattleCoreCombinationSession
	actor = s.selected_unit()
	s.board.move_unit(actor, Vector2i(0, 1))
	for item: ItemInstance in s.state.get_owner(actor.id)._items.values(): item.armor_remaining = 0
	actor.vitals.set_hp(1)
	_demo._refresh()
	_push_hover(target)
	_check(_demo.board_view.move_forecast_pending and _demo.board_view.pending_move_path == s.path_to(target) and _demo.board_view._path.is_empty() and _demo.board_view._blocked_path.is_empty() and _demo.board_view._movement_stop_cell == Vector2i(-1, -1) and _demo.board_view._forecast_entry(actor.id).is_empty(), "lethal requested geometry stays metadata while pending")
	await _settle_forecast()
	f = _demo._move_forecast
	_check(f != null and f.status == ActionReceipt.INTERRUPTED and f.traversed_path == [Vector2i(0, 1), Vector2i(1, 1)], "lethal route shows only executed prefix")
	_check(not _demo.board_view.move_forecast_pending and _demo.board_view.pending_move_path.is_empty() and _demo.board_view._path == f.traversed_path, "interruption retains exact executed prefix")
	_check(_demo.board_view._blocked_path == [Vector2i(1, 1), target] and _demo.board_view._movement_stop_cell == Vector2i(1, 1) and _demo.board_view._movement_requested_cell == target, "lethal forecast retains blocked remainder and distinguishes stop from requested target")
	_check(_demo._forecast_panel.text.contains("Остановка на B2 вместо C2"), "lethal forecast explicitly names actual and requested cells")
	_check(_demo._forecast_panel.text.contains("Маршрут прервётся") and _demo._forecast_panel.text.contains("ГИБЕЛЬ") and _demo._forecast_panel.text.contains("расход 1.0 ОД"), "lethal forecast explains endpoint cost and death")
	await _capture("move-forecast-interrupted")
	await _key(KEY_A)
	_check(_demo._move_forecast == null and _demo.board_view.move_forecast == null, "attack mode clears movement forecast")
	_check(_demo.board_view._blocked_path.is_empty() and _demo.board_view._movement_stop_cell == Vector2i(-1, -1), "mode change clears blocked tail and stop marker")
	await _key(KEY_M)
	await _hover(target)
	actor.move_points_left = 0
	_demo._refresh()
	await _settle_forecast()
	_check(_demo._move_forecast != f and _demo._move_forecast.status == ActionReceipt.REJECTED and _demo._forecast_panel.text.contains("не хватает"), "refresh without revision invalidates result")
	_check(_demo.board_view._forecast_entry(actor.id).is_empty() and _demo.board_view._path.is_empty(), "rejected forecast clears health bars and route")
	_check(_demo.board_view._blocked_path.is_empty() and _demo.board_view._movement_requested_cell == Vector2i(-1, -1), "rejected forecast leaves no stale blocked target")
	await _capture("move-forecast-refusal")
	var unchanged := ItemSimulationSnapshot.capture(s.state, []).snapshot.to_dict()
	await _click(target)
	_check(s.last_receipt.status == ActionReceipt.REJECTED and ItemSimulationSnapshot.capture(s.state, []).snapshot.to_dict() == unchanged, "fresh click refuses without spending")
	await _key(KEY_R)
	s = _demo.session as BattleCoreCombinationSession
	await _hover(Vector2i(0, 1))
	f = _demo._move_forecast
	await _click(s.units[4].cell)
	_push_hover(Vector2i(4, 5))
	_check(_demo.board_view.pending_move_path.is_empty() and _demo.board_view._path.is_empty(), "stunned selection has no provisional route")
	await _hover(Vector2i(4, 5))
	_check(_demo._move_forecast != f and _demo._move_forecast.reason == &"control/stunned", "selection invalidates and stun explains refusal")
	_demo.inspect_enemy(s.units[1].id)
	_check(_demo.inspected_id == s.units[1].id and _demo._move_forecast == null, "enemy inspection suppresses movement forecast")
	await _key(KEY_ESCAPE)
	await _click(s.units[0].cell)
	await _key(KEY_6)
	_check(_demo._move_forecast == null, "raise targeting has no movement preview")
	await _key(KEY_ESCAPE)
	await _key(KEY_ENTER)
	_check(_demo._move_forecast == null, "enemy phase clears movement forecast")
	await _click_control(_demo._mode_button)
	_check(not _demo.tactical_mode and _demo._move_forecast == null, "scenario switch during AI clears movement forecast")
	await _hover(Vector2i(0, 1))
	_check(_demo._move_forecast != null and _demo._move_forecast.status == ActionReceipt.APPLIED, "sandbox supports movement forecast")
	var sandbox := _demo.session
	var sandbox_actor := sandbox.selected_unit()
	sandbox.board.set_height_steps(sandbox_actor.cell, 6)
	sandbox_actor.height = 3
	_demo._refresh()
	var fall_target := Vector2i(0, 3)
	await _hover(fall_target)
	f = _demo._move_forecast
	_check(_demo.board_view.hover_cell == fall_target, "fall hover hits destination surface")
	_check(f != null and f.status == ActionReceipt.APPLIED and f.units[sandbox_actor.id]["after"]["hp"] < sandbox_actor.vitals.get_hp(), "sandbox predicts existing fall rule")
	await _capture("move-forecast-fall")
	await _click(fall_target)
	_check(sandbox.last_receipt != null and f != null and sandbox.last_receipt.get_events() == f.events and ItemSimulationSnapshot.capture(sandbox.state, []).snapshot.to_dict() == f.snapshot_after, "fall preview matches real click")
	await _async_cases()
	_demo.set_process(false)
	_demo._exit_tree()
	print("MOVE FORECAST UI RESULTS: %d passed, %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

func _async_cases() -> void:
	# Сбрасываем и присоединяем работу предыдущего наведения, чтобы она не смешивалась с проверяемой пачкой.
	await _key(KEY_R)
	await _settle_forecast()
	await _drain_worker()
	var s := _demo.session
	var a := Vector2i(0, 1)
	var b := Vector2i(1, 2)
	var before := ItemSimulationSnapshot.capture(s.state, []).snapshot.to_dict()
	var counters := s.context.simulation_counters()
	var last := s.last_receipt
	var next_id := UnitId.get_counter()
	_push_hover(Vector2i(7, 7))
	_check(_demo._move_forecast_pending and _demo.board_view.pending_move_path.is_empty() and _demo.board_view._path.is_empty(), "unreachable target has no provisional route")
	# Пачка событий одного кадра не должна исполнять промежуточные прогнозы.
	for cell: Vector2i in [a, b, a, b]: _push_hover(cell)
	_check(_demo.board_view.hover_cell == b and _demo._move_forecast_pending and _demo._move_forecast == null and not _demo._move_forecast_worker.is_started(), "rapid hover coalesces before simulation starts")
	_check(_demo.board_view.move_forecast_pending and _demo.board_view.pending_move_path == s.path_to(b) and _demo.board_view._path.is_empty() and _demo.board_view._blocked_path.is_empty() and _demo.board_view._movement_stop_cell == Vector2i(-1, -1) and _demo.board_view._forecast_entry(s.selected_id).is_empty(), "latest requested geometry is metadata only before worker")
	_check(_demo._forecast_panel.text.contains("Рассчитываем маршрут и угрозы…") and not _demo._forecast_panel.text.contains("HP"), "pending forecast text describes route and threat calculation")
	_check(ItemSimulationSnapshot.capture(s.state, []).snapshot.to_dict() == before and s.last_receipt == last and UnitId.get_counter() == next_id, "pending burst keeps live state and allocator")
	_check(s.context.simulation_counters() == counters, "same-frame hover burst preserves live counters")
	await _settle_forecast()
	_check(_demo._move_forecast_cell == b and _demo._move_forecast.requested_path[-1] == b, "only latest target gets a completed result")
	_push_hover(a)
	_check(_demo._move_forecast_due <= Time.get_ticks_msec(), "zero settle delay makes first start due without overriding deadline")
	await _tick_forecast()
	_check(_demo._move_forecast_worker.is_started(), "real worker starts for settled target")
	_push_hover(b)
	_check(_demo.board_view.pending_move_path == s.path_to(b) and _demo.board_view._path.is_empty() and _demo.board_view._blocked_path.is_empty() and _demo.board_view._movement_stop_cell == Vector2i(-1, -1) and _demo._move_forecast == null, "rapid rehover clears old route and markers while latest target is pending")
	await _settle_forecast()
	_check(_demo._move_forecast_cell == b and _demo._move_forecast.requested_path[-1] == b and _demo.board_view._path == _demo._move_forecast.traversed_path, "in-flight target change discards stale result and publishes only current exact route")
	_push_hover(a)
	_demo._move_forecast_due = 0
	await _tick_forecast()
	s.selected_unit().move_points_left = 0
	_demo._refresh()
	_check(_demo.board_view.pending_move_path.is_empty() and _demo.board_view._path.is_empty(), "refresh clears provisional route when movement budget is exhausted")
	await _settle_forecast()
	_check(_demo._move_forecast.status == ActionReceipt.REJECTED, "refresh without revision discards in-flight result")
	await _key(KEY_R)
	s = _demo.session
	_push_hover(a)
	_demo._move_forecast_due = 0
	await _tick_forecast()
	await _click(a)
	await _settle_forecast()
	_check(s.selected_unit().cell == a and s.last_receipt.status == ActionReceipt.APPLIED and _demo._move_forecast == null, "click during worker executes fresh move and discards old preview")
	_push_hover(b)
	_demo._move_forecast_due = 0
	await _tick_forecast()
	await _key(KEY_A)
	await _drain_worker()
	_check(_demo._move_forecast == null and not _demo._move_forecast_pending and _demo.board_view.move_forecast == null and _demo.board_view.pending_move_path.is_empty() and _demo.board_view._path.is_empty(), "attack mode discards worker result and provisional route")
	await _key(KEY_M)
	_push_hover(b)
	_demo._move_forecast_due = 0
	await _tick_forecast()
	var old_context := s.context
	await _key(KEY_R)
	await _settle_forecast()
	_check(_demo.session.context != old_context and (_demo._move_forecast == null or _demo._move_forecast.snapshot_before == ItemSimulationSnapshot.capture(_demo.session.state, []).snapshot.to_dict()), "reset cannot publish old session result")
	_push_hover(a)
	_demo._move_forecast_due = 0
	await _tick_forecast()
	await _motion(Vector2(4, 4))
	await _drain_worker()
	_check(_demo._move_forecast == null and not _demo._move_forecast_pending, "leaving board discards worker result")
	_check(_demo.board_view.pending_move_path.is_empty() and _demo.board_view._path.is_empty(), "leaving board clears requested route")
	await _click_control(_demo._mode_button)
	_push_hover(a)
	_demo._move_forecast_due = 0
	await _tick_forecast()
	# После клика переключатель владеет focus: Enter активировал бы его повторно.
	await _click_control(_demo._end_turn_button)
	await _drain_worker()
	_check(_demo._move_forecast == null and not _demo._move_forecast_pending, "enemy phase discards in-flight movement tactical=%s phase=%s pending=%s" % [_demo.tactical_mode, _demo._battle.phase if _demo._battle != null else -1, _demo._move_forecast_pending])
	await _key(KEY_R)
	_push_hover(a)
	_demo._move_forecast_due = 0
	await _tick_forecast()
	await _click_control(_demo._mode_button)
	await _drain_worker()
	_check(not _demo.tactical_mode and _demo._move_forecast == null and not _demo._move_forecast_pending, "scenario switch discards in-flight movement tactical=%s pending=%s" % [_demo.tactical_mode, _demo._move_forecast_pending])
	_push_hover(b)
	_demo._move_forecast_due = 0
	await _tick_forecast()
	# Основной teardown ниже обязан присоединить работающий поток без утечки.
	_check(_demo._move_forecast_worker.is_started(), "teardown has in-flight worker")

func _drain_worker() -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while _demo._move_forecast_worker.is_started() and Time.get_ticks_msec() < deadline:
		await create_timer(0.005).timeout
	_check(not _demo._move_forecast_worker.is_started(), "obsolete worker finishes within timeout")

func _push_hover(cell: Vector2i) -> void:
	var event := InputEventMouseMotion.new()
	event.position = _demo.board_view.global_position + _demo.board_view.cell_center(cell)
	event.global_position = event.position
	_viewport.push_input(event, true)

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	_viewport.push_input(event, true)
	event.pressed = false
	_viewport.push_input(event, true)
	await process_frame
	await preload("res://tests/fixtures/attack_forecast_wait.gd").settle(self, _demo)

func _motion(position: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	_viewport.push_input(event, true)
	await process_frame
	await process_frame
	await preload("res://tests/fixtures/attack_forecast_wait.gd").settle(self, _demo)

func _hover(cell: Vector2i) -> void:
	await _motion(_demo.board_view.global_position + _demo.board_view.cell_center(cell))
	await _settle_forecast()

func _settle_forecast() -> void:
	var deadline := Time.get_ticks_msec() + 5000
	while _demo._move_forecast_pending and Time.get_ticks_msec() < deadline:
		await create_timer(0.005).timeout
	_check(not _demo._move_forecast_pending, "movement forecast completes within timeout")

func _click(cell: Vector2i) -> void:
	await _button(_demo.board_view.global_position + _demo.board_view.cell_center(cell), MOUSE_BUTTON_LEFT)

func _wheel(cell: Vector2i) -> void:
	await _button(_demo.board_view.global_position + _demo.board_view.cell_center(cell), MOUSE_BUTTON_WHEEL_DOWN)

func _click_control(control: Control) -> void:
	await _button(control.global_position + control.size * 0.5, MOUSE_BUTTON_LEFT)

func _button(position: Vector2, button: MouseButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		event.position = position
		event.global_position = position
		_viewport.push_input(event, true)
	await process_frame

func _capture(label: String) -> void:
	if _captures.is_empty(): return
	await process_frame
	await RenderingServer.frame_post_draw
	var picture := _viewport.get_texture().get_image()
	_check(picture != null and picture.save_png(_captures.path_join(label + ".png")) == OK, "capture " + label)

func _visual_ids(visuals: Array[BattleDemoIsoVisual]) -> Array[int]:
	var ids: Array[int] = []
	for visual: BattleDemoIsoVisual in visuals: ids.append(visual.get_instance_id())
	return ids

func _tick_forecast() -> void:
	_demo._process_move_forecast()
	await preload("res://tests/fixtures/forecast_preparation_wait.gd").settle(self, _demo)
