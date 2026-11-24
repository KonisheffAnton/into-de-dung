extends SceneTree

## Нижний ряд исходного листа: меняем только RGB внутри пяти готовых alpha-масок.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var package := ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--package="): package = arg.trim_prefix("--package=")
	assert(not package.is_empty())
	var old_package := package.get_base_dir().path_join("original-reference-animation-20261124")
	var preparation: Array = JSON.parse_string(FileAccess.get_file_as_string(old_package.path_join("source-preparation.json")))
	var lut: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(package.path_join("palette-lut.json")))
	var sheet := Image.load_from_file(preparation[0].source)
	assert(sheet != null)
	sheet.convert(Image.FORMAT_RGBA8)
	var changed := 0
	for entry: Dictionary in preparation:
		var original := Image.load_from_file(old_package.path_join("models").path_join(entry.id).path_join("input-256.png"))
		assert(original != null)
		for y: int in 256:
			for x: int in 256:
				var color := original.get_pixel(x, y)
				if color.a == 0.0: continue
				var position := Vector2i(int(entry.crop[0]) + x, int(entry.crop[1]) + y)
				assert(sheet.get_pixelv(position) == color, "mask/source colors diverged")
				var code := (color.r8 << 16) | (color.g8 << 8) | color.b8
				var target := int(lut[str(code)])
				var mapped := Color8((target >> 16) & 255, (target >> 8) & 255, target & 255, color.a8)
				sheet.set_pixelv(position, mapped)
				if code != target: changed += 1
	assert(sheet.save_png(package.path_join("lower-row-palette.png")) == OK)
	print("LOWER ROW: %d changed RGB pixels; upper row and ground untouched" % changed)
	quit(0)
