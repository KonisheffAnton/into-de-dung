extends "res://tests/test_movement_path_style_ui.gd"

const CURSOR = preload("res://art_twin_swords_cursor/cursor_styles.gd")
const FONT = preload("res://assets/ui/combat_fonts/combat_letters.ttf")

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
	var cursor: Node2D = CURSOR.new()
	cursor.z_index = 4095
	cursor.position = board.global_position + board.world_to_view(endpoint) + Vector2(-38, -70)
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
	var enlarged: Node2D = CURSOR.new()
	enlarged.position = Vector2(39, 39)
	enlarged.scale = Vector2(3, 3)
	detail_view.add_child(enlarged)
	var asset_view := SubViewport.new()
	asset_view.size = Vector2i(64, 64)
	asset_view.transparent_bg = true
	asset_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(asset_view)
	var isolated: Node2D = CURSOR.new()
	isolated.position = Vector2(12, 12)
	asset_view.add_child(isolated)
	var cards: Array[Texture2D] = []
	var details: Array[Texture2D] = []
	for i: int in 10:
		cursor.variant = i
		enlarged.variant = i
		isolated.variant = i
		cursor.queue_redraw()
		enlarged.queue_redraw()
		isolated.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var stem := "T%02d" % (i + 1)
		var full := _viewport.get_texture().get_image()
		var game := full.get_region(crop)
		var detail := detail_view.get_texture().get_image()
		full.save_png(_captures.path_join("variants/" + stem + "-full.png"))
		game.save_png(_captures.path_join("variants/" + stem + "-game.png"))
		detail.save_png(_captures.path_join("variants/" + stem + "-detail.png"))
		asset_view.get_texture().get_image().save_png(_captures.path_join("variants/" + stem + "-cursor.png"))
		cards.append(ImageTexture.create_from_image(game))
		details.append(ImageTexture.create_from_image(detail))
	await make_sheet(cards, details, 0, 10, "overview.png")
	await make_sheet(cards, details, 0, 6, "options-01-06.png")
	await make_sheet(cards, details, 6, 4, "options-07-10.png")
	await make_choices()
	var file := FileAccess.open(_captures.path_join("render.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"count": 10, "names": CURSOR.NAMES, "notes": CURSOR.NOTES,
		"route_end_cell": [enemy.cell.x, enemy.cell.y], "cursor_anchor": "upper-left edge of enemy", "cursor_png_hotspot": [12, 12],
		"cursor_png_size": [64, 64], "detail_scale": 3, "game_scale": 1, "runtime_integration": false,
		"crop": [crop.position.x, crop.position.y, crop.size.x, crop.size.y]}, "\t"))
	file.close()
	_demo.queue_free()
	detail_view.queue_free()
	asset_view.queue_free()
	await process_frame
	print("TWIN SWORDS CURSOR: 10 variants rendered; no runtime integration")
	quit(0)

func make_sheet(cards: Array[Texture2D], details: Array[Texture2D], first: int, count: int, filename: String) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1440, 126 + ceili(float(count) / 2.0) * 324)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var canvas := Node2D.new()
	view.add_child(canvas)
	canvas.draw.connect(func() -> void:
		canvas.draw_rect(Rect2(Vector2.ZERO, Vector2(view.size)), Color("171d20"))
		canvas.draw_string(FONT, Vector2(24, 42), "ДВА МЕЧА ПРЯМО НА СТРЕЛКЕ", HORIZONTAL_ALIGNMENT_LEFT, -1, 29, Color("f4e5c7"))
		canvas.draw_string(FONT, Vector2(24, 76), "10 вариантов в цветах курсора. Дорожка доходит до врага.", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("c4cccc"))
		canvas.draw_string(FONT, Vector2(24, 103), "Поле 1:1 · курсор ×3 · только визуальные предложения", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8c9b9e"))
		for n: int in count:
			var i := first + n
			var p := Vector2(20 + (n % 2) * 710, 124 + (n / 2) * 324)
			canvas.draw_rect(Rect2(p, Vector2(690, 308)), Color("242c2f"))
			canvas.draw_string(FONT, p + Vector2(14, 29), "%02d  %s" % [i + 1, CURSOR.NAMES[i]], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("edce92"))
			canvas.draw_texture(cards[i], p + Vector2(10, 45))
			canvas.draw_texture(details[i], p + Vector2(514, 95))
			canvas.draw_string(FONT, p + Vector2(574, 78), "×3", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8c9b9e"))
			canvas.draw_string(FONT, p + Vector2(12, 300), CURSOR.NOTES[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("b7c1c3"))
	)
	canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(_captures.path_join(filename))
	view.queue_free()
	await process_frame

func make_choices() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1200, 1170)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var textures: Array[Texture2D] = []
	for i: int in 10:
		textures.append(ImageTexture.create_from_image(Image.load_from_file(_captures.path_join("variants/T%02d-cursor.png" % (i + 1)))))
	var canvas := Node2D.new()
	view.add_child(canvas)
	canvas.draw.connect(func() -> void:
		canvas.draw_rect(Rect2(0, 0, 1200, 1170), Color("171d20"))
		canvas.draw_string(FONT, Vector2(24, 44), "ДВА МЕЧА ПРЯМО НА СТРЕЛКЕ", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("f4e5c7"))
		canvas.draw_string(FONT, Vector2(24, 80), "10 вариантов · светлая заливка и тёмный контур курсора", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("b7c1c3"))
		for i: int in 10:
			var p := Vector2(20 + (i % 2) * 590, 110 + (i / 2) * 210)
			canvas.draw_rect(Rect2(p, Vector2(570, 196)), Color("242c2f"))
			canvas.draw_string(FONT, p + Vector2(14, 28), "%02d · %s" % [i + 1, CURSOR.NAMES[i]], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("edce92"))
			canvas.draw_texture_rect_region(textures[i], Rect2(p + Vector2(20, 32), Vector2(176, 160)), Rect2(8, 8, 44, 40))
			canvas.draw_string(FONT, p + Vector2(220, 92), "Увеличение ×4", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("b7c1c3"))
			canvas.draw_string(FONT, p + Vector2(445, 76), "Размер 1:1", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("b7c1c3"))
			canvas.draw_texture(textures[i], p + Vector2(455, 88))
	)
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(_captures.path_join("choices.png"))
	view.queue_free()
	await process_frame
