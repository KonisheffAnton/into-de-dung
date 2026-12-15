extends "res://tests/test_battle_action_performance.gd"

## Опциональный прогон. Время операций измеряем отдельно от интервалов сцены.
var _results: Array[Dictionary] = []
var _actor: UnitState
var _targets: Array[UnitState] = []
var _pre_draw: int = 0
var _post_draw: int = 0
var _started_frame: int = 0
var _drawn_frame: int = 0
var _request_visible: bool = false
var _request_drawn: int = 0
var _focus_changes: int = 0
var _windowed: bool = false
var _clock: Array[Dictionary] = []
var _pending_wheel: Dictionary = {}

func _on_pre_draw() -> void:
	_pre_draw = Time.get_ticks_usec()
	_request_visible = is_instance_valid(demo) and demo._execution_worker.is_started() \
		and demo._phase_label.is_visible_in_tree() and demo._phase_label.text == BattleDemo._request_caption(demo._execution_worker.method)
	if not _pending_wheel.is_empty():
		_pending_wheel.zoom_draw = demo.board_view.camera_view.zoom
		_pending_wheel = {}

func _sync_clock() -> void:
	# Внешняя трасса использует другой таймер. Сохраняем обе границы чтения часов.
	var first := Time.get_ticks_usec()
	var unix := Time.get_unix_time_from_system()
	_clock.append({"before_us": first, "unix_s": unix, "after_us": Time.get_ticks_usec()})

func _focus_changed() -> void:
	_focus_changes += 1

func _on_draw() -> void:
	_post_draw = Time.get_ticks_usec()
	if _request_visible and _request_drawn == 0: _request_drawn = _post_draw
	if _started_frame > 0 and _drawn_frame == 0: _drawn_frame = _post_draw

func _on_presented(_frame: Dictionary) -> void:
	if _started_frame == 0: _started_frame = Time.get_ticks_usec()


