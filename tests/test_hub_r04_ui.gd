extends SceneTree

var passed: int = 0
var failed: int = 0
var viewport: SubViewport
var captures: String = ""

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): captures = argument.trim_prefix("--captures=")
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL HUB R04 UI: " + label)

func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(900, 480)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.notify_mouse_entered()
	var surface := Panel.new()
	surface.size = Vector2(viewport.size)
	surface.theme = load("res://assets/ui/hub/r04_theme.tres") as Theme
	viewport.add_child(surface)
	var button := Button.new()
	button.text = "Нанять · 250"
	button.position = Vector2(30, 40)
	button.size = Vector2(270, 58)
	surface.add_child(button)
	var secondary := Button.new()
	secondary.text = "Вернуться"
	secondary.theme_type_variation = &"HubSecondary"
	secondary.position = Vector2(30, 120)
	secondary.size = Vector2(270, 50)
	surface.add_child(secondary)
	var disabled_button := Button.new()
	disabled_button.text = "Недоступно"
	disabled_button.disabled = true
	disabled_button.position = Vector2(30, 190)
	disabled_button.size = Vector2(270, 50)
	surface.add_child(disabled_button)
	var option := OptionButton.new()
	option.add_item("Выбор облика")
	option.position = Vector2(30, 260)
	option.size = Vector2(270, 40)
	surface.add_child(option)
	var toggle := CheckButton.new()
	toggle.text = "Движение"
	toggle.position = Vector2(30, 320)
	toggle.size = Vector2(270, 40)
	surface.add_child(toggle)
	var card := (load("res://scenes/demo/hub/sections/deck_type_card.tscn") as PackedScene).instantiate() as HubDeckTypeCard
	card.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	card.position = Vector2(350, 35)
	card.size = Vector2(180, 270)
	surface.add_child(card)
	card.render_card(MageCardCatalog.get_card("card.fire"), 1, false)
	card.configure_drag(5, 7, true)
	var hero_card := (load("res://scenes/demo/hub/sections/roster_hero_card.tscn") as PackedScene).instantiate() as HubSkeletonCard
	hero_card.position = Vector2(580, 35)
	hero_card.size = Vector2(200, 270)
	surface.add_child(hero_card)
	var hero := HeroProgression.new()
	hero.id = 1
	hero.class_id = &"fighter"
	hero.name = "Боец"
	hero.base_attributes = [10, 10, 10, 10, 10]
	hero.allocated = [0, 0, 0, 0, 0]
	hero.hp_current = 24.0
	hero_card.render_card("hero:1", "Боец", "Воин · ур. 1", "В отряде")
	hero_card.render_hero_presentation(HeroHubState.new(), hero, &"red_bastion")
	(hero_card.get_node("Portrait") as HubCardPortrait).motion_enabled = false
	await _settle()
	var normal := await _capture("01-normal")
	_motion(button.get_global_rect().get_center())
	await _settle()
	check(button.is_hovered() and button.get_draw_mode() == BaseButton.DRAW_HOVER, "native pointer reaches hover state")
	var hover := await _capture("02-hover")
	_mouse(button.get_global_rect().get_center(), true)
	await _settle()
	check(button.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED], "held pointer reaches depressed state")
	var pressed := await _capture("03-pressed")
	if normal != null and hover != null and pressed != null:
		var region := Rect2i(30, 40, 270, 62)
		check(_different(normal, hover, region) > 300, "hover visibly changes real rendered button")
		check(_different(hover, pressed, region) > 300, "press visibly differs from hover")
	_mouse(button.get_global_rect().get_center(), false)
	button.release_focus()
	_motion(Vector2(820, 380))
	await _settle()
	var card_normal := await _capture("04-card-normal")
	_motion(card.get_global_rect().get_center())
	await _settle()
	check(card.is_hovered() and card.mouse_default_cursor_shape == Control.CURSOR_DRAG, "draggable card advertises drag")
	var card_hover := await _capture("05-card-hover")
	if card_normal != null and card_hover != null:
		check(_different(card_normal, card_hover, Rect2i(350, 35, 180, 270)) > 100, "draggable card draws hover frame")
		check(_different(card_normal, card_hover, Rect2i(356, 41, 168, 258)) == 0, "drag hover leaves card interior unchanged")
	card.configure_drag(5, 8, false)
	check(card.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND and card._get_drag_data(Vector2.ZERO) == null, "disabled drag has no drag affordance or payload")
	card.configure_drag(5, 9, true)
	card.hide()
	check(card._get_drag_data(Vector2.ZERO) == null, "hidden spell card cannot drag")
	for definition: MageCardDefinition in MageCardCatalog.all():
		card.render_card(definition, 0, false)
		check((card.get_node("Illustration") as TextureRect).texture != null, "art field available for " + definition.id)
	var original_theme := load("res://assets/ui/hub/skeleton_theme.tres") as Theme
	check(original_theme.get_stylebox("normal", "Button") is StyleBoxFlat, "legacy parent theme is unchanged")
	check(button.get_theme_stylebox("normal") is HubMetalStyleBox, "hub action has texture-free metal surface")
	check(option.get_theme_stylebox("normal") is HubMetalStyleBox, "option button inherits metal")
	check(toggle.get_theme_stylebox("normal") is HubMetalStyleBox, "check button inherits metal")
	check(button.get_theme_font("font").get_font_name().contains("Runic"), "button uses selected runic font")
	var body_font := surface.get_theme_font("font", "Label")
	check(body_font.get_font_name().contains("Combat Lettering"), "small body text uses Play-derived lettering")
	var heading_font := surface.get_theme_font("font", "HubHeading")
	check(heading_font.get_font_name().contains("Runic"), "headings use selected runic font")
	for character: String in "Поход Наёмники Кузнец Колода Ёё 0123456789":
		check(heading_font.has_char(character.unicode_at(0)), "runic covers hub glyph " + character)
	await _scaled_button_captures(surface, button)
	viewport.queue_free()
	await process_frame
	print("HUB R04 UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _scaled_button_captures(surface: Control, button: Button) -> void:
	# Прежние кадры меняли лишь размер layout. Здесь повторяем дробный canvas-scale
	# полноэкранного режима: база850px по высоте и expand по горизонтали.
	var logical_size := Vector2i(1511, 850)
	surface.size = Vector2(logical_size)
	viewport.size_2d_override = logical_size
	viewport.size_2d_override_stretch = true
	for physical_size: Vector2i in [Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]:
		viewport.size = physical_size
		_motion(Vector2(820, 380))
		button.release_focus()
		await _settle()
		var bounds := button.get_global_rect()
		var normal := await _capture("scaled-%dx%d-normal" % [physical_size.x, physical_size.y])
		_motion(bounds.get_center())
		await _settle()
		check(button.get_draw_mode() == BaseButton.DRAW_HOVER, "scaled native hover %s" % physical_size)
		await _capture("scaled-%dx%d-hover" % [physical_size.x, physical_size.y])
		_mouse(bounds.get_center(), true)
		await _settle()
		check(button.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED], "scaled native press %s" % physical_size)
		await _capture("scaled-%dx%d-pressed" % [physical_size.x, physical_size.y])
		check(button.get_global_rect() == bounds, "pressed hit area stable %s" % physical_size)
		if normal != null:
			check(normal.get_size() == physical_size, "capture has native physical pixels %s" % physical_size)
		_mouse(bounds.get_center(), false)

func _motion(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = point
	viewport.push_input(event, true)

func _mouse(point: Vector2, held: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = held
	viewport.push_input(event, true)

func _settle() -> void:
	for frame: int in 4: await process_frame

func _capture(label: String) -> Image:
	if captures.is_empty(): return null
	await RenderingServer.frame_post_draw
	var result := viewport.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(captures)
	check(result.save_png(captures.path_join(label + ".png")) == OK, "capture " + label)
	return result

func _different(a: Image, b: Image, rect: Rect2i) -> int:
	var count := 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			if a.get_pixel(x, y) != b.get_pixel(x, y): count += 1
	return count
