extends "res://tests/test_movement_path_style_ui.gd"

const PAIR = preload("res://sword_left_cursor/cursor_pair.gd")
const NATIVE = preload("res://sword_left_cursor/sword_styles.gd")
const FONT = preload("res://assets/ui/combat_fonts/combat_letters.ttf")
var _labels: Array[String] = []
var _notes: Array[String] = []

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(_captures)
	var profile := HeroHubState.create(9404, 4)
	profile.enable_mage_deck()
	profile.select_mage_host(profile.party[0])
	profile = ExpeditionTransitions.apply(profile, "start").profile
	var session: BattleCoreReactionsSession = HeroHubBattleFactory.create(profile).session
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1280, 850)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_viewport)
	_demo = CURRENT_BATTLE.instantiate() as HeroHubBattleView
	_demo.expedition_battle = true
	_demo.supplied_session = session
	_viewport.add_child(_demo)
	_demo.set_process(false)
	_demo.end_turn()
	_demo._confirm_selected_mulligan()
	session._enemy_index = session._enemy_ids.size()
	session.step_enemy()
	session.selected_id = session.living_ids(Faction.Type.PLAYER)[0]
	_demo._refresh()
	var board := _demo.board_view
	var mover := session.selected_unit()
	var enemy: UnitState
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.ENEMY and unit.is_alive(): enemy = unit; break
	for i: int in session.units.size(): session.board.move_unit(session.units[i], Vector2i(i, 0))
	for x: int in range(1, 9):
		for y: int in range(1, 6):
			session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
			session.board.set_height_steps(Vector2i(x, y), 0)
	session.board.move_unit(mover, Vector2i(2, 3))
	session.board.move_unit(enemy, Vector2i(6, 3))
	mover.height = 0
	enemy.height = 0
	_demo._refresh()
	_frame_route(board, mover.cell, enemy.cell, 1.0)
	await process_frame
	await process_frame
	# Ровное демонстрационное поле из штатных ассетов: сравниваем значки,
	# а не проходимость случайных препятствий исходного боя. Это только DTO показа.
	board._capture_board_view(session.board)
	board._view_heights.fill(0)
	board._view_terrain.fill(TerrainType.Type.FLOOR)
	board._view_fires.clear()
	board._view_hazards.clear()
	board._view_corpses.clear()
	board._view_collapse.clear()
	for i: int in range(board._view_units.size() - 1, -1, -1):
		if board._view_units[i].unit.id not in [mover.id, enemy.id]: board._view_units.remove_at(i)
	board._rebuild_visuals(false)
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual is BattleCharacterSkinVisual: (visual as BattleCharacterSkinVisual).ambient_animation_paused = true
	_demo._clear_forecast()
	board._path.assign([Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3)])
	board._overlay.queue_redraw()
	var endpoint := board._world_cell_center(enemy.cell)
	var briefs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_captures.path_join("briefs.json")))
	var native_view := SubViewport.new()
	native_view.size = Vector2i(32, 32)
	native_view.transparent_bg = true
	native_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(native_view)
	var sword: Node2D = NATIVE.new()
	native_view.add_child(sword)
	DirAccess.make_dir_recursive_absolute(_captures.path_join("native"))
	for i: int in 10:
		sword.variant = i
		sword.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		native_view.get_texture().get_image().save_png(_captures.path_join("native/N%02d.png" % (i + 1)))
	native_view.queue_free()
	var cursor: Node2D = PAIR.new()
	cursor.z_index = 4095
	# Верхний левый край фигуры оставляет значок на фактуре поля, а не на светлой броне.
	cursor.position = (board.global_position + board.world_to_view(endpoint) + Vector2(-28, -61)).round()
	_viewport.add_child(cursor)
	var center := board.global_position + board.world_to_view((board._world_cell_center(mover.cell) + endpoint) * 0.5)
	var crop := Rect2i(Vector2i(center) - Vector2i(250, 145), Vector2i(500, 240))
	DirAccess.make_dir_recursive_absolute(_captures.path_join("variants"))
	var detail_view := SubViewport.new()
	detail_view.size = Vector2i(170, 170)
	detail_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(detail_view)
	var bg := ColorRect.new()
	bg.color = Color("242c2f")
	bg.size = Vector2(170, 170)
	detail_view.add_child(bg)
	var enlarged: Node2D = PAIR.new()
	enlarged.position = Vector2(110, 39)
	enlarged.scale = Vector2(3, 3)
	detail_view.add_child(enlarged)
	var asset_view := SubViewport.new()
	asset_view.size = Vector2i(64, 64)
	asset_view.transparent_bg = true
	asset_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(asset_view)
	var isolated: Node2D = PAIR.new()
	isolated.position = Vector2(40, 16)
	asset_view.add_child(isolated)
	var cards: Array[Texture2D] = []
	var details: Array[Texture2D] = []
	var entries: Array[Dictionary] = []
	for i: int in 10:
		for family: String in ["N", "PL"]:
			var stem := "%s%02d" % [family, i + 1]
			var source := "native/" + stem + ".png" if family == "N" else "pixellab/" + stem + "/image.png"
			var icon := Image.load_from_file(_captures.path_join(source))
			if icon == null: printerr("Missing sword: " + source); quit(1); return
			cursor.set_sword(icon)
			enlarged.set_sword(icon)
			isolated.set_sword(icon)
			await process_frame
			await RenderingServer.frame_post_draw
			var full := _viewport.get_texture().get_image()
			var game := full.get_region(crop)
			var detail := detail_view.get_texture().get_image()
			full.save_png(_captures.path_join("variants/" + stem + "-full.png"))
			game.save_png(_captures.path_join("variants/" + stem + "-game.png"))
			detail.save_png(_captures.path_join("variants/" + stem + "-detail.png"))
			asset_view.get_texture().get_image().save_png(_captures.path_join("variants/" + stem + "-cursor.png"))
			cards.append(ImageTexture.create_from_image(game))
			details.append(ImageTexture.create_from_image(detail))
			_labels.append(stem + " · " + str(briefs.variants[i].name))
			_notes.append("Мой вариант · обычный курсор" if family == "N" else "PixelLab · обычный курсор")
			entries.append({"id": stem, "source": source, "region": [cursor.sword_region.position.x, cursor.sword_region.position.y, cursor.sword_region.size.x, cursor.sword_region.size.y], "draw_rect": [cursor.sword_rect.position.x, cursor.sword_rect.position.y, cursor.sword_rect.size.x, cursor.sword_rect.size.y]})
	await make_sheet(cards, details, 0, 20, "overview.png")
	await make_sheet(cards, details, 0, 10, "pairs-01-05.png")
	await make_sheet(cards, details, 10, 10, "pairs-06-10.png")
	await make_choices(briefs)
	var file := FileAccess.open(_captures.path_join("render.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"count": 20, "entries": entries, "route_end_cell": [enemy.cell.x, enemy.cell.y], "cursor_png_hotspot": [40, 16], "cursor_png_size": [64, 64], "detail_scale": 3, "game_scale": 1, "runtime_integration": false}, "\t"))
	file.close()
	_demo.queue_free()
	detail_view.queue_free()
	asset_view.queue_free()
	await process_frame
	print("SWORD LEFT CURSOR PAIRS: 10 native + 10 PixelLab rendered; pointer fixed")
	quit(0)

func make_choices(briefs: Dictionary) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1320, 1170)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var textures: Array[Texture2D] = []
	for i: int in 10:
		for family: String in ["N", "PL"]:
			textures.append(ImageTexture.create_from_image(Image.load_from_file(_captures.path_join("variants/%s%02d-cursor.png" % [family, i + 1]))))
	var canvas := Node2D.new()
	view.add_child(canvas)
	canvas.draw.connect(func() -> void:
		canvas.draw_rect(Rect2(0, 0, 1320, 1170), Color("171d20"))
		canvas.draw_string(FONT, Vector2(24, 44), "МЕЧ СЛЕВА ОТ КУРСОРА", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("f4e5c7"))
		canvas.draw_string(FONT, Vector2(24, 80), "10 моих вариантов + 10 PixelLab · обычная стрелка одинакова · увеличение ×4", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("b7c1c3"))
		for i: int in 10:
			var p := Vector2(20 + (i % 2) * 650, 110 + (i / 2) * 210)
			canvas.draw_rect(Rect2(p, Vector2(630, 196)), Color("242c2f"))
			canvas.draw_string(FONT, p + Vector2(14, 28), "%02d · %s" % [i + 1, briefs.variants[i].name], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("edce92"))
			canvas.draw_string(FONT, p + Vector2(30, 56), "Мой N%02d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b7c1c3"))
			canvas.draw_string(FONT, p + Vector2(346, 56), "PixelLab PL%02d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b7c1c3"))
			canvas.draw_texture_rect_region(textures[i * 2], Rect2(p + Vector2(48, 62), Vector2(208, 128)), Rect2(8, 12, 52, 32))
			canvas.draw_texture_rect_region(textures[i * 2 + 1], Rect2(p + Vector2(362, 62), Vector2(208, 128)), Rect2(8, 12, 52, 32))
	)
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(_captures.path_join("choices.png"))
	view.queue_free()
	await process_frame