func _run() -> void:
	_windowed = DisplayServer.get_name() != "headless"
	var camera_only := OS.get_cmdline_user_args().has("--camera-only")
	var trace_only := camera_only or OS.get_cmdline_user_args().has("--trace-only")
	if _windowed:
		root.focus_entered.connect(_focus_changed)
		root.focus_exited.connect(_focus_changed)
		if OS.get_cmdline_user_args().has("--request-focus") and not root.has_focus():
			root.grab_focus()
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	RenderingServer.frame_post_draw.connect(_on_draw)
	for stress: bool in [false, true]:
		var cold := Time.get_ticks_usec()
		session = _fixture(stress)
		check(session != null, "valid v09 expedition fixture, stress=%s" % stress)
		if session == null: continue
		var fixture_ms := _elapsed(cold)
		cold = Time.get_ticks_usec()
		demo = HERO_BATTLE_SCENE.instantiate() as HeroHubBattleView
		demo.supplied_session = session
		demo.expedition_battle = true
		root.add_child(demo)
		demo._presentation_player.frame_started.connect(_on_presented)
		var init_ms := _elapsed(cold)
		await process_frame
		var row := {"units": session.units.size(), "operations": {}, "windows": {}, "fixture_ms": fixture_ms,
			"scene_init_ms": init_ms, "first_interval_ms": _elapsed(cold)}
		for warmup: int in 23: await process_frame
		row.display_start = _display_metadata()
		_results.append(row)
		var before := ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict()
		var rng := session.context.get_rng().to_dict()
		var counters := session.context.simulation_counters()
		if not trace_only: _measure_operations(row.operations)
		_sync_clock()
		for shallow: bool in [false, true, false]:
			var start := Time.get_ticks_usec()
			check(demo.board_view.set_shallow_projection(shallow), "projection switch allowed")
			var key := "2x1" if shallow else "4x3" if not row.windows.has("4x3") else "return"
			var window := {"switch_ms": _elapsed(start)}
			row.windows[key] = window
			for settle: int in 6: await process_frame
			if _windowed:
				_check_vitals_layout(true)
				await _check_forecast_layout()
			window.idle = await _frames(120)
			if key == "return": continue
			window.camera = await _frames(144, true)
			demo.board_view.zoom_camera(1.0, demo.board_view.size * 0.5)
			for settle: int in 8: await process_frame
			if _windowed: _check_vitals_layout(false)
			window.zoom = await _frames(144, true)
			demo.board_view.reset_camera()
			if camera_only: continue
			await _card_window(window)
			if demo.is_execution_pending():
				_abort_pending()
				return
		check(session.context.simulation_counters() == counters and session.context.get_rng().to_dict() == rng
			and ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict() == before,
			"BT, camera and card previews preserve live graph, RNG and counters")
		row.display_end = _display_metadata()
		if camera_only:
			_sync_clock()
			demo.queue_free()
			await process_frame
			_targets.clear()
			continue
		demo._action_bar_requested(&"attack:v09_volley")
		demo.handle_cell(_targets[0].cell)
		var cell := _targets[1].cell
		var started := Time.get_ticks_usec()
		demo.handle_cell(cell)
		row.volley = await _await_action(started)
		if demo.is_execution_pending():
			_abort_pending()
			return
		check(session.last_receipt != null and session.last_receipt.status == ActionReceipt.APPLIED
			and _actor.action_resources.get_main_left() == 0, "live Volley completes")
		started = Time.get_ticks_usec()
		demo.end_turn()
		row.end_turn = await _await_action(started)
		if demo.is_execution_pending():
			_abort_pending()
			return
		check(session.phase == BattleTacticalSession.Phase.ENEMY_TURN, "enemy turn reached")
		row.end_turn.plan_started = demo._execution_worker.has_enemy_plan()
		demo._ai_delay = 0.0
		started = Time.get_ticks_usec()
		await process_frame
		row.enemy = await _await_action(started)
		if demo.is_execution_pending():
			_abort_pending()
			return
		row.enemy.planned = demo._execution_worker.last_enemy_plan_used
		check(session.phase != BattleTacticalSession.Phase.FAULTED, "first enemy step completes")
		check(row.end_turn.plan_started and row.enemy.planned, "unchanged enemy step uses the isolated plan")
		_sync_clock()
		demo.queue_free()
		await process_frame
		_targets.clear()
	if _windowed and camera_only:
		await _run_zoom_bar_regression()
	var file := FileAccess.open("user://battle-v09-pacing.json", FileAccess.WRITE)
	check(file != null, "open timing report")
	if file != null:
		file.store_string(JSON.stringify({"runtime": _runtime_metadata(), "runs": _results, "failed": failed,
			"trace_only": trace_only, "camera_only": camera_only, "clock": _clock}, "\t", true, true))
		file.close()
	print("BATTLE V09 PACING RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _run_zoom_bar_regression() -> void:
	# Отдельная сцена изолирует раскладку полос от окон измерения pacing.
	session = _fixture(true)
	check(session != null and session.units.size() == 32, "zoom bars fixture creates 32 fighters")
	if session == null:
		_targets.clear()
		return
	var board: BattleBoard = session.board
	var staging: Array[Vector2i] = []
	for y: int in board.height:
		for x: int in board.width:
			var cell := Vector2i(x, y)
			if not board.is_occupied(cell) and not Rect2i(7, 5, 10, 6).has_point(cell):
				staging.append(cell)
	check(staging.size() >= session.units.size(), "zoom bars setup has enough outer staging cells")
	if staging.size() < session.units.size():
		session.close()
		_targets.clear()
		return
	for index: int in session.units.size():
		var cell := staging[index]
		board.set_terrain(cell, TerrainType.Type.FLOOR)
		check(board.move_unit(session.units[index], cell), "zoom bars fighter moves through board to staging")
	for index: int in session.units.size():
		var cell := Vector2i(8 + index % 8, 7 + (index >> 3))
		board.set_terrain(cell, TerrainType.Type.FLOOR)
		check(board.set_height_steps(cell, 0), "zoom bars packed cell uses ground height")
		check(board.move_unit(session.units[index], cell), "zoom bars fighter moves through board into packed rectangle")

	demo = HERO_BATTLE_SCENE.instantiate() as HeroHubBattleView
	demo.supplied_session = session
	demo.expedition_battle = true
	root.add_child(demo)
	for settle: int in 8: await process_frame
	var before := ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict()
	for shallow: bool in [false, true, false]:
		check(demo.board_view.set_shallow_projection(shallow), "zoom bars projection switch succeeds")
		demo.board_view.reset_camera()
		for settle: int in 6: await process_frame
		var label := "2:1" if shallow else "4:3"
		_check_zoom_bar_layout(true, label + " at overview")
		await _check_forecast_layout(label)
		for zoom: float in [0.34, 0.42, 0.5, 0.62, 0.75, 0.90, 0.94, 0.97]:
			demo.board_view.zoom_camera(zoom, demo.board_view.size * 0.5)
			for settle: int in 8: await process_frame
			var stage_label := "%s at %.0f%%" % [label, zoom * 100.0]
			_check_zoom_bar_layout(true, stage_label)
			if zoom in [0.62, 0.94, 0.97]: await _check_forecast_layout(stage_label, true)
		demo.board_view.zoom_camera(1.0, demo.board_view.size * 0.5)
		for settle: int in 8: await process_frame
		_check_zoom_bar_layout(false, label + " at 100%")
	# Следим за FRAGCOORD шейдера при дробном stretch. Маска в логических
	# координатах может вырезать заливку даже у разнесённых полос.
	var initial_scale := root.content_scale_factor
	root.content_scale_factor = initial_scale * 0.9
	for settle: int in 6: await process_frame
	check(not is_equal_approx(root.get_final_transform().x.length(), 1.0), "fixture exercises fractional stretch")
	for shallow: bool in [true, false]:
		check(demo.board_view.set_shallow_projection(shallow), "fractional zoom projection switch succeeds")
		demo.board_view.reset_camera()
		demo.board_view.zoom_camera(0.75, demo.board_view.size * 0.5)
		for settle: int in 8: await process_frame
		_check_zoom_bar_layout(true, "fractional stretch " + ("2:1" if shallow else "4:3"))
	root.content_scale_factor = initial_scale
	for settle: int in 6: await process_frame
	for panel: Control in [demo._compact_inspection, demo._status, demo._mage_label, demo._diagnostics, demo._character_card]:
		check(panel in demo.board_view.vitals_hud_controls, "zoom bars account for " + panel.name)
	demo._diagnostics.show()
	for settle: int in 6: await process_frame
	var diagnostics := root.get_final_transform() * demo._diagnostics.get_global_rect()
	for visual: BattleDemoIsoVisual in demo.board_view._entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.UNIT:
			check(not diagnostics.intersects(visual.vitals_screen_bounds()), "zoom bars avoid open diagnostics")
	check(ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict() == before,
		"camera zoom and projection preserve the positioned battle snapshot")
	# Выход из дерева закрывает сессию штатно и освобождает её представление.
	demo.queue_free()
	await process_frame
	_targets.clear()

func _check_zoom_bar_layout(overview: bool, label: String) -> void:
	var bars: Array[Rect2] = []
	var segments: Array[PackedVector2Array] = []
	var segment_ids: Array[int] = []
	var shifted: int = 0
	var linked: int = 0
	var bad_body_occlusion: int = 0
	var image := root.get_texture().get_image() if overview else null
	var final_transform: Transform2D = root.get_final_transform()
	var visuals: Array[BattleDemoIsoVisual] = []
	var models: Dictionary[int, Array] = {}
	for visual: BattleDemoIsoVisual in demo.board_view._entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.UNIT and visual.unit != null and visual.unit.alive:
			visuals.append(visual)
			models[visual.unit.id] = visual.vitals_body_screen_rects()
	for visual: BattleDemoIsoVisual in visuals:
		var bar := visual.vitals_screen_bounds()
		check(bar.has_area(), "zoom bar exists " + label)
		if not bar.has_area(): continue
		var base: Rect2 = visual.vitals_screen_bounds(true)
		var is_shifted: bool = bar.position.distance_to(base.position) > 0.5
		if is_shifted: shifted += 1
		var has_link := is_instance_valid(visual._vitals_link) and visual._vitals_link.is_visible_in_tree()
		if has_link:
			linked += 1
			var line := visual._vitals_link
			check(line.get_point_count() >= 2, "link has endpoints " + label)
			if line.get_point_count() >= 2:
				var screen_transform := final_transform * line.get_global_transform_with_canvas()
				var start := screen_transform * line.get_point_position(0)
				var finish := screen_transform * line.get_point_position(line.get_point_count() - 1)
				check(start.distance_to(finish) > 0.01, "link is nondegenerate %d " % visual.unit.id + label)
				check(finish.distance_to(bar.get_center()) < 1.0, "link ends at its own stack " + label)
				var body := Rect2()
				for part: Rect2 in models[visual.unit.id]:
					body = body.merge(part) if body.has_area() else part
				check(body.grow(1.0).has_point(start), "link starts on its own fighter " + label)
				# Проверяем каждый участок Line2D, включая возможные изгибы.
				for point: int in range(1, line.get_point_count()):
					segments.append(PackedVector2Array([
						screen_transform * line.get_point_position(point - 1),
						screen_transform * line.get_point_position(point)
					]))
					segment_ids.append(visual.unit.id)
		if overview:
			check(has_link == is_shifted, "each shifted bar has exactly its own visible link " + label)
			if visual.forecast_entry.is_empty():
				check(_has_hp_fill(image, bar), "rendered green HP fill for %d " % visual.unit.id + label)
		if overview and not visual.selected:
			var covered_area: float = 0.0
			for other: BattleDemoIsoVisual in visuals:
				if other == visual: continue
				for body: Rect2 in models[other.unit.id]:
					if bar.intersects(body): covered_area += bar.intersection(body).get_area()
			if covered_area > bar.get_area() * 0.1: bad_body_occlusion += 1
		if overview:
			for previous: Rect2 in bars:
				check(not bar.intersects(previous), "zoom bars do not overlap " + label)
		bars.append(bar)
	# Проверяем экранные отрезки независимо от алгоритма размещения.
	var crossing := ""
	var occlusion := ""
	# Половина ширины учитывает край линии, малый допуск убирает шум float.
	for i: int in segments.size():
		for visual: BattleDemoIsoVisual in visuals:
			if visual.unit.id == segment_ids[i]: continue
			var group := BattleUnitVitalsPainter.with_forecast(
				visual.vitals_screen_bounds(), visual.unit, visual.forecast_entry)
			if not group.has_area(): continue
			if _zoom_segment_hits_rect(segments[i][0], segments[i][1], group.grow(0.6499)):
				occlusion = "%d / %d" % [segment_ids[i], visual.unit.id]
				break
		if not occlusion.is_empty(): break
	check(occlusion.is_empty(), "zoom links avoid foreign vital groups " + label + " " + occlusion)
	for i: int in segments.size():
		for j: int in range(i + 1, segments.size()):
			if segment_ids[i] == segment_ids[j]: continue
			if _zoom_links_intersect(segments[i][0], segments[i][1], segments[j][0], segments[j][1]):
				crossing = "%d / %d" % [segment_ids[i], segment_ids[j]]
				break
		if not crossing.is_empty(): break
	check(crossing.is_empty(), "zoom links do not intersect " + label + " " + crossing)
	check(bars.size() == 32, "all 32 zoom bars are present " + label)
	if overview:
		check(shifted > 0 and linked == shifted, "shifted zoom bars have visible links " + label)
		check(bad_body_occlusion == 0, "nonselected zoom bars have at most 10% body coverage " + label)
	else:
		check(shifted == 0 and linked == 0, "100% restores original zoom bar anchors without links " + label)

func _zoom_segment_hits_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	# Проверяем границы независимо от способа прокладки выноски.
	if not rect.has_area(): return false
	if rect.has_point(a) or rect.has_point(b): return true
	var top_left := rect.position
	var top_right := Vector2(rect.end.x, rect.position.y)
	var bottom_right := rect.end
	var bottom_left := Vector2(rect.position.x, rect.end.y)
	return _zoom_links_intersect(a, b, top_left, top_right) \
		or _zoom_links_intersect(a, b, top_right, bottom_right) \
		or _zoom_links_intersect(a, b, bottom_right, bottom_left) \
		or _zoom_links_intersect(a, b, bottom_left, top_left)

func _zoom_links_intersect(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> bool:
	# Допуск в экранных пикселях учитывает касания и коллинеарные наложения.
	const EPS: float = 0.01
	var ab := b - a
	var cd := d - c
	if ab.cross(c - a) * ab.cross(d - a) < 0 and cd.cross(a - c) * cd.cross(b - c) < 0:
		return true
	for p: Vector2 in [a, b]:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, c, d)) <= EPS: return true
	for p: Vector2 in [c, d]:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) <= EPS: return true
	return false

