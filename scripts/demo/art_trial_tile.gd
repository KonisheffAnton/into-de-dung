extends BattleTerrainVisual

@export_range(0.0, 3.0, 0.05) var minimum_seam_pixels: float = 1.15
@export_range(6.0, 48.0, 1.0) var side_depth_pixels: float = 30.0
@export_range(0.0, 1.0, 0.01) var left_top_darkening: float = 0.25
@export_range(0.0, 1.0, 0.01) var right_top_darkening: float = 0.12
@export var side_base_tint: Color = Color("8b6345")
@export var left_bottom_color: Color = Color("1d2326")
@export var right_bottom_color: Color = Color("20272a")
@export var left_ground_bottom_color: Color = Color("30251f")
@export var right_ground_bottom_color: Color = Color("3b2b22")
var _screen_scale_at_one: float = 0.0
var _seam_to_layer := Transform2D.IDENTITY
var _seam_bounds := Rect2()
@onready var _seam: Line2D = $ArtRoot/GroundSurface/QuietSeam
@onready var _authored_seam_width: float = _seam.width

func _ready() -> void:
	super._ready()
	set_notify_transform(not board_manages_camera)
	_sync_seam_width()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and is_node_ready():
		_sync_seam_width()

func sync_view_transform() -> void:
	_sync_seam_width()

func _sync_seam_width() -> void:
	if _seam == null: return
	var screen_transform := _seam.get_screen_transform()
	var scale_factor := minf(screen_transform.x.length(), screen_transform.y.length())
	if board_manages_camera:
		# Родитель — слой фигур с равномерным zoom. Остальные масштабы (проекция,
		# DPI, stretch) перечитываем при смене геометрии и экранной матрицы доски.
		var layer := get_parent() as Node2D
		var zoom := layer.transform.x.length()
		if zoom > 0.0: _screen_scale_at_one = scale_factor / zoom
		var points := _seam.points
		_seam_bounds = Rect2()
		if not points.is_empty() and not is_zero_approx(layer.global_transform.determinant()):
			_seam_to_layer = layer.global_transform.affine_inverse() * _seam.global_transform
			_seam_bounds = Rect2(points[0], Vector2.ZERO)
			for point: Vector2 in points: _seam_bounds = _seam_bounds.expand(point)
	_apply_seam_width(scale_factor)

func sync_camera_scale(zoom: float) -> void:
	if _seam != null: _apply_seam_width(_screen_scale_at_one * zoom)

func sync_camera_region(zoom: float, region: Rect2) -> void:
	var scale_factor := _screen_scale_at_one * zoom
	if _seam == null or scale_factor <= 0.0: return
	if _seam_bounds.has_area():
		# На каждом шаге проверяем весь ромб с запасом на острые углы и сглаживание.
		# Вошедший в окно край должен получить точную ширину до своего первого кадра.
		var width := maxf(_authored_seam_width, minimum_seam_pixels / scale_factor)
		var margin := maxf(width, _seam.width) * maxf(1.0, _seam.sharp_limit) + 2.0 / scale_factor
		if not region.intersects(_seam_to_layer * _seam_bounds.grow(margin), true): return
	_apply_seam_width(scale_factor)

func _apply_seam_width(scale_factor: float) -> void:
	if scale_factor <= 0.0: return
	# Геометрия остаётся авторской; тонкий стык не исчезает при уменьшении камеры/окна.
	var desired := maxf(_authored_seam_width, minimum_seam_pixels / scale_factor)
	if _seam.width != desired: _seam.width = desired


func _sync_scene_sides(factor: float) -> void:
	super._sync_scene_sides(factor)
	var left := get_node_or_null("ArtRoot/SideLeft") as Polygon2D
	var right := get_node_or_null("ArtRoot/SideRight") as Polygon2D
	if left == null or right == null or not left.visible or not right.visible: return
	var ground_art_active := _uses_ground_art()
	var base_tint: Color = side_base_tint if ground_art_active else _surface_tint()
	var left_bottom: Color = left_ground_bottom_color if ground_art_active else left_bottom_color
	var right_bottom: Color = right_ground_bottom_color if ground_art_active else right_bottom_color
	left.color = Color.WHITE
	right.color = Color.WHITE
	left.vertex_colors = PackedColorArray([
		base_tint.darkened(left_top_darkening), base_tint.darkened(left_top_darkening),
		left_bottom, left_bottom,
	])
	right.vertex_colors = PackedColorArray([
		base_tint.darkened(right_top_darkening), base_tint.darkened(right_top_darkening),
		right_bottom, right_bottom,
	])
	if not ground_art_active: return
	# Работаем после super в координатах ArtRoot; верх и его UV остаются авторскими.
	var left_points := left.polygon
	left_points[2].y = maxf(left_points[2].y + side_depth_pixels - 6.0,
		left_points[1].y + side_depth_pixels)
	left_points[3].y = maxf(left_points[3].y + side_depth_pixels - 6.0,
		left_points[0].y + side_depth_pixels)
	left.polygon = left_points
	var right_points := right.polygon
	right_points[2].y = maxf(right_points[2].y + side_depth_pixels - 6.0,
		right_points[1].y + side_depth_pixels)
	right_points[3].y = maxf(right_points[3].y + side_depth_pixels - 6.0,
		right_points[0].y + side_depth_pixels)
	right.polygon = right_points

# Разнообразная постоянная раскладка держит эталонные пучки вне игрового RNG.
const VARIANT_GRID: Array[int] = [
	2, 0, 2, 2, 0, 2, 2, 1,
	2, 3, 2, 1, 2, 0, 2, 1,
	2, 0, 2, 3, 1, 2, 0, 2,
	3, 2, 3, 2, 1, 2, 0, 2,
	2, 0, 2, 1, 3, 2, 0, 2,
	2, 3, 1, 2, 0, 2, 1, 2,
	2, 1, 2, 3, 2, 1, 0, 2,
	1, 2, 3, 2, 0, 2, 1, 0,
]

func sync_scene_art() -> void:
	super.sync_scene_art()
	var table_index: int = posmod(grid_anchor.y, 8) * 8 + posmod(grid_anchor.x, 8)
	var selected_index: int = VARIANT_GRID[table_index]
	for index: int in range(4):
		var variant := get_node_or_null("ArtRoot/GroundSurface/Grass%d" % index) as Polygon2D
		if variant != null:
			# Сетка привязывает рисунок к клетке и не меняет состояние боя.
			variant.visible = index == selected_index and _uses_ground_art()
	_sync_seam_width()
