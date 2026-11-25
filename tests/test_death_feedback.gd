extends "res://tests/test_character_skins.gd"

func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 850)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	await _check_live_death_feedback()
	viewport.queue_free()
	await process_frame
	print("DEATH FEEDBACK RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _check_live_death_feedback() -> void:
	var fixture := await _make_battle(84573)
	check(not fixture.is_empty(), "production UI death fixture starts")
	if fixture.is_empty(): return
	var session := fixture.session as BattleCoreReactionsSession
	var demo := fixture.demo as HeroHubBattleView
	var board := fixture.board as BattleDemoBoard
	var target := session.board.get_unit_by_id(int(fixture.target_id))
	session.unit_visual_classes[target.id] = &"shieldbearer"
	board.character_skins[&"shieldbearer"] = &"watch_shield"
	target.vitals.set_hp(1.0)
	var fighter := session.board.get_unit_by_id(int(fixture.fighter_id))
	fighter.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	fighter.stats.set_base_value(StatTypes.StatType.POWER, 30.0)
	fighter.stats.set_base_value(StatTypes.StatType.MASTERY, 30.0)
	session.warrior_selected = &""
	board.refresh()
	board.set_process(false)
	var visual := board._presentation_visual(target.id) as BattleCharacterSkinVisual
	var contact_seen := false
	var checked_frames := 0
	demo._execute_live(&"attack_unit", [target.id], true)
	for tick: int in 600:
		demo._poll_execution()
		var player := demo._presentation_player
		if player.active and player._tween != null and player._tween.is_valid():
			player._tween.pause()
			player._tween.custom_step(0.025)
		await process_frame
		if board._death_playback.records.has(target.id):
			checked_frames += 1
			check(board._presentation_visual(target.id) == visual and visual.class_still_sprite().visible
				and visual._skin_dying and visual.body_is_visible(), "every rendered handoff frame retains the dying body")
			if not contact_seen:
				contact_seen = true
				check(not visual.unit.alive and is_zero_approx(visual.unit.hp)
					and not visual._vitals_hud.visible, "contact updates lethal HP without a living bar")
				check(board._numbers.get_child_count() > 0, "contact shows the damage number")
				board._death_playback.advance(board, 0.7)
				if DisplayServer.get_name() != "headless": await _capture_body(board, visual, "contact")
		if not demo.is_execution_pending(): break
	check(contact_seen and checked_frames > 1, "real UI traverses contact and multiple after publications")
	check(not demo.is_execution_pending() and not board.execution_pending and not demo._end_turn_button.disabled,
		"production UI releases controls before the death clip finishes")
	check(board._death_playback.records.has(target.id) and visual.death_progress < 1.0,
		"authored death is still running after controls return")
	if DisplayServer.get_name() != "headless": await _capture_body(board, visual, "controls-returned")
	var committed := _snapshot(session)
	var progress := visual.death_progress
	board.refresh()
	check(board._presentation_visual(target.id) == visual and is_equal_approx(visual.death_progress, progress),
		"live refresh preserves the exact death pose")
	# Следующее действие действительно запускается через UI, пока прежняя смерть идёт.
	check(session.select_unit(int(fixture.shield_id)), "next living ally remains selectable")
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
		"another living unit executes Guard during the death clip")
	check(board._presentation_visual(target.id) == visual and is_equal_approx(visual.death_progress, progress),
		"next action neither restarts nor replaces the dying renderer")
	committed = _snapshot(session)
	# Проверяем также обычные кадры игры: отдельные часы должны тикать без custom_step.
	var natural_start := Time.get_ticks_msec()
	board.set_process(true)
	while board._death_playback.records.has(target.id) and Time.get_ticks_msec() - natural_start < 6000:
		await process_frame
	board.set_process(false)
	check(not board._death_playback.records.has(target.id), "ordinary board process finishes background death without manual stepping")
	check(board._presentation_visual(target.id) == visual and visual.class_still_sprite().visible
		and visual.corpse_pose and is_equal_approx(visual.death_progress, 1.0), "terminal corpse is the same opaque renderer")
	check(_snapshot(session) == committed, "background completion never changes battle state/RNG/counters")
	if DisplayServer.get_name() != "headless": await _capture_body(board, visual, "terminal-corpse")
	var final_view := ActionPresentationState.capture(session.state)
	for change: String in ["revived", "consumed", "bones"]:
		board.show_presentation_state(final_view)
		board._death_playback.start(board, target.id)
		board._death_playback.advance(board, 0.2)
		var next := final_view.duplicate(true)
		if change == "revived":
			next.units[target.id].alive = true
			next.units[target.id].hp = 1.0
		elif change == "consumed":
			next.corpses = next.corpses.filter(func(row: Dictionary) -> bool: return int(row.source_unit_id) != target.id)
		else:
			for row: Dictionary in next.corpses:
				if int(row.source_unit_id) == target.id: row.remains = "bones"
		board.show_presentation_state(next)
		check(not board._death_playback.records.has(target.id) and not board._field_presentation.poses.has(target.id),
			change + " cancels the old death clock and pose")
		if change == "revived":
			var revived := board._presentation_visual(target.id) as BattleCharacterSkinVisual
			check(revived != null and revived.unit.alive and not revived._skin_dying and not revived.corpse_pose,
				"revival restores living art without replaying the old death")
		else:
			check(board._presentation_visual(target.id) == null, change + " removes the stale body renderer")
	check(_snapshot(session) == committed, "lifecycle projections leave the real runtime unchanged")
	await _close_battle(fixture)

func _capture_body(board: BattleDemoBoard, visual: BattleCharacterSkinVisual, label: String) -> void:
	for number: BattlePresentationNumber in board._numbers.get_children():
		if number._tween != null and number._tween.is_valid(): number._tween.pause()
	for impact: BattlePresentationImpact in board._impacts.get_children():
		if impact._tween != null and impact._tween.is_valid(): impact._tween.pause()
	await process_frame
	await RenderingServer.frame_post_draw
	var shown := viewport.get_texture().get_image()
	check(shown.save_png(_capture_path().path_join(label + ".png")) == OK, "save actual battlefield " + label)
	var sprite := visual.class_still_sprite()
	var transform := sprite.get_global_transform_with_canvas()
	var bounds := transform * sprite.get_rect()
	var region := Rect2i(bounds.grow(2.0)).intersection(Rect2i(Vector2i.ZERO, shown.get_size()))
	sprite.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	var hidden := viewport.get_texture().get_image()
	sprite.show()
	await process_frame
	await RenderingServer.frame_post_draw
	# Разница с тем же полем без тела доказывает реальные пиксели, не только visible=true.
	var changed := 0
	for y: int in range(region.position.y, region.end.y):
		for x: int in range(region.position.x, region.end.x):
			if shown.get_pixel(x, y) != hidden.get_pixel(x, y): changed += 1
	check(changed > 100, "%s rendered body contributes visible pixels (%d)" % [label, changed])
