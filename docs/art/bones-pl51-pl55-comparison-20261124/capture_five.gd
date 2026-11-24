extends SceneTree

## Снимает выбранные кости рядом с воином, не меняя состояние боевой сессии.
const BOARD_SCENE: PackedScene = preload("res://scenes/demo/battle/battle_board.tscn")
const UNIT_SCENE: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const TILE_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_comparison_tile.tscn")
const ENV_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_room_environment.tscn")
const VIEW_SIZE: Vector2i = Vector2i(1440, 1100)
const OFFSETS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]

var output_dir: String = ""
var variants_path: String = ""
var viewport: SubViewport
var board: BattleDemoBoard
var session: BattleCoreReactionsSession
var failed: Array[String] = []


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--captures="): output_dir = arg.trim_prefix("--captures=")
		elif arg.begins_with("--variants="): variants_path = arg.trim_prefix("--variants=")
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	if not ok:
		failed.append(label)
		printerr("FAIL BONES FIVE CAPTURE: " + label)


func _snapshot() -> Dictionary:
	return {"state": ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict(),
		"rng": session.context.get_rng().to_dict(), "counters": session.context.simulation_counters(),
		"revision": session.context.get_revision()}


func _find_floor(cell: Vector2i) -> BattleDemoIsoVisual:
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.FLOOR and visual.grid_anchor == cell: return visual
	return null


func _occupied_cells() -> Dictionary:
	var occupied: Dictionary = {}
	for unit: UnitState in session.units:
		if unit.is_alive(): occupied[unit.cell] = true
	var env: CombatEnvironmentState = session.state.environment
	if env != null:
		for fire: Dictionary in env.fires: occupied[fire.get("cell", Vector2i(-1, -1))] = true
		for acid: Vector2i in env.hazards.get("acid", []): occupied[acid] = true
		for trap: Dictionary in env.hazards.get("traps", []): occupied[trap.get("cell", Vector2i(-1, -1))] = true
		for corpse: Dictionary in env.corpses: occupied[corpse.get("cell", Vector2i(-1, -1))] = true
	return occupied


func _safe_floor(cell: Vector2i, occupied: Dictionary) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= board._view_width or cell.y >= board._view_height: return false
	if occupied.has(cell) or session.state.get_board().get_terrain(cell) != TerrainType.Type.FLOOR: return false
	var floor_found := false
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual.grid_anchor != cell: continue
		if visual.role == BattleDemoIsoVisual.Role.FLOOR:
			floor_found = true
			if visual.is_void or visual.burning: return false
		elif visual.role in [BattleDemoIsoVisual.Role.PLATFORM, BattleDemoIsoVisual.Role.WALL]: return false
	return floor_found


func _add_variant(entry: Dictionary, cell: Vector2i) -> Dictionary:
	var id := String(entry.get("id", ""))
	var floor_visual := _find_floor(cell)
	_check(floor_visual != null, id + " floor visual exists")
	if floor_visual == null: return {}
	var image := Image.load_from_file(String(entry.get("path", "")))
	_check(image != null and image.get_size() == Vector2i(64, 64), id + " source loads as 64x64")
	if image == null: return {}
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.scale = Vector2.ONE
	sprite.position = floor_visual.get_visual_offset() + Vector2(0.0, 0.5)
	floor_visual.add_child(sprite)
	var transform := sprite.get_global_transform_with_canvas()
	var center := transform.origin
	var bounds := Rect2(center - Vector2(32, 32), Vector2(64, 64))
	var used := image.get_used_rect()
	var visible_bounds := transform * Rect2(Vector2(used.position) - Vector2(32, 32), Vector2(used.size))
	_check(sprite.scale == Vector2.ONE and transform.get_scale().is_equal_approx(Vector2.ONE), id + " local and canvas scale are one")
	_check(bounds.position.x >= 0 and bounds.position.y >= 0 and bounds.end.x <= VIEW_SIZE.x and bounds.end.y <= VIEW_SIZE.y,
		id + " native sprite remains in viewport")
	var label := Label.new()
	label.text = id
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("d8d0b9"))
	label.add_theme_color_override("font_outline_color", Color("171b24"))
	label.add_theme_constant_override("outline_size", 3)
	return {"id": id, "path": String(entry.get("path", "")), "cell": [cell.x, cell.y],
		"viewport_bounds": [bounds.position.x, bounds.position.y, bounds.size.x, bounds.size.y],
		"visible_bounds": [visible_bounds.position.x, visible_bounds.position.y, visible_bounds.size.x, visible_bounds.size.y],
		"label": label, "sprite_bounds": bounds, "label_sprite_bounds": visible_bounds, "canvas_origin": [center.x, center.y]}


