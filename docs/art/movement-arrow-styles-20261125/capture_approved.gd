extends SceneTree

const UNIT_SCENE: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const CLASSES: Array[StringName] = [&"fighter", &"shieldbearer", &"archer", &"mage", &"rogue"]
const FEET: Array[Vector2] = [Vector2(320, 400), Vector2(448, 400), Vector2(576, 400), Vector2(704, 400), Vector2(832, 400)]
const TILE_SIZE := Vector2(128.0, 64.0)
const OUTPUT_SIZE := Vector2i(1280, 720)

var _viewport: SubViewport
var _output_directory: String
var _background_path: String
var _failures: Array[String] = []
var _unit_records: Array[Dictionary] = []

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	_output_directory = ""
	_background_path = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--output="): _output_directory = argument.trim_prefix("--output=")
		elif argument.begins_with("--background="): _background_path = argument.trim_prefix("--background=")
	if _output_directory.is_empty() or not _output_directory.is_absolute_path():
		_failures.append("--output должен быть абсолютным путём")
	if _background_path.is_empty() or not _background_path.is_absolute_path():
		_failures.append("--background должен быть абсолютным путём к PNG")
	if not _failures.is_empty():
		printerr("APPROVED ARROW CAPTURE FAILED: ", "; ".join(_failures))
		quit(2)
		return
	var directory_error := DirAccess.make_dir_recursive_absolute(_output_directory)
	if directory_error != OK:
		_failures.append("не удалось создать каталог вывода: %s" % error_string(directory_error))
		_finish(false)
		return
	var background_image := Image.new()
	var image_error := background_image.load(_background_path)
	if image_error != OK or background_image.get_size() != OUTPUT_SIZE:
		_failures.append("исходный PNG должен читаться и иметь размер 1280×720")
		_finish(false)
		return
	if DisplayServer.get_name() == "headless":
		_finish(false, true)
		return
	var background_texture := ImageTexture.create_from_image(background_image)
	_viewport = SubViewport.new()
	_viewport.size = OUTPUT_SIZE
	_viewport.transparent_bg = false
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	var background := TextureRect.new()
	background.name = "SavedFieldBackground"
	background.texture = background_texture
	background.position = Vector2.ZERO
	background.size = Vector2(OUTPUT_SIZE)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_viewport.add_child(background)
	await process_frame
	await RenderingServer.frame_post_draw
	var background_save_error := _viewport.get_texture().get_image().save_png(_output_directory.path_join("background-only.png"))
	if background_save_error != OK: _failures.append("не удалось сохранить background-only.png")
	for index: int in CLASSES.size():
		_add_runtime_visual(index, CLASSES[index], FEET[index])
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var capture := _viewport.get_texture().get_image()
	if capture.is_empty() or capture.get_size() != OUTPUT_SIZE:
		_failures.append("GPU не вернул кадр 1280×720")
	else:
		var save_error := capture.save_png(_output_directory.path_join("approved-board.png"))
		if save_error != OK: _failures.append("не удалось сохранить approved-board.png")
	_finish(_failures.is_empty())