func _has_hp_fill(image: Image, bar: Rect2) -> bool:
	# Фикстура с полным HP. Геометрия может быть верна даже при полностью
	# вырезанной маской заливке, поэтому проверяем и сам кадр GPU.
	if image == null or not Rect2(Vector2.ZERO, image.get_size()).encloses(bar): return false
	var fill := Color("a2bf7b")
	var y := roundi(bar.end.y) - 12
	for x: int in range(roundi(bar.position.x) + 2, roundi(bar.end.x) - 2):
		var color := image.get_pixel(x, y)
		if absf(color.r - fill.r) < 0.02 and absf(color.g - fill.g) < 0.02 and absf(color.b - fill.b) < 0.02:
			return true
	return false

func _check_forecast_layout(packed_label: String = "", multiple: bool = false) -> void:
	# Только тест размещения опубликованных данных. Сценарий с картой ниже
	# отдельно строит настоящий прогноз на копии состояния.
	var board := demo.board_view
	var saved := board.forecast
	var forecast := AttackForecast.new()
	forecast.status = ActionReceipt.APPLIED
	if multiple:
		# В нижнем ряду место под подпись ограничивают панели боевого HUD.
		for index: int in range(1, session.units.size(), 5):
			forecast.units[session.units[index].id] = {"after": {"hp": 0.0, "alive": false}}
	else:
		forecast.units[_targets[1].id] = {"after": {"hp": 0.0, "alive": false}}
	board.forecast = forecast
	board.refresh_forecast()
	for settle: int in 3: await process_frame
	_check_vitals_layout(true, forecast.units)
	if not packed_label.is_empty(): _check_zoom_bar_layout(true, packed_label + " with lethal forecast")
	board.forecast = saved
	board.refresh_forecast()
	for settle: int in 3: await process_frame
	_check_vitals_layout(true)

