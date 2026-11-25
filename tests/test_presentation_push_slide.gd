extends "res://tests/test_presentation_consequences.gd"

func _slide_data(direction: Vector2i) -> Dictionary:
	var s := open_lane()
	var actor := s.units[0]
	var target := s.units[1]
	target.vitals.set_balance(8.0)
	s.unit_visual_classes[target.id] = &"warrior"
	check(s.board.move_unit(actor, Vector2i(0, 7)), "slide fixture parks actor")
	check(s.board.move_unit(target, Vector2i(1, 7)), "slide fixture parks target")
	check(s.board.move_unit(actor, Vector2i(3, 3) - direction), "slide fixture places attacker")
	check(s.board.move_unit(target, Vector2i(3, 3)), "slide fixture places target")
	var data := packet(s, "grounded slide %s" % str(direction))
	var moved := false
	for event: Dictionary in data.events:
		if event.get("kind") == &"moved" and int(event.get("target_unit_id", 0)) == target.id:
			moved = true
	check(moved and target.cell == Vector2i(3, 3) + direction, "real receipt pushes target one cell")
	check(actor.cell == Vector2i(3, 3) - direction, "slide fixture leaves attacker adjacent")
	return {"session": s, "data": data, "target_id": target.id, "start": Vector2i(3, 3), "end": Vector2i(3, 3) + direction}

func _wait_for_slide(id: int) -> bool:
	var guard := 0
	while player.active and not board._slide_poses.has(id) and guard < 200:
		advance(0.01)
		guard += 1
	return board._slide_poses.has(id)

func _check_slide_pose(id: int, start: Vector2i, destination: Vector2i, direction: Vector2i, label: String) -> void:
	var visual := board._presentation_visual(id)
	var expected := expected_screen_direction(direction)
	var progress := float(board._slide_poses[id].progress)
	var eased := BattleDemoBoard.push_slide_distance(progress)
	var start_screen := IsoGridUtils.grid_to_screen(start, board.grid_config, 0)
	var end_screen := IsoGridUtils.grid_to_screen(destination, board.grid_config, 0)
	var expected_support := start_screen.lerp(end_screen, eased)
	var actual_support := visual.position + visual.get_visual_offset()
	check(actual_support.is_equal_approx(expected_support), label + " foot support follows grounded path")
	check(visual.fall_drop == 0.0 and visual.presentation_lift == 0.0, label + " slide adds no hop or fall")
	check(visual.push_lean.dot(expected) > 0.0, label + " body leans along screen impulse")
	check(board._view_unit_cell(id) == start, label + " logical cell publishes only at segment end")
	var art := visual.get_node_or_null("ArtRoot") as Node2D
	if art != null:
		check(art.transform.origin.is_equal_approx(visual.get_visual_offset() + visual.action_offset), label + " ArtRoot keeps foot origin")
		var authored_scale := board.grid_config.tile_size.x / 128.0 * visual.get_unit_art_scale()
		check(is_equal_approx(art.transform.x.length(), authored_scale), label + " ArtRoot retains authored horizontal zoom scale under lean")
	if visual._ground_shadow != null:
		check(is_zero_approx(visual._ground_shadow.rotation) and visual._ground_shadow.position == visual.get_visual_offset(), label + " shadow stays at support without lean")
	if visual._status_hud != null:
		check(visual._status_hud.position == visual.get_visual_offset(), label + " HUD stays at support without lean")

func _check_damping_curve() -> void:
	var prior_distance := -1.0
	var prior_increment := INF
	var prior_speed := 2.0
	for index: int in range(101):
		var u := float(index) / 100.0
		var distance := BattleDemoBoard.push_slide_distance(u)
		var speed := BattleDemoBoard.push_slide_speed_ratio(u)
		check(is_finite(distance) and distance >= 0.0 and distance <= 1.0, "damping distance stays finite and bounded at %.2f" % u)
		check(distance >= prior_distance, "damping distance is monotonic at %.2f" % u)
		check(speed >= 0.0 and speed <= 1.0 and speed <= prior_speed, "damping speed decreases from one to zero at %.2f" % u)
		if index > 0:
			var increment := distance - prior_distance
			check(increment <= prior_increment + 0.000001, "damping increments decrease at %.2f" % u)
			prior_increment = increment
		prior_distance = distance
		prior_speed = speed
	check(is_equal_approx(BattleDemoBoard.push_slide_distance(-1.0), 0.0) and is_equal_approx(BattleDemoBoard.push_slide_distance(2.0), 1.0), "damping distance clamps out-of-range input")
	check(is_equal_approx(BattleDemoBoard.push_slide_speed_ratio(-1.0), 1.0) and is_equal_approx(BattleDemoBoard.push_slide_speed_ratio(2.0), 0.0), "damping speed clamps out-of-range input")
	check(BattleDemoBoard.push_slide_distance(0.25) >= 0.60 and BattleDemoBoard.push_slide_distance(0.25) <= 0.63, "damping travels about 61 percent at quarter time")
	check(BattleDemoBoard.push_slide_distance(0.5) >= 0.87 and BattleDemoBoard.push_slide_distance(0.5) <= 0.89, "damping travels about 88 percent at half time")
	check(BattleDemoBoard.push_slide_distance(0.9) < 1.0, "damping approaches but does not reach destination early")
	check(1.0 - BattleDemoBoard.push_slide_distance(0.99) < 0.0001, "damping covers less than 0.01 percent in final percent")