func make_sheet(cards: Array[Texture2D], details: Array[Texture2D], first: int, count: int, filename: String) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1440, 126 + ceili(float(count) / 2.0) * 324)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var canvas := Node2D.new()
	view.add_child(canvas)
	canvas.draw.connect(func() -> void:
		canvas.draw_rect(Rect2(Vector2.ZERO, Vector2(view.size)), Color("171d20"))
		canvas.draw_string(FONT, Vector2(24, 42), "МЕЧ СЛЕВА ОТ ОБЫЧНОГО КУРСОРА", HORIZONTAL_ALIGNMENT_LEFT, -1, 29, Color("f4e5c7"))
		canvas.draw_string(FONT, Vector2(24, 76), "Мои варианты N — слева. PixelLab PL — справа. Одни и те же 10 заданий.", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("c4cccc"))
		canvas.draw_string(FONT, Vector2(24, 103), "Поле 1:1 · курсор ×3 · меч всегда слева от стрелки · без внедрения", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8c9b9e"))
		for n: int in count:
			var i := first + n
			var p := Vector2(20 + (n % 2) * 710, 124 + (n / 2) * 324)
			canvas.draw_rect(Rect2(p, Vector2(690, 308)), Color("242c2f"))
			canvas.draw_string(FONT, p + Vector2(14, 29), _labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("edce92"))
			canvas.draw_texture(cards[i], p + Vector2(10, 45))
			canvas.draw_texture(details[i], p + Vector2(514, 95))
			canvas.draw_string(FONT, p + Vector2(574, 78), "×3", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8c9b9e"))
			canvas.draw_string(FONT, p + Vector2(12, 300), _notes[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("b7c1c3"))
	)
	canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(_captures.path_join(filename))
	view.queue_free()
	await process_frame
