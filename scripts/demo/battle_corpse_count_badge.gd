class_name BattleCorpseCountBadge
extends RefCounted

const ICON: Texture2D = preload("res://assets/art_presets/approved/status_icons_silhouette_v1/16/corpse.png")
const FONT_PATH: String = "res://assets/ui/combat_fonts/jersey20_numbers.ttf"
const FONT_SIZE: int = 20
const ICON_SIZE: Vector2 = Vector2(16.0, 16.0)
const HORIZONTAL_PADDING: float = 3.0
const VERTICAL_PADDING: float = 1.0
const ICON_GAP: float = 3.0

var _font: FontFile
var _style: StyleBoxFlat


func _init() -> void:
	# Приватная копия шрифта не меняет общие настройки Jersey 20 у других счётчиков.
	_font = (load(FONT_PATH) as FontFile).duplicate() as FontFile
	_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	_font.hinting = TextServer.HINTING_NORMAL
	_font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	_font.oversampling = 1.0
	_font.keep_rounding_remainders = false
	_style = StyleBoxFlat.new()
	_style.bg_color = Color("1a1d22", 0.96)
	_style.border_color = Color("777466", 0.95)
	_style.set_border_width_all(1)
	_style.set_corner_radius_all(3)
	_style.set_content_margin_all(0.0)
	_style.content_margin_left = HORIZONTAL_PADDING
	_style.content_margin_right = HORIZONTAL_PADDING
	_style.content_margin_top = VERTICAL_PADDING
	_style.content_margin_bottom = VERTICAL_PADDING


func draw(canvas: Node2D, anchor_world: Vector2, count: int) -> void:
	if count <= 0:
		return
	var screen_transform: Transform2D = canvas.get_global_transform_with_canvas()
	if is_zero_approx(screen_transform.determinant()):
		return
	var badge_rect: Rect2 = screen_rect(canvas, anchor_world, count)
	# Обратный transform удерживает значок и цифры в физических пикселях при зуме камеры.
	canvas.draw_set_transform_matrix(screen_transform.affine_inverse())
	canvas.draw_style_box(_style, badge_rect)
	var icon_position := badge_rect.position + Vector2(HORIZONTAL_PADDING, (badge_rect.size.y - ICON_SIZE.y) * 0.5)
	canvas.draw_texture_rect(ICON, Rect2(icon_position, ICON_SIZE), false, Color.WHITE)
	var text: String = str(count)
	var text_position := Vector2(
		icon_position.x + ICON_SIZE.x + ICON_GAP,
		badge_rect.position.y + (badge_rect.size.y - _font.get_ascent(FONT_SIZE) - _font.get_descent(FONT_SIZE)) * 0.5 + _font.get_ascent(FONT_SIZE)
	)
	canvas.draw_string(_font, text_position.round(), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, Color("f2e7ce"))
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func screen_rect(canvas: Node2D, anchor_world: Vector2, count: int) -> Rect2:
	if count <= 0:
		return Rect2()
	var text: String = str(count)
	var text_width: float = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x
	var height: float = maxf(20.0, ICON_SIZE.y + VERTICAL_PADDING * 2.0)
	var width: float = ceilf(HORIZONTAL_PADDING * 2.0 + ICON_SIZE.x + ICON_GAP + text_width)
	var screen_anchor: Vector2 = (canvas.get_global_transform_with_canvas() * anchor_world).round()
	# Опора — середина нижнего правого ребра; плашка выступает наружу, освобождая центр клетки.
	return Rect2(screen_anchor + Vector2(-4.0, -3.0), Vector2(width, height))
