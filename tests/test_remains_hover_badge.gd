extends SceneTree

const BOARD_SCENE: PackedScene = preload("res://scenes/demo/battle/battle_board.tscn")
const UNIT_SCENE: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const TILE_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_comparison_tile.tscn")
const ENV_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_room_environment.tscn")
var passed := 0
var failed := 0
var captures := ""
var viewport: SubViewport
var board: BattleDemoBoard
var session: BattleCoreReactionsSession
var target := Vector2i(2, 4)

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): captures = argument.trim_prefix("--captures=")
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL REMAINS HOVER BADGE: " + label)

func _audit() -> Dictionary:
	return {"state": ItemSimulationSnapshot.capture(session.state, []).snapshot.to_dict(),
		"rng": session.context.get_rng().to_dict(), "counters": session.context.simulation_counters(),
		"revision": session.context.get_revision()}

func _motion(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = point
	board._gui_input(event)

func _hover_target() -> void:
	_motion(board.cell_center(target) + Vector2(10, 4))
	check(board._remains_hover_cell == target, "real motion picks target tile")

func _freeze_ambient() -> void:
	for visual: BattleManagedUnitVisual in board._unit_visuals.values():
		visual.ambient_animation_paused = true

func _capture(name: String) -> Image:
	await process_frame
	await process_frame
	if DisplayServer.get_name() == "headless": return null
	await RenderingServer.frame_post_draw
	var picture := viewport.get_texture().get_image()
	if not captures.is_empty():
		DirAccess.make_dir_recursive_absolute(captures)
		check(picture.save_png(captures.path_join(name + ".png")) == OK, "capture " + name)
	return picture

func _check_icon(picture: Image, count: int) -> void:
	if picture == null: return
	var bounds := board._corpse_count_badge.screen_rect(board._overlay, board.remains_badge_anchor(), count)
	var icon_position := Vector2i(bounds.position + Vector2(3, 2))
	var icon := BattleCorpseCountBadge.ICON.get_image()
	var total := 0
	var exact := 0
	for y: int in 16:
		for x: int in 16:
			var color := icon.get_pixel(x, y)
			if color.a < 1.0: continue
			total += 1
			if picture.get_pixelv(icon_position + Vector2i(x, y)).is_equal_approx(color): exact += 1
	check(total > 0 and total == exact, "native icon stays pixel-exact above all tiles and bodies")
	print("ICON PIXELS: %d/%d" % [exact, total])

func _refill(faction: Faction.Type) -> void:
	var ids: Array[int] = []
	for unit: UnitState in session.board.get_all_units():
		if unit.is_alive() and unit.faction == faction: ids.append(unit.id)
	var receipt := session._queue.submit(BattleTurnRefill.new(ids, session.context.get_revision(), faction), session.context)
	check(receipt.status == ActionReceipt.APPLIED, "queued refill " + String(receipt.reason))

func _run() -> void:
	var profile := HeroHubState.create(73191, 4)
	check(profile.start_battle(), "profile enters real test field")
	session = HeroHubBattleFactory.create(profile).session
	# Три реальные гибели на одной клетке: новый ход/фиктивные corpse записи для основного показа не нужны.
	var victims: Array[UnitState] = [session.units[-1], session.units[-2], session.units[3]]
	for unit: UnitState in victims:
		check(session.board.move_unit(unit, target), "fresh bodies leave occupancy free")
		var receipt := session._queue.submit(DeathCommand.new(unit.id, DamageSource.new(&"test", 0, target)), session.context)
		check(receipt.status == ActionReceipt.APPLIED, "queued actual death " + String(receipt.reason))
	check(session.state.environment.corpses_at(target).size() == 3, "three real fresh corpses share one tile")
	viewport = SubViewport.new()
	viewport.size = Vector2i(1440, 1100)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	board = BOARD_SCENE.instantiate() as BattleDemoBoard
	board.size = Vector2(viewport.size)
	board.session = session
	board.environment_mode = true
	board.unit_visual_scene = UNIT_SCENE
	board.tile_visual_scene = TILE_SCENE
	board.environment_visual_scene = ENV_SCENE
	viewport.add_child(board)
	board.refresh()
	board.get_node("CameraControls").hide()
	_freeze_ambient()
	await process_frame
	var before := _audit()
	check(board.hovered_remains_count() == 0, "hidden before actual pointer hover")
	var hidden := await _capture("fresh-three-no-hover-100")
	_hover_target()
	check(board.hovered_remains_count() == 3, "hover shows all three fresh corpses")
	check(board._overlay.z_index > board._entities.z_index, "badge drawn in overlay above terrain and bodies")
	var shown := await _capture("fresh-three-hover-100")
	_check_icon(shown, 3)
	var bounds := board._corpse_count_badge.screen_rect(board._overlay, board.remains_badge_anchor(), 3)
	if shown != null:
		check(hidden.get_region(Rect2i(bounds)).get_data() != shown.get_region(Rect2i(bounds)).get_data(), "GPU count appears only on hover")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = board.cell_center(target)
	var clicked: Array[Vector2i] = []
	board.cell_clicked.connect(func(cell: Vector2i) -> void: clicked.append(cell))
	board._gui_input(click)
	check(clicked == [target], "badge adds no input interceptor")
	board.attack_mode = true
	_hover_target()
	check(board.hovered_remains_count() == 3, "attack hover still shows remains count")
	board.attack_mode = false
	_motion(board.cell_center(Vector2i(0, 0)))
	check(board.hovered_remains_count() == 0, "empty hovered tile has no badge")
	_hover_target()
	board.mouse_exited.emit()
	check(board.hovered_remains_count() == 0 and not board._has_remains_pointer, "board mouse exit hides badge")

	# Pending осматривает только показанное поле: новый счётчик не запускает live forecast.
	var public_hover := board.hover_cell
	board.execution_pending = true
	board.session = null
	_hover_target()
	check(board.hovered_remains_count() == 3 and board.hover_cell == public_hover, "detached pending hover updates badge without changing forecast hover")
	_motion(board.cell_center(Vector2i(0, 0)))
	check(board.hovered_remains_count() == 0, "pending movement clears old cell badge")
	board.execution_pending = false
	board.session = session
	_hover_target()
	for zoom: float in [0.75, 1.25]:
		board.zoom_camera(zoom, board.cell_center(target))
		_hover_target()
		var zoom_bounds := board._corpse_count_badge.screen_rect(board._overlay, board.remains_badge_anchor(), 3)
		check(zoom_bounds.size == bounds.size, "icon and smooth number keep readable screen dimensions under zoom")
		_check_icon(await _capture("fresh-three-hover-" + str(roundi(zoom * 100))), 3)
	board.reset_camera()
	_hover_target()
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.ctrl_pressed = true
	wheel.pressed = true
	wheel.position = board.cell_center(target)
	board._gui_input(wheel)
	check(board.hovered_remains_count() == 0 and not board._has_remains_pointer, "camera gesture hides stale hover until new pointer motion")
	board.reset_camera()
	board.pan_camera(Vector2(90, 30))
	_hover_target()
	check(board.hovered_remains_count() == 3, "panned field hover follows new projected cell")
	board.reset_camera()
	check(board.set_shallow_projection(false), "switch to 4:3")
	_hover_target()
	check(board.hovered_remains_count() == 3, "4:3 hover counts same records")
	_check_icon(await _capture("fresh-three-hover-4x3"), 3)
	check(board.set_shallow_projection(true), "restore 2:1")
	board.size += Vector2(30, 20)
	_hover_target()
	check(board.hovered_remains_count() == 3, "resize reanchors hover")
	board.size = Vector2(viewport.size)
	_hover_target()
	check(_audit() == before, "hover/camera/click presentation preserves state RNG counters revision")

	var first := session.state.abilities.first_team as Faction.Type
	var other := Faction.Type.ENEMY if first == Faction.Type.PLAYER else Faction.Type.PLAYER
	_refill(first)
	for _round: int in 3:
		_refill(other)
		_refill(first)
	board.refresh()
	_freeze_ambient()
	_hover_target()
	check(session.state.environment.corpses_at(target).all(func(c: Dictionary) -> bool: return c.remains == "bones")
		and board.hovered_remains_count() == 3, "three full rounds turn all bodies to bones without changing count")
	_check_icon(await _capture("bones-three-hover-100"), 3)
	board.mouse_exited.emit()
	await _capture("bones-three-no-hover-100")
	_hover_target()
	var displayed := ActionPresentationState.capture(session.state)
	# Сравниваем одинаково опубликованные позы без live-подсветки доступных клеток.
	board.show_presentation_state(displayed)
	_freeze_ambient()
	board.mouse_exited.emit()
	var three_bones := await _capture("bones-three-comparison-no-hover-100")
	var single := displayed.duplicate(true)
	single.corpses = [single.corpses[0]]
	board.show_presentation_state(single)
	_freeze_ambient()
	board.mouse_exited.emit()
	var one_bone := await _capture("bones-one-no-hover-100")
	var center := board.cell_center(target)
	var pile_region := Rect2i(Vector2i(center) - Vector2i(64, 40), Vector2i(128, 112))
	if three_bones != null:
		check(three_bones.get_region(pile_region).get_data() == one_bone.get_region(pile_region).get_data(),
			"three bones records render exactly the same single PL51 as one record")
	board.show_presentation_state(displayed)
	_hover_target()
	var body_id: int = session.state.environment.corpses_at(target)[0].id
	session.state.environment.consume_corpse(body_id)
	var after_consume := _audit()
	check(board.hovered_remains_count() == 3, "unpublished core mutation never leaks into badge")
	board.refresh()
	check(board.hovered_remains_count() == 2, "published consumption updates count at stationary pointer")
	board.show_presentation_state(displayed)
	check(board.hovered_remains_count() == 3, "detached publication controls badge")
	var many := displayed.duplicate(true)
	while many.corpses.size() < 12:
		var body: Dictionary = many.corpses[0].duplicate(true)
		body.id = 1000 + many.corpses.size()
		many.corpses.append(body)
	board.show_presentation_state(many)
	_freeze_ambient()
	check(board.hovered_remains_count() == 12, "count is independent of the single bones model")
	var wide_bounds := board._corpse_count_badge.screen_rect(board._overlay, board.remains_badge_anchor(), 12)
	check(wide_bounds.size.x > bounds.size.x and wide_bounds.size.y == bounds.size.y, "two-digit label expands without clipping")
	_check_icon(await _capture("synthetic-twelve-count"), 12)
	board.mouse_exited.emit()
	var twelve_bones := await _capture("bones-twelve-no-hover-100")
	if twelve_bones != null:
		check(twelve_bones.get_region(pile_region).get_data() == one_bone.get_region(pile_region).get_data(),
			"twelve bones records also keep the exact same single PL51")
	# Кости должны быть видны и после трёх fresh-записей, вне прежнего лимита рисунков.
	var mixed := displayed.duplicate(true)
	for index: int in 3:
		var fresh: Dictionary = mixed.corpses[0].duplicate(true)
		fresh.id = 2000 + index
		fresh.remains = "fresh"
		mixed.corpses.push_front(fresh)
	board.show_presentation_state(mixed)
	var mixed_image := await _capture("bones-after-three-fresh-records")
	var only_fresh := mixed.duplicate(true)
	only_fresh.corpses = only_fresh.corpses.filter(func(body: Dictionary) -> bool: return body.remains == "fresh")
	board.show_presentation_state(only_fresh)
	var only_fresh_image := await _capture("three-fresh-records-without-bones")
	if mixed_image != null:
		check(mixed_image.get_region(pile_region).get_data() != only_fresh_image.get_region(pile_region).get_data(),
			"bones remain visible even after three fresh records")
	board.refresh()
	_hover_target()
	for remains: Dictionary in session.state.environment.corpses_at(target):
		session.state.environment.consume_corpse(remains.id)
	board.refresh()
	check(board.hovered_remains_count() == 0, "last consumed remains removes badge without pointer motion")
	board.show_presentation_state({})
	check(board.hovered_remains_count() == 0, "empty published field hides badge")
	check(after_consume != before, "fixture mutations are real and separate from rendering")
	board.session = null
	viewport.queue_free()
	session.close()
	await process_frame
	print("REMAINS HOVER BADGE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