func _check_vitals_layout(overview: bool, lethal: Dictionary = {}) -> void:
	var bars: Array[Rect2] = []
	var shifted := 0
	var overlaps := 0
	var linked := 0
	for visual: BattleDemoIsoVisual in demo.board_view._entity_visuals:
		if visual.role != BattleDemoIsoVisual.Role.UNIT: continue
		var bar := visual.vitals_screen_bounds()
		if not bar.has_area(): continue
		if bar != visual.vitals_screen_bounds(true): shifted += 1
		if is_instance_valid(visual._vitals_link) and visual._vitals_link.is_visible_in_tree(): linked += 1
		if lethal.has(visual.unit.id):
			check(not visual.forecast_entry.is_empty(), "lethal forecast published on target")
			# Независимые от раскладчика границы двух строк под стеком.
			bar = bar.merge(Rect2(bar.get_center().x - 32.0, bar.end.y + 14.0, 64.0, 26.0))
		for previous: Rect2 in bars:
			if bar.intersects(previous): overlaps += 1
		bars.append(bar)
	check(bars.size() == session.units.size(), "every living fighter retains a bar")
	if overview:
		check(shifted > 0 and overlaps == 0 and linked == shifted, "overview separates crowded bars with links")
	else:
		check(shifted == 0 and linked == 0, "regular zoom restores original anchors and removes links")

