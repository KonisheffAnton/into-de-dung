extends SceneTree

const BOARD_SCENE: PackedScene = preload("res://scenes/demo/battle/battle_board.tscn")
const UNIT_SCENE: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const TILE_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_comparison_tile.tscn")
const ENV_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_room_environment.tscn")
const BONES: Texture2D = preload("res://assets/battle_tiles/remains/pl51_bones.png")
var passed := 0
var failed := 0
var viewport: SubViewport
var captures := ""

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): captures = argument.trim_prefix("--captures=")
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL FRESH REMAINS VISUAL: " + label)

func _audit(session: BattleCoreReactionsSession) -> Dictionary:
	return {"snapshot": ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict(),
		"rng": session.context.get_rng().to_dict(), "counters": session.context.simulation_counters(),
		"revision": session.context.get_revision()}

func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1440, 1100)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	_test_skin_terminal_poses()
	await _test_live_board_lifecycle()
	await _test_round_boundaries()
	viewport.queue_free()
	await process_frame
	print("FRESH REMAINS VISUAL RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func _test_skin_terminal_poses() -> void:
	var sampler := BattleDemoBoard.new()
	var serial := 5000
	for kind: StringName in [&"fighter", &"shieldbearer", &"rogue", &"mage", &"archer", &"sick_hobgoblin", &"tamed_troglodyte"]:
		for skin_id: StringName in CharacterSkinCatalog.ids(kind):
			for faction: int in [Faction.Type.PLAYER, Faction.Type.ENEMY]:
				serial += 1
				var visual := UNIT_SCENE.instantiate() as BattleCharacterSkinVisual
				visual.role = BattleDemoIsoVisual.Role.UNIT
				viewport.add_child(visual)
				var statuses: Array[Dictionary] = []
				var values := {"cell": Vector2i.ZERO, "half_steps": 0,
					"unit": {"id": serial, "faction": faction, "name": "pose", "alive": true,
						"hp": 20.0, "hp_max": 20.0, "balance": 0.0, "balance_max": 5.0},
					"visual_class_id": kind, "visual_skin_id": skin_id, "selected": false,
					"inspected": false, "hovered": false, "acting": false, "forecast_entry": {},
					"show_rear": false, "summon_pending": false, "armor_values": {},
					"shield_view": {}, "raised_shield_view": {}, "reaction_view": {},
					"action_resources_view": {}, "status_entries": statuses}
				var config := IsoGridConfig.new()
				config.tile_size = Vector2(128, 64)
				visual.apply_view(values, config)
				visual.sample_death(1.0)
				var sprite := visual.class_still_sprite()
				var expected := visual.skin_definition.animations.get_frame_texture(&"death", visual.skin_definition.animations.get_frame_count(&"death") - 1)
				var transform := sprite.get_global_transform()
				var shadow := visual._ground_shadow.transform
				values.unit.alive = false
				values.unit.hp = 0.0
				visual.reset_view_pose()
				visual.apply_view(values, config)
				sampler._apply_fresh_corpse_pose(visual)
				check(not visual.unit.alive and visual.corpse_pose and sprite.visible and sprite.texture == expected,
					"dead %s/%s holds its last authored frame" % [skin_id, faction])
				check(sprite.get_global_transform().is_equal_approx(transform) and visual._ground_shadow.transform.is_equal_approx(shadow),
					"terminal frame keeps anchor, scale, facing and shadow %s/%s" % [skin_id, faction])
				check(not visual._vitals_hud.visible and not visual._status_hud.visible and not visual.is_processing(),
					"corpse has no live HUD or idle clock %s/%s" % [skin_id, faction])
				visual.reset_view_pose()
				values.unit.alive = true
				values.unit.hp = 20.0
				visual.apply_view(values, config)
				check(not visual.corpse_pose and visual.death_progress == 0.0 and visual._vitals_hud.visible,
					"live replay/revival clears corpse-only pose %s/%s" % [skin_id, faction])
				visual.retire_view()
				visual.free()
	sampler.free()

func _make_board(session: BattleCoreReactionsSession) -> BattleDemoBoard:
	var board := BOARD_SCENE.instantiate() as BattleDemoBoard
	board.size = Vector2(viewport.size)
	board.session = session
	board.environment_mode = true
	board.camera_controls_enabled = true
	board.unit_visual_scene = UNIT_SCENE
	board.tile_visual_scene = TILE_SCENE
	board.environment_visual_scene = ENV_SCENE
	viewport.add_child(board)
	board.refresh()
	board.get_node("CameraControls").hide()
	return board

func _source_corpse(session: BattleCoreReactionsSession, id: int) -> Dictionary:
	for corpse: Dictionary in session.state.environment.corpses:
		if int(corpse.source_unit_id) == id: return corpse
	return {}

func _refill(session: BattleCoreReactionsSession, faction: Faction.Type) -> void:
	var ids: Array[int] = []
	for unit: UnitState in session.board.get_all_units():
		if unit.is_alive() and unit.faction == faction: ids.append(unit.id)
	var receipt := session._queue.submit(BattleTurnRefill.new(ids, session.context.get_revision(), faction), session.context)
	check(receipt.status == ActionReceipt.APPLIED, "real queued faction refill: " + String(receipt.reason))

func _test_live_board_lifecycle() -> void:
	var profile := HeroHubState.create(73191, 4)
	check(profile.start_battle(), "profile starts test battle")
	var session := HeroHubBattleFactory.create(profile).session as BattleCoreReactionsSession
	var victim: UnitState
	for unit: UnitState in session.units:
		if session.unit_visual_classes.get(unit.id, &"") == &"tamed_troglodyte": victim = unit
	check(victim != null, "real troglodyte found")
	if victim == null: session.close(); return
	var cell := Vector2i(2, 4)
	check(session.board.move_unit(victim, cell), "fixture moves victim next to warrior through board")
	var board := _make_board(session)
	await process_frame
	var live := board._unit_visuals.get(victim.id) as BattleCharacterSkinVisual
	live.sample_death(1.0)
	var terminal_texture := live.class_still_sprite().texture
	var terminal_transform := live.class_still_sprite().get_global_transform()
	board.refresh()
	var before := ActionPresentationState.capture(session.state)
	session._queue.capture_presentation = true
	var receipt := session._queue.submit(DeathCommand.new(victim.id, DamageSource.new(&"test", 0, cell)), session.context)
	check(receipt.status == ActionReceipt.APPLIED, "queued death creates real fresh remains")
	var after_death := _audit(session)
	var player := BattlePresentationPlayer.new()
	root.add_child(player)
	var final_state := ActionPresentationState.capture(session.state)
	player.play(board, before, receipt.get_presentation_frames(), final_state)
	var saw_clip := false
	for tick: int in range(160):
		if not player.active: break
		var shown := board._unit_visuals.get(victim.id) as BattleCharacterSkinVisual
		if shown != null and shown._skin_dying and shown.death_progress > 0.0 and shown.death_progress < 1.0:
			saw_clip = true
			check(not shown.unit.alive and shown.corpse_pose, "contact publishes death while cosmetic clip continues")
		if player._tween != null and player._tween.is_valid():
			player._tween.pause()
			player._tween.custom_step(0.1)
		await process_frame
	check(not player.active and board._death_playback.records.has(victim.id), "death does not hold the command player")
	var during := board._unit_visuals.get(victim.id) as BattleCharacterSkinVisual
	check(during == live and during._skin_dying and during.class_still_sprite().visible, "death retains the same visible renderer through corpse publication")
	board._death_playback.advance(board, 0.5)
	check(during.death_progress > 0.0 and during.death_progress < 1.0, "corpse keeps animating after controls are released")
	board._death_playback.advance(board, 4.0)
	var published := board._unit_visuals.get(victim.id) as BattleCharacterSkinVisual
	check(published != null and published.corpse_pose and published.class_still_sprite().texture == terminal_texture,
		"natural after publication holds terminal C2 before live refresh")
	player.play(board, before, receipt.get_presentation_frames(), final_state)
	player.skip()
	published = board._unit_visuals.get(victim.id) as BattleCharacterSkinVisual
	check(published != null and published.corpse_pose and published.class_still_sprite().texture == terminal_texture,
		"skip publishes the same terminal corpse")
	player.queue_free()
	await process_frame
	board.refresh()
	var corpse := board._unit_visuals.get(victim.id) as BattleCharacterSkinVisual
	check(corpse != null and corpse.corpse_pose and not corpse.unit.alive, "fresh record retains dead figure")
	if corpse == null: board.queue_free(); session.close(); return
	check(corpse.class_still_sprite().texture == terminal_texture and corpse.class_still_sprite().get_global_transform().is_equal_approx(terminal_transform),
		"real board retains exact C2 endpoint transform")
	check(not _source_corpse(session, victim.id).has("character_body"), "presentation annotation never enters runtime corpse")
	check(board._environment_visuals[cell].corpse_records[0].get("character_body", false), "overlay suppresses duplicate primitive body")
	check(_audit(session) == after_death, "fresh rendering preserves state/RNG/counters/revision")
	await _capture("fresh-c2.png")
	board.size += Vector2(20, 10)
	board._rescale_layout()
	board.size = Vector2(viewport.size)
	board._rescale_layout()
	check(board._unit_visuals.get(victim.id) == corpse and corpse.class_still_sprite().texture == terminal_texture,
		"resize keeps the held final death frame on the retained root")
	board.shallow_projection = false
	board.refresh()
	check(corpse.class_still_sprite().texture == terminal_texture, "4:3 projection keeps terminal frame")
	board.queue_free()
	await process_frame
	board = _make_board(session)
	corpse = board._unit_visuals.get(victim.id) as BattleCharacterSkinVisual
	check(corpse != null and corpse.class_still_sprite().texture == terminal_texture, "cold board reconstructs fresh corpse without cached animation")
	var first := session.state.abilities.first_team as Faction.Type
	var other := Faction.Type.ENEMY if first == Faction.Type.PLAYER else Faction.Type.PLAYER
	_refill(session, first)
	check(_source_corpse(session, victim.id).fresh_turns_left == 3, "incomplete death round skipped")
	for round_index: int in range(1, 4):
		_refill(session, other)
		_refill(session, first)
		board.refresh()
		if round_index < 3:
			check(_source_corpse(session, victim.id).remains == "fresh" and board._unit_visuals.has(victim.id), "full round %d still holds corpse" % round_index)
		else:
			check(_source_corpse(session, victim.id).remains == "bones" and not board._unit_visuals.has(victim.id), "third full round replaces body by bones")
	var after_age := _audit(session)
	await _capture("bones-pl51.png")
	_assert_native_bones(board, cell)
	board.shallow_projection = false
	board._sync_layout_geometry()
	board.refresh()
	await _capture("bones-pl51-4x3.png")
	_assert_native_bones(board, cell)
	board.shallow_projection = true
	board._sync_layout_geometry()
	board.refresh()
	check(_audit(session) == after_age, "bones rendering preserves state/RNG/counters/revision")
	# Съеденное/поднятое тело исчезает при публикации, даже если мёртвый юнит ещё в registry.
	var another: UnitState = session.units[0]
	var another_receipt := session._queue.submit(DeathCommand.new(another.id, DamageSource.new(&"test", 0, another.cell)), session.context)
	check(another_receipt.status == ActionReceipt.APPLIED, "second queued death")
	board.refresh()
	check(board._unit_visuals.has(another.id), "second fresh body visible")
	session.state.environment.consume_corpse(int(_source_corpse(session, another.id).id))
	board.refresh()
	check(not board._unit_visuals.has(another.id), "consumed corpse retires its visual")
	var undead: UnitState = session.units[1]
	undead.creature_kind = &"undead"
	var undead_receipt := session._queue.submit(DeathCommand.new(undead.id, DamageSource.new(&"test", 0, undead.cell)), session.context)
	check(undead_receipt.status == ActionReceipt.APPLIED, "undead real queued death")
	board.refresh()
	check(_source_corpse(session, undead.id).get("remains") == "bones" and not board._unit_visuals.has(undead.id),
		"undead immediately uses bones without a fresh figure")
	# Legacy без death-клипа сохраняет именно конец прежнего процедурного падения.
	var legacy: UnitState = session.units[3]
	session.unit_visual_classes[legacy.id] = &""
	board.refresh()
	var legacy_visual := board._unit_visuals[legacy.id] as BattleCharacterSkinVisual
	check(not legacy_visual.can_play_death(), "legacy fixture has no authored death clip")
	board._field_presentation.sample_death(1.0, board, legacy.id)
	var legacy_transform := (legacy_visual.get_node("ArtRoot") as Node2D).transform
	var legacy_alpha := legacy_visual.modulate.a
	board._field_presentation.clear()
	var legacy_receipt := session._queue.submit(DeathCommand.new(legacy.id, DamageSource.new(&"test", 0, legacy.cell)), session.context)
	check(legacy_receipt.status == ActionReceipt.APPLIED, "legacy queued death")
	board.refresh()
	legacy_visual = board._unit_visuals[legacy.id] as BattleCharacterSkinVisual
	check(legacy_visual.corpse_pose and not legacy_visual.unit.alive and not legacy_visual.can_play_death()
		and (legacy_visual.get_node("ArtRoot") as Node2D).transform.is_equal_approx(legacy_transform)
		and is_equal_approx(legacy_visual.modulate.a, legacy_alpha), "legacy corpse preserves terminal procedural transform/alpha")
	check(not legacy_visual._vitals_hud.visible and not legacy_visual._status_hud.visible, "legacy corpse has no live HUD")
	var stacked: UnitState = session.units[4]
	check(session.board.move_unit(stacked, legacy.cell), "fresh remains do not occupy their tile")
	var stacked_receipt := session._queue.submit(DeathCommand.new(stacked.id, DamageSource.new(&"test", 0, stacked.cell)), session.context)
	check(stacked_receipt.status == ActionReceipt.APPLIED, "second real death at the same anchor")
	board.refresh()
	check(board._unit_visuals.has(legacy.id) and board._unit_visuals.has(stacked.id)
		and board._environment_visuals[legacy.cell].corpse_records.size() == 2,
		"two bodies share their authored anchor and have a two-body overlay count")
	session.state.environment.consume_corpse(int(_source_corpse(session, legacy.id).id))
	board.refresh()
	check(not board._unit_visuals.has(legacy.id) and board._unit_visuals.has(stacked.id), "consuming one body keeps the other body on the same tile")
	board.queue_free()
	session.close()
	await process_frame

func _assert_native_bones(board: BattleDemoBoard, cell: Vector2i) -> void:
	if DisplayServer.get_name() == "headless": return
	var overlay := board._environment_visuals[cell] as BattleEnvironmentVisual
	var origin := overlay.get_global_transform_with_canvas().origin
	var source := BONES.get_image()
	var image := viewport.get_texture().get_image()
	var total := 0
	var exact := 0
	for y: int in 64:
		for x: int in 64:
			var color := source.get_pixel(x, y)
			if color.a < 1.0: continue
			total += 1
			if image.get_pixel(int(floor(origin.x - 32)) + x, int(floor(origin.y - 32)) + y).is_equal_approx(color): exact += 1
	check(total == 1041 and exact == total, "PL51 all1041 opaque pixels match native source on actual tile")

func _test_round_boundaries() -> void:
	for first: int in [Faction.Type.PLAYER, Faction.Type.ENEMY]:
		for death_in_first: bool in [true, false]:
			var profile := HeroHubState.create(73191, 4)
			profile.start_battle()
			var session := HeroHubBattleFactory.create(profile).session as BattleCoreReactionsSession
			# У default правил первая ENEMY; PLAYER-ветка использует штатный legacy fixture без часов мага.
			if first == Faction.Type.PLAYER: session.state.abilities = null
			var other := Faction.Type.ENEMY if first == Faction.Type.PLAYER else Faction.Type.PLAYER
			var victim: UnitState = session.units[-1]
			var receipt := session._queue.submit(DeathCommand.new(victim.id, DamageSource.new(&"test", 0, victim.cell)), session.context)
			check(receipt.status == ActionReceipt.APPLIED, "round matrix death first=%d phase=%s: %s" % [first, death_in_first, receipt.reason])
			if receipt.status != ActionReceipt.APPLIED:
				session.close()
				continue
			if death_in_first: _refill(session, other)
			_refill(session, first as Faction.Type)
			check(_source_corpse(session, victim.id).fresh_turns_left == 3 and not _source_corpse(session, victim.id).fresh_round_pending,
				"either death phase skips only the incomplete round")
			for round_index: int in range(1, 4):
				_refill(session, other)
				check(_source_corpse(session, victim.id).fresh_turns_left == 4 - round_index, "other faction never ages corpse")
				_refill(session, first as Faction.Type)
				check(_source_corpse(session, victim.id).fresh_turns_left == 3 - round_index, "first faction boundary counts one full round")
			check(_source_corpse(session, victim.id).remains == "bones", "both first-team modes reach bones after3full rounds")
			session.close()
			await process_frame

func _capture(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if not captures.is_empty():
		DirAccess.make_dir_recursive_absolute(captures)
		check(viewport.get_texture().get_image().save_png(captures.path_join(name)) == OK, "saved " + name)
