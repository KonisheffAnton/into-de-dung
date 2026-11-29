extends SceneTree

const UNIT_SCENE: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const TILE_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_comparison_tile.tscn")

var passed: int = 0
var failed: int = 0
var captures: String = ""
var viewport: SubViewport
var board: BattleDemoBoard
var player: BattlePresentationPlayer

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): captures = argument.trim_prefix("--captures=")
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL TROGLODYTE CANNIBALISM PRESENTATION: " + label)

func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(960, 640)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	if not captures.is_empty(): DirAccess.make_dir_recursive_absolute(captures)
	await _scenario(false)
	await _scenario(true)
	await _scenario(false, true)
	await _scenario(true, true)
	if is_instance_valid(player): player.cancel()
	if is_instance_valid(board): board.queue_free()
	viewport.queue_free()
	await process_frame
	print("TROGLODYTE CANNIBALISM PRESENTATION RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _scenario(same_cell: bool, shallow: bool = false) -> void:
	var profile := HeroHubState.create(773100 + int(same_cell), 4)
	check(profile != null and profile.start_battle(), "battle fixture starts")
	if profile == null or profile.phase != "battle": return
	var bundle := HeroHubBattleFactory.create(profile)
	check(not bundle.is_empty(), "battle factory builds fixture")
	if bundle.is_empty(): return
	var session := bundle.session as BattleCoreReactionsSession
	var trog: UnitState
	var victim: UnitState
	for unit: UnitState in session.units:
		if TroglodyteKit.owns(unit): trog = unit
		elif unit.faction == Faction.Type.ENEMY and victim == null: victim = unit
	if trog == null or victim == null:
		check(false, "fixture includes troglodyte and corpse source")
		session.close()
		return
	# Стабильная свободная площадка исключает случайные препятствия и падение.
	for y: int in session.board.height:
		for x: int in session.board.width:
			var cell := Vector2i(x, y)
			session.board.set_terrain(cell, TerrainType.Type.FLOOR)
			session.board.set_height_steps(cell, 0)
	var actor_cell := Vector2i(3, 3)
	var corpse_cell := actor_cell + Vector2i.RIGHT
	var reserved := {actor_cell: true, corpse_cell: true}
	var parking_cells: Array[Vector2i] = []
	for y: int in session.board.height:
		for x: int in session.board.width:
			var cell := Vector2i(x, y)
			if reserved.has(cell) or session.board.occupant_at(cell) != null: continue
			parking_cells.append(cell)
	var parked_all := parking_cells.size() >= session.board.get_alive_units().size()
	if parked_all:
		for unit: UnitState in session.board.get_alive_units():
			parked_all = session.board.move_unit(unit, parking_cells.pop_back()) and parked_all
	check(parked_all and session.board.move_unit(trog, actor_cell) and session.board.move_unit(victim, corpse_cell),
		"units park on two reserved adjacent floor cells")
	var death := session._queue.submit(DeathCommand.new(victim.id, DamageSource.new(&"test", 0, corpse_cell)), session.context)
	check(death.status == ActionReceipt.APPLIED, "real death command creates fresh corpse")
	var corpse: Dictionary = {}
	for event: Dictionary in death.get_events():
		if event.get("kind") == &"corpse_created": corpse = event.get("corpse", {})
	if same_cell:
		check(session.board.move_unit(trog, corpse_cell), "actor moves onto corpse cell for same-cell case")
	check(not corpse.is_empty(), "fresh corpse event available")
	if corpse.is_empty(): session.close(); return
	if session.state.abilities != null:
		session.state.abilities.team = int(Faction.Type.ENEMY)
		session.state.abilities.stage = "active"
		session.state.abilities.serials[Faction.Type.ENEMY] = 1
	trog.armor.fractional = true
	trog.vitals.set_hp(18.0)
	trog.action_resources._set_for_refill(1, 0)
	var before := ActionPresentationState.capture(session.state)
	session._queue.capture_presentation = true
	var command := CannibalizeCommand.new(trog.id, int(corpse.id), session.context.get_revision())
	var receipt := session._queue.submit(command, session.context)
	var final_view := ActionPresentationState.capture(session.state)
	var after_rng := session.context.get_rng().to_dict().duplicate(true)
	var after_counters := session.context.simulation_counters()
	check(receipt.status == ActionReceipt.APPLIED and receipt.get_presentation_frames().size() > 0,
		"real command receipt contains presentation packet")
	check(receipt.get_events().any(func(event: Dictionary) -> bool: return event.get("kind") == &"corpse_consumed"),
		"receipt contains matching corpse consumption event")
	board = BattleDemoBoard.new()
	board.shallow_projection = shallow
	board.position = Vector2.ZERO
	board.size = Vector2(960, 640)
	board.session = session
	board.unit_visual_scene = UNIT_SCENE
	board.tile_visual_scene = TILE_SCENE
	board.character_skins[&"tamed_troglodyte"] = &"tamed_troglodyte"
	viewport.add_child(board)
	board._capture_board_view(session.board)
	var corpse_visual := board._presentation_visual(victim.id)
	var cannibal_frame: Dictionary = {}
	for frame: Dictionary in receipt.get_presentation_frames():
		if frame.get("step", {}).get("kind") == &"cannibalize": cannibal_frame = frame; break
	var rejected_step: Dictionary = cannibal_frame.get("step", {}).duplicate(true)
	rejected_step["status"] = "REJECTED"
	check(board._matching_cannibalism(cannibal_frame.get("events", []), rejected_step).is_empty(),
		"rejected command cannot start roar or jump")
	var stale_events: Array = cannibal_frame.get("events", []).duplicate(true)
	for event: Dictionary in stale_events:
		if event.get("kind") == &"corpse_consumed": event["command_seq"] = int(event.get("command_seq", 0)) + 1
	check(board._matching_cannibalism(stale_events, cannibal_frame.get("step", {})).is_empty(),
		"unmatched command sequence cannot start roar or jump")
	var prior_class: StringName = board._view_actor_classes[trog.id]
	board._view_actor_classes[trog.id] = &"fighter"
	check(board._matching_cannibalism(cannibal_frame.get("events", []), cannibal_frame.get("step", {})).is_empty(),
		"another class cannot route the troglodyte roar")
	board._view_actor_classes[trog.id] = prior_class
	player = BattlePresentationPlayer.new()
	board.add_child(player)
	player.play(board, before, receipt.get_presentation_frames(), final_view)
	player._tween.pause()
	var probe_visual := board._presentation_visual(trog.id) as BattleCharacterSkinVisual
	check(probe_visual != null, "fixture uses a skin-capable troglodyte renderer")
	if probe_visual == null:
		player.cancel()
		session.close()
		board.queue_free()
		await process_frame
		return
	check(probe_visual._skin_buff_elapsed >= 0.0, "skip probe begins inside roar")
	player.skip()
	check(ActionPresentationState.capture(session.state) == final_view and board._view_unit_cell(trog.id) == corpse.cell
		and board._impacts.get_child_count() == 0, "skip during roar publishes the committed result")
	player = BattlePresentationPlayer.new()
	board.add_child(player)
	player.play(board, before, receipt.get_presentation_frames(), final_view)
	player._tween.pause()
	probe_visual = board._presentation_visual(trog.id) as BattleCharacterSkinVisual
	player._tween.custom_step((probe_visual.buff_duration() + BattleDemoBoard.POUNCE_JUMP_SECONDS * 0.45) / AnimationTiming.SPEED)
	if player.active: player._tween.pause()
	check(probe_visual.action_offset.length() > 0.0, "skip probe reaches an in-flight jump")
	player.skip()
	check(ActionPresentationState.capture(session.state) == final_view and board._view_unit_cell(trog.id) == corpse.cell
		and board._action_offsets.is_empty() and board._impacts.get_child_count() == 0,
		"skip during jump clears pose and publishes the committed result")
	var faulted_frames: Array[Dictionary] = receipt.get_presentation_frames().duplicate(true)
	for frame: Dictionary in faulted_frames:
		if frame.get("step", {}).get("kind") != &"cannibalize": continue
		frame["step"]["status"] = "FAULTED"
		var without_heal: Array[Dictionary] = []
		for event: Dictionary in frame.get("events", []):
			if event.get("kind") != &"healed": without_heal.append(event)
		frame["events"] = without_heal
	player = BattlePresentationPlayer.new()
	board.add_child(player)
	player.play(board, before, faulted_frames, final_view)
	player._tween.pause()
	probe_visual = board._presentation_visual(trog.id) as BattleCharacterSkinVisual
	check(probe_visual._skin_buff_elapsed < 0.0 and board._action_offsets.is_empty()
		and board._cannibal_blood == null, "FAULTED paid-prefix packet without heal never starts roar/jump/blood")
	player.cancel()
	player = BattlePresentationPlayer.new()
	board.add_child(player)
	player.play(board, before, receipt.get_presentation_frames(), final_view)
	player._tween.pause()
	var visual := board._presentation_visual(trog.id) as BattleCharacterSkinVisual
	var replay_corpse_visual := board._presentation_visual(victim.id)
	check(replay_corpse_visual != null and replay_corpse_visual.visible, "replay restores fresh corpse body before contact")
	check(visual != null and visual._skin_buff_elapsed >= 0.0, "matching APPLIED packet starts authored roar")
	var roar_duration := visual.buff_duration()
	var start_foot := visual.position + visual.get_visual_offset()
	player._tween.custom_step(roar_duration * 0.9 / AnimationTiming.SPEED)
	if player.active: player._tween.pause()
	check(visual._skin_buff_elapsed >= 0.0 and (visual.position + visual.get_visual_offset()).is_equal_approx(start_foot),
		"full roar completes on the ground before the jump")
	player._tween.custom_step((roar_duration * 0.1 + 0.001) / AnimationTiming.SPEED)
	if player.active: player._tween.pause()
	check(visual._skin_buff_elapsed < 0.0 and not board._cannibal_pose.is_empty(),
		"jump begins only after roar clip completes")
	player._tween.custom_step(BattleDemoBoard.POUNCE_JUMP_SECONDS * 0.45 / AnimationTiming.SPEED)
	if player.active: player._tween.pause()
	check(visual.action_offset.length() > 0.0, "body visibly leaves its starting cell during jump")
	if not captures.is_empty(): await _capture("jump-" + ("same" if same_cell else "adjacent") + ("-2x1" if shallow else "-4x3"))
	board.size = Vector2(840, 560)
	board._rescale_layout()
	var target_offset := (board._world_cell_center(corpse.cell) - board._world_cell_center(before.units[trog.id].cell)).length()
	player._tween.custom_step(BattleDemoBoard.POUNCE_JUMP_SECONDS * 0.55 / AnimationTiming.SPEED)
	if player.active: player._tween.pause()
	check(board._presentation_visual(trog.id).action_offset.length() > 0.0 or target_offset == 0.0,
		"resize preserves the in-flight jump pose")
	# Завершаем оставшуюся доставку к контакту, фиксируя именно event boundary.
	player._tween.custom_step(0.001)
	if player.active: player._tween.pause()
	check(board._view_unit_cell(trog.id) == corpse.cell and board._view_corpses.all(func(row: Dictionary) -> bool: return int(row.get("id", 0)) != int(corpse.id)),
		"only consumed corpse disappears at contact")
	var contact_corpse_visual := board._presentation_visual(victim.id)
	check(contact_corpse_visual == null or not contact_corpse_visual.visible,
		"consumed fresh corpse source body disappears at contact")
	check(board._impacts.get_children().any(func(node: Node) -> bool: return node is BattleCannibalismBlood),
		"dark red pixel blood is present at corpse contact")
	var blood := board._cannibal_blood
	check(blood != null and blood.position.is_equal_approx(board._world_cell_center(corpse.cell)),
		"blood particles anchor to the consumed corpse cell")
	check(not board._numbers.get_children().is_empty() and is_equal_approx(board._presentation_visual(trog.id).unit.hp, final_view.units[trog.id].hp),
		"healing HP and feedback publish on the contact event")
	var floor_at_contact: BattleDemoIsoVisual
	for field_visual: BattleDemoIsoVisual in board._entity_visuals:
		if field_visual.grid_anchor == corpse.cell and field_visual.role == BattleDemoIsoVisual.Role.FLOOR:
			floor_at_contact = field_visual
			break
	check(floor_at_contact != null and board._presentation_visual(trog.id).get_index() > floor_at_contact.get_index(),
		"actor sorts in front of the corpse-cell tile at contact")
	if not captures.is_empty(): await _capture("contact-" + ("same" if same_cell else "adjacent") + ("-2x1" if shallow else "-4x3"))
	check(ActionPresentationState.capture(session.state) == final_view and after_rng == session.context.get_rng().to_dict()
		and after_counters == session.context.simulation_counters(), "presentation does not change command snapshot, RNG or counters")
	check(final_view.units[trog.id].cell == corpse.cell, "actual command commits actor on the corpse cell")
	player.cancel()
	var restored_corpse_visual := board._presentation_visual(victim.id)
	check(board._view_corpses.any(func(row: Dictionary) -> bool: return int(row.get("id", 0)) == int(corpse.id))
		and restored_corpse_visual != null and restored_corpse_visual.visible
		and board._impacts.get_child_count() == 0 and board._action_offsets.is_empty(),
		"cancel restores the pre-contact corpse, body and actor pose")
	player = BattlePresentationPlayer.new()
	board.add_child(player)
	player.play(board, before, receipt.get_presentation_frames(), final_view)
	player._tween.pause()
	visual = board._presentation_visual(trog.id) as BattleCharacterSkinVisual
	player._tween.custom_step((visual.buff_duration() + BattleDemoBoard.POUNCE_JUMP_SECONDS + 0.001) / AnimationTiming.SPEED)
	if player.active: player._tween.pause()
	player.skip()
	check(ActionPresentationState.capture(session.state) == final_view and after_rng == session.context.get_rng().to_dict(),
		"skip completes the real result without additional state or RNG changes")
	var skipped_corpse_visual := board._presentation_visual(victim.id)
	check(board._impacts.get_child_count() == 0 and board._action_offsets.is_empty()
		and (skipped_corpse_visual == null or not skipped_corpse_visual.visible),
		"skip clears blood/pose and preserves consumed body removal")
	player.cancel()
	player = BattlePresentationPlayer.new()
	board.add_child(player)
	player.play(board, before, receipt.get_presentation_frames(), final_view)
	player._tween.pause()
	visual = board._presentation_visual(trog.id) as BattleCharacterSkinVisual
	player._tween.custom_step((visual.buff_duration() + BattleDemoBoard.POUNCE_JUMP_SECONDS + 0.33) / AnimationTiming.SPEED)
	await process_frame
	for _frame: int in 8:
		if not player.active: break
		if player._tween != null and player._tween.is_valid():
			player._tween.pause()
			player._tween.custom_step(0.5)
		await process_frame
	check(not player.active and board._view_unit_cell(trog.id) == corpse.cell
		and board._presentation_visual(trog.id).action_offset == Vector2.ZERO,
		"natural completion leaves the actor on the consumed corpse cell")
	check(ActionPresentationState.capture(session.state) == final_view and board._impacts.get_child_count() == 0,
		"natural completion keeps the committed result and clears blood")
	player.cancel()
	await process_frame
	session.close()
	board.queue_free()
	await process_frame

func _capture(label: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	check(viewport.get_texture().get_image().save_png(captures.path_join("cannibalism-" + label + ".png")) == OK,
		"capture " + label)

