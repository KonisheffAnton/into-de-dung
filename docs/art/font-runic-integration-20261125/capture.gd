extends SceneTree
## Реальный result_number поверх сохранённого поля: модель/фон не перерисовываются.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("This specimen requires the GPU renderer")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		push_error("Expected background PNG and output directory")
		quit(1)
		return
	var background := Image.load_from_file(args[0])
	if background == null or background.get_size() != Vector2i(1280, 720):
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var world := Node2D.new()
	viewport.add_child(world)
	var field := Sprite2D.new()
	field.centered = false
	field.texture = ImageTexture.create_from_image(background)
	world.add_child(field)
	var scene := load("res://scenes/demo/visuals/result_number.tscn") as PackedScene
	var values: Array[String] = ["−24", "БЛОК", "КРИТ · −137", "+32 HP", "ПРОМАХ"]
	var colors: Array[Color] = [Color("f3ead7"), Color("8dcaff"), Color("f29b9b"), Color("65dfcc"), Color("d2d9e5")]
	for i: int in values.size():
		var number := scene.instantiate() as BattlePresentationNumber
		world.add_child(number)
		number.position = Vector2(320 + i * 128, 340)
		number.start(values[i], colors[i])
		number._tween.pause()
		number.sample(0.0)
	for zoom: float in [0.75, 1.0, 1.4]:
		world.scale = Vector2.ONE * zoom
		world.position = Vector2(640, 360) * (1.0 - zoom)
		await process_frame
		await RenderingServer.frame_post_draw
		var path := args[1].path_join("runtime-field-%d.png" % roundi(zoom * 100))
		if viewport.get_texture().get_image().save_png(path) != OK:
			quit(1)
			return
	viewport.queue_free()
	await process_frame
	print("RUNIC FIELD CAPTURE PASS: current result_number at 75/100/140 percent")
	quit()