func _abort_pending() -> void:
	# Пока не получен join, диагностике тоже запрещено читать живую сессию.
	check(false, "timeout awaiting ownership")
	demo.free()
	quit(1)

func _elapsed(start: int) -> float:
	return float(Time.get_ticks_usec() - start) / 1000.0

func _fixture(stress: bool) -> BattleCoreReactionsSession:
	var profile := HeroHubState.create_v09(98114)
	var archer: HeroProgression
	for hero: HeroProgression in profile.heroes.values():
		if hero.class_id == &"archer": archer = hero
	archer.random_active = &"attack:v09_volley"
	profile.party.assign([archer.id])
	for hero: HeroProgression in profile.heroes.values():
		if profile.party.size() < 3 and hero != archer: profile.party.append(hero.id)
	profile.mage_deck.host_hero_id = archer.id
	var started := ExpeditionTransitions.apply(profile, "start")
	if not started.is_ok(): return null
	var bundle := HeroHubBattleFactory.create(started.profile)
	if bundle.is_empty(): return null
	var battle: BattleCoreReactionsSession = bundle.session
	_actor = battle.board.get_unit_by_id(bundle.hero_units[archer.id])
	for unit: UnitState in battle.units:
		if unit.is_hostile_to(_actor): _targets.append(unit)
	if not battle.confirm_mage_deployment() or battle.confirm_mage_mulligan([]).status != ActionReceipt.APPLIED or not battle.start_battle():
		battle.close()
		return null
	if battle.phase == BattleTacticalSession.Phase.ENEMY_TURN and not battle._refill(Faction.Type.PLAYER):
		battle.close()
		return null
	# Одинаковая линия для двух целей и фиксированный набор карт в обоих размерах.
	for index: int in 3:
		var cell := Vector2i(3 + index, 12)
		battle.board.set_terrain(cell, TerrainType.Type.FLOOR)
		battle.board.set_height_steps(cell, 0)
		if not battle.board.move_unit(_actor if index == 0 else _targets[index - 1], cell):
			battle.close()
			return null
	var deck := battle.state.deck
	for card: Dictionary in deck.cards:
		if card.type_id != "card.fire": continue
		if not deck.hand_ids.has(card.id):
			deck.draw_ids[deck.draw_ids.find(card.id)] = deck.hand_ids[0]
			deck.hand_ids[0] = card.id
		break
	if stress and not _expand(battle):
		battle.close()
		return null
	battle.selected_id = _actor.id
	if battle.state.deck.catalog_version != 9 or not MageDeckRules.references_valid(battle.context) \
			or ItemSimulationSnapshot.capture(battle.state, []).code != ItemSnapshotResult.Code.OK:
		battle.close()
		return null
	return battle