func _place_label(label: Label, sprite_bounds: Rect2, all_sprites: Array[Rect2], placed: Array[Rect2], warrior_bounds: Array[Rect2]) -> Rect2:
	var candidates: Array[Vector2] = [
		Vector2(sprite_bounds.get_center().x - label.size.x * 0.5, sprite_bounds.end.y + 3),
		Vector2(sprite_bounds.get_center().x - label.size.x * 0.5, sprite_bounds.position.y - label.size.y - 3),
		Vector2(sprite_bounds.position.x - label.size.x - 3, sprite_bounds.get_center().y - label.size.y * 0.5),
		Vector2(sprite_bounds.end.x + 3, sprite_bounds.get_center().y - label.size.y * 0.5)]
	for position: Vector2 in candidates:
		var rect := Rect2(position, label.size)
		if rect.position.x < 0 or rect.position.y < 0 or rect.end.x > VIEW_SIZE.x or rect.end.y > VIEW_SIZE.y: continue
		var overlap := false
		for other: Rect2 in all_sprites + warrior_bounds:
			if rect.intersects(other): overlap = true; break
		if overlap: continue
		for other_label: Rect2 in placed:
			if rect.intersects(other_label): overlap = true; break
		if not overlap:
			label.position = position
			return rect
	return Rect2()


