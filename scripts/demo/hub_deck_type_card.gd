extends Button
class_name HubDeckTypeCard

const DRAG_HOVER_STYLE: StyleBox = preload("res://assets/ui/hub/r04/drag_hover.tres")
const ILLUSTRATION_IDS: Dictionary[String, StringName] = {
	"card.binding_thread": &"counterattack", "card.bleeding": &"bleeding",
	"card.burning": &"burning", "card.fire": &"fire_on_tile",
	"card.fire_imbue": &"burning", "card.freeze": &"frozen",
	"card.heal": &"cover", "card.light_step": &"opportunist",
	"card.poison": &"poison", "card.raise": &"corpse",
	"card.return_to_life": &"cover", "card.roots": &"entangled",
	"card.shield": &"shield", "card.stun": &"stunned",
	"card.summon": &"pending", "card.wet": &"wet",
}

var type_id: String = ""
var drag_started: bool = false
var _drag_enabled: bool = false
var _page_id: int = -1
var _generation: int = -1

func _ready() -> void:
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)

func _draw() -> void:
	if _drag_enabled and not disabled and not type_id.is_empty() and is_hovered():
		DRAG_HOVER_STYLE.draw(get_canvas_item(), Rect2(Vector2.ONE, size - Vector2(2.0, 2.0)))

func configure_drag(page_id: int, generation: int, enabled: bool) -> void:
	_page_id = page_id
	_generation = generation
	_drag_enabled = enabled
	_sync_cursor()

func _sync_cursor() -> void:
	mouse_default_cursor_shape = Control.CURSOR_DRAG if _drag_enabled and not disabled and not type_id.is_empty() else Control.CURSOR_POINTING_HAND
	queue_redraw()

func render_card(card: MageCardDefinition, count: int, selected: bool) -> void:
	type_id = "" if card == null else card.id
	disabled = card == null
	tooltip_text = "" if card == null else "%s\nСтоимость: %d маны\nВ колоде: %d/2 копии" % [card.description, card.mana_cost, count]
	var title := "" if card == null else ("▸ " if selected else "") + card.name
	for child: Node in find_children("*", "", true, false):
		match String(child.get_meta(&"hub_field", "")):
			"title":
				if child is Label: (child as Label).text = title
			"subtitle":
				if child is Label: (child as Label).text = "" if card == null else "Общая"
			"description":
				if child is Label: (child as Label).text = "" if card == null else _short_description(card.description)
			"mana":
				if child is Label: (child as Label).text = "" if card == null else str(card.mana_cost)
			"count":
				if child is Label: (child as Label).text = "" if card == null else "×%d" % count
			"sigil":
				if child is Label: (child as Label).text = "" if card == null else _sigil_for(card.id)
			"illustration":
				# Повторно используем утверждённые символы, не меняя боевые ресурсы.
				if child is TextureRect:
					(child as TextureRect).texture = null if card == null else BattleConditionIcons.texture(ILLUSTRATION_IDS.get(card.id, &"pending"), 32, false)
	set_meta(&"hub_type_id", type_id)
	set_meta(&"hub_selected", selected)
	_sync_cursor()

func _get_drag_data(_at_position: Vector2) -> Variant:
	if not _drag_enabled or type_id.is_empty() or not is_visible_in_tree() or disabled:
		return null
	if MageCardCatalog.get_card(type_id) == null:
		return null
	var preview := duplicate(0) as Control
	if preview != null:
		preview.set_script(null)
		preview.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		preview.custom_minimum_size = Vector2(140, 190)
		preview.size = Vector2(140, 190)
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_drag_preview(preview)
	drag_started = true
	return {
		"kind": "hub_spellbook_card",
		"type_id": type_id,
		"source_id": int(get_instance_id()),
		"page_id": _page_id,
		"generation": _generation,
	}

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		set_deferred("drag_started", false)

func _short_description(value: String) -> String:
	return value if value.length() <= 54 else value.substr(0, 53) + "…"

func _sigil_for(card_id: String) -> String:
	match card_id:
		"card.binding_thread": return "⌁"
		"card.fire", "card.burning", "card.fire_imbue": return "✦"
		"card.shield", "card.heal": return "◇"
		"card.summon", "card.raise": return "✹"
		_: return "✧"
