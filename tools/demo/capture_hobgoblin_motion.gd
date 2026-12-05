extends SceneTree

## Контрольные кадры реального поля и импортированных клипов без исполнения игровых команд.
const BOARD: PackedScene = preload("res://scenes/demo/battle/battle_board.tscn")
const UNIT: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const TILE: PackedScene = preload("res://scenes/demo/visuals/dungeon_comparison_tile.tscn")
const ENVIRONMENT: PackedScene = preload("res://scenes/demo/visuals/dungeon_room_environment.tscn")
const ORDER: Array[StringName] = [&"shieldbearer", &"rogue", &"fighter", &"sick_hobgoblin", &"tamed_troglodyte", &"mage", &"archer"]

var output: String = ""
var viewport: SubViewport
var board: BattleDemoBoard
var session: BattleCoreReactionsSession
var target: UnitState
var failed: int = 0
var rows: Array[Dictionary] = []


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): output = argument.trim_prefix("--captures=")
	call_deferred("_run")


func check(value: bool, label: String) -> void:
	if not value:
		failed += 1
		printerr("FAIL HOB CAPTURE: " + label)


func snapshot() -> Dictionary:
	return {"state": ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict(),
		"rng": session.context.get_rng().to_dict(), "counters": session.context.simulation_counters(),
		"revision": session.context.get_revision()}


func pose(clip: StringName, frame: int) -> void:
	for visual: BattleManagedUnitVisual in board._unit_visuals.values():
		visual.reset_view_pose()
		if visual is BattleCharacterSkinVisual:
			var skin := visual as BattleCharacterSkinVisual
			skin.skin_clock.elapsed = 0.0
			skin.skin_clock.secondary = false
			if skin.unit.id == target.id:
				if clip == &"buff": skin.sample_buff(frame * 0.083 + 0.001)
				elif clip == &"death": skin.sample_death((frame * 0.060 + 0.001) / skin.death_duration())
				else: skin.skin_clock.elapsed = frame * 0.083 + 0.001
		visual.sync_scene_art()
		visual.set_process(false)


func projection(shallow: bool, zoom: float) -> void:
	check(board.set_shallow_projection(shallow), "switch projection")
	board.reset_camera()
	board.zoom_camera(zoom, board.size * 0.5)
	board.pan_camera(Vector2(600, 435) - board.cell_center(target.cell))
	pose(&"idle", 0)


func capture(name: String, clip: StringName = &"idle", frame: int = 0) -> Image:
	pose(clip, frame)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	check(image.save_png(output.path_join(name)) == OK, "save " + name)
	var visual := board._presentation_visual(target.id) as BattleCharacterSkinVisual
	check(visual.class_still_sprite().texture == visual.skin_definition.animations.get_frame_texture(clip, frame), "selected frame " + name)
	var shadow := visual._ground_shadow.global_position
	rows.append({"file": name, "projection": "2:1" if board.shallow_projection else "4:3",
		"zoom": board.camera_view.zoom, "clip": clip, "frame": frame,
		"shadow": [shadow.x, shadow.y], "shadow_visible": visual._ground_shadow.is_visible_in_tree()})
	return image


func _run() -> void:
	if output.is_empty() or DisplayServer.get_name() == "headless":
		printerr("Use GPU renderer and -- --captures=<absolute directory>")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var profile := HeroHubState.create(73191, 4)
	check(profile.start_battle(), "start fixture battle")
	var bundle := HeroHubBattleFactory.create(profile)
	if bundle.is_empty():
		quit(1)
		return
	session = bundle.session
	var by_class: Dictionary[StringName, UnitState] = {}
	for unit: UnitState in session.units:
		var class_id: StringName = session.actor_loadouts[unit.id].class_id
		by_class[class_id] = unit
	# Ровная демонстрационная полоса изменяет только тестовую расстановку через BattleBoard.
	for y: int in 8:
		for x: int in 8:
			session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
			session.board.set_height_steps(Vector2i(x, y), 0)
	for index: int in session.units.size():
		check(session.board.move_unit(session.units[index], Vector2i(index, 7)), "park fixture")
	for index: int in ORDER.size():
		check(by_class.has(ORDER[index]), "roster contains " + String(ORDER[index]))
		if not by_class.has(ORDER[index]):
			session.close()
			quit(1)
			return
		check(session.board.move_unit(by_class[ORDER[index]], Vector2i(index, 6 - index)), "place fixture")
	target = by_class[&"sick_hobgoblin"]
	var before := snapshot()
	viewport = SubViewport.new()
	viewport.size = Vector2i(1200, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	board = BOARD.instantiate() as BattleDemoBoard
	board.size = Vector2(viewport.size)
	board.session = session
	board.camera_controls_enabled = false
	board.unit_visual_scene = UNIT
	board.tile_visual_scene = TILE
	board.environment_visual_scene = ENVIRONMENT
	viewport.add_child(board)
	board.refresh()
	board.get_node("CameraControls").hide()
	await process_frame
	board.set_process(false)
	for shallow: bool in [true, false]:
		var prefix := "2x1" if shallow else "4x3"
		projection(shallow, 1.0)
		await capture(prefix + "-roster.png")
		projection(shallow, 2.5)
		for clip: StringName in [&"idle", &"buff", &"death"]:
			for frame: int in 33:
				await capture("%s-%s-%02d.png" % [prefix, clip, frame], clip, frame)
	projection(true, 2.5)
	var initial := await capture("switch-before.png")
	projection(false, 2.5)
	await capture("switch-middle.png")
	projection(true, 2.5)
	var restored := await capture("switch-restored.png")
	check(initial.get_data() == restored.get_data(), "projection return is pixel exact")
	check(snapshot() == before, "render leaves state/RNG/revision unchanged")
	var metadata := FileAccess.open(output.path_join("capture.json"), FileAccess.WRITE)
	metadata.store_string(JSON.stringify({"source": "production board/factory/skins; sampled visual poses, no combat commands",
		"viewport": [1200, 720], "failed_checks": failed, "animation_speed": AnimationTiming.SPEED,
		"pixel_exact_projection_return": initial.get_data() == restored.get_data(), "frames": rows}, "\t"))
	metadata.close()
	viewport.queue_free()
	session.close()
	await process_frame
	print("HOB CAPTURE: %d images, %d failed checks" % [rows.size(), failed])
	quit(1 if failed > 0 else 0)