func _expand(battle: BattleCoreReactionsSession) -> bool:
	var owners := battle.state.get_owners()
	var inventories := battle.state.get_inventories()
	var equipment := battle.state.get_equipment_facades()
	# Дополнительные противники без класса используют штатную базовую атаку.
	while battle.units.size() < 32:
		var cell := _find_free_cell(battle, Vector2i(-1, -1))
		if cell.x < 0: return false
		var unit := _clone_unit(_targets[0], cell, owners, inventories, equipment, battle)
		if unit == null: return false
		unit.archetype_id = &""
		unit.combat_perks = CombatPerksState.new()
		unit.combat_perks.uses_bonus_actions = true
		battle.actor_loadouts.erase(unit.id)
		battle.unit_visual_classes.erase(unit.id)
		battle.state.card_effects.ordinary_attacks[-1].attack_id = "demo_strike"
	battle.state = _replace_state(battle.state, owners, inventories, equipment)
	var ids: Array[int] = []
	for unit: UnitState in battle.units: ids.append(unit.id)
	var pairs: Array[Dictionary] = []
	for actor: int in ids:
		for target: int in ids:
			if actor != target: pairs.append({"actor_unit_id": actor, "target_unit_id": target})
	var context := battle.context
	context._state = battle.state
	context._move_rules = MoveRules.new(ids, 1, &"spatial_move_v1")
	context._attack_rules = AttackRules.new(ids, pairs, context.get_attack_rules().get_definitions())
	return battle.units.size() == 32

