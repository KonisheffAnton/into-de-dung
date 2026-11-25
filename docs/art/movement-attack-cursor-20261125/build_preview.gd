extends "res://tests/test_movement_path_style_ui.gd"

const CURSOR = preload("res://art_attack_cursor/cursor_draw.gd")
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
	cursor.position = board.global_position + board.world_to_view(endpoint) + Vector2(1, -44)
	_viewport.add_child(cursor)
	var center := board.global_position + board.world_to_view((board._world_cell_center(mover.cell) + endpoint) * 0.5)
	var crop := Rect2i(Vector2i(center) - Vector2i(280, 155), Vector2i(580, 280))
	await process_frame
	await RenderingServer.frame_post_draw
	var full := _viewport.get_texture().get_image()
	full.save_png(_captures.path_join("full.png"))
	var detail := full.get_region(crop)
	detail.save_png(_captures.path_join("game-1x.png"))
	var tex := ImageTexture.create_from_image(detail)
	var sheet := SubViewport.new()
	sheet.size = Vector2i(920, 430)
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sheet)
	var canvas := Node2D.new()
	sheet.add_child(canvas)
	canvas.draw.connect(func() -> void:
		canvas.draw_rect(Rect2(0, 0, 920, 430), Color("171d20"))
		canvas.draw_string(FONT, Vector2(24, 39), "ДОРОЖКА ДО ВРАГА · АТАКА НА КУРСОРЕ", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("f4e5c7"))
		canvas.draw_string(FONT, Vector2(24, 72), "Указатель мыши сообщает действие над целью", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("bbc6c7"))
		canvas.draw_texture(tex, Vector2(20, 104))
		canvas.draw_rect(Rect2(625, 104, 275, 280), Color("242c2f"))
		canvas.draw_string(FONT, Vector2(653, 140), "Курсор ×4", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("edce92"))
		canvas.draw_string(FONT, Vector2(653, 350), "Обычная атака", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("bbc6c7"))
		canvas.draw_string(FONT, Vector2(24, 413), "Штатные модели и точки · визуальный пример, без внедрения", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("8c9b9e"))
	)
	var enlarged: Node2D = CURSOR.new()
	enlarged.position = Vector2(683, 190)
	enlarged.scale = Vector2(4, 4)
	canvas.add_child(enlarged)
	canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	sheet.get_texture().get_image().save_png(_captures.path_join("preview.png"))
	var file := FileAccess.open(_captures.path_join("render.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"route_end_cell": [enemy.cell.x, enemy.cell.y], "cursor_anchor": "mouse over enemy torso", "icon": "single basic-attack sword; concept drawing", "runtime_integration": false, "crop": [crop.position.x, crop.position.y, crop.size.x, crop.size.y]}, "\t"))
	file.close()
	_demo.queue_free()
	sheet.queue_free()
	await process_frame
	print("ATTACK CURSOR PREVIEW: target route and mouse attack icon rendered")
	quit(0)