func _add_runtime_visual(index: int, class_id: StringName, feet: Vector2) -> void:
	var skin_id := CharacterSkinCatalog.resolve_id(class_id)
	var visual := UNIT_SCENE.instantiate() as BattleCharacterSkinVisual
	if visual == null:
		_failures.append("сцена юнита не создала BattleCharacterSkinVisual: %s" % class_id)
		return
	visual.role = BattleDemoIsoVisual.Role.UNIT
	visual.show_ground_shadow = false
	_viewport.add_child(visual)
	var config := IsoGridConfig.new()
	config.tile_size = TILE_SIZE
	var state: Dictionary = _visual_values(index + 1, class_id, skin_id)
	if not visual.apply_view(state, config):
		_failures.append("apply_view не применил штатный облик %s/%s" % [class_id, skin_id])
	visual.position = feet
	visual.ambient_animation_paused = true
	# Повторная синхронизация после паузы фиксирует штатный still для снимка.
	visual.sync_scene_art()
	visual.set_process(false)
	# Только витрина стрелок: полосы не должны подменять сравнение рисунка маршрута.
	(visual.get_node("VitalsHud") as Node2D).hide()
	(visual.get_node("StatusHud") as Node2D).hide()
	var still := visual.class_still_sprite()
	if still == null or still.texture == null:
		_failures.append("runtime still отсутствует для %s/%s" % [class_id, skin_id])
		return
	var definition := CharacterSkinCatalog.definition(class_id, skin_id)
	var source_path := still.texture.resource_path
	if source_path.is_empty(): source_path = String(still.texture.get_meta(&"original_texture_path", ""))
	_unit_records.append({
		"class_id": String(class_id),
		"skin_id": String(definition.id) if definition != null else String(skin_id),
		"default_skin_id": String(CharacterSkinCatalog.resolve_id(class_id)),
		"faction": "PLAYER",
		"feet_screen": [feet.x, feet.y],
		"get_unit_art_scale": visual.get_unit_art_scale(),
		"texture_scale": definition.texture_scale if definition != null else null,
		"source_facing_x": definition.source_facing_x if definition != null else null,
		"source_facing": "left" if definition != null and definition.source_facing_x < 0 else "right",
		"rendered_facing": "right",
		"mirrored_for_player_facing": definition != null and definition.source_facing_x < 0,
		"texture_source_path": source_path,
		"texture_origin_local": [still.position.x, still.position.y],
		"texture_scale_local": [still.scale.x, still.scale.y],
		"texture_transform_global": _transform_record(still.global_transform),
		"visible": still.visible,
	})

func _visual_values(unit_id: int, class_id: StringName, skin_id: StringName) -> Dictionary:
	var status_entries: Array[Dictionary] = []
	return {
		"cell": Vector2i(unit_id, 1), "half_steps": 0,
		"unit": {"id": unit_id, "faction": int(Faction.Type.PLAYER), "name": String(class_id), "alive": true,
			"hp": 100.0, "hp_max": 100.0, "balance": 0.0, "balance_max": 100.0},
		"visual_class_id": class_id, "visual_skin_id": skin_id,
		"selected": false, "inspected": false, "hovered": false, "acting": false,
		"forecast_entry": {}, "show_rear": false, "summon_pending": false,
		"armor_values": {}, "shield_view": {}, "raised_shield_view": {},
		"reaction_view": {}, "action_resources_view": {}, "status_entries": status_entries,
	}

func _transform_record(value: Transform2D) -> Dictionary:
	return {
		"x": [value.x.x, value.x.y], "y": [value.y.x, value.y.y],
		"origin": [value.origin.x, value.origin.y],
	}

func _finish(success: bool, headless_rejection: bool = false) -> void:
	var report := {
		"result": "PASS" if success else ("REJECTED_HEADLESS" if headless_rejection else "FAIL"),
		"headless_rejection": headless_rejection,
		"failures": _failures,
		"background_source_path": _background_path,
		"background_size": [OUTPUT_SIZE.x, OUTPUT_SIZE.y],
		"grid_tile_size": [TILE_SIZE.x, TILE_SIZE.y],
		"scene_source_path": "res://scenes/demo/visuals/art_trial_unit.tscn",
		"units": _unit_records,
	}
	if not _output_directory.is_empty() and _output_directory.is_absolute_path():
		var file := FileAccess.open(_output_directory.path_join("capture-approved.json"), FileAccess.WRITE)
		if file != null: file.store_string(JSON.stringify(report, "\t") + "\n")
		else: printerr("APPROVED ARROW CAPTURE: не удалось сохранить capture-approved.json")
	if not success: printerr("APPROVED ARROW CAPTURE ", "REJECTED_HEADLESS" if headless_rejection else "FAILED", ": ", "; ".join(_failures))
	else: print("APPROVED ARROW CAPTURE: PASS")
	quit(0 if success else 1)