func _run() -> void:
	if output_dir.is_empty() or variants_path.is_empty() or DisplayServer.get_name() == "headless":
		printerr("GPU renderer required for field capture")
		quit(1)
		return
	var variant_file := FileAccess.open(variants_path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(variant_file.get_as_text()) if variant_file != null else null
	if variant_file != null: variant_file.close()
	_check(parsed is Array and (parsed as Array).size() == 5, "five source variants supplied")
	if not (parsed is Array) or (parsed as Array).size() != 5: quit(1); return
	var profile := HeroHubState.create(73191, 4)
	_check(profile.start_battle(), "isolated battle starts")
	var bundle := HeroHubBattleFactory.create(profile)
	if bundle.is_empty(): quit(1); return
	session = bundle.session as BattleCoreReactionsSession
	var warrior: UnitState
	for unit: UnitState in session.units:
		if unit.is_alive() and unit.faction == Faction.Type.PLAYER and session.unit_visual_classes.get(unit.id, &"") == &"fighter":
			warrior = unit
			break
	_check(warrior != null, "live PLAYER fighter exists")
	if warrior == null: session.close(); quit(1); return
	var before := _snapshot()
	viewport = SubViewport.new()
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
	_check(board.grid_config.tile_size == Vector2(128, 64), "stone tile is 128x64")
	_check(board.shallow_projection and is_equal_approx(board.camera_view.zoom, 1.0), "shallow projection and camera 1.0")
	_check(board._view_width == 8 and board._view_height == 8, "battle field is 8x8")
	var warrior_visual: BattleCharacterSkinVisual
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.UNIT and visual.unit != null and visual.unit.id == warrior.id:
			warrior_visual = visual as BattleCharacterSkinVisual
	_check(warrior_visual != null and warrior_visual.skin_definition != null and warrior_visual.skin_definition.id == &"red_bastion",
		"fighter uses red_bastion skin")
	if warrior_visual == null: viewport.queue_free(); session.close(); quit(1); return
	_check(warrior.cell == Vector2i(1, 4), "fighter cell matches fixed relative arrangement")
	var warrior_transform := warrior_visual.get_global_transform_with_canvas()
	var body_rect := warrior_visual.vitals_body_screen_rects()
	# Диапазон охватывает голову, оружие и HUD вокруг опорной точки бойца.
	var warrior_bounds := Rect2(warrior_transform.origin + Vector2(-100, -140), Vector2(200, 220))
	if not body_rect.is_empty(): warrior_bounds = warrior_bounds.merge(body_rect[0])
	# Для подписей используются экранные тела и фактическое место виталий всех живых фигур.
	var warrior_rects: Array[Rect2] = []
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual.role != BattleDemoIsoVisual.Role.UNIT or visual.unit == null or not visual.unit.alive: continue
		for body: Rect2 in visual.vitals_body_screen_rects(): warrior_rects.append(body)
		var anchor := visual.get_visual_offset() + visual.get_unit_bars_offset() * board.grid_config.tile_size.x / 128.0
		var bar_origin := (visual.get_global_transform_with_canvas() * anchor).round()
		warrior_rects.append(Rect2(bar_origin + Vector2(-25, 0), Vector2(50, 26)))
	var occupied := _occupied_cells()
	var cells: Array[Vector2i] = []
	for offset: Vector2i in OFFSETS:
		var cell := warrior.cell + offset
		_check(_safe_floor(cell, occupied), "safe empty floor at offset %s" % [offset])
		cells.append(cell)
	_check(cells.size() == 5, "five fixed relative cells selected")
	var records: Array[Dictionary] = []
	var labels: Array[Label] = []
	var sprite_bounds: Array[Rect2] = []
	var visible_sprite_bounds: Array[Rect2] = []
	for index: int in 5:
		var entry: Dictionary = (parsed as Array)[index]
		_check(String(entry.get("id", "")) == "PL%d" % (51 + index), "variant order PL51–PL55")
		var record := _add_variant(entry, cells[index])
		if record.is_empty(): continue
		labels.append(record.label)
		sprite_bounds.append(record.sprite_bounds)
		visible_sprite_bounds.append(record.label_sprite_bounds)
		record.erase("label")
		record.erase("sprite_bounds")
		record.erase("label_sprite_bounds")
		records.append(record)
	var layer := CanvasLayer.new()
	layer.layer = 1
	viewport.add_child(layer)
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(overlay)
	var title := Label.new()
	title.text = "PL51–PL55 · камера 100% · исходные 64×64"
	title.position = Vector2(24, 18)
	title.add_theme_color_override("font_color", Color("d8d0b9"))
	title.add_theme_color_override("font_outline_color", Color("171b24"))
	title.add_theme_constant_override("outline_size", 3)
	overlay.add_child(title)
	for label: Label in labels: overlay.add_child(label)
	await process_frame
	var placed: Array[Rect2] = []
	var label_bounds: Array[Array] = []
	for index: int in labels.size():
		var label_rect := _place_label(labels[index], visible_sprite_bounds[index], visible_sprite_bounds, placed, warrior_rects)
		_check(not label_rect.size.is_zero_approx(), String(records[index].id) + " label avoids sprites, warrior and vitals bars")
		if not label_rect.size.is_zero_approx():
			placed.append(label_rect)
			label_bounds.append([label_rect.position.x, label_rect.position.y, label_rect.size.x, label_rect.size.y])
	await RenderingServer.frame_post_draw
	var unchanged := _snapshot() == before
	_check(unchanged, "state, RNG, counters and revision unchanged")
	var warrior_rect_json := [warrior_bounds.position.x, warrior_bounds.position.y, warrior_bounds.size.x, warrior_bounds.size.y]
	var save_error := viewport.get_texture().get_image().save_png(output_dir.path_join("field-full-100.png"))
	_check(save_error == OK, "full viewport saved")
	var report := {"renderer": RenderingServer.get_current_rendering_method(), "viewport": [VIEW_SIZE.x, VIEW_SIZE.y],
		"field_size": [board._view_width, board._view_height], "tile_size": [board.grid_config.tile_size.x, board.grid_config.tile_size.y],
		"camera_zoom": board.camera_view.zoom, "warrior": {"id": warrior.id, "class": String(warrior_visual.visual_class_id),
		"skin": String(warrior_visual.skin_definition.id), "cell": [warrior.cell.x, warrior.cell.y], "viewport_bounds": warrior_rect_json,
		"vitals_bounds": warrior_rects.map(func(rect: Rect2) -> Array[float]: return [rect.position.x, rect.position.y, rect.size.x, rect.size.y])},
		"variants": records, "label_bounds": label_bounds, "selected_cells_unique": cells.size(),
		"snapshot_unchanged": unchanged, "failed_checks": failed}
	var output := FileAccess.open(output_dir.path_join("capture-five.json"), FileAccess.WRITE)
	if output != null: output.store_string(JSON.stringify(report, "\t")); output.close()
	else: _check(false, "report written")
	board.queue_free()
	viewport.queue_free()
	session.close()
	await process_frame
	print("BONES FIVE CAPTURE: %d variants, %d failed checks" % [records.size(), failed.size()])
	quit(1 if not failed.is_empty() else 0)
