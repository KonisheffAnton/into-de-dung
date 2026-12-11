extends SceneTree

const BATTLE_SCENE: PackedScene = preload("res://scenes/demo/battle/hero_hub_battle.tscn")
var passed: int = 0
var failed: int = 0
var viewport: SubViewport

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL V09 UI: " + label)

func _settle(frames: int = 3) -> void:
	for index: int in frames: await process_frame

func _labels_fit(view: HeroHubBattleView) -> void:
	for button: Button in view._action_bar._buttons:
		var usable_width := button.size.x - button.get_theme_stylebox("normal").get_minimum_size().x
		var font := button.get_theme_font("font")
		for line: String in button.text.split("\n"):
			check(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x <= usable_width,
				"full action name and price fit their rendered line: " + line)

func _make(class_id: StringName, ability: StringName) -> Dictionary:
	var profile := HeroHubState.create_v09(98114)
	var actor_hero: HeroProgression
	for hero: HeroProgression in profile.heroes.values():
		if hero.class_id == class_id: actor_hero = hero
	actor_hero.random_active = ability
	profile.party.assign([actor_hero.id])
	for hero: HeroProgression in profile.heroes.values():
		if profile.party.size() < 3 and hero.id != actor_hero.id: profile.party.append(hero.id)
	profile.mage_deck.host_hero_id = actor_hero.id
	var transition := ExpeditionTransitions.apply(profile, "start")
	if not transition.is_ok(): return {}
	var bundle := HeroHubBattleFactory.create(transition.profile)
	if bundle.is_empty(): return {}
	var session: BattleCoreReactionsSession = bundle.session
	session.state.abilities.serials = [1, 1]
	session.state.abilities.ended = [0, 1]
	session.state.abilities.team = Faction.Type.PLAYER
	session.state.abilities.stage = "active"
	session.state.abilities.mage_allowed = true
	session.state.deck.mulligan_done = true
	session.phase = BattleTacticalSession.Phase.PLAYER_TURN
	session.selected_id = bundle.hero_units[actor_hero.id]
	var actor := session.selected_unit()
	var enemies: Array[UnitState] = []
	# На поле 24×16 десять бойцов не помещаются в один ряд с двумя клетками под Залп.
	var columns := floori(float(session.board.width - 2) / 3.0)
	for index: int in session.units.size():
		var unit: UnitState = session.units[index]
		var cell := Vector2i(2 + 3 * (index % columns), 12 + floori(float(index) / columns))
		session.board.set_terrain(cell, TerrainType.Type.FLOOR)
		session.board.set_height_steps(cell, 0)
		if not session.board.move_unit(unit, cell): session.close(); return {}
		if unit.is_hostile_to(actor): enemies.append(unit)
	for index: int in 2:
		var cell := actor.cell + Vector2i(index + 1, 0)
		session.board.set_terrain(cell, TerrainType.Type.FLOOR)
		session.board.set_height_steps(cell, 0)
		if not session.board.move_unit(enemies[index], cell): session.close(); return {}
	var view := BATTLE_SCENE.instantiate() as HeroHubBattleView
	view.supplied_session = session
	view.expedition_battle = true
	viewport.add_child(view)
	return {"view": view, "session": session, "actor": actor, "enemies": enemies}

func _finish(view: HeroHubBattleView) -> void:
	view._join_execution()
	view._clear_forecast()
	view.queue_free()
	await _settle()

func _wait_execution(view: HeroHubBattleView) -> void:
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline:
		if not view.is_execution_pending(): return
		await process_frame
	check(false, "execution worker and presentation finish")