func _check_contact_to_slide(actor_class: StringName) -> void:
	player.cancel()
	var case := _slide_data(Vector2i.RIGHT)
	var s := case.session as BattleCoreReactionsSession
	var data: Dictionary = case.data
	var actor_id := int(s.units[0].id)
	var target_id := int(case.target_id)
	var start: Vector2i = case.start
	var destination: Vector2i = case.end
	var before_hp := float(data.before.units[target_id].hp)
	# Класс подачи берётся из отделённого view-входа, как при настоящем playback.
	board._view_actor_classes[actor_id] = actor_class
	board._view_visual_classes.assign(s.unit_visual_classes)
	var started: Array[Dictionary] = []
	var published: Array[Dictionary] = []
	var on_start := func(frame: Dictionary) -> void: started.append(frame)
	var on_finish := func(state: Dictionary) -> void: published.append(state)
	player.frame_started.connect(on_start)
	player.frame_finished.connect(on_finish)
	player.set_speed(1.0)
	player.play(board, data.before, data.frames, data.after)
	if player.active: player._tween.pause()
	var approach_seconds := BattleDemoBoard.STRIKE_WINDUP_SECONDS + BattleDemoBoard.STRIKE_LUNGE_SECONDS
	if actor_class == &"rogue": approach_seconds = BattleDemoBoard.POUNCE_PREPARE_SECONDS + BattleDemoBoard.POUNCE_JUMP_SECONDS
	# Проверяем выбранный клип до контакта, включая длинный прыжок разбойника.
	advance(approach_seconds - 0.001)
	check(board._numbers.get_child_count() == 0 and not board._slide_poses.has(target_id), String(actor_class) + " no result or push before hit contact")
	var actor := board._presentation_visual(actor_id)
	var target := board._presentation_visual(target_id)
	var direction := expected_screen_direction(Vector2i.RIGHT)
	check(actor.action_offset.dot(direction) > 0.0, String(actor_class) + " attacker is at the end of approach before contact")
	var no_result_hp := target.unit.hp
	advance(0.002)
	check(board._numbers.get_child_count() > 0 and target.unit.hp < no_result_hp, String(actor_class) + " confirmed damage and HP appear at hit contact")
	check(board._slide_poses.has(target_id), String(actor_class) + " pushed target starts moving within 0.01 seconds of contact")
	check(actor.action_offset.dot(direction) > 0.0, String(actor_class) + " attacker recovery overlaps the target push")
	check(target.action_offset == Vector2.ZERO, String(actor_class) + " ordinary hit recoil does not oppose the grounded push")
	if board._slide_poses.has(target_id):
		check(is_zero_approx(float(board._slide_poses[target_id].progress)), String(actor_class) + " grounded segment starts at contact without carrying old tween time")
		var support_at_contact := target.position + target.get_visual_offset()
		advance(0.01)
		_check_slide_pose(target_id, start, destination, Vector2i.RIGHT, String(actor_class) + " contact push")
		var support_after := target.position + target.get_visual_offset()
		check(support_after != support_at_contact and board._view_unit_cell(target_id) == start, String(actor_class) + " target support travels while its logical cell stays put")
		await capture("push-contact-" + String(actor_class))
	finish()
	check(started == data.frames, String(actor_class) + " every presentation frame starts once in receipt order")
	var expected_publications: Array[Dictionary] = []
	for frame: Dictionary in data.frames: expected_publications.append(frame.after)
	expected_publications.append(data.after)
	check(published == expected_publications, String(actor_class) + " each frame and final state publish once in order")
	check(board._view_unit_cell(target_id) == destination, String(actor_class) + " logical target cell changes at segment completion")
	player.frame_started.disconnect(on_start)
	player.frame_finished.disconnect(on_finish)
	check(float(data.before.units[target_id].hp) == before_hp, String(actor_class) + " receipt keeps original HP snapshot")
	player.cancel()
	s.close()
	await process_frame

