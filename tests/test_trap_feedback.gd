extends "res://tests/test_character_skins.gd"

func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 850)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	await _check_live_trap_tail()
	await _check_empty_trap_tail()
	viewport.queue_free()
	await process_frame
	print("TRAP FEEDBACK RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _check_live_trap_tail() -> void:
	var fixture := await _make_battle(95421)
	check(not fixture.is_empty(), "production UI trap fixture starts")
	if fixture.is_empty(): return
	var session := fixture.session as BattleCoreReactionsSession
	var demo := fixture.demo as HeroHubBattleView
	var board := fixture.board as BattleDemoBoard
	var fighter := session.board.get_unit_by_id(int(fixture.fighter_id))
	var cell := Vector2i(-1, -1)
	for direction: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		var candidate := fighter.cell + direction
		if session.board.is_in_bounds(candidate) and session.board.can_enter(candidate, fighter):
			cell = candidate
			break
	check(cell.x >= 0, "trap fixture has a free adjacent landing cell")
	if cell.x < 0:
		await _close_battle(fixture)
		return
	session.board.set_height_steps(fighter.cell, 2)
	fighter.height = session.board.get_height(fighter.cell)
	session.board.set_height_steps(cell, 0)
	session.state.environment.hazards = BattleHazards.empty()
	check(BattleHazards.add_trap(session.state.environment.hazards, cell), "trap fixture arms a real ally's floor cell")
	var trap: Dictionary = session.state.environment.hazards.traps[0]
	check(session.select_unit(fighter.id), "armed trap victim remains selected for turn action")
	board.refresh()
	board.set_process(false)
	demo._execute_live(&"move_to", [cell])
	var tail_seen := false
	for tick: int in 900:
		demo._poll_execution()
		var player := demo._presentation_player
		if player.active and player._tween != null and player._tween.is_valid():
			player._tween.pause()
			player._tween.custom_step(0.025)
		await process_frame
		var tails := board._trap_playback.restore()
		if not tails.is_empty():
			tail_seen = true
			if not demo.is_execution_pending(): break
		if not demo.is_execution_pending() and tail_seen: break
	check(tail_seen, "real drop onto a trap starts a detached spike tail")
	if not tail_seen:
		await _close_battle(fixture)
		return
	var overlay := board._environment_visuals.get(cell) as BattleEnvironmentVisual
	check(overlay != null and is_equal_approx(overlay.trap_progress, 1.0), "real UI returns controls with lethal trap spikes fully raised")
	check(not demo.is_execution_pending() and not board.execution_pending and not demo._end_turn_button.disabled,
		"real execution controls release before the authored hold ends")
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		check(viewport.get_texture().get_image().save_png(_capture_path().path_join("spikes-controls-returned.png")) == OK,
			"capture actual field while controls are returned and spikes are raised")
	var committed := _snapshot(session)
	board.refresh()
	check(overlay == board._environment_visuals.get(cell) and is_equal_approx(overlay.trap_progress, 1.0),
		"normal live refresh preserves the spike tail")
	var next_ally_id := int(fixture.shield_id)
	check(session.select_unit(next_ally_id), "another living ally is selectable during the hold")
	demo._execute_live(&"guard_selected", [], false)
	for tick: int in 600:
		demo._poll_execution()
		var player := demo._presentation_player
		if player.active and player._tween != null and player._tween.is_valid():
			player._tween.pause()
			player._tween.custom_step(0.05)
		await process_frame
		if not demo.is_execution_pending(): break
	check(not demo.is_execution_pending() and session.selected_unit().guard_stance,
		"another ally completes Guard while the old trap tail remains")
	check(is_equal_approx(overlay.trap_progress, 1.0), "next ordinary packet preserves the full spike tail")
	committed = _snapshot(session)
	board.set_process(true)
	var start_msec := Time.get_ticks_msec()
	while not board._trap_playback.restore().is_empty() and Time.get_ticks_msec() - start_msec < 3000:
		await process_frame
	board.set_process(false)
	check(board._trap_playback.restore().is_empty() and is_equal_approx(overlay.trap_progress, -1.0),
		"ordinary board process retracts and clears the independent tail")
	check(_snapshot(session) == committed, "background trap completion leaves battle state and RNG unchanged")
	await _check_tail_lifecycle(board, session, cell)
	await _close_battle(fixture)

func _check_tail_lifecycle(board: BattleDemoBoard, session: BattleCoreReactionsSession, cell: Vector2i) -> void:
	var view := ActionPresentationState.capture(session.state)
	var combined := view.duplicate(true)
	combined.hazards.traps.append({"id": 900, "cell": cell, "kind": "wall",
		"direction": Vector2i.UP, "occupant_id": 0, "armed_team": -1})
	board.show_presentation_state(combined)
	var wall_event := {"kind": &"trap_fired", "cell": cell, "trap_kind": "wall",
		"direction": Vector2i.UP, "actor_unit_id": 0, "target_unit_id": 0, "trap_id": 900}
	board.start_trap_tail(wall_event, 1.0)
	board.show_presentation_state(combined)
	board.size += Vector2(10, 8)
	board._rebuild_visuals()
	var overlay := board._environment_visuals.get(cell) as BattleEnvironmentVisual
	check(not board._trap_playback.restore().is_empty() and overlay.wall_trap_direction == Vector2i.UP
		and not overlay.floor_trap and is_equal_approx(overlay.trap_progress, 1.0),
		"active wall survives resize when a floor trap is first in the same cell")
	board.advance_trap_tails(0.89 / AnimationTiming.SPEED)
	var floor_event := wall_event.duplicate(true)
	floor_event.trap_kind = "floor"
	floor_event.direction = Vector2i.ZERO
	var player := BattlePresentationPlayer.new()
	viewport.add_child(player)
	var packet: Array[Dictionary] = [{"step": {"kind": &"hazard_trigger"},
		"events": [floor_event], "after": combined}]
	player.play(board, combined, packet, combined)
	player._tween.pause()
	board.advance_trap_tails(0.3)
	check(overlay.floor_trap and is_equal_approx(overlay.trap_progress, 0.5),
		"expired old wall tail cannot retract a new floor extension on the same cell")
	await _drain_paused_player(player)
	check(is_equal_approx(overlay.trap_progress, 1.0), "retrigger starts a fresh full hold")
	board.show_presentation_state(view)
	check(is_equal_approx(overlay.trap_progress, 1.0), "floor tail survives removal of another same-cell trap")
	var removed := view.duplicate(true)
	removed.hazards.traps = removed.hazards.traps.filter(func(trap: Dictionary) -> bool: return trap.cell != cell)
	board.show_presentation_state(removed)
	check(board._trap_playback.restore().is_empty() and not board._field_presentation.cells.has(cell),
		"removing the active trap clears both its clock and resize pose")
	board.show_presentation_state(view)
	board.start_trap_tail(floor_event, 1.0)
	var collapsed := view.duplicate(true)
	collapsed.terrain[cell.y * int(view.width) + cell.x] = TerrainType.Type.VOID
	board.show_presentation_state(collapsed)
	check(board._trap_playback.restore().is_empty(), "collapsed floor cancels its trap tail")
	player.cancel()
	board.refresh()
	check(board._trap_playback.restore().is_empty(), "explicit cancel leaves no background tail after refresh")
	player.queue_free()
	await process_frame

func _check_empty_trap_tail() -> void:
	var fixture := await _make_battle(95422)
	check(not fixture.is_empty(), "empty trap fixture starts")
	if fixture.is_empty(): return
	var session := fixture.session as BattleCoreReactionsSession
	var board := fixture.board as BattleDemoBoard
	var fighter := session.board.get_unit_by_id(int(fixture.fighter_id))
	var origin := fighter.cell
	var cell := Vector2i(-1, -1)
	for direction: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		var candidate := origin + direction
		if session.board.is_in_bounds(candidate) and session.board.can_enter(candidate, fighter):
			cell = candidate
			break
	check(cell.x >= 0, "empty trap fixture has an adjacent floor")
	if cell.x < 0:
		await _close_battle(fixture)
		return
	session.board.set_height_steps(cell, session.board.get_height_steps(origin))
	session.state.environment.hazards = BattleHazards.empty()
	check(BattleHazards.add_trap(session.state.environment.hazards, cell), "empty trap fixture adds a floor plate")
	check(session.move_to(cell).status == ActionReceipt.APPLIED, "real movement arms the floor plate")
	check(session.move_to(origin).status == ActionReceipt.APPLIED, "real movement leaves the armed plate empty")
	check(session.board.occupant_at(cell) == null, "armed plate has no victim at trigger time")
	board.refresh()
	board.set_process(false)
	var before := ActionPresentationState.capture(session.state)
	session._queue.capture_presentation = true
	var receipt := session._queue.submit(BleedingTurnCommand.new(fighter.faction, session.context.get_revision()), session.context)
	var frames := receipt.get_presentation_frames()
	var index := frames.find_custom(func(frame: Dictionary) -> bool: return not BattleFieldPresentation.trap_event(frame.events).is_empty())
	check(receipt.status == ActionReceipt.APPLIED and index >= 0, "real turn receipt captures an empty trap firing")
	if index < 0:
		await _close_battle(fixture)
		return
	var event := BattleFieldPresentation.trap_event(frames[index].events)
	check(int(event.target_unit_id) == 0 and frames[index].step.kind == &"hazard_trigger",
		"empty firing uses its real command frame without a victim")
	check(not frames[index].events.any(func(row: Dictionary) -> bool: return row.kind in [&"damaged", &"died"]),
		"empty trap frame contains no damage or death")
	var committed := _snapshot(session)
	var player := BattlePresentationPlayer.new()
	viewport.add_child(player)
	player.play(board, before, frames, ActionPresentationState.capture(session.state))
	await _drain_paused_player(player)
	var overlay := board._environment_visuals.get(cell) as BattleEnvironmentVisual
	check(overlay != null and is_equal_approx(overlay.trap_progress, 1.0)
		and board._numbers.get_child_count() == 0, "actual empty packet completes with fully raised spikes and no damage number")
	board.advance_trap_tails(0.89 / AnimationTiming.SPEED)
	board.refresh()
	check(is_equal_approx(overlay.trap_progress, 1.0), "empty spikes remain fully raised through the longer hold and refresh")
	if DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		check(viewport.get_texture().get_image().save_png(_capture_path().path_join("empty-spikes-long-hold.png")) == OK,
			"capture actual empty spikes near the end of the longer hold")
	board.advance_trap_tails(0.12 / AnimationTiming.SPEED)
	check(board._trap_playback.restore().is_empty() and is_equal_approx(overlay.trap_progress, -1.0),
		"empty trap retracts after the longer hold without retaining a clock")
	check(_snapshot(session) == committed, "empty trap playback leaves committed state and RNG unchanged")
	player.queue_free()
	await _close_battle(fixture)
