extends Button
class_name HubSmithSlot

const DRAG_HOVER_STYLE: StyleBox = preload("res://assets/ui/hub/r04/drag_hover.tres")

@export var gear_slot: String = "weapon"
var smith_page: HubSectionPage
var item_id: int = 0:
	set(value):
		item_id = value
		_sync_affordance()
var _drag_started: bool = false

func _ready() -> void:
	mouse_entered.connect(_sync_affordance)
	mouse_exited.connect(queue_redraw)

func _can_start_drag() -> bool:
	return not disabled and is_visible_in_tree() and item_id > 0 and smith_page != null and not HubSmithDrag.payload(smith_page, item_id, "slot").is_empty()

func _sync_affordance() -> void:
	mouse_default_cursor_shape = Control.CURSOR_DRAG if _can_start_drag() else Control.CURSOR_POINTING_HAND
	queue_redraw()

func _draw() -> void:
	if is_hovered() and _can_start_drag():
		DRAG_HOVER_STYLE.draw(get_canvas_item(), Rect2(Vector2.ONE, size - Vector2(2.0, 2.0)))

func _get_drag_data(_at_position: Vector2) -> Variant:
	if not _can_start_drag(): return null
	var data := HubSmithDrag.payload(smith_page, item_id, "slot")
	if data.is_empty(): return null
	_drag_started = true
	var preview := Label.new()
	preview.text = text
	set_drag_preview(preview)
	return data

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	var refusal := HubSmithDrag.reason(smith_page, data, gear_slot)
	if not refusal.is_empty() and data is Dictionary and data.get("kind") == "hub_smith": HubSmithDrag.show_reason(smith_page, refusal)
	return refusal.is_empty()

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	HubSmithDrag.commit(smith_page, data, gear_slot)

func _pressed() -> void:
	if not _drag_started and item_id > 0 and smith_page != null:
		smith_page._on_selected("item:%d" % item_id)

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		var data: Variant = get_viewport().gui_get_drag_data()
		if data is Dictionary and data.get("kind") == "hub_smith":
			self_modulate = Color(0.78, 1.0, 0.78) if HubSmithDrag.reason(smith_page, data, gear_slot).is_empty() else Color(1.0, 0.86, 0.82)
	elif what == NOTIFICATION_DRAG_END:
		self_modulate = Color.WHITE
		set_deferred("_drag_started", false)
	elif what == NOTIFICATION_VISIBILITY_CHANGED: self_modulate = Color.WHITE
