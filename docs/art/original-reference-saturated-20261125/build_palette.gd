extends SceneTree

## Автономная палитра: один LUT на всю серию, без перемещения/рисования пикселей.
var profile: Dictionary
var lut: Dictionary[int, int] = {}
var occupied: Dictionary[int, bool] = {}
var collisions := 0
var largest_radius := 0

func _initialize() -> void:
	call_deferred("_run")

func _read(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func _rgb(value: int) -> Vector3i:
	return Vector3i((value >> 16) & 255, (value >> 8) & 255, value & 255)

func _pack(value: Vector3i) -> int:
	return (value.x << 16) | (value.y << 8) | value.z

func _ideal(value: int) -> Vector3i:
	var rgb := _rgb(value)
	if maxi(rgb.x, maxi(rgb.y, rgb.z)) <= int(profile.black_preserve_max_byte):
		return rgb
	var c := Color8(rgb.x, rgb.y, rgb.z)
	var shade := smoothstep(0.13, 0.32, c.v)
	var warm := smoothstep(0.015, 0.035, c.h) * (1.0 - smoothstep(0.12, 0.16, c.h))
	var skin := warm * smoothstep(0.47, 0.68, c.v) * smoothstep(0.17, 0.35, c.s) * (1.0 - smoothstep(0.75, 0.95, c.s))
	var neutral := 1.0 - smoothstep(0.10, 0.28, c.s)
	var contrast := float(profile.contrast) * shade * (1.0 - float(profile.skin_contrast_protection) * skin) * (1.0 - float(profile.neutral_contrast_protection) * neutral)
	var value_curve := lerpf(c.v, smoothstep(0.0, 1.0, c.v), contrast)
	value_curve -= float(profile.midtone_depth) * shade * c.v * (1.0 - c.v) * (1.0 - float(profile.skin_depth_protection) * skin) * (1.0 - float(profile.neutral_depth_protection) * neutral)
	var saturation := c.s + float(profile.saturation) * shade * c.s * (1.0 - c.s) * (1.0 - float(profile.skin_saturation_protection) * skin) * (1.0 - neutral)
	var result := Color.from_hsv(c.h, clampf(saturation, 0.0, 1.0), clampf(value_curve, 0.0, 1.0))
	return Vector3i(roundi(result.r * 255.0), roundi(result.g * 255.0), roundi(result.b * 255.0))

func _reserve(value: int) -> void:
	var ideal := _ideal(value)
	var packed := _pack(ideal)
	if not occupied.has(packed):
		lut[value] = packed
		occupied[packed] = true
		return
	# Различные исходные цвета не сливаются при округлении к RGB8.
	collisions += 1
	for radius: int in range(1, 257):
		var best := -1
		var best_distance := 2147483647
		for dr: int in range(-radius, radius + 1):
			for dg: int in range(-radius, radius + 1):
				for db: int in range(-radius, radius + 1):
					if maxi(absi(dr), maxi(absi(dg), absi(db))) != radius: continue
					var candidate := ideal + Vector3i(dr, dg, db)
					if mini(candidate.x, mini(candidate.y, candidate.z)) < 0 or maxi(candidate.x, maxi(candidate.y, candidate.z)) > 255: continue
					var code := _pack(candidate)
					if occupied.has(code): continue
					var distance := dr * dr + dg * dg + db * db
					if distance < best_distance or (distance == best_distance and code < best):
						best = code
						best_distance = distance
		if best >= 0:
			largest_radius = maxi(largest_radius, radius)
			lut[value] = best
			occupied[best] = true
			return
	assert(false, "RGB space exhausted")

func _run() -> void:
	var job_path := ""
	var models_only := false
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--job="): job_path = arg.trim_prefix("--job=")
		elif arg == "--models-only": models_only = true
	assert(not job_path.is_empty())
	var job: Dictionary = _read(job_path)
	profile = _read(job.profile)
	# Сначала резервируем тёмные глаза/контур без единого изменения RGB.
	for entry: Array in job.colors:
		var value := int(entry[0])
		var rgb := _rgb(value)
		if maxi(rgb.x, maxi(rgb.y, rgb.z)) <= int(profile.black_preserve_max_byte):
			lut[value] = value
			occupied[value] = true
	for entry: Array in job.colors:
		var value := int(entry[0])
		if not lut.has(value): _reserve(value)
	var lut_file := FileAccess.open(job.lut_output, FileAccess.WRITE)
	lut_file.store_string(JSON.stringify(lut))
	lut_file.close()
	print("LUT: %d colors; %d collisions; radius %d" % [lut.size(), collisions, largest_radius])
	var written := 0
	for row: Dictionary in job.images:
		if models_only and not String(row.output).begins_with("models/"): continue
		assert(FileAccess.get_sha256(row.source) == row.source_sha256, "source changed")
		var image := Image.load_from_file(row.source)
		assert(image != null and image.get_size() == Vector2i(256, 256))
		image.convert(Image.FORMAT_RGBA8)
		var data := image.get_data()
		for offset: int in range(0, data.size(), 4):
			if data[offset + 3] == 0: continue
			var code := (int(data[offset]) << 16) | (int(data[offset + 1]) << 8) | int(data[offset + 2])
			var mapped: int = lut[code]
			data[offset] = (mapped >> 16) & 255
			data[offset + 1] = (mapped >> 8) & 255
			data[offset + 2] = mapped & 255
		image.set_data(256, 256, false, Image.FORMAT_RGBA8, data)
		DirAccess.make_dir_recursive_absolute(String(row.destination).get_base_dir())
		assert(image.save_png(row.destination) == OK, "save failed")
		written += 1
		if written % 150 == 0: print("PNG exported: %d" % written)
	var report := {"images_written": written, "models_only": models_only,
		"unique_source_rgb": lut.size(), "unique_output_rgb": occupied.size(),
		"collision_resolutions": collisions, "largest_collision_radius": largest_radius,
		"profile_sha256": FileAccess.get_sha256(job.profile), "lut_sha256": FileAccess.get_sha256(job.lut_output),
		"runtime_integration": false}
	var report_file := FileAccess.open(job.report_output, FileAccess.WRITE)
	report_file.store_string(JSON.stringify(report, "\t"))
	report_file.close()
	print(JSON.stringify(report))
	quit(0)