func _volley(two_targets: bool) -> void:
	var fixture := _make(&"archer", &"attack:v09_volley")
	check(not fixture.is_empty(), "actual V9 battle scene fixture")
	if fixture.is_empty(): return
	var view: HeroHubBattleView = fixture.view
	var session: BattleCoreReactionsSession = fixture.session
	await _settle(6)
	_labels_fit(view)
	check(view._action_bar._buttons[2].get_meta("action_id") == &"unit.root_shot"
		and view._action_bar._buttons[3].get_meta("action_id") == &"attack:v09_volley", "two visible slots contain fixed Root Shot and saved Volley")
	view._action_bar_requested(&"attack:v09_volley")
	check(view.attack_mode and session.warrior_selected == ClassV09Kit.VOLLEY, "real action button selects Volley")
	var target: UnitState = fixture.enemies[0]
	var second: UnitState = fixture.enemies[1]
	var revision: int = session.context.get_revision()
	view.handle_cell(target.cell)
	check(session.series_targets == [target.id] and session.context.get_revision() == revision
		and fixture.actor.action_resources.get_main_left() == 1, "first click selects first target without payment or command")
	check(view._instructions.visible and view._instructions.text.contains("Первая цель"), "actual hub battle preserves the series confirmation instructions")
	if DisplayServer.get_name() != "headless" and two_targets:
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		check(not image.is_empty() and image.save_png("user://v09-volley-selection.png") == OK, "rendered class buttons and instructions captured")
	view.handle_cell(second.cell if two_targets else target.cell)
	await _wait_execution(view)
	check(session.last_receipt != null and session.last_receipt.status == ActionReceipt.APPLIED, "second click executes the selected series")
	var actual: Array[int] = []
	if session.last_receipt != null:
		for event: Dictionary in session.last_receipt.get_events():
			if event.get("kind") == &"attacked" and event.get("actor_unit_id") == fixture.actor.id: actual.append(int(event.target_unit_id))
	var expected: Array[int] = [target.id]
	if two_targets: expected.append(second.id)
	check(actual == expected and fixture.actor.action_resources.get_main_left() == 0, "series executes one or two ordered targets for one main")
	check(session.series_targets.is_empty() and not view.attack_mode, "series input clears after execution")
	await _finish(view)

func _fortify() -> void:
	var fixture := _make(&"shieldbearer", &"unit.fortify")
	check(not fixture.is_empty(), "Fortify actual scene fixture")
	if fixture.is_empty(): return
	var view: HeroHubBattleView = fixture.view
	var session: BattleCoreReactionsSession = fixture.session
	await _settle(6)
	view._action_bar_requested(&"unit.fortify")
	await _settle(6)
	_labels_fit(view)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		check(not image.is_empty() and image.save_png("user://v09-fortify-selection.png") == OK, "rendered Fortify name and instructions captured")
	check(session.elemental_selected == &"unit.fortify" and view._instructions.text.contains("самого бойца"), "Fortify button explains self and adjacent allies")
	var prepared := session.prepare_cast_forecast(fixture.actor.id)
	var worker := ActionForecastWorker.new()
	worker.start(prepared)
	var forecast: ForecastSimulation
	var deadline := Time.get_ticks_msec() + 30000
	while forecast == null and Time.get_ticks_msec() < deadline:
		forecast = worker.take_finished()
		if forecast == null: await process_frame
	check(forecast != null and forecast.status == ActionReceipt.APPLIED, "class effect runs through actual action forecast worker")
	if forecast != null:
		var rows: Dictionary = {}
		for id: int in forecast.units_before: rows[id] = {"before": forecast.units_before[id], "after": forecast.units_after[id]}
		var model := BattleCompactForecast.build("Укрепление позиции", forecast.status, "", rows, forecast.events, fixture.actor.id, {fixture.actor.id: "Щитоносец"})
		check(model.text.contains("воздействие −2"), "compact forecast describes the class effect")
	view.handle_cell(fixture.actor.cell)
	await _wait_execution(view)
	check(session.last_receipt.status == ActionReceipt.APPLIED and fixture.actor.class_effects_v09.size() == 1, "self click executes Fortify through real execution worker")
	check(view._log.text.contains("Укрепление позиции"), "battle log names the new class effect")
	await _finish(view)

func _flask() -> void:
	var fixture := _make(&"archer", &"attack:v09_volley")
	check(not fixture.is_empty(), "V9 flask fixture")
	if fixture.is_empty(): return
	var view: HeroHubBattleView = fixture.view
	var session: BattleCoreReactionsSession = fixture.session
	await _settle(6)
	var actor: UnitState = fixture.actor
	actor.vitals.set_hp(actor.get_stat(StatTypes.StatType.HP_MAX) - 5)
	view._refresh()
	check(view._healing_button.is_visible_in_tree() and not view._healing_button.disabled,
		"common flask remains usable outside the two class slots")
	check(view._action_bar._buttons[2].get_meta("action_id") == &"unit.root_shot"
		and view._action_bar._buttons[3].get_meta("action_id") == &"attack:v09_volley", "flask does not replace either class action")
	var hp_before := actor.vitals.get_hp()
	var flask := session.healing_item()
	view._healing_button.pressed.emit()
	await _wait_execution(view)
	check(session.last_receipt != null and session.last_receipt.status == ActionReceipt.APPLIED
		and actor.vitals.get_hp() == hp_before + 4 and actor.action_resources.get_main_left() == 0
		and flask.get_charges_left() == 0, "real common-item button heals four, pays main and spends its charge")
	check(view._healing_button.disabled, "spent flask button is disabled")
	await _finish(view)

func run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 850)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	await _volley(true)
	await _volley(false)
	await _fortify()
	await _flask()
	viewport.queue_free()
	await _settle()
	print("V09 UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
