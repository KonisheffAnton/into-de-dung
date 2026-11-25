extends SceneTree

## Выбираем готовые кадры только во временном представлении изолированной доски.
const BOARD_SCENE: PackedScene = preload("res://scenes/demo/battle/battle_board.tscn")
const UNIT_SCENE: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const TILE_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_comparison_tile.tscn")
const ENV_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_room_environment.tscn")
var package := ""
var output_dir := ""
var board: BattleDemoBoard
var session: BattleCoreReactionsSession
var viewport: SubViewport
var sprites: Array[Sprite2D] = []
var failed: Array[String] = []

func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--package="): package = arg.trim_prefix("--package=")
		elif arg.begins_with("--captures="): output_dir = arg.trim_prefix("--captures=")
	call_deferred("_run")

func _snapshot() -> Dictionary:
	return {"state": ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict(),
		"rng": session.context.get_rng().to_dict(), "counters": session.context.simulation_counters(),
		"revision": session.context.get_revision()}

func _check(ok: bool, label: String) -> void:
	if not ok:
		failed.append(label)
		printerr("FAIL FIELD MOTION: " + label)

func _path(relative: String) -> String:
	return package.path_join(relative).simplify_path()

func _add_actor(actor: Dictionary) -> Dictionary:
	var cell := Vector2i(int(actor.cell[0]), int(actor.cell[1]))
	var floor_visual: BattleDemoIsoVisual
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual.grid_anchor != cell: continue
		if visual.role == BattleDemoIsoVisual.Role.FLOOR: floor_visual = visual
		_check(visual.role not in [BattleDemoIsoVisual.Role.WALL, BattleDemoIsoVisual.Role.PLATFORM], "no obstacle " + str(cell))
	_check(floor_visual != null and not floor_visual.is_void, "safe floor " + str(cell))
	if floor_visual == null: return {}
	var holder := Node2D.new()
	## Только витрина: соседний пол не должен скрывать длинный эффект смерти.
	holder.z_index = 1
	holder.position = floor_visual.position + floor_visual.get_visual_offset()
	board._entities.add_child(holder)
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * float(actor.scale)
	sprite.position = -Vector2(float(actor.anchor[0]), float(actor.anchor[1])) * float(actor.scale)
	holder.add_child(sprite)
	var initial_origin := sprite.get_global_transform_with_canvas().origin
	sprite.position += initial_origin.round() - initial_origin
	var transform := sprite.get_global_transform_with_canvas()
	_check(transform.origin.is_equal_approx(Vector2(actor.origin[0], actor.origin[1])), "original canvas origin " + String(actor.id))
	_check(Rect2(0, 0, 1280, 720).encloses(transform * Rect2(0, 0, 256, 256)), "full canvas visible " + String(actor.id))
	sprites.append(sprite)
	return {"id": actor.id, "cell": actor.cell, "anchor": actor.anchor,
		"origin": [transform.origin.x, transform.origin.y], "scale": float(actor.scale)}

func _run() -> void:
	if package.is_empty() or output_dir.is_empty() or DisplayServer.get_name() == "headless":
		quit(1); return
	DirAccess.make_dir_recursive_absolute(output_dir)
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(package.path_join("manifest.json")))
	_check(manifest.groups.size() == 9, "nine groups")
	var profile := HeroHubState.create(73191, 4)
	_check(profile.start_battle(), "isolated battle")
	var bundle := HeroHubBattleFactory.create(profile)
	if bundle.is_empty(): quit(1); return
	session = bundle.session as BattleCoreReactionsSession
	var before := _snapshot()
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	board = BOARD_SCENE.instantiate() as BattleDemoBoard
	board.size = Vector2(1280, 720)
	board.session = session
	board.camera_controls_enabled = true
	board.unit_visual_scene = UNIT_SCENE
	board.tile_visual_scene = TILE_SCENE
	board.environment_visual_scene = ENV_SCENE
	viewport.add_child(board)
	board.refresh()
	board.get_node("CameraControls").hide()
	await process_frame
	await process_frame
	board.zoom_camera(1.0, board.size * 0.5)
	board.pan_camera(Vector2(640, 400) - (board.cell_center(Vector2i(3, 3)) + board.cell_center(Vector2i(4, 4))) * 0.5)
	_check(board.grid_config.tile_size == Vector2(128, 64) and board.shallow_projection, "original field projection")
	_check(is_equal_approx(board.camera_view.zoom, 1.0), "camera100")
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.UNIT: visual.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	_check(viewport.get_texture().get_image().save_png(output_dir.path_join("field-empty.png")) == OK, "empty field saved")
	var placements: Array[Dictionary] = []
	for actor: Dictionary in manifest.groups[0].actors: placements.append(_add_actor(actor))
	_check(sprites.size() == 5, "five actors")
	if sprites.size() != 5: session.close(); quit(1); return
	var groups: Array[Dictionary] = []
	for group: Dictionary in manifest.groups:
		var frame_sets: Array = []
		for actor: Dictionary in group.actors:
			var textures: Array[Texture2D] = []
			_check(actor.frames.size() == 33, "33 frames " + String(actor.clip_key))
			for index: int in actor.frames.size():
				var path := _path(actor.frames[index])
				_check(FileAccess.get_sha256(path) == actor.sha256_frames[index], "source SHA " + String(actor.clip_key) + "/" + str(index))
				var source := Image.load_from_file(path)
				_check(source != null and source.get_size() == Vector2i(256, 256), "source size")
				textures.append(ImageTexture.create_from_image(source))
			frame_sets.append(textures)
		var directory := output_dir.path_join(group.key)
		DirAccess.make_dir_recursive_absolute(directory)
		var records: Array[Dictionary] = []
		for frame_index: int in 33:
			for actor_index: int in 5:
				var textures: Array = frame_sets[actor_index]
				sprites[actor_index].texture = textures[frame_index] as Texture2D
			await process_frame
			await RenderingServer.frame_post_draw
			var path := directory.path_join("frame-%02d.png" % frame_index)
			_check(viewport.get_texture().get_image().save_png(path) == OK, "capture saved")
			records.append({"index": frame_index, "path": path, "sha256": FileAccess.get_sha256(path)})
		_check(_snapshot() == before, "state/RNG unchanged " + String(group.key))
		groups.append({"key": group.key, "durations_ms": group.durations_ms, "frames": records})
		print("FIELD MOTION: %s 33 frames captured" % String(group.key))
	var report := {"renderer": RenderingServer.get_current_rendering_method(), "canvas": [1280, 720],
		"groups": groups, "placements": placements, "snapshot_unchanged": _snapshot() == before,
		"showcase_actor_relative_z_index": 1,
		"failed_checks": failed, "runtime_integration": false}
	var file := FileAccess.open(output_dir.path_join("capture.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t")); file.close()
	board.queue_free(); viewport.queue_free(); session.close()
	await process_frame
	print("FIELD MOTION: %d failed checks" % failed.size())
	quit(1 if not failed.is_empty() else 0)
