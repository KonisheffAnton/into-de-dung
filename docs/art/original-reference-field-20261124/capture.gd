extends SceneTree

## Временная GPU-примерка PNG: ни Resource обликов, ни состояние боя не заменяются.
const BOARD_SCENE: PackedScene = preload("res://scenes/demo/battle/battle_board.tscn")
const UNIT_SCENE: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const TILE_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_comparison_tile.tscn")
const ENV_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_room_environment.tscn")
const IDS: Array[String] = ["fighter", "shieldbearer", "archer", "mage", "rogue"]
const VIEW_SIZE := Vector2i(1280, 720)
const TRIAL_SCALE := 0.6

var output_dir := ""
var models_dir := ""
var board: BattleDemoBoard
var session: BattleCoreReactionsSession
var failed: Array[String] = []

func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--captures="): output_dir = arg.trim_prefix("--captures=")
		elif arg.begins_with("--models="): models_dir = arg.trim_prefix("--models=")
	call_deferred("_run")

func _snapshot() -> Dictionary:
	return {"state": ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict(),
		"rng": session.context.get_rng().to_dict(), "counters": session.context.simulation_counters(),
		"revision": session.context.get_revision()}

func _check(ok: bool, label: String) -> void:
	if not ok:
		failed.append(label)
		printerr("FAIL REFERENCE FIELD: " + label)

func _run() -> void:
	if output_dir.is_empty() or models_dir.is_empty() or DisplayServer.get_name() == "headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output_dir)
	var profile := HeroHubState.create(73191, 4)
	_check(profile.start_battle(), "isolated profile starts")
	var bundle := HeroHubBattleFactory.create(profile)
	if bundle.is_empty():
		quit(1)
		return
	session = bundle.session as BattleCoreReactionsSession
	var before := _snapshot()
	var viewport := SubViewport.new()
	viewport.size = VIEW_SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	board = BOARD_SCENE.instantiate() as BattleDemoBoard
	board.size = Vector2(VIEW_SIZE)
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
	_check(board.grid_config.tile_size == Vector2(128, 64), "tile 128x64")
	_check(board.shallow_projection and is_equal_approx(board.camera_view.zoom, 1.0), "projection and camera100")
	# Скрываем только штатное представление, состояние и набор юнитов остаются прежними.
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.UNIT: visual.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	_check(viewport.get_texture().get_image().save_png(output_dir.path_join("field-gpu-empty.png")) == OK, "empty board saved")
	var records: Array[Dictionary] = []
	for index: int in IDS.size():
		var cell := Vector2i(index + 1, 6 - index)
		var floor_visual: BattleDemoIsoVisual
		for visual: BattleDemoIsoVisual in board._entity_visuals:
			if visual.grid_anchor != cell: continue
			if visual.role == BattleDemoIsoVisual.Role.FLOOR: floor_visual = visual
			_check(visual.role not in [BattleDemoIsoVisual.Role.WALL, BattleDemoIsoVisual.Role.PLATFORM], "no obstruction at " + str(cell))
		_check(floor_visual != null and not floor_visual.is_void, "safe floor " + str(cell))
		if floor_visual == null: continue
		var path := models_dir.path_join(IDS[index]).path_join("input-256.png")
		var image := Image.load_from_file(path)
		_check(image != null and image.get_size() == Vector2i(256, 256), "source PNG " + IDS[index])
		if image == null: continue
		var bounds := image.get_used_rect()
		var anchor := Vector2(128, bounds.end.y - 1)
		var holder := Node2D.new()
		holder.position = floor_visual.position + floor_visual.get_visual_offset()
		board._entities.add_child(holder)
		var sprite := Sprite2D.new()
		sprite.texture = ImageTexture.create_from_image(image)
		sprite.centered = false
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.scale = Vector2.ONE * TRIAL_SCALE
		sprite.position = -anchor * TRIAL_SCALE
		holder.add_child(sprite)
		# Целая экранная опора холста исключает пограничный выбор texel при NEAREST.
		var initial_origin := sprite.get_global_transform_with_canvas().origin
		sprite.position += initial_origin.round() - initial_origin
		var transform := sprite.get_global_transform_with_canvas()
		var screen_rect := transform * Rect2(Vector2.ZERO, Vector2(256, 256))
		_check(Rect2(Vector2.ZERO, Vector2(VIEW_SIZE)).encloses(screen_rect), "full canvas visible " + IDS[index])
		records.append({"id": IDS[index], "cell": [cell.x, cell.y], "source": path,
			"source_sha256": FileAccess.get_sha256(path), "anchor": [anchor.x, anchor.y],
			"scale": TRIAL_SCALE, "canvas_origin": [transform.origin.x, transform.origin.y],
			"canvas_scale": [transform.get_scale().x, transform.get_scale().y],
			"tile_center_screen": [holder.get_global_transform_with_canvas().origin.x, holder.get_global_transform_with_canvas().origin.y],
			"feet_screen": [(transform * anchor).x, (transform * anchor).y]})
	await process_frame
	await RenderingServer.frame_post_draw
	_check(_snapshot() == before, "state/RNG/counters/revision unchanged")
	_check(records.size() == 5, "five distinct figures")
	_check(viewport.get_texture().get_image().save_png(output_dir.path_join("field-gpu.png")) == OK, "field saved")
	var report := {"renderer": RenderingServer.get_current_rendering_method(), "viewport": [1280, 720],
		"tile_size": [128, 64], "camera_zoom": board.camera_view.zoom,
		"snapshot_unchanged": _snapshot() == before, "figures": records, "failed_checks": failed,
		"runtime_integration": false, "trial_scale_accepted": false}
	var file := FileAccess.open(output_dir.path_join("capture.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	board.queue_free()
	viewport.queue_free()
	session.close()
	await process_frame
	print("REFERENCE FIELD: %d failed checks" % failed.size())
	quit(1 if not failed.is_empty() else 0)
