class_name CharacterEyeAppearance
extends RefCounted

const MASK_PATH := "res://assets/ui/character_eye_pixels.json"
const REQUIRED_COLOR := "0d0d14"

static var _masks: Dictionary = {}
static var _mask_state: int = 0
static var _texture_cache: Dictionary[String, Texture2D] = {}


static func corrected_definition(source: CharacterSkinDefinition) -> CharacterSkinDefinition:
	if source == null or source.animations == null:
		return source
	var skin_id := String(source.id)
	var masks := _load_masks(skin_id)
	if masks.is_empty():
		return source

	# Сначала валидируем весь пакет текстур: один неверный пиксель отменяет всю косметическую копию.
	var sources: Dictionary[String, Texture2D] = {}
	var atlas_sources: Dictionary[String, bool] = {}
	if not _collect_source(source.still, sources, atlas_sources):
		return source
	for animation: StringName in source.animations.get_animation_names():
		for frame_index: int in source.animations.get_frame_count(animation):
			if not _collect_source(source.animations.get_frame_texture(animation, frame_index), sources, atlas_sources):
				return source
	for file_name: String in masks:
		var points: Array = masks[file_name]
		if points.is_empty():
			continue
		var matching_path := ""
		for path: String in sources:
			if path.get_file() == file_name:
				if matching_path != "":
					return source
				matching_path = path
		if matching_path == "":
			return source
		var image := sources[matching_path].get_image()
		if image == null or image.is_empty():
			return source
		for point: Vector2i in points:
			if point.x < 0 or point.y < 0 or point.x >= image.get_width() or point.y >= image.get_height():
				return source

	# Новые текстуры собираются локально и попадают в общий кэш только после успешной проверки.
	var pending_cache: Dictionary[String, Texture2D] = {}
	var replacements: Dictionary[String, Texture2D] = {}
	for path: String in sources:
		var file_name := path.get_file()
		var points: Array = masks.get(file_name, [])
		if points.is_empty():
			continue
		var cache_key := skin_id + "|" + path
		if _texture_cache.has(cache_key):
			replacements[path] = _texture_cache[cache_key]
			continue
		var source_image := sources[path].get_image()
		var copied_image := source_image.duplicate() as Image
		for point: Vector2i in points:
			var prior := copied_image.get_pixel(point.x, point.y)
			copied_image.set_pixel(point.x, point.y, Color(Color(REQUIRED_COLOR), prior.a))
		var corrected := ImageTexture.create_from_image(copied_image) as Texture2D
		if corrected == null:
			return source
		corrected.set_meta("original_texture_path", path)
		if atlas_sources.has(path):
			corrected.set_meta("original_atlas_file", file_name)
		pending_cache[cache_key] = corrected
		replacements[path] = corrected

	var cloned_frames := source.animations.duplicate(false) as SpriteFrames
	var clone := source.duplicate(false) as CharacterSkinDefinition
	if clone == null or cloned_frames == null:
		return source
	if replacements.has(source.still.resource_path):
		clone.still = replacements[source.still.resource_path]
	for animation: StringName in cloned_frames.get_animation_names():
		for frame_index: int in cloned_frames.get_frame_count(animation):
			var source_frame := source.animations.get_frame_texture(animation, frame_index)
			var frame_texture := cloned_frames.get_frame_texture(animation, frame_index)
			var original_atlas := frame_texture as AtlasTexture
			var source_atlas := source_frame as AtlasTexture
			var source_texture: Texture2D = source_atlas.atlas if source_atlas != null else source_frame
			if source_texture == null or not replacements.has(source_texture.resource_path):
				continue
			var corrected_atlas_texture := _copy_atlas(original_atlas, replacements[source_texture.resource_path]) if original_atlas != null else replacements[source_texture.resource_path]
			if corrected_atlas_texture == null:
				return source
			cloned_frames.set_frame(animation, frame_index, corrected_atlas_texture, source.animations.get_frame_duration(animation, frame_index))
	clone.animations = cloned_frames
	for cache_key: String in pending_cache:
		_texture_cache[cache_key] = pending_cache[cache_key]
	return clone


static func _load_masks(skin_id: String) -> Dictionary:
	if _mask_state == 0:
		_mask_state = -1
		if not FileAccess.file_exists(MASK_PATH):
			return {}
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MASK_PATH))
		if not parsed is Dictionary or parsed.get("version") != 1 or parsed.get("color") != REQUIRED_COLOR or not parsed.get("skins") is Dictionary:
			return {}
		var parsed_skins: Dictionary = parsed["skins"]
		for parsed_skin: Variant in parsed_skins:
			if not parsed_skin is String or not parsed_skins[parsed_skin] is Dictionary:
				return {}
			var converted_skin: Dictionary[String, Array] = {}
			for file_name: Variant in parsed_skins[parsed_skin]:
				var coordinates: Variant = parsed_skins[parsed_skin][file_name]
				if not file_name is String or not coordinates is Array:
					return {}
				var converted_coordinates: Array[Vector2i] = []
				for coordinate: Variant in coordinates:
					if not coordinate is Array or coordinate.size() != 2:
						return {}
					if not _is_integer_coordinate(coordinate[0]) or not _is_integer_coordinate(coordinate[1]):
						return {}
					converted_coordinates.append(Vector2i(int(coordinate[0]), int(coordinate[1])))
				converted_skin[file_name] = converted_coordinates
			parsed_skins[parsed_skin] = converted_skin
		_masks = parsed_skins
		_mask_state = 1
	if _mask_state != 1:
		return {}
	var skin_masks: Variant = _masks.get(skin_id, {})
	return skin_masks if skin_masks is Dictionary else {}


static func _collect_source(texture: Texture2D, sources: Dictionary[String, Texture2D], atlas_sources: Dictionary[String, bool]) -> bool:
	if texture == null:
		return false
	var atlas_texture := texture as AtlasTexture
	var source_texture: Texture2D = atlas_texture.atlas if atlas_texture != null else texture
	if source_texture == null or source_texture.resource_path.is_empty():
		return false
	sources[source_texture.resource_path] = source_texture
	if atlas_texture != null:
		atlas_sources[source_texture.resource_path] = true
	return true


static func _is_integer_coordinate(value: Variant) -> bool:
	if not value is int and not value is float:
		return false
	var number := float(value)
	return is_finite(number) and number == floor(number)


static func _copy_atlas(source: AtlasTexture, corrected_image: Texture2D) -> AtlasTexture:
	if source == null or corrected_image == null:
		return null
	var result := AtlasTexture.new()
	result.atlas = corrected_image
	result.region = source.region
	result.margin = source.margin
	result.filter_clip = source.filter_clip
	return result
