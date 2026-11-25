extends "res://tests/test_movement_path_style_ui.gd"

const MARKER = preload("res://art_underfoot_attack/marker_draw.gd")
const FONT = preload("res://assets/ui/combat_fonts/combat_letters.ttf")
const NAMES = MARKER.NAMES
const NOTES = MARKER.NOTES

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(_captures)
	DirAccess.make_dir_recursive_absolute(_captures.path_join("variants"))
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
		if visual is BattleCharacterSkinVisual:
			(visual as BattleCharacterSkinVisual).ambient_animation_paused = true
			# Вариант раскладки только для сравнения: штатные полосы закрывают наземный знак.
			visual._vitals_hud.position.y = -95
			visual._vitals_hud.queue_redraw()
	_demo._clear_forecast()
	# Маршрут и маркер только для этой композиции: над полом, под фигурой цели.
	board._path.clear()
	board._overlay.queue_redraw()
	var endpoint := board._world_cell_center(enemy.cell)
	var route_preview := Node2D.new()
	board._overlay.add_child(route_preview)
	var route := PackedVector2Array()
	for cell: Vector2i in [Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3)]:
		route.append(board._world_cell_center(cell))
	route_preview.draw.connect(func() -> void: BattleMovementPathStyle.draw_path(route_preview, route, 0.5, false))
	route_preview.queue_redraw()
	var floor_visual: BattleDemoIsoVisual
	for visual: BattleDemoIsoVisual in board._entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.FLOOR and visual.grid_anchor == enemy.cell:
			floor_visual = visual
			break
	if floor_visual == null:
		printerr("Missing target floor visual")
		quit(1)
		return
	var marker: Node2D = MARKER.new()
	marker.position = floor_visual.get_visual_offset() + Vector2(0, 0.5)
	floor_visual.add_child(marker)
	var target_screen := board.global_position + board.world_to_view(endpoint)
	var center := board.global_position + board.world_to_view((board._world_cell_center(mover.cell) + board._world_cell_center(enemy.cell)) * 0.5)
	var crop := Rect2i(Vector2i(center) - Vector2i(260, 205), Vector2i(520, 300))
	var cards: Array[Texture2D] = []
	var details: Array[Texture2D] = []
	var detail_view := SubViewport.new()
	detail_view.size = Vector2i(200, 150)
	detail_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(detail_view)
	detail_view.transparent_bg = true
	var detail_marker: Node2D = MARKER.new()
	detail_marker.position = Vector2(100, 75)
	detail_marker.scale = Vector2(3, 3)
	detail_view.add_child(detail_marker)
	for index: int in 10:
		marker.variant = index
		detail_marker.variant = index
		marker.queue_redraw()
		detail_marker.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var full := _viewport.get_texture().get_image()
		var game := full.get_region(crop)
		var isolated_marker := detail_view.get_texture().get_image()
		var detail := full.get_region(Rect2i(Vector2i(target_screen) + Vector2i(-50, -108), Vector2i(100, 140)))
		detail.resize(200, 280, Image.INTERPOLATE_NEAREST)
		var stem := "U%02d" % (index + 1)
		full.save_png(_captures.path_join("variants/" + stem + "-full.png"))
		game.save_png(_captures.path_join("variants/" + stem + "-game.png"))
		detail.save_png(_captures.path_join("variants/" + stem + "-detail.png"))
		isolated_marker.save_png(_captures.path_join("variants/" + stem + "-marker.png"))
		cards.append(ImageTexture.create_from_image(game))
		details.append(ImageTexture.create_from_image(detail))
	await make_sheet(cards, details, 0, 10, "overview.png")
	await make_sheet(cards, details, 0, 6, "options-01-06.png")
	await make_sheet(cards, details, 6, 4, "options-07-10.png")
	var metadata := {"native_scale": 1.0, "detail_scale": 2, "isolated_marker_scale": 3, "count": 10, "route_end_cell": [6, 3], "marker_cell": [6, 3], "marker_anchor": "enemy cell floor center", "marker_layer": "target terrain visual child", "vitals_offset_y_fixture_only": -95, "mouse_cursor_changed": false, "names": NAMES, "notes": NOTES,
		"crop": [crop.position.x, crop.position.y, crop.size.x, crop.size.y], "source": "approved catalog4 models and native tiles; flat presentation-only fixture", "runtime_integration": false}
	var file := FileAccess.open(_captures.path_join("render.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(metadata, "\t"))
	file.close()
	_demo.queue_free()
	detail_view.queue_free()
	await process_frame
	print("UNDERFOOT ATTACK: 10 rendered; target cell marker; no cursor changes")
	quit(0)

func make_sheet(cards: Array[Texture2D], details: Array[Texture2D], first: int, count: int, filename: String) -> void:
	var rows := ceili(float(count) / 2.0)
	var view := SubViewport.new()
	view.size = Vector2i(1560, 126 + rows * 384)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var canvas := Node2D.new()
	view.add_child(canvas)
	canvas.draw.connect(func() -> void:
		canvas.draw_rect(Rect2(Vector2.ZERO, Vector2(view.size)), Color("171d20"))
		canvas.draw_string(FONT, Vector2(28, 43), "АТАКА: МАРКЕР ПОД ВРАГОМ", HORIZONTAL_ALIGNMENT_LEFT, -1, 29, Color("f4e5c7"))
		canvas.draw_string(FONT, Vector2(28, 76), "Конец дорожки на клетке цели · два меча под ногами · курсор мыши не меняется", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("c4cccc"))
		canvas.draw_string(FONT, Vector2(28, 103), "Поле 1:1 · цель ×2 · полоски над фигурой — только для этой примерки", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8c9b9e"))
		for n: int in count:
			var index := first + n
			var p := Vector2(20 + (n % 2) * 770, 124 + (n / 2) * 384)
			canvas.draw_rect(Rect2(p, Vector2(750, 368)), Color("242c2f"))
			canvas.draw_string(FONT, p + Vector2(16, 29), "%02d  %s" % [index + 1, NAMES[index]], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("edce92"))
			canvas.draw_texture(cards[index], p + Vector2(10, 45))
			canvas.draw_texture(details[index], p + Vector2(540, 66))
			canvas.draw_string(FONT, p + Vector2(624, 57), "×2", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8c9b9e"))
			canvas.draw_string(FONT, p + Vector2(12, 360), NOTES[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("b7c1c3"))
	)
	canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(_captures.path_join(filename))
	view.queue_free()
	await process_frame