func _check_hit_chain_boundaries() -> void:
	var case := _slide_data(Vector2i.RIGHT)
	var s := case.session as BattleCoreReactionsSession
	var frames: Array[Dictionary] = case.data.frames
	var hit_index := -1
	var strike: Dictionary = {}
	for index: int in range(frames.size()):
		if frames[index].step.get("kind") == &"attack_hit": hit_index = index
		for event: Dictionary in frames[index].events:
			if event.get("kind") == &"attacked": strike = event.duplicate(true)
	check(hit_index >= 0 and not strike.is_empty(), "real receipt supplies mandatory hit and its attacked event")
	if hit_index < 0 or strike.is_empty():
		s.close()
		return
	check(not BattleChainTimeline.collect_from_hit(frames, hit_index, strike).is_empty(), "real hit, balance break and spatial push form one accepted prefix")
	var boundaries: Array[String] = ["root", "actor", "target", "seq", "status", "parent", "direction", "balance-break", "unrelated-status", "spatial"]
	for boundary: String in boundaries:
		var altered: Array[Dictionary] = frames.duplicate(true)
		var spatial_index := -1
		for index: int in range(hit_index + 1, altered.size()):
			if altered[index].events.any(func(e: Dictionary) -> bool: return e.get("kind") in [&"moved", &"fell", &"collision", &"push_blocked"]):
				spatial_index = index
				break
		match boundary:
			"root": altered[hit_index].events[0].root_id += 1
			"actor": altered[hit_index].events[0].actor_unit_id += 1
			"target": altered[hit_index].events[0].target_unit_id += 1
			"seq": altered[hit_index].step.command_seq += 1
			"status": altered[hit_index].step.status = "FAULTED"
			"parent": altered[hit_index + 1].step.parent_event_seq = 1
			"direction":
				if spatial_index >= 0:
					for event: Dictionary in altered[spatial_index].events:
						if event.get("kind") == &"moved": event.to_cell += Vector2i.UP
			"balance-break":
				for event: Dictionary in altered[hit_index + 1].events:
					if event.get("kind") == &"balance_broken": event.kind = &"balance_changed"
			"unrelated-status": altered[hit_index + 1].events.append({"kind": &"status_changed", "root_id": strike.root_id, "command_seq": altered[hit_index + 1].step.command_seq, "actor_unit_id": strike.actor_unit_id, "target_unit_id": strike.target_unit_id})
			"spatial":
				if spatial_index >= 0: altered[spatial_index].events.clear()
		check(BattleChainTimeline.collect_from_hit(altered, hit_index, strike).is_empty(), boundary + " cannot bridge an unrelated or unsupported hit prefix")
	s.close()

