extends TextureRect
class_name HubCardPortrait

@export var motion_enabled: bool = true:
	set(value):
		motion_enabled = value
		_sync_motion()

var _class_id: StringName = &""
var _skin_id: StringName = &""
var _skin: CharacterSkinDefinition
var _elapsed: float = 0.0

func _ready() -> void:
	_sync_motion()

func configure_hero(class_id: StringName, skin_id: StringName = &"") -> void:
	var resolved_id := CharacterSkinCatalog.resolve_id(class_id, skin_id)
	var next_skin := CharacterSkinCatalog.definition(class_id, resolved_id)
	if class_id == _class_id and resolved_id == _skin_id and next_skin == _skin:
		_sync_motion()
		return
	_class_id = class_id
	_skin_id = resolved_id
	_skin = next_skin
	_elapsed = 0.0
	texture = _skin.still if _skin != null else null
	_sync_motion()

func clear_hero() -> void:
	_class_id = &""
	_skin_id = &""
	_skin = null
	_elapsed = 0.0
	texture = null
	_sync_motion()

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_EXIT_TREE:
		_sync_motion()

func _sync_motion() -> void:
	var can_animate := motion_enabled and is_inside_tree() and is_visible_in_tree() and _skin != null and _skin.clip_valid(&"idle")
	set_process(can_animate)
	if not motion_enabled and _skin != null:
		texture = _skin.still

func _process(delta: float) -> void:
	if _skin == null or not _skin.clip_valid(&"idle"):
		set_process(false)
		return
	# Фаза живёт только в карточке и не сбрасывается повторной настройкой того же образа.
	_elapsed = fmod(_elapsed + delta * AnimationTiming.SPEED, _skin.clip_duration(&"idle"))
	texture = _frame_at(_elapsed)

func _frame_at(elapsed: float) -> Texture2D:
	var frames := _skin.animations
	var remaining := elapsed * frames.get_animation_speed(&"idle")
	for index: int in frames.get_frame_count(&"idle"):
		remaining -= frames.get_frame_duration(&"idle", index)
		if remaining < 0.0:
			return frames.get_frame_texture(&"idle", index)
	return frames.get_frame_texture(&"idle", frames.get_frame_count(&"idle") - 1)