func _measure_operations(values: Dictionary) -> void:
	var witness := BattleForecastFreshness.capture(session)
	var options := BattleV09BT.candidates(session, _actor)
	check(not options.is_empty(), "ordinary attack candidate exists")
	if options.is_empty(): return
	var command: Command = options[0].command
	var start := Time.get_ticks_usec()
	var packet := ForecastSimulation.prepare(session.context, session._queue, command, true)
	values["prepare_ms"] = _elapsed(start)
	values["clone_fallbacks"] = int(packet.cloned_state == null)
	start = Time.get_ticks_usec()
	var forecast := ForecastSimulation.run_prepared(packet)
	values["simulation_ms"] = _elapsed(start)
	check(forecast.status == ActionReceipt.APPLIED and command is AttackCommand, "ordinary forecast applied")

	var presentation := ActionPresentationState.capture(session.state)
	var unsupported: Array[StringName] = []
	var operations := {
		"process": demo._process.bind(0.0), "panel": demo._refresh_mage,
		"validate": command.validate.bind(session.context),
		"references": MageDeckRules.references_valid.bind(session.context),
		"board": demo.board_view.refresh, "board_prepare": demo.board_view.prepare_refresh,
		"publish": demo.board_view.publish_refresh, "rules_copy": session.context.get_attack_rules,
		"capture": ItemSimulationSnapshot.capture.bind(session.state, unsupported),
		"vitals": demo.board_view._sync_vitals_model_masks,
		"hud": demo._render_presentation_hud.bind(presentation),
		"candidates": BattleV09BT.candidates.bind(session, _actor),
		"choose": BattleV09BT.choose.bind(session, _actor),
	}
	if witness != null: operations["matches"] = witness.matches.bind(session)
	for key: String in operations:
		var samples: Array[float] = []
		var count := 3 if key in ["choose", "candidates"] else 10 if key in ["capture", "board", "board_prepare", "publish", "validate"] else 40
		if key in ["choose", "candidates"] and session.units.size() == 32: count = 1
		for iteration: int in count:
			if key == "candidates":
				var started := Time.get_ticks_usec()
				values["candidate_count"] = BattleV09BT.candidates(session, _actor).size()
				samples.append(_elapsed(started))
			else: samples.append(_time_call(operations[key]))
		values[key] = _summarize(samples)
		print("V09 ", session.units.size(), " ", key, " median ms ", values[key].median_ms)
	check(values.candidate_count > 1, "multi-candidate decision")
	demo._refresh()

func _summarize(samples: Array[float]) -> Dictionary:
	var summary := super._summarize(samples)
	var late := 0
	for sample: float in samples:
		if sample > 1000.0 / 60.0: late += 1
	summary["over_60hz"] = late
	return summary

func _start_frame() -> Dictionary:
	return {"start_us": Time.get_ticks_usec(), "focused": _windowed and root.has_focus(),
		"focus_epoch": _focus_changes}

func _end_frame(sample: Dictionary) -> float:
	var end := Time.get_ticks_usec()
	sample.end_us = end
	sample.focused = sample.focused and sample.focus_epoch == _focus_changes and root.has_focus()
	if sample.start_us <= _pre_draw and _pre_draw <= _post_draw and _post_draw <= end:
		sample.pre_us = _pre_draw
		sample.post_us = _post_draw
	return float(end - int(sample.start_us)) / 1000.0