func _check_cover_cue_survives_push_prefix() -> void:
	player.cancel()
	var s := open_lane()
	var protector := s.units[0]
	var attacker := s.units[1]
	attacker.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 16.0)
	var target := s.units[2]
	check(s.board.move_unit(protector, Vector2i(3, 4)), "cover-push fixture places protector")
	check(s.board.move_unit(attacker, Vector2i(4, 3)), "cover-push fixture places attacker")
	check(s.board.move_unit(target, Vector2i(4, 4)), "cover-push fixture places covered ally")
	attacker.stats.set_base_value(StatTypes.StatType.STRENGTH, 10.0)
	attacker.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 8.0)
	target.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 12.0)
	target.vitals.set_balance(8.0)
	var armed := s._queue.submit(GuardCommand.new(protector.id, s.context.get_revision(), 2, target.id), s.context)
	check(armed.status == ActionReceipt.APPLIED, "cover-push protector arms real cover stance")
	var before := ActionPresentationState.capture(s.state)
	s._queue.capture_presentation = true
	var command := AttackCommand.new(attacker.id, target.id, attacker.cell, target.cell, &"demo_strike", s.context.get_revision())
	var receipt := s._queue.submit(command, s.context)
	var data := {"before": before, "frames": receipt.get_presentation_frames(), "after": ActionPresentationState.capture(s.state), "events": receipt.get_events()}
	var cover_push: bool = (
		data.events.any(func(event: Dictionary) -> bool: return event.get("kind") == &"reaction_used" and int(event.get("mode", -1)) == 2)
		and data.events.any(func(event: Dictionary) -> bool: return event.get("kind") == &"moved" and int(event.get("target_unit_id", 0)) == target.id))
	check(receipt.status == ActionReceipt.APPLIED and cover_push, "one real receipt combines cover use with covered ally push")
	if not cover_push:
		s.close()
		return
	var state := snapshot(s)
	var rng := s.context.get_rng().to_dict().duplicate(true)
	var counters := s.context.simulation_counters()
	var immutable := data.duplicate(true)
	board._view_visual_classes.assign(s.unit_visual_classes)
	player.set_speed(1.0)
	player.play(board, data.before, data.frames, data.after)
	if player.active: player._tween.pause()
	var approach_seconds := BattleDemoBoard.REACTION_CUE_SECONDS + BattleDemoBoard.STRIKE_WINDUP_SECONDS + BattleDemoBoard.STRIKE_LUNGE_SECONDS
	advance(approach_seconds - 0.001)
	advance(0.002)
	var has_cover := board._reaction_cues.any(func(cue: BattlePresentationReaction) -> bool: return cue.kind == &"cover")
	check(board._numbers.get_child_count() > 0 and board._presentation_visual(target.id).unit.hp < float(data.before.units[target.id].hp), "cover push receipt shows confirmed HP at hit contact")
	check(player._chain != null and has_cover, "cover cue and grouped push are active at confirmed contact")
	check(board._slide_poses.has(target.id) and board._presentation_visual(target.id).action_offset == Vector2.ZERO, "cover does not replace grounded pushed-target ownership with hit recoil")
	# Публикация hit-prefix проходит, пока общий push ещё движется; cue должен пережить её.
	advance(0.01)
	check(player._chain != null and board._reaction_cues.any(func(cue: BattlePresentationReaction) -> bool: return cue.kind == &"cover"), "cover cue remains visible while pushed target travels after prefix publication")
	finish()
	check(board._reaction_cues.is_empty() and board._ghosts.get_child_count() == 0, "cover push completion clears cue and ghost feedback")
	check(snapshot(s) == state and s.context.get_rng().to_dict() == rng and s.context.simulation_counters() == counters and data == immutable, "cover push playback preserves runtime snapshot RNG counters and receipt")
	player.cancel()
	s.close()
	await process_frame

func _run_direction(direction: Vector2i, native_scene: bool, save_captures: bool) -> void:
	player.cancel()
	var case := _slide_data(direction)
	var s := case.session as BattleCoreReactionsSession
	var data: Dictionary = case.data
	var id := int(case.target_id)
	var start: Vector2i = case.start
	var destination: Vector2i = case.end
	if not native_scene: board.unit_visual_scene = null
	# Класс — отделённый вход представления; playback не получает ссылку на session.
	board._view_visual_classes.assign(s.unit_visual_classes)
	var state := snapshot(s)
	var rng := s.context.get_rng().to_dict().duplicate(true)
	var counters := s.context.simulation_counters()
	var immutable := data.duplicate(true)
	player.set_speed(1.0)
	player.play(board, data.before, data.frames, data.after)
	if player.active: player._tween.pause()
	check(_wait_for_slide(id), "real receipt starts grounded slide")
	if not board._slide_poses.has(id):
		s.close()
		return
	var visual := board._presentation_visual(id)
	if native_scene:
		var native_sprite := visual.class_still_sprite()
		check(native_sprite != null and native_sprite.texture != null and native_sprite.visible, "native slide uses visible authored sprite")
	if save_captures: await capture("push-slide-start")
	var distances: Array[float] = []
	var lean_amounts: Array[float] = []
	for sample: float in [0.25, 0.5, 0.9]:
		var pose: Dictionary = board._slide_poses[id]
		var remaining := (sample - float(pose.progress)) * BattleDemoBoard.FORCED_MOVE_SEGMENT_SECONDS
		if remaining > 0.0: advance(remaining)
		_check_slide_pose(id, start, destination, direction, "slide %.2f" % sample)
		var travelled := (visual.position + visual.get_visual_offset() - IsoGridUtils.grid_to_screen(start, board.grid_config, 0)).length()
		var segment_length := (IsoGridUtils.grid_to_screen(destination, board.grid_config, 0) - IsoGridUtils.grid_to_screen(start, board.grid_config, 0)).length()
		distances.append(travelled / segment_length)
		lean_amounts.append(visual.push_lean.length())
		if save_captures and is_equal_approx(sample, 0.5): await capture("push-slide-mid")
	check(distances[0] > 0.0 and distances[1] > distances[0] and distances[2] > distances[1], "slide never moves backward")
	check(distances[0] >= 0.60 and distances[0] <= 0.63 and distances[1] >= 0.87 and distances[1] <= 0.89, "real receipt follows damped quarter and half distances")
	check(distances[0] / 0.25 > (distances[1] - distances[0]) / 0.25 and (distances[1] - distances[0]) / 0.25 > (distances[2] - distances[1]) / 0.4, "slide speed decreases toward destination")
	check(lean_amounts[1] < lean_amounts[0] and lean_amounts[2] < lean_amounts[0], "real receipt lean fades after its early peak")
	board.size += Vector2(12, 10)
	board.zoom_camera(0.8, board.size * 0.5)
	if board._slide_poses.has(id): _check_slide_pose(id, start, destination, direction, "resized slide")
	finish()
	visual = board._presentation_visual(id)
	check(board._slide_poses.is_empty() and visual.push_lean == Vector2.ZERO, "completed slide clears registry and lean")
	check(board._view_unit_cell(id) == destination, "completed slide publishes destination")
	var factor := board.grid_config.tile_size.x / 128.0 * visual.get_unit_art_scale()
	var neutral := Transform2D(0.0, Vector2.ONE * factor, 0.0, visual.get_visual_offset() + visual.action_offset)
	check(is_zero_approx(visual.push_lean.length()) and neutral.origin == visual.get_visual_offset() + visual.action_offset, "neutral pose restores body foot transform")
	var art := visual.get_node_or_null("ArtRoot") as Node2D
	if art != null:
		check(art.transform.is_equal_approx(neutral), "neutral ArtRoot transform restores unit scale")
	if save_captures: await capture("push-slide-after")
	check(snapshot(s) == state and s.context.get_rng().to_dict() == rng and s.context.simulation_counters() == counters and data == immutable, "presentation leaves battle state RNG counters and receipt unchanged")
	s.close()
	board.size = viewport.size
	board.zoom_camera(1.0, board.size * 0.5)
	await process_frame

