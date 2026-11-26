extends HubSkeletonCard
class_name HubSmithItemCard

const DRAG_HOVER_STYLE: StyleBox = preload("res://assets/ui/hub/r04/drag_hover.tres")

var smith_page: HubSectionPage
var item_id: int = 0:
	set(value):
		item_id = value
		_sync_affordance()
var _drag_started: bool = false

func _ready() -> void:
	super._ready()
	mouse_entered.connect(_sync_affordance)
	mouse_exited.connect(queue_redraw)

func _can_start_drag() -> bool:
	return not disabled and is_visible_in_tree() and item_id > 0 and smith_page != null and not HubSmithDrag.payload(smith_page, item_id, "inventory").is_empty()

func _sync_affordance() -> void:
	mouse_default_cursor_shape = Control.CURSOR_DRAG if _can_start_drag() else Control.CURSOR_POINTING_HAND
	queue_redraw()

func _draw() -> void:
	if is_hovered() and _can_start_drag():
		DRAG_HOVER_STYLE.draw(get_canvas_item(), Rect2(Vector2.ONE, size - Vector2(2.0, 2.0)))

func _get_drag_data(_at_position: Vector2) -> Variant:
	if not _can_start_drag(): return null
	var data := HubSmithDrag.payload(smith_page, item_id, "inventory")
	if data.is_empty(): return null
	_drag_started = true
	var preview := Label.new()
	var title := get_node_or_null("Title") as Label
	preview.text = title.text if title != null else tooltip_text.get_slice("\n", 0)
	set_drag_preview(preview)
	return data

func _on_pressed() -> void:
	if not _drag_started: super._on_pressed()

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	var inventory := HubSmithDrag.inventory_target(self)
	return inventory != null and inventory._can_drop_data(at_position, data)

func _drop_data(at_position: Vector2, data: Variant) -> void:
	var inventory := HubSmithDrag.inventory_target(self)
	if inventory != null: inventory._drop_data(at_position, data)

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END: set_deferred("_drag_started", false)