func _frames(count: int, camera: bool = false) -> Dictionary:
	var frames: Array[float] = []
	var main: Array[float] = []
	var draw: Array[float] = []
	var tail: Array[float] = []
	var trace: Array[Dictionary] = []
	var focused := 0
	var moved := 0
	var responses := 0
	for index: int in count:
		var sample := _start_frame()
		if camera:
			sample.zoom_before = demo.board_view.camera_view.zoom
		if camera and index % 6 == 0:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_WHEEL_UP if index % 36 < 18 else MOUSE_BUTTON_WHEEL_DOWN
			event.pressed = true
			event.factor = 1.0
			event.position = demo.board_view.get_global_transform_with_canvas() * (demo.board_view.size * 0.5)
			event.global_position = event.position
			sample.wheel = true
			# Импульс проходит через маршрутизацию HUD. Отметка исключает создание события.
			sample.input_us = Time.get_ticks_usec()
			root.push_input(event, true)
			sample.handled_us = Time.get_ticks_usec()
			sample.zoom_handled = demo.board_view.camera_view.zoom
			event.pressed = false
			root.push_input(event, true)
			if _windowed: _pending_wheel = sample
		await process_frame
		frames.append(_end_frame(sample))
		if camera:
			_pending_wheel = {}
			sample.zoom_after = demo.board_view.camera_view.zoom
			if sample.zoom_before != sample.zoom_after: moved += 1
			if sample.has("input_us") and sample.zoom_before != sample.zoom_handled:
				if not _windowed or (sample.has("pre_us") and sample.get("zoom_draw") == sample.zoom_handled):
					responses += 1
		if sample.has("pre_us"):
			main.append(float(sample.pre_us - sample.start_us) / 1000.0)
			draw.append(float(sample.post_us - sample.pre_us) / 1000.0)
			tail.append(float(sample.end_us - sample.post_us) / 1000.0)
		if sample.focused: focused += 1
		trace.append(sample)
	if camera:
		check(moved >= count / 6, "wheel changes camera scale")
		check(responses == count / 6, "each viewport pulse changes zoom before the next draw")
	return {"interval": _summarize(frames), "focused": focused, "trace": trace, "moved": moved,
		"main": _summarize(main) if not main.is_empty() else {},
		"draw_wait": _summarize(draw) if not draw.is_empty() else {},
		"after_draw": _summarize(tail) if not tail.is_empty() else {}}

func _card_window(window: Dictionary) -> void:
	var deck := session.state.deck
	var slot := -1
	for index: int in deck.hand_ids.size():
		if deck.card(deck.hand_ids[index]).type_id == "card.fire": slot = index
	check(slot >= 0, "fire card available")
	if slot < 0: return
	var start := Time.get_ticks_usec()
	demo._choose_card_slot(slot)
	window.input_ms = _elapsed(start)
	var deadline := Time.get_ticks_msec() + 15000
	while demo.is_execution_pending() and Time.get_ticks_msec() < deadline: await process_frame
	if demo.is_execution_pending(): return
	var cell := _targets[0].cell
	demo.board_view.hover_cell = cell
	start = Time.get_ticks_usec()
	demo._hover(cell)
	window.hover_ms = _elapsed(start)
	while demo._elemental_forecast == null and Time.get_ticks_msec() < deadline: await process_frame
	window.ready_ms = _elapsed(start)
	if demo.is_execution_pending(): return
	window.freshness_fallbacks = int(demo._action_forecast_freshness == null)
	check(demo._elemental_forecast != null and demo._elemental_forecast.status == ActionReceipt.APPLIED, "live card forecast")
	window.ready = await _frames(60)
	demo.board_view.hover_cell = Vector2i(-1, -1)
	demo._clear_action_mode()
	demo._refresh()

func _await_action(start: int) -> Dictionary:
	var frames: Array[float] = []
	var trace: Array[Dictionary] = []
	var worker_ms := -1.0
	var focused := 0
	_started_frame = 0
	_drawn_frame = 0
	_request_drawn = 0
	while demo.is_execution_pending() and _elapsed(start) < 30000.0:
		var sample := _start_frame()
		sample.worker = demo._execution_worker.is_started()
		if not demo._refresh_followup.is_empty(): sample.refresh_stage = demo._refresh_stage
		if worker_ms < 0.0 and not demo._execution_worker.is_started(): worker_ms = _elapsed(start)
		await process_frame
		frames.append(_end_frame(sample))
		if sample.focused: focused += 1
		trace.append(sample)
	check(not frames.is_empty() and not demo.is_execution_pending(), "action entered and left pending")
	if _windowed:
		check(_request_drawn >= start and _request_drawn < _drawn_frame, "request feedback is drawn before playback")
	return {"duration_ms": _elapsed(start), "worker_until_ms": worker_ms, "focused": focused, "trace": trace,
		"request_draw_ms": float(_request_drawn - start) / 1000.0 if _request_drawn >= start else -1.0,
		"first_playback_ms": float(_started_frame - start) / 1000.0 if _started_frame >= start else -1.0,
		"first_draw_ms": float(_drawn_frame - start) / 1000.0 if _drawn_frame >= start else -1.0,
		"interval": _summarize(frames) if not frames.is_empty() else {}}