func _interruptions() -> void:
	var case := _slide_data(Vector2i.RIGHT)
	var s := case.session as BattleCoreReactionsSession
	var data: Dictionary = case.data
	var id := int(case.target_id)
	var state := snapshot(s)
	var rng := s.context.get_rng().to_dict().duplicate(true)
	var counters := s.context.simulation_counters()
	var immutable := data.duplicate(true)
	for mode: String in ["finish", "skip", "cancel", "replay", "speed3"]:
		player.cancel()
		player.set_speed(1.0)
		player.play(board, data.before, data.frames, data.after)
		if player.active: player._tween.pause()
		check(_wait_for_slide(id), mode + " reaches actual slide")
		advance(0.04)
		if mode == "speed3": player.set_speed(3.0)
		match mode:
			"finish": finish()
			"skip": player.skip()
			"cancel": player.cancel()
			"replay":
				player.play(board, data.before, data.frames, data.after)
				if player.active: player._tween.pause()
				finish()
			"speed3": finish()
		check(not player.active and board._slide_poses.is_empty() and board._presentation_visual(id).push_lean == Vector2.ZERO, mode + " clears slide registry and lean")
		check(not (board._presentation_visual(id) as BattleManagedUnitVisual).ambient_animation_paused, mode + " resumes idle")
		check(snapshot(s) == state and s.context.get_rng().to_dict() == rng and s.context.simulation_counters() == counters and data == immutable, mode + " interruption preserves state RNG counters and receipt")
	player.cancel()
	s.close()

func run() -> void:
	_check_damping_curve()
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 850)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	board = BattleDemoBoard.new()
	board.size = viewport.size
	board.camera_controls_enabled = true
	board.unit_visual_scene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
	viewport.add_child(board)
	player = BattlePresentationPlayer.new()
	root.add_child(player)
	await process_frame
	await _check_contact_to_slide(&"warrior")
	await _check_contact_to_slide(&"rogue")
	await _check_hit_chain_boundaries()
	await _check_cover_cue_survives_push_prefix()
	for direction: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		await _run_direction(direction, true, direction == Vector2i.RIGHT)
	await _run_direction(Vector2i.RIGHT, false, false)
	board.unit_visual_scene = preload("res://scenes/demo/visuals/placeholder_unit.tscn")
	await _interruptions()
	player.cancel()
	player.queue_free()
	viewport.queue_free()
	await process_frame
	print("PRESENTATION PUSH SLIDE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
