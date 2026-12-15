extends Control
class_name BattleDemoBoard

class DisplayedPick extends RefCounted:
	var cell: Vector2i = Vector2i(-1, -1)
	var unit_id: int = UnitId.NONE

@export var authored_layout: bool = false
@export var shallow_projection: bool = false

signal cell_clicked(cell: Vector2i)
signal cell_hovered(cell: Vector2i)
signal cancel_requested()
signal displayed_unit_hovered(unit_id: int)
signal character_card_requested(unit_id: int)

const CYAN := Color("65dfcc")
const GOLD := Color("f7c97d")
const MUTED := Color("a5b3c5")
var session: BattleDemoSession
var execution_pending: bool = false:
	set(value):
		execution_pending = value
		var projection_button := get_node_or_null("CameraControls/Projection") as Button
		if projection_button != null: projection_button.disabled = value
var _presentation_animation_unit_ids: Dictionary[int, bool] = {}
const PendingMarker = preload("res://scripts/demo/battle_pending_marker.gd")
var _pending_marker: PendingMarker
@export var camera_controls_enabled: bool = false
@export var character_card_input_enabled: bool = false
@export var dotted_movement_path: bool = true:
	set(value):
		if dotted_movement_path == value: return
		dotted_movement_path = value
		# Переключение нужно для визуального сравнения без пересборки маршрута.
		if _overlay != null: _overlay.queue_redraw()
var forecast_wheel_handler: Callable
var camera_view := BattleBoardCamera.new()
var _wheel_input_frame: int = -1
var _wheel_terrain_queued: bool = false
var _camera_dragging: bool = false
var _camera_gesture_active: bool = false
var _camera_press_position: Vector2 = Vector2.ZERO
var _camera_last_position: Vector2 = Vector2.ZERO
var _camera_max_displacement: float = 0.0
var _character_card_gesture: bool = false
var _captured_character_card_id: int = UnitId.NONE
var _camera_reset: Button
var _projection_button: Button
var _camera_layout_size := Vector2.ZERO
var _layout_dimensions := Vector2i.ZERO
var _overview_zoom: float = 1.0
var attack_mode: bool = false
var retreat_mode: bool = false
var summoning_mode: bool = false
var raising_mode: bool = false
var environment_mode: bool = false
var defender_cloth_palette: int = 0
## Значения выбора из хаба; playback не читает файл или живой профиль.
var character_skins: Dictionary = {}
var elemental_mode: bool = false
var inspected_id: int = UnitId.NONE
var displayed_selected_id: int = UnitId.NONE
var acting_id: int = UnitId.NONE
var hovered_unit_id: int = UnitId.NONE
var compact_forecast: BattleForecastCard
var hover_cell := Vector2i(-1, -1)
var _remains_hover_cell := Vector2i(-1, -1)
var _remains_pointer_canvas := Vector2.ZERO
var _has_remains_pointer: bool = false
var _corpse_count_badge := BattleCorpseCountBadge.new()
var grid_config := IsoGridConfig.new()
var _reachable: Dictionary = {}
var inspection_cells: Dictionary = {}
var reaction_zone_cells: Array[Vector2i] = []
var action_areas: Array[Dictionary] = []
var area_preview_owner: int = UnitId.NONE
var cover_target_ids: Array[int] = []
var sneak_threat_ids: Array[int] = []
var forecast: AttackForecast
var move_forecast: MoveForecast
var move_forecast_pending: bool = false
var forecast_preparation_pending: bool = false
var pending_move_path: Array[Vector2i] = []
var _movement_routes := BattleMovementRouteMap.new()
var click_attack_preview_enabled: bool = false
var _click_attack_routes := BattleClickAttackRouteMap.new()
var _attack_target_id: int = UnitId.NONE
var _attack_target_cell := Vector2i(-1, -1)
var _attack_target_marker: BattleAttackTargetMarker
var _path: Array[Vector2i] = []
var _blocked_path: Array[Vector2i] = []
var _movement_stop_cell: Vector2i = Vector2i(-1, -1)
var _movement_requested_cell: Vector2i = Vector2i(-1, -1)
var _tiles: Node2D
var _entities: Node2D
var _overlay: Node2D
var _ghosts: Node2D
var _numbers: Node2D
var _result_number_batch_depth: int = 0
var _result_number_batch_dirty: bool = false
var _impacts: Node2D
var _pending_strikes: Dictionary = {}
var _early_result_frames: Dictionary[String, bool] = {}
var _action_offsets: Dictionary = {}
var _slide_poses: Dictionary[int, Dictionary] = {}
var _falling: Dictionary = {}
var _fallen_ids: Dictionary = {}
var _shown_board: BattleBoard
var _tile_visuals: Array[BattleDemoIsoVisual] = []
var _entity_visuals: Array[BattleDemoIsoVisual] = []
var _mask_rectangles: Dictionary[int, Array] = {}
var _mask_selection: Array[int] = []
var _vitals_layout_key: Array = []
var vitals_hud_controls: Array[Control] = []
var _terrain_camera_zoom: float = 1.0
var _terrain_zoom_partial: bool = false
var _ordered_cells: Array[Vector2i] = []
var _ordered_cell_size := Vector2i.ZERO
var _terrain_publication_key: Array = []
var _terrain_draw_order: Array[BattleDemoIsoVisual] = []
var _terrain_draw_values: Dictionary[BattleDemoIsoVisual, Dictionary] = {}
var _environment_draw_values: Dictionary[Vector2i, Dictionary] = {}
const DEFAULT_TILE_SCENE: PackedScene = preload("res://scenes/demo/visuals/placeholder_tile.tscn")
var _terrain_visuals: Dictionary[Vector3i, BattleDemoIsoVisual] = {}
var _terrain_board_id: int = 0
var _terrain_size: Vector2i = Vector2i.ZERO
var _terrain_scene: PackedScene
var _unit_visuals: Dictionary[int, BattleManagedUnitVisual] = {}
var _unit_board_id: int = 0
var _unit_session_id: int = 0
var _unit_size: Vector2i = Vector2i.ZERO
var _unit_scene: PackedScene
var _terrain_screen_transform := Transform2D.IDENTITY
var _visual_lifecycle: Dictionary[String, int] = {
	"terrain_created": 0, "terrain_retired": 0,
	"environment_created": 0, "environment_retired": 0,
	"unit_created": 0, "unit_retired": 0,
}
var _view_width: int = 0
var host_unit_id: int = 0
var host_glow: Dictionary = {}
var _view_height: int = 0
var _view_heights: PackedInt32Array = PackedInt32Array()
var _view_terrain: PackedByteArray = PackedByteArray()
var _view_units: Array[Dictionary] = []
var _view_actor_classes: Dictionary = {}
var _view_visual_classes: Dictionary[int, StringName] = {}
var _view_trog_tiers: Dictionary[int, int] = {}
var _view_fires: Array[Dictionary] = []
var _view_hazards: Dictionary = {}
var _view_corpses: Array[Dictionary] = []
## Только индекс отделённого показа: наличие тела задаёт environment, не мёртвый UnitState.
var _fresh_corpse_units: Dictionary[int, Vector2i] = {}
var _view_collapse: Array[Vector2i] = []
var _view_host_anchor: Dictionary = {}
var _host_anchor_visual: HostAnchorVisual
const DEFAULT_ENVIRONMENT_SCENE: PackedScene = preload("res://scenes/demo/visuals/environment_overlay.tscn")
var environment_visual_scene: PackedScene = DEFAULT_ENVIRONMENT_SCENE
var _environment_visuals: Dictionary = {}
var _environment_scene: PackedScene
var _field_presentation := BattleFieldPresentation.new()
var _trap_playback := BattleTrapPlayback.new()
var _blocking_trap_cells: Dictionary[Vector2i, bool] = {}
var _death_playback := BattleDeathPlayback.new()
var _contact_vitals: Dictionary[String, Array] = {}
var _contact_overrides: Dictionary[String, Array] = {}
signal contact_vitals_applied(rows: Array)
var _warning_phase: float = 0.0
## Сменяемая временная фигура; будущая сцена может использовать AnimationPlayer/AnimatedSprite2D.
@export var unit_visual_scene: PackedScene = preload("res://scenes/demo/visuals/placeholder_unit.tscn")
@export var tile_visual_scene: PackedScene = DEFAULT_TILE_SCENE
const MOVE_SEGMENT_SECONDS: float = 0.08
const FORCED_MOVE_SEGMENT_SECONDS: float = 0.24
const PUSH_SLIDE_DAMPING: float = 3.0
const STRIKE_WINDUP_SECONDS: float = 0.10
const STRIKE_LUNGE_SECONDS: float = 0.025
const STRIKE_LUNGE_DISTANCE: float = 32.0
const POUNCE_PREPARE_SECONDS: float = 0.10
const POUNCE_JUMP_SECONDS: float = 0.12
const POUNCE_PREPARE_DISTANCE: float = -10.0
const POUNCE_CONTACT_DISTANCE: float = 32.0
const POUNCE_PREPARE_LIFT: float = 3.0
const POUNCE_JUMP_ARC_HEIGHT: float = 18.0
const HIT_STOP_SECONDS: float = 0.0
const HIT_NUMBER_DELAY_SECONDS: float = 0.0
const STRIKE_RECOVERY_SECONDS: float = 0.20
const NORMAL_RECOIL_DISTANCE: float = 18.0
const CRITICAL_RECOIL_DISTANCE: float = 24.0
const CRITICAL_SHAKE_DISTANCE: float = 8.0
const CRITICAL_SHAKE_CYCLES: float = 3.0
const SHOT_WINDUP_SECONDS: float = 0.10
const OBSTACLE_APPROACH_SECONDS: float = 0.07
const OBSTACLE_HOLD_SECONDS: float = 0.05
const OBSTACLE_RECOVERY_SECONDS: float = 0.20
var number_scene: PackedScene = preload("res://scenes/demo/visuals/result_number.tscn")
var impact_scene: PackedScene = preload("res://scenes/demo/visuals/hit_impact.tscn")
var projectile_scene: PackedScene = preload("res://scenes/demo/visuals/shot_projectile.tscn")
var mage_scene: PackedScene = preload("res://scenes/demo/visuals/mage_delivery.tscn")
var support_effect_scene: PackedScene = preload("res://scenes/demo/visuals/support_effect.tscn")
var reaction_scene: PackedScene = preload("res://scenes/demo/visuals/reaction_cue.tscn")
const REACTION_CUE_SECONDS: float = 0.18
var _reaction_cues: Array[BattlePresentationReaction] = []
var _mage_effect: BattlePresentationMage
var _mage_target_id: int = UnitId.NONE
var _mage_target_cell: Vector2i = Vector2i(-1, -1)
var _mage_spell_id: StringName = &""
var _mage_recoil_direction: Vector2 = Vector2.ZERO
var _mage_dying: bool = false
var _support_effect: BattleSupportEffect
var _support_kind: StringName = &""
var _support_actor_id: int = UnitId.NONE
var _support_target_cell: Vector2i = Vector2i(-1, -1)
var _support_target_id: int = UnitId.NONE
var _support_started: bool = false
var _defender_buff_visual: BattleDefenderIdleVisual
var _defender_buff_elapsed: float = 0.0
var _skin_cast_facing: Dictionary = {}
var _cannibal_pose: Dictionary = {}
var _cannibal_blood: BattleCannibalismBlood
var _consumed_corpse_sources: Dictionary[int, bool] = {}

func show_presentation_state(value: Dictionary) -> void:
	clear_presentation_effects()
	_field_presentation.clear()
	_clear_slide_poses()
	action_areas.assign(value.get("action_areas", []).duplicate(true))
	area_preview_owner = UnitId.NONE
	_view_width = int(value.get("width", 0))
	_view_height = int(value.get("height", 0))
	_view_heights = value.get("heights", PackedInt32Array()).duplicate()
	_view_terrain = value.get("terrain", PackedByteArray()).duplicate()
	_view_units.clear()
	_view_trog_tiers.clear()
	for row: Dictionary in value.get("units", {}).values():
		var view := BattleUnitView.new()
		view.id = row.id
		view.debug_name = row.name
		view.faction = int(row.faction) as Faction.Type
		view.alive = row.alive
		view.hp = row.hp
		view.hp_max = row.hp_max
		view.balance = row.balance
		view.balance_max = row.balance_max
		var form_id := StringName(row.get("archetype_id", ""))
		if form_id in TrogKit.FORMS:
			# Форма лежит в снимке шага, чтобы before/after не подменялись итогом команды.
			view.visual_skin_id = form_id
			view.trog_tier = TrogKit.FORMS.find(form_id)
			_view_trog_tiers[view.id] = view.trog_tier
		_view_units.append({"unit": view, "cell": row.cell, "selected": view.id == displayed_selected_id,
			"rules_version": int(row.get("rules_version", 0)), "recovery": float(row.get("recovery", 0.0)),
			"attack_range": float(row.get("attack_range", 1.0)),
			"shield": row.get("shield", {}).duplicate(true), "pending": bool(row.get("pending", false)),
			"raised_shield": row.get("raised_shield", {}).duplicate(true),
			"inspected": false, "show_rear": false, "armor": row.armor.duplicate(true),
			"statuses": BattleStatusPresentation.entries(row), "resources": _presentation_resources(row),
			"reaction_view": row.get("reaction_view", {}).duplicate(true)})
	_view_fires.assign(value.get("fires", []).duplicate(true))
	_view_hazards = value.get("hazards", {}).duplicate(true)
	_view_corpses.assign(value.get("corpses", []).duplicate(true))
	_view_collapse.assign(value.get("collapse", {}).get("marked", []).duplicate(true))
	_view_host_anchor = value.get("host_anchor", {}).duplicate(true)
	for key: String in _contact_overrides:
		_apply_contact_vitals(key, false)
	host_unit_id = int(_view_host_anchor.get("unit_id", 0))
	_reachable.clear()
	inspection_cells.clear()
	reaction_zone_cells.clear()
	cover_target_ids.clear()
	sneak_threat_ids.clear()
	_path.clear()
	_clear_movement_path_markers()
	_movement_routes = BattleMovementRouteMap.new()
	_click_attack_routes = BattleClickAttackRouteMap.new()
	_clear_attack_target()
	_rebuild_visuals(true)
	_sync_host_anchor_visual()
	queue_redraw()
	if _overlay != null: _overlay.queue_redraw()

func set_presentation_animation_events(events: Array) -> void:
	var active_ids: Dictionary[int, bool] = {}
	for event: Dictionary in events:
		for field: String in ["actor_unit_id", "target_unit_id", "blocker_unit_id"]:
			var unit_id: int = int(event.get(field, UnitId.NONE))
			if unit_id > 0: active_ids[unit_id] = true
	_presentation_animation_unit_ids = active_ids
	_sync_ambient_animation_pause()

func _sync_ambient_animation_pause() -> void:
	for visual: BattleManagedUnitVisual in _unit_visuals.values():
		if visual.unit != null:
			visual.ambient_animation_paused = _presentation_animation_unit_ids.has(visual.unit.id) or _fresh_corpse_units.has(visual.unit.id) or _death_playback.records.has(visual.unit.id)

static func presentation_status(row: Dictionary) -> String:
	return BattleStatusPresentation.summary(BattleStatusPresentation.entries(row))

static func _presentation_resources(row: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key: String in ["main", "bonus", "move", "reaction"]:
		if row.has(key): result[key] = row[key]
	return result

func clear_presentation_effects() -> void:
	_clear_defender_buff()
	_restore_cannibalism_view()
	_cannibal_pose.clear()
	if is_instance_valid(_cannibal_blood): _cannibal_blood.queue_free()
	_cannibal_blood = null
	_clear_layer(_ghosts)
	_reaction_cues.clear()
	if _mage_target_id != UnitId.NONE: _set_action_offset(_mage_target_id, Vector2.ZERO)
	if is_instance_valid(_mage_effect):
		remove_child(_mage_effect)
		_mage_effect.free()
	_mage_effect = null
	_mage_target_id = UnitId.NONE
	_mage_target_cell = Vector2i(-1, -1)
	_mage_spell_id = &""
	_mage_recoil_direction = Vector2.ZERO
	_mage_dying = false
	if is_instance_valid(_support_effect):
		remove_child(_support_effect)
		_support_effect.free()
	_support_effect = null
	_support_kind = &""
	_support_actor_id = UnitId.NONE
	_support_target_cell = Vector2i(-1, -1)
	_support_target_id = UnitId.NONE
	_support_started = false

func clear_strike_poses(preserve_results: bool = false) -> void:
	_pending_strikes.clear()
	if not preserve_results: _early_result_frames.clear()
	_action_offsets.clear()
	_clear_slide_poses()
	for visual: BattleDemoIsoVisual in _entity_visuals:
		# Setter синхронизирует весь арт/HUD. Нулевой сброс сотен неподвижных
		# тайлов на каждой границе действия создавал заметный стоп-кадр.
		if visual.presentation_facing_x != 0: visual.presentation_facing_x = 0
		if visual.action_offset != Vector2.ZERO: visual.action_offset = Vector2.ZERO

func _clear_slide_poses() -> void:
	_slide_poses.clear()
	for visual: BattleDemoIsoVisual in _entity_visuals:
		if visual.push_lean != Vector2.ZERO: visual.push_lean = Vector2.ZERO

func clear_presentation_feedback() -> void:
	_death_playback.clear()
	_contact_vitals.clear()
	_contact_overrides.clear()
	clear_presentation_effects()
	clear_strike_poses()
	_field_presentation.clear()
	_trap_playback.clear()
	_blocking_trap_cells.clear()
	_rebuild_visuals()
	_clear_layer(_numbers)
	_clear_layer(_impacts)

func _exit_tree() -> void:
	_trap_playback.clear()

static func _strike_key(event: Dictionary) -> String:
	return "%d:%d" % [int(event.get("root_id", 0)), int(event.get("event_seq", 0))]

func _strike_direction(event: Dictionary) -> Vector2:
	var from: Vector2i = event.actor_cell
	var to: Vector2i = event.target_cell
	return IsoGridUtils.grid_direction_to_screen(to - from, grid_config.tile_size)

func _face_strike_target(event: Dictionary) -> void:
	var visual := _presentation_visual(int(event.actor_unit_id))
	if visual == null or visual.unit == null or not visual.unit.alive: return
	# Изометрические оси клетки не совпадают с экранным лево/право. Вертикальная
	# цель сохраняет авторский разворот; к механической «спине» эта поза не относится.
	var horizontal := _strike_direction(event).x
	visual.presentation_facing_x = 0 if is_zero_approx(horizontal) else (1 if horizontal > 0.0 else -1)

func _restore_attack_facings() -> void:
	# Кадры замаха/контакта и resize пересобирают вид, но ещё не заканчивают атаку.
	for strike: Dictionary in _pending_strikes.values():
		_face_strike_target(strike)
	if not _skin_cast_facing.is_empty(): _face_strike_target(_skin_cast_facing)

func _set_action_offset(id: int, offset: Vector2) -> void:
	_action_offsets[id] = offset
	var visual := _presentation_visual(id)
	if visual != null:
		var scaled := offset * grid_config.tile_size.x / 128.0
		# Соседние cues цепочки могут семплировать одну позу несколько раз.
		if visual.action_offset != scaled: visual.action_offset = scaled

func _obstacle_direction(event: Dictionary) -> Vector2:
	var from_cell: Vector2i = event.get("from_cell", Vector2i.ZERO)
	var attempted_cell: Vector2i = event.get("attempted_cell", from_cell)
	var delta := attempted_cell - from_cell
	return IsoGridUtils.grid_direction_to_screen(delta, grid_config.tile_size)

func _obstacle_participant_alive(id: int) -> bool:
	for row: Dictionary in _view_units:
		var unit := row.get("unit") as BattleUnitView
		if unit != null and unit.id == id:
			return unit.alive and _presentation_visual(id) != null
	return false

func _obstacle_approach(progress: float, event: Dictionary) -> void:
	var target_id := int(event.get("target_unit_id", UnitId.NONE))
	if not _obstacle_participant_alive(target_id): return
	_set_action_offset(target_id, _obstacle_direction(event) * 28.0 * clampf(progress, 0.0, 1.0))

func _obstacle_recovery(progress: float, event: Dictionary) -> void:
	var amount := clampf(progress, 0.0, 1.0)
	var direction := _obstacle_direction(event)
	var recovery_curve := cos(amount * TAU) * pow(1.0 - amount, 2.0)
	var target_id := int(event.get("target_unit_id", UnitId.NONE))
	if _obstacle_participant_alive(target_id):
		# Затухающая отдача остаётся только в рисунке тела и точно сходит к нулю.
		_set_action_offset(target_id, direction * 28.0 * recovery_curve)
	if event.get("kind") == &"collision":
		var blocker_id := int(event.get("blocker_unit_id", UnitId.NONE))
		if _obstacle_participant_alive(blocker_id):
			_set_action_offset(blocker_id, direction * 10.0 * recovery_curve)
	if amount >= 1.0:
		if _obstacle_participant_alive(target_id): _set_action_offset(target_id, Vector2.ZERO)
		if event.get("kind") == &"collision":
			var final_blocker_id := int(event.get("blocker_unit_id", UnitId.NONE))
			if _obstacle_participant_alive(final_blocker_id): _set_action_offset(final_blocker_id, Vector2.ZERO)

func _obstacle_impact(event: Dictionary) -> void:
	var direction := _obstacle_direction(event)
	var target_id := int(event.get("target_unit_id", UnitId.NONE))
	if _obstacle_participant_alive(target_id):
		var impact := impact_scene.instantiate() as BattlePresentationImpact
		_impacts.add_child(impact)
		impact.set_meta("obstacle_contact", true)
		impact.set_meta("cell", event.get("from_cell", Vector2i.ZERO))
		impact.set_meta("anchor", direction * 38.0 + Vector2(0.0, -18.0))
		impact.set_meta("impact_scale", 1.0)
		_place_impacts()
		impact.start(Color("ffd08a"))
	if event.get("kind") == &"collision":
		var blocker_id := int(event.get("blocker_unit_id", UnitId.NONE))
		if _obstacle_participant_alive(blocker_id):
			_set_action_offset(blocker_id, direction * 10.0)

func _strike_pose(distance: float, event: Dictionary) -> void:
	_set_action_offset(int(event.actor_unit_id), _strike_direction(event) * distance)

func _pounce_prepare(progress: float, event: Dictionary) -> void:
	var amount := clampf(progress, 0.0, 1.0)
	var offset := _strike_direction(event) * lerpf(0.0, POUNCE_PREPARE_DISTANCE, amount)
	offset += Vector2(0.0, POUNCE_PREPARE_LIFT * amount)
	_set_action_offset(int(event.actor_unit_id), offset)

func _pounce_jump(progress: float, event: Dictionary) -> void:
	var amount := clampf(progress, 0.0, 1.0)
	if amount >= 1.0:
		# Контакт должен совпасть с прежним выпадом без остатка от lift по вертикали.
		_set_action_offset(int(event.actor_unit_id), _strike_direction(event) * POUNCE_CONTACT_DISTANCE)
		return
	var offset := _strike_direction(event) * lerpf(POUNCE_PREPARE_DISTANCE, POUNCE_CONTACT_DISTANCE, amount * amount)
	offset += Vector2(0.0, POUNCE_PREPARE_LIFT * (1.0 - amount) - POUNCE_JUMP_ARC_HEIGHT * sin(PI * amount))
	_set_action_offset(int(event.actor_unit_id), offset)

static func _impact_recoil(progress: float) -> float:
	if progress <= 0.0 or progress >= 1.0: return 0.0
	if progress <= 0.2: return sin((progress / 0.2) * PI * 0.5)
	var fade_progress := (progress - 0.2) / 0.8
	return cos(fade_progress * TAU) * pow(1.0 - fade_progress, 2.0)

func _hit_recovery(progress: float, strike: Dictionary, dying: bool, seconds: float = STRIKE_RECOVERY_SECONDS) -> void:
	# Длинный клип жертвы не растягивает возврат атакующего и отдачу попадания.
	var amount := clampf(progress * seconds / STRIKE_RECOVERY_SECONDS, 0.0, 1.0)
	_strike_return(amount, strike)
	var recoil := _strike_direction(strike) * _impact_recoil(amount) * NORMAL_RECOIL_DISTANCE
	if bool(strike.get("modifiers", {}).get("critical", false)):
		if amount <= 0.0 or amount >= 1.0:
			recoil = Vector2.ZERO
		else:
			var direction := _strike_direction(strike)
			var perpendicular := Vector2(-direction.y, direction.x)
			# Критический удар заметнее, но толчок остаётся только на рисунке тела.
			var shake := sin(amount * PI * CRITICAL_SHAKE_CYCLES * 2.0) * pow(1.0 - amount, 2.0)
			recoil = direction * _impact_recoil(amount) * CRITICAL_RECOIL_DISTANCE
			recoil += perpendicular * shake * CRITICAL_SHAKE_DISTANCE
	_set_action_offset(int(strike.target_unit_id), recoil)
	# Смерть семплируется отдельными часами и не растягивает восстановление удара.

func _strike_return(progress: float, strike: Dictionary) -> void:
	_strike_pose((0.0 if strike.get("presentation_ranged", false) or strike.get("presentation_skin_ability", false) else STRIKE_LUNGE_DISTANCE) * pow(1.0 - clampf(progress, 0.0, 1.0), 3.0), strike)

func _restore_strike_cues(strike: Dictionary) -> void:
	if not _reaction_cues.is_empty(): return
	for cue: Dictionary in strike.get("presentation_cues", []):
		var effect := _make_reaction_cue(cue)
		_sample_reaction_cue(1.0, effect)

func _begin_strike_contact(events: Array, strike: Dictionary) -> void:
	_restore_strike_cues(strike)
	var tint := Color("f29b9b") if events.any(func(e: Dictionary) -> bool: return e.get("kind") == &"damaged") else (Color("8dcaff") if events.any(func(e: Dictionary) -> bool: return e.get("kind") == &"armor_changed") else Color("d6dfeb"))
	_hit_impact(strike, tint)
	_show_contact_result(events, strike)

func _is_ranged_strike(event: Dictionary) -> bool:
	# Дальность приходит из отделённого кадра; соседство не превращает стрелка в бойца ближнего боя.
	for row: Dictionary in _view_units:
		if row.unit.id == int(event.actor_unit_id) and float(row.get("attack_range", 1.0)) > 1.0: return true
	return (event.actor_cell as Vector2i).distance_squared_to(event.target_cell) > 1

static func _shot_flight_seconds(event: Dictionary) -> float:
	var delta: Vector2i = event.target_cell - event.actor_cell
	return clampf(0.10 + 0.025 * float(absi(delta.x) + absi(delta.y) - 1), 0.10, 0.24)

static func _shot_arc_height(from_cell: Vector2i, to_cell: Vector2i) -> float:
	var delta := to_cell - from_cell
	var distance := float(absi(delta.x) + absi(delta.y))
	# Дальние дуги растут быстрее длины пути; предел удерживает заглушку в пределах поля.
	return minf(180.0, 12.0 * distance + 2.0 * distance * distance)

func _effect_anchor(id: int) -> Vector2:
	var visual := _presentation_visual(id)
	var anchor := visual.get_node_or_null("ArtRoot/EffectAnchor") as Node2D if visual != null else null
	return (anchor.position if anchor != null else Vector2(0, -18)) * (visual.get_unit_art_scale() if visual != null else 1.0)

func _prepare_projectile(event: Dictionary) -> BattlePresentationProjectile:
	var projectile := projectile_scene.instantiate() as BattlePresentationProjectile
	_ghosts.add_child(projectile)
	projectile.configure_stone(bool(event.get("presentation_stone", false)))
	projectile.set_meta("from_cell", event.actor_cell)
	projectile.set_meta("to_cell", event.target_cell)
	projectile.set_meta("from_anchor", _effect_anchor(int(event.actor_unit_id)) - _strike_direction(event) * (0.0 if event.get("presentation_skin_ability", false) else 8.0))
	projectile.set_meta("to_anchor", _effect_anchor(int(event.target_unit_id)))
	projectile.set_meta("progress", 0.0)
	return projectile

func _place_projectiles() -> void:
	if _ghosts == null: return
	for child: Node in _ghosts.get_children():
		var projectile := child as BattlePresentationProjectile
		if projectile == null: continue
		var art_scale := grid_config.tile_size.x / 128.0
		var from := _world_cell_center(projectile.get_meta("from_cell")) + (projectile.get_meta("from_anchor") as Vector2) * art_scale
		var to := _world_cell_center(projectile.get_meta("to_cell")) + (projectile.get_meta("to_anchor") as Vector2) * art_scale
		var arc_height := _shot_arc_height(projectile.get_meta("from_cell"), projectile.get_meta("to_cell")) * art_scale
		projectile.sample(from, to, float(projectile.get_meta("progress")), art_scale, arc_height)

func _shot_flight(progress: float, event: Dictionary, projectile: BattlePresentationProjectile) -> void:
	if not is_instance_valid(projectile): return
	projectile.visible = true
	projectile.set_meta("progress", progress)
	_place_projectiles()
	_strike_pose(0.0 if event.get("presentation_skin_ability", false) else -8.0 * (1.0 - progress), event)

func _hit_impact(event: Dictionary, tint: Color) -> void:
	var visual := _presentation_visual(int(event.target_unit_id))
	if visual == null: return
	var impact := impact_scene.instantiate() as BattlePresentationImpact
	_impacts.add_child(impact)
	var anchor := visual.get_node_or_null("ArtRoot/EffectAnchor") as Node2D
	impact.set_meta("impact_scale", 0.85)
	impact.set_meta("cell", _view_unit_cell(int(event.target_unit_id)))
	impact.set_meta("anchor", (anchor.position if anchor != null else Vector2(0, -18)) * visual.get_unit_art_scale())
	_place_impacts()
	impact.start(tint)

func _place_impacts() -> void:
	if _impacts == null: return
	for impact: Node2D in _impacts.get_children():
		if impact is BattleCannibalismBlood:
			impact.position = _world_cell_center(impact.get_meta("cell", Vector2i(-1, -1)))
			impact.scale = Vector2.ONE * grid_config.tile_size.x / 128.0
			continue
		var anchor: Vector2 = impact.get_meta("anchor")
		impact.position = _world_cell_center(impact.get_meta("cell")) + anchor * grid_config.tile_size.x / 128.0
		impact.scale = Vector2.ONE * grid_config.tile_size.x / 128.0 * float(impact.get_meta("impact_scale", 0.7))

func _matching_strike(events: Array, step: Dictionary) -> Dictionary:
	if step.get("kind") != &"attack_hit": return {}
	for event: Dictionary in events:
		if event.get("kind") not in [&"damaged", &"healed", &"armor_changed", &"hit_resolved"]: continue
		# Mandatory attack_hit наследует parent_event_seq=0, а не event_seq атаки.
		# Связываем только следующий шаг attack_hit того же root и тех же участников.
		for strike: Dictionary in _pending_strikes.values():
			if event.get("root_id") == strike.root_id and int(step.get("command_seq", 0)) == int(strike.command_seq) + 1 and event.get("source", {}).get("kind") == &"attack" and event.get("actor_unit_id") == strike.actor_unit_id and event.get("target_unit_id") == strike.target_unit_id:
				return strike
	return {}

## Публикацией after владеет Player; связанный толчок сохраняет возврат атакующего.
func finish_presentation_frame(events: Array, step: Dictionary = {}, before: Dictionary = {}, after: Dictionary = {}, preserve_strike: bool = false) -> void:
	_begin_result_number_batch()
	var strike := _matching_strike(events, step)
	for feedback: Dictionary in BattleReactionPresentation.feedback(events, step, before, after):
		_add_result_number(int(feedback.id), String(feedback.text), Color("93dce9"), &"reaction")
	var results_shown := _early_result_frames.erase(_result_frame_key(events))
	_show_event_feedback(events, strike, not results_shown, true)
	_show_consequence_feedback(BattleConsequenceFeedback.entries(events, before, after), int(events[0].get("root_id", 0)) if not events.is_empty() else 0)
	# Командный refill остаётся кадром значений без боевого импакта/HP-события.
	if step.get("kind") == &"battle_turn_refill" and step.get("status") == &"APPLIED":
		_show_consequence_feedback(BattleConsequenceFeedback.recovery_entries(before, after), 0)
	# FAULTED attack_hit без результата снимает замах без выдуманного попадания.
	if step.get("kind") == &"attack_hit" and not preserve_strike: clear_strike_poses()
	_end_result_number_batch()

func _begin_result_number_batch() -> void:
	_result_number_batch_depth += 1

func _end_result_number_batch() -> void:
	if _result_number_batch_depth <= 0: return
	_result_number_batch_depth -= 1
	if _result_number_batch_depth == 0 and _result_number_batch_dirty:
		_result_number_batch_dirty = false
		_place_result_numbers()

static func _result_frame_key(events: Array) -> String:
	if events.is_empty(): return ""
	return "%d:%d" % [int(events[0].get("root_id", 0)), int(events[0].get("command_seq", 0))]

func _show_contact_result(events: Array, strike: Dictionary = {}) -> void:
	var key := _result_frame_key(events)
	if key.is_empty() or _early_result_frames.has(key): return
	_early_result_frames[key] = true
	_begin_contact_deaths(events)
	_apply_contact_vitals(key)
	_show_event_feedback(events, strike, true, false)

func remember_consumed_corpses(before: Dictionary, frames: Array[Dictionary]) -> void:
	# Skip может опередить контакт, а FAULTED prefix уже удалить тело в core.
	# Запоминаем источник по отделённому пакету; пока fresh DTO есть, тело видно.
	var sources: Dictionary[int, int] = {}
	for corpse: Dictionary in before.get("corpses", []): sources[int(corpse.id)] = int(corpse.source_unit_id)
	for frame: Dictionary in frames:
		for event: Dictionary in frame.get("events", []):
			if event.get("kind") == &"corpse_consumed" and sources.has(int(event.get("corpse_id", 0))):
				_consumed_corpse_sources[sources[int(event.corpse_id)]] = true
		for corpse: Dictionary in frame.get("after", {}).get("corpses", []): sources[int(corpse.id)] = int(corpse.source_unit_id)

func configure_contact_vitals(frames: Array[Dictionary]) -> void:
	_contact_vitals.clear()
	_contact_overrides.clear()
	for frame: Dictionary in frames:
		var ids: Dictionary[int, bool] = {}
		for entry: Dictionary in BattleDamageFeedback.entries(frame.events): ids[int(entry.target)] = true
		for event: Dictionary in frame.events:
			if event.get("kind") == &"died": ids[int(event.target_unit_id)] = true
		if ids.is_empty(): continue
		var rows: Array = []
		for row: Dictionary in frame.after.get("units", {}).values():
			if ids.has(int(row.id)): rows.append(row.duplicate(true))
		_contact_vitals[_result_frame_key(frame.events)] = rows

func release_contact_vitals(events: Array) -> void:
	_contact_overrides.erase(_result_frame_key(events))

func _apply_contact_vitals(key: String, notify_hud: bool = true) -> void:
	# Берём только подтверждённые vital-значения, не поздние позиции/статусы из final.
	if notify_hud: _contact_overrides[key] = _contact_vitals.get(key, [])
	for values: Dictionary in _contact_vitals.get(key, []):
		for row: Dictionary in _view_units:
			var unit: BattleUnitView = row.unit
			if unit.id != int(values.id): continue
			unit.hp = values.hp
			unit.hp_max = values.hp_max
			unit.alive = values.alive
			if not unit.alive and _death_playback.records.has(unit.id): _death_playback.records[unit.id].dead = true
			row.armor = values.armor.duplicate(true)
			row.shield = values.get("shield", {}).duplicate(true)
			var visual := _presentation_visual(unit.id) as BattleManagedUnitVisual
			if visual != null and notify_hud:
				visual.apply_view(_unit_view_values(row), grid_config)
				_death_playback.restore(self, unit.id)
			break
	if notify_hud: contact_vitals_applied.emit(_contact_vitals.get(key, []))

func _begin_contact_deaths(events: Array) -> void:
	for event: Dictionary in events:
		if event.get("kind") != &"died": continue
		var id := int(event.target_unit_id)
		# Пропасть/кислота и обвал сохраняют собственное пространственное падение.
		var source: Dictionary = event.get("source", {})
		if source.get("kind") == &"fall": continue
		if source.get("kind") == &"cell" and _view_terrain_at(source.get("origin_cell", _view_unit_cell(id))) in [TerrainType.Type.VOID, TerrainType.Type.HAZARD, TerrainType.Type.DEEP_ACID]: continue
		_death_playback.start(self, id)

func _show_event_feedback(events: Array, strike: Dictionary, show_results: bool, show_statuses: bool) -> void:
	if show_statuses:
		for event: Dictionary in events:
			var status_feedback := BattleStatusPresentation.event_feedback(event)
			if not status_feedback.is_empty(): _add_result_number(int(event.get("target_unit_id", 0)), status_feedback, Color("ffd08a"), &"status")
	if not show_results: return
	for entry: Dictionary in BattleDamageFeedback.entries(events):
		var target: int = entry.target
		var amount: float = entry.amount
		match StringName(entry.kind):
			&"damage":
				var text := "−%.1f" % amount if amount > 0.0 else "0"
				var critical := amount > 0.0 and bool(strike.get("modifiers", {}).get("critical", false))
				if critical: text = "КРИТ · " + text
				# Получатель есть и у ловушки/внешнего мага: источник не определяет место числа.
				_add_result_number(target, text, Color("f29b9b") if critical else Color("f3ead7"), &"result", true)
			&"healed": _add_result_number(target, "+%.1f HP" % amount, Color("65dfcc"))
			&"armor_gain": _add_result_number(target, "+%.1f броня" % amount, Color("8dcaff"))
			&"shield_gain": _add_result_number(target, "Щит %s" % String.num(amount, 1), Color("71cefa"))

func _show_consequence_feedback(entries: Array[Dictionary], root_id: int) -> void:
	var grouped: Dictionary = {}
	for entry: Dictionary in entries:
		# Запас, пробой и восстановление видны по шкале; текст не заслоняет поле.
		if StringName(entry.kind) == &"balance": continue
		var id := int(entry.unit_id)
		if not grouped.has(id): grouped[id] = {}
		var parts: Dictionary = grouped[id]
		var kind := StringName(entry.kind)
		parts[kind] = String(parts[kind]) + "\n" + String(entry.text) if parts.has(kind) else String(entry.text)
	for id: int in grouped:
		var parts: Dictionary = {}
		# Один блок причин на фигуру: исходный пробой остаётся рядом с последующим упором.
		for number: BattlePresentationNumber in _numbers.get_children():
			if number.feedback_kind == &"consequence" and int(number.get_meta("unit_id", 0)) == id:
				if int(number.get_meta("root_id", -1)) == root_id: parts = number.get_meta("parts").duplicate(true)
				_numbers.remove_child(number)
				number.queue_free()
		parts.merge(grouped[id], true)
		var texts: PackedStringArray = []
		for kind: StringName in [&"armor", &"balance", &"push"]:
			if parts.has(kind): texts.append(String(parts[kind]).replace(" · ", "\n").replace("Столкновение: ", "Столкновение:\n"))
		var tint := Color("8dcaff") if parts.size() == 1 and parts.has(&"armor") else Color("f7c97d")
		var number := _add_result_number(id, "\n".join(texts), tint, &"consequence")
		if number != null:
			number.set_meta("root_id", root_id)
			number.set_meta("parts", parts)

func begin_presentation_frame(events: Array) -> void:
	set_acting_unit(UnitId.NONE)
	for event: Dictionary in events:
		var actor_id := int(event.get("actor_unit_id", UnitId.NONE))
		if _view_unit_cell(actor_id).x >= 0:
			set_acting_unit(actor_id)
			break
	# Следующее действие участника убирает прежнюю причину до движения/замаха.
	# Числа результата привязаны к месту прошлого удара и сохраняют свой срок R05.
	for event: Dictionary in events:
		var root_id := int(event.get("root_id", 0))
		var participants: Array[int] = []
		for field: String in ["actor_unit_id", "target_unit_id", "from_unit_id", "blocker_unit_id"]:
			if event.has(field): participants.append(int(event[field]))
		for number: BattlePresentationNumber in _numbers.get_children():
			if number.feedback_kind == &"consequence" and int(number.get_meta("root_id", -1)) != root_id and int(number.get_meta("unit_id", 0)) in participants:
				_numbers.remove_child(number)
				number.queue_free()

func _add_result_number(id: int, text: String, tint: Color, feedback_kind: StringName = &"result", compact_damage: bool = false) -> BattlePresentationNumber:
	var cell := _view_unit_cell(id)
	if cell.x < 0: return null
	var number := number_scene.instantiate() as BattlePresentationNumber
	number.feedback_kind = feedback_kind
	_numbers.add_child(number)
	number.set_meta("cell", cell)
	number.set_meta("unit_id", id)
	number.set_meta("compact_damage", compact_damage)
	var visual := _presentation_visual(id)
	var anchor := visual.get_node_or_null("ArtRoot/LabelAnchor") as Node2D if visual != null else null
	number.set_meta("anchor", (anchor.position if anchor != null else Vector2(0, -48)) * (visual.get_unit_art_scale() if visual != null else 1.0))
	if feedback_kind == &"consequence":
		number.rise = 0.0
		number._label.add_theme_font_size_override("font_size", 20)
		number.set_meta("anchor", Vector2(0, 35))
		var leader := Line2D.new()
		leader.name = "Leader"
		leader.width = 1.0
		leader.default_color = Color(tint, 0.55)
		leader.z_index = -1
		number.add_child(leader)
	number.start(text, tint)
	if compact_damage:
		# Новый штрих чуть перекрывает старый, учитывая уже пройденный им подъём.
		# Смещение фиксируется при рождении: resize/исчезновение соседа не сбрасывают стек.
		for index: int in range(_numbers.get_child_count() - 2, -1, -1):
			var previous := _numbers.get_child(index) as BattlePresentationNumber
			if previous.is_queued_for_deletion() or not _same_damage_stack(number, previous): continue
			var offset: Vector2 = previous.get_meta("damage_offset", Vector2.ZERO)
			var travelled := previous._label.position.y + previous._label.size.y
			number.set_meta("damage_offset", Vector2(4.0 - offset.x, offset.y + travelled - 12.0))
			break
	if _result_number_batch_depth > 0:
		_result_number_batch_dirty = true
	else:
		_place_result_numbers()
	return number

func _same_damage_stack(first: BattlePresentationNumber, second: BattlePresentationNumber) -> bool:
	return bool(first.get_meta("compact_damage", false)) and bool(second.get_meta("compact_damage", false)) \
		and first.get_meta("unit_id") == second.get_meta("unit_id") and first.get_meta("cell") == second.get_meta("cell")

func _place_result_numbers() -> void:
	if _numbers == null: return
	var occupied: Array[Rect2] = []
	var owners: Array[BattlePresentationNumber] = []
	var viewport_in_layer: Rect2 = _numbers.get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()
	var visible_top: float = viewport_in_layer.position.y + 3.0
	var ordered: Array[Node] = []
	for number: BattlePresentationNumber in _numbers.get_children():
		if number.feedback_kind != &"consequence": ordered.append(number)
	for number: BattlePresentationNumber in _numbers.get_children():
		if number.feedback_kind == &"consequence": ordered.append(number)
	for number: BattlePresentationNumber in ordered:
		if number.is_queued_for_deletion(): continue
		var anchor: Vector2 = number.get_meta("anchor")
		var point := _world_cell_center(number.get_meta("cell")) + anchor * grid_config.tile_size.x / 128.0
		point += Vector2(number.get_meta("damage_offset", Vector2.ZERO))
		# Полный путь защищает остальные подписи; свой стек урона допускает малый нахлёст.
		var dimensions := number._label.size
		var consequence := number.feedback_kind == &"consequence"
		if consequence: point.y += dimensions.y
		var bounds := Rect2(point - Vector2(dimensions.x * 0.5, dimensions.y + number.rise), dimensions + Vector2(0, number.rise)).grow(3.0)
		var allow_damage_overlap := bounds.position.y >= visible_top
		if not consequence and bounds.position.y < visible_top:
			point.y += visible_top - bounds.position.y
			bounds.position.y = visible_top
		var initial_y := point.y
		var collision := true
		while collision:
			collision = false
			for prior_index: int in occupied.size():
				var prior := occupied[prior_index]
				if allow_damage_overlap and _same_damage_stack(number, owners[prior_index]): continue
				if bounds.intersects(prior):
					point.y = prior.end.y + dimensions.y + 4.0 if consequence else prior.position.y - 4.0
					bounds.position.y = point.y - dimensions.y - number.rise - 3.0
					if not consequence and bounds.position.y < visible_top:
						# Несколько попаданий одного автора не должны вытеснять лечение за верх экрана.
						point = Vector2(prior.end.x + dimensions.x * 0.5 + 7.0, initial_y)
						if point.x + dimensions.x * 0.5 + 3.0 > viewport_in_layer.end.x:
							point.x = _world_cell_center(number.get_meta("cell")).x + anchor.x * grid_config.tile_size.x / 128.0
							for used: Rect2 in occupied:
								point.y = maxf(point.y, used.end.y + dimensions.y + number.rise + 7.0)
						bounds.position = point - Vector2(dimensions.x * 0.5 + 3.0, dimensions.y + number.rise + 3.0)
					collision = true
					break
		number.position = point
		occupied.append(bounds)
		owners.append(number)
		if consequence:
			var leader := number.get_node("Leader") as Line2D
			leader.points = PackedVector2Array([_world_cell_center(number.get_meta("cell")) + Vector2(0, 18) * grid_config.tile_size.x / 128.0 - point, Vector2(0, -dimensions.y - 2)])

func _presentation_visual(id: int) -> BattleDemoIsoVisual:
	for visual: BattleDemoIsoVisual in _entity_visuals:
		if visual.unit != null and visual.unit.id == id: return visual
	return null

func _presentation_motion(progress: float, id: int, from: Vector2i, to: Vector2i) -> void:
	# Поиск текущего узла сохраняет Tween при rebuild/resize; ссылки на runtime здесь нет.
	var visual := _presentation_visual(id)
	if visual == null: return
	visual.half_steps = 0
	var origin := IsoGridUtils.grid_to_screen(from, grid_config, 0)
	var destination := IsoGridUtils.grid_to_screen(to, grid_config, 0)
	var foot := origin.lerp(destination, progress)
	# Обе поверхности сегмента должны оставаться под стопами и между центрами.
	# Смещаем только ключ сортировки; стены следующего ряда остаются впереди.
	visual.position = Vector2(foot.x, maxf(origin.y, destination.y) - 0.25)
	visual.set_motion_pose(foot - visual.position,
		-0.5 * lerpf(_view_height_steps(from), _view_height_steps(to), progress) * grid_config.height_step)
	_sort_visuals()
	if progress >= 1.0:
		# После сегмента возвращаем обычную глубину клетки до дальнейших эффектов шага.
		visual.position = destination
		visual.presentation_offset = Vector2.ZERO
		_sort_visuals()
		for row: Dictionary in _view_units:
			if row.unit.id == id: row.cell = to

func _presentation_slide(progress: float, id: int, from: Vector2i, to: Vector2i) -> void:
	var amount := clampf(progress, 0.0, 1.0)
	# Общий линейный clock позволяет отдельно тормозить опору и выпрямлять тело.
	# Опора не прыгает: наклон применяется только к ArtRoot вокруг стоп.
	_presentation_motion(push_slide_distance(amount), id, from, to)
	var visual := _presentation_visual(id)
	if visual == null: return
	if amount >= 1.0:
		visual.push_lean = Vector2.ZERO
		_slide_poses.erase(id)
		return
	_slide_poses[id] = {"progress": amount, "from": from, "to": to}
	var rise := smoothstep(0.0, 0.1, amount)
	var early_speed := push_slide_speed_ratio(0.1)
	var settle := push_slide_speed_ratio(amount) / early_speed if early_speed > 0.0 else 0.0
	visual.push_lean = IsoGridUtils.grid_direction_to_screen(to - from, grid_config.tile_size) * clampf(rise * settle, 0.0, 1.0)

static func push_slide_distance(progress: float) -> float:
	var u := clampf(progress, 0.0, 1.0)
	if u <= 0.0: return 0.0
	if u >= 1.0: return 1.0
	var damping := PUSH_SLIDE_DAMPING
	var rest_speed := exp(-damping)
	# Поправка на остаточную скорость гасит импульс ровно в конце отрезка.
	return (1.0 - exp(-damping * u) - damping * u * rest_speed) / (1.0 - (1.0 + damping) * rest_speed)

static func push_slide_speed_ratio(progress: float) -> float:
	var u := clampf(progress, 0.0, 1.0)
	if u <= 0.0: return 1.0
	if u >= 1.0: return 0.0
	var rest_speed := exp(-PUSH_SLIDE_DAMPING)
	# Отношение скорости синхронизирует выпрямление тела с торможением опоры.
	return (exp(-PUSH_SLIDE_DAMPING * u) - rest_speed) / (1.0 - rest_speed)

func _presentation_pulse(progress: float, id: int, dying: bool, falling: bool) -> void:
	var visual := _presentation_visual(id)
	if visual == null: return
	if dying:
		visual.modulate.a = 1.0 - progress
		if falling: visual.fall_drop = progress * grid_config.tile_size.y * 1.4
	else:
		visual.modulate = Color.WHITE.lerp(Color("ffd07a"), sin(progress * PI) * 0.8)

func _presentation_badge(event: Dictionary) -> void:
	clear_presentation_effects()
	var id := int(event.get("target_unit_id", 0))
	var cell: Vector2i = event.get("cell", _view_unit_cell(id))
	if cell.x < 0: return
	# Внутри одного шага moved может уже сдвинуть фигуру до died/control_changed.
	var visual := _presentation_visual(id)
	var anchor := visual.position + visual.get_visual_offset() if visual != null else _world_cell_center(cell)
	var label := Label.new()
	label.text = _presentation_caption(event)
	label.add_theme_color_override("font_color", Color("fff2bd"))
	label.add_theme_color_override("font_shadow_color", Color("101522"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.position = anchor + Vector2(-35, -72)
	_ghosts.add_child(label)
	if event.get("kind") in [&"attacked", &"opportunity_attacked", &"counterattacked"]:
		var from: Vector2i = event.get("actor_cell", cell)
		var line := Line2D.new()
		line.width = 3.0
		line.default_color = Color("ffd07a")
		line.points = PackedVector2Array([_world_cell_center(from) + Vector2(0, -20), anchor + Vector2(0, -20)])
		_ghosts.add_child(line)

static func _presentation_caption(event: Dictionary) -> String:
	match StringName(event.get("kind", &"")):
		&"damaged": return "−%.1f HP" % float(event.amount)
		&"healed": return "+%.1f HP" % float(event.amount)
		&"armor_changed": return "БРОНЯ"
		&"attacked": return "УДАР"
		&"opportunity_attacked", &"counterattacked", &"reaction_used": return "РЕАКЦИЯ"
		&"died": return "ПАДЕНИЕ" if event.get("source", {}).get("kind") == &"fall" else "ГИБЕЛЬ"
		&"shield_changed": return "ЩИТ"
		&"mage_cast", &"mage_card_play": return "МАГ"
		&"elemental_cast", &"elemental_changed", &"control_changed", &"bleeding_changed": return "СОСТОЯНИЕ"
		&"summoned", &"corpse_raised": return "ПРИЗЫВ"
		&"corpse_consumed": return "КАННИБАЛИЗМ"
		&"mage_summoned": return "ПОДНЯТИЕ" if int(event.get("corpse_id", 0)) > 0 else "ПРИЗЫВ"
		&"support_collapsed": return "ОБВАЛ"
		&"fell": return "ПАДЕНИЕ"
		&"guarded": return "ЗАЩИТА"
		&"raised_shields": return "ПОДНЯТЬ ЩИТЫ"
	return ""

func animate_presentation_frame(events: Array, step: Dictionary = {}, contact_events: Array = []) -> Tween:
	var cannibal := _matching_cannibalism(events, step)
	if not cannibal.is_empty(): return _animate_cannibalism(cannibal)
	var scavenging := _matching_trog_scavenge(events, step)
	if not scavenging.is_empty(): return _animate_trog_scavenge(scavenging)
	var defender := _matching_defender_buff(events, step)
	if defender != null:
		_defender_buff_visual = defender
		_sample_defender_buff(0.0)
		var buff_tween := create_tween()
		buff_tween.tween_method(_sample_defender_buff, 0.0, defender.buff_duration(), defender.buff_duration())
		return buff_tween
	var mage_frame := _matching_mage_cast(events, step)
	if not mage_frame.is_empty(): return _animate_mage_frame(events, mage_frame)
	var support_frame := _matching_support_action(events, step)
	if not support_frame.is_empty(): return _animate_support_action(support_frame)
	var tween := create_tween()
	var visible_event := false
	var skin_cast := _matching_skin_cast(events, step)
	if not skin_cast.is_empty():
		_defender_buff_visual = _presentation_visual(int(skin_cast.actor_unit_id)) as BattleDefenderIdleVisual
		_skin_cast_facing = skin_cast
		_face_strike_target(skin_cast)
		_sample_defender_buff(0.0)
		tween.tween_method(_sample_defender_buff, 0.0, _defender_buff_visual.buff_duration(), _defender_buff_visual.buff_duration())
		visible_event = true
	var strike := _matching_strike(events, step)
	var obstacle_deaths := _matching_obstacle_deaths(events) if strike.is_empty() else {}
	var consequence_pulses: Dictionary = {}
	var reaction_cues := BattleReactionPresentation.cues(events, step)
	# Исторический источник тика может указывать на прежнюю клетку: подсвечиваем
	# только реальное исполнение опасности, а не любой урон с таким source.
	var hazard := BattleFieldPresentation.hazard_cell(events, _view_fires) if step.get("kind") == &"fire_entry" else Vector2i(-1, -1)
	var trap_event := BattleFieldPresentation.trap_event(events) if step.get("kind") in [&"hazard_contact", &"hazard_trigger"] else {}
	var trap_cell: Vector2i = trap_event.get("cell", Vector2i(-1, -1))
	if trap_cell.x >= 0:
		cancel_trap_tail(trap_cell)
		_blocking_trap_cells[trap_cell] = true
		var trap_kind: String = String(trap_event.get("trap_kind", "floor"))
		var trap_direction: Vector2i = trap_event.get("direction", Vector2i.ZERO)
		if trap_kind == "floor":
			# Единственная промежуточная поза видна сразу; за 40 мс происходит резкий полный вылет.
			# Она принадлежит тем же сохраняемым позам, поэтому resize/skip/cancel не оставляют шипы поднятыми.
			_field_presentation.sample_trap(0.5, self, trap_cell, trap_kind, trap_direction)
			tween.tween_interval(BattleFieldPresentation.SPIKE_EXTEND_SECONDS)
			tween.tween_callback(_field_presentation.sample_trap.bind(1.0, self, trap_cell, trap_kind, trap_direction))
		else:
			tween.tween_method(_field_presentation.sample_trap.bind(self, trap_cell, trap_kind, trap_direction), 0.0, 1.0, BattleFieldPresentation.SPIKE_EXTEND_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_callback(_show_contact_result.bind(events))
		# Шипы остаются поднятыми во время урона/смерти и публикации чисел.
		# Втягивание принадлежит отдельному хвосту уже опубликованного кадра.
		visible_event = true
	if hazard.x >= 0:
		tween.tween_callback(_show_contact_result.bind(events))
		tween.tween_method(_field_presentation.sample_cell.bind(self, hazard, &"hazard"), 0.0, 1.0, BattleFieldPresentation.HAZARD_SECONDS)
		visible_event = true
	# Тик без потери HP тоже может повредить броню/щит: не ждём его статусного импульса.
	var spatial_contact: bool = events.any(func(event: Dictionary) -> bool: return event.get("kind") in [&"collision", &"push_blocked", &"moved", &"fell"])
	if strike.is_empty() and trap_cell.x < 0 and hazard.x < 0 and not spatial_contact:
		if BattleDamageFeedback.entries(events).any(func(entry: Dictionary) -> bool: return entry.kind == &"damage"):
			tween.tween_callback(_show_contact_result.bind(events))
	var falling_ids: Array[int] = []
	for event: Dictionary in events:
		if event.get("kind") == &"fell": falling_ids.append(int(event.target_unit_id))
	if not strike.is_empty():
		tween.tween_callback(_begin_strike_contact.bind(events, strike))
		var dying := events.any(func(e: Dictionary) -> bool: return e.get("kind") == &"died" and e.get("target_unit_id") == strike.target_unit_id)
		var recovery_seconds := STRIKE_RECOVERY_SECONDS
		var skin_remaining := _resume_skin_shot(strike)
		recovery_seconds = maxf(recovery_seconds, skin_remaining)
		tween.tween_method(_hit_recovery.bind(strike, dying, recovery_seconds), 0.0, 1.0, recovery_seconds)
		if skin_remaining > 0.0:
			tween.parallel().tween_method(_sample_defender_buff, _defender_buff_elapsed, _defender_buff_visual.buff_duration(), skin_remaining)
		visible_event = true
	for event: Dictionary in events:
		var kind := StringName(event.get("kind", &""))
		var id := int(event.get("target_unit_id", 0))
		if kind == &"support_collapsed":
			tween.tween_method(_field_presentation.sample_cell.bind(self, event.cell, &"collapse"), 0.0, 1.0, BattleFieldPresentation.COLLAPSE_SECONDS)
			visible_event = true
			continue
		if kind == &"fell":
			tween.tween_method(_field_presentation.sample_fall.bind(self, id, event.from_cell, event.attempted_cell, true), 0.0, 1.0, BattleFieldPresentation.FALL_SECONDS)
			visible_event = true
			continue
		if kind == &"died":
			if id in falling_ids or not strike.is_empty() or obstacle_deaths.has(id): continue
			var cell := _view_unit_cell(id)
			var origin: Vector2i = event.get("source", {}).get("origin_cell", cell)
			if event.get("source", {}).get("kind") in [&"fall", &"cell"] and _view_terrain_at(origin) in [TerrainType.Type.VOID, TerrainType.Type.HAZARD, TerrainType.Type.DEEP_ACID]:
				# moved и died могут находиться в одном кадре: падение начинается
				# после уже показанного сдвига, а не повторяет его из старой клетки.
				for prior: Dictionary in events:
					if prior == event: break
					if prior.get("kind") == &"moved" and int(prior.get("target_unit_id", 0)) == id: cell = prior.to_cell
				tween.tween_method(_field_presentation.sample_fall.bind(self, id, cell, origin, true), 0.0, 1.0, BattleFieldPresentation.FALL_SECONDS)
			else:
				tween.tween_callback(_show_contact_result.bind(events))
			visible_event = true
			continue
		# Расход уже объяснён единственным клипом действия; это не ещё одно попадание.
		if kind == &"reaction_used" or (kind == &"shield_changed" and not strike.is_empty()): continue
		if kind == &"guarded" and not reaction_cues.is_empty():
			for cue: Dictionary in reaction_cues:
				if cue.kind == &"guard": _append_reaction_cue(tween, cue)
			visible_event = true
			continue
		if kind in [&"push_blocked", &"collision"]:
			var obstacle_event := event.duplicate(true)
			tween.tween_method(_obstacle_approach.bind(obstacle_event), 0.0, 1.0, OBSTACLE_APPROACH_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			tween.tween_callback(_obstacle_impact.bind(obstacle_event))
			tween.tween_callback(_show_contact_result.bind(contact_events if not contact_events.is_empty() else events))
			var deaths: Dictionary = {}
			var hold_seconds := OBSTACLE_HOLD_SECONDS
			for participant: int in [id, int(event.get("blocker_unit_id", UnitId.NONE))]:
				if obstacle_deaths.has(participant):
					deaths[participant] = obstacle_deaths[participant]
			tween.tween_interval(hold_seconds)
			if deaths.is_empty():
				tween.tween_method(_obstacle_recovery.bind(obstacle_event), 0.0, 1.0, OBSTACLE_RECOVERY_SECONDS)
			else:
				# Одиночная пара начинает смерть от контакта, как общая цепочка;
				# живые тела возвращаются в прежнем темпе параллельно клипу жертвы.
				tween.parallel().tween_method(_obstacle_recovery.bind(obstacle_event), 0.0, 1.0, OBSTACLE_RECOVERY_SECONDS).set_delay(OBSTACLE_HOLD_SECONDS)
			visible_event = true
			continue
		if kind in [&"balance_changed", &"balance_broken", &"chain_link"]:
			# Изменение и пробой одного balance — один импульс, без обещания сдвига.
			if not consequence_pulses.has(id):
				tween.tween_method(_presentation_pulse.bind(id, false, false), 0.0, 1.0, 0.16)
				consequence_pulses[id] = true
				visible_event = true
			continue
		if kind in [&"bleeding_changed", &"elemental_changed", &"control_changed"]:
			# Название изменения публикуется вместе с after; до него — только короткий импульс.
			if hazard.x < 0:
				tween.tween_method(_presentation_pulse.bind(id, false, false), 0.0, 1.0, 0.16)
				visible_event = true
			continue
		if kind == &"died" and not strike.is_empty(): continue
		if kind in [&"attacked", &"opportunity_attacked", &"counterattacked"]:
			clear_strike_poses()
			var start := event.duplicate(true)
			var trog_tier: int = int(_view_trog_tiers.get(int(event.actor_unit_id), -1))
			# Базовая форма метает камень даже по соседней цели; следующие ступени бьют вблизи.
			start["presentation_ranged"] = _is_ranged_strike(event) or trog_tier == 0
			start["presentation_stone"] = trog_tier == 0
			# Класс берётся только из снимка боя, чтобы playback не читал session во время worker.
			start["presentation_pounce"] = not bool(start.presentation_ranged) and _view_actor_classes.get(int(event.actor_unit_id), &"") == &"rogue"
			start["presentation_cues"] = reaction_cues.duplicate(true)
			_pending_strikes[_strike_key(event)] = start
			_face_strike_target(start)
			var skin_actor := _presentation_visual(int(event.actor_unit_id)) as BattleCharacterSkinVisual
			var actor_class: StringName = _view_actor_classes.get(int(event.actor_unit_id), &"")
			var skin_shot: bool = actor_class in [&"mage", &"archer"] and bool(start.presentation_ranged)
			var skin_ability: bool = skin_actor != null and skin_actor.can_play_buff() and (skin_shot \
				or (kind == &"attacked" and StringName(event.get("attack_definition_id", &"")) == WarriorKit.CLEAVE and actor_class == &"fighter"))
			start["presentation_skin_ability"] = skin_ability
			for cue: Dictionary in reaction_cues:
				if cue.kind in [&"opportunist", &"counterattack"]: _append_reaction_cue(tween, cue)
			for cue: Dictionary in reaction_cues:
				if cue.kind == &"cover": _append_reaction_cue(tween, cue)
			if skin_ability:
				_defender_buff_visual = skin_actor
				_sample_defender_buff(0.0)
				if skin_shot:
					# Выпуск на21-м интервале выбранных листов; восстановление продолжается в кадре попадания.
					var release_seconds := 21.0 * 0.07
					var contact_seconds := release_seconds + _shot_flight_seconds(start)
					start["presentation_skin_contact"] = contact_seconds
					start["presentation_skin_id"] = skin_actor.skin_definition.id
					var projectile := _prepare_projectile(start)
					projectile.visible = false
					tween.tween_method(_sample_defender_buff, 0.0, contact_seconds, contact_seconds)
					tween.parallel().tween_method(_shot_flight.bind(start, projectile), 0.0, 1.0, _shot_flight_seconds(start)).set_delay(release_seconds)
				else:
					tween.tween_method(_sample_defender_buff, 0.0, skin_actor.buff_duration(), skin_actor.buff_duration())
			elif start.presentation_ranged:
				var projectile := _prepare_projectile(start)
				tween.tween_method(_strike_pose.bind(start), 0.0, -8.0, SHOT_WINDUP_SECONDS)
				tween.tween_method(_shot_flight.bind(start, projectile), 0.0, 1.0, _shot_flight_seconds(start))
			else:
				if bool(start.presentation_pounce):
					tween.tween_method(_pounce_prepare.bind(start), 0.0, 1.0, POUNCE_PREPARE_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
					tween.tween_method(_pounce_jump.bind(start), 0.0, 1.0, POUNCE_JUMP_SECONDS)
				else:
					tween.tween_method(_strike_pose.bind(start), 0.0, -10.0, STRIKE_WINDUP_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
					tween.tween_method(_strike_pose.bind(start), -10.0, STRIKE_LUNGE_DISTANCE, STRIKE_LUNGE_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			visible_event = true
			continue
		if kind in [&"damaged", &"healed", &"armor_changed", &"hit_resolved"]:
			# Контакт уже показал эту пару: после смерти не запускаем новый импульс урона.
			if not obstacle_deaths.is_empty() and event.get("source", {}).get("kind") == &"collision": continue
			# Несколько технических записей попадания не создают повторную отдачу.
			if strike.is_empty() and hazard.x < 0 and event.get("source", {}).get("kind") != &"fall" and kind in [&"damaged", &"healed"]:
				tween.tween_method(_presentation_pulse.bind(id, false, false), 0.0, 1.0, 0.16)
				visible_event = true
			continue
		if kind == &"moved":
			var path: Array = event.get("transit_path", [event.from_cell, event.get("to_cell", event.get("attempted_cell", event.from_cell))])
			# Толчок имеет собственную позу скольжения, падение сохраняет отдельный клип.
			var segment_seconds: float = MOVE_SEGMENT_SECONDS if event.get("movement_kind", &"") in [&"voluntary", &"safe_retreat"] else FORCED_MOVE_SEGMENT_SECONDS
			for index in range(1, path.size()):
				if _is_presentation_drop(path[index - 1], path[index]):
					tween.tween_method(_field_presentation.sample_fall.bind(self, id, path[index - 1], path[index], false), 0.0, 1.0, BattleFieldPresentation.FALL_SECONDS)
					tween.tween_method(_field_presentation.sample_land.bind(self, id), 0.0, 1.0, BattleFieldPresentation.LAND_SECONDS)
				elif event.get("movement_kind", &"") in [&"voluntary", &"safe_retreat"]:
					tween.tween_method(_presentation_motion.bind(id, path[index - 1], path[index]), 0.0, 1.0, segment_seconds).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				else:
					tween.tween_method(_presentation_slide.bind(id, path[index - 1], path[index]), 0.0, 1.0, segment_seconds)
			visible_event = true
		elif not _presentation_caption(event).is_empty():
			tween.tween_callback(_presentation_badge.bind(event.duplicate(true)))
			var dying := kind == &"died"
			var falling: bool = dying and event.get("source", {}).get("kind") == &"fall"
			tween.tween_method(_presentation_pulse.bind(id, dying, falling), 0.0, 1.0, 0.3 if dying else 0.16)
			visible_event = true
	if not visible_event: tween.tween_interval(0.0)
	return tween

func _matching_cannibalism(events: Array, step: Dictionary) -> Dictionary:
	if step.get("status") != "APPLIED" or step.get("kind") != &"cannibalize": return {}
	var seq := int(step.get("command_seq", -2))
	for event: Dictionary in events:
		if event.get("kind") != &"corpse_consumed" or int(event.get("command_seq", -1)) != seq: continue
		var actor_id := int(event.get("actor_unit_id", UnitId.NONE))
		if actor_id <= 0 or actor_id != int(event.get("target_unit_id", UnitId.NONE)): continue
		if _view_actor_classes.get(actor_id, &"") != TroglodyteKit.ID: continue
		var visual := _presentation_visual(actor_id) as BattleDefenderIdleVisual
		if visual == null or not visual.can_play_buff(): continue
		var corpse_id := int(event.get("corpse_id", 0))
		if corpse_id <= 0: continue
		var event_cell: Vector2i = event.get("cell", Vector2i(-1, -1))
		var corpse_matches := false
		for corpse: Dictionary in _view_corpses:
			if int(corpse.get("id", 0)) == corpse_id and corpse.get("cell", Vector2i(-1, -1)) == event_cell and String(corpse.get("remains", "")) == "fresh":
				corpse_matches = true
				break
		if not corpse_matches: continue
		return {"actor_unit_id": actor_id, "actor_cell": _view_unit_cell(actor_id),
			"cell": event_cell, "corpse_id": corpse_id,
			"event": event.duplicate(true), "events": events.duplicate(true), "visual": visual,
			"before_corpses": _view_corpses.duplicate(true), "hidden_source_id": UnitId.NONE,
			"facing_before": visual.presentation_facing_x}
	return {}

func _matching_trog_scavenge(events: Array, step: Dictionary) -> Dictionary:
	if step.get("status") != "APPLIED" or step.get("kind") != &"trog_scavenge": return {}
	var seq := int(step.get("command_seq", -2))
	for event: Dictionary in events:
		if event.get("kind") != &"trog_scavenged" or int(event.get("command_seq", -1)) != seq: continue
		var actor_id := int(event.get("actor_unit_id", UnitId.NONE))
		if actor_id <= 0 or actor_id != int(event.get("target_unit_id", UnitId.NONE)): continue
		if not _view_trog_tiers.has(actor_id): continue
		if event.get("ability_id") not in [TrogKit.DIG_BONES, TrogKit.DIG_CORPSES]: continue
		var visual := _presentation_visual(actor_id) as BattleCharacterSkinVisual
		if visual == null or visual.skin_definition == null or not visual.can_play_buff(): continue
		return {"visual": visual, "actor_unit_id": actor_id}
	return {}

func _animate_trog_scavenge(action: Dictionary) -> Tween:
	# Копание удерживает before до after, чтобы клип оставался у прежней формы.
	_defender_buff_visual = action.visual as BattleDefenderIdleVisual
	_sample_defender_buff(0.0)
	var tween := create_tween()
	var duration := _defender_buff_visual.buff_duration()
	tween.tween_method(_sample_defender_buff, 0.0, duration, duration)
	return tween

func _animate_cannibalism(action: Dictionary) -> Tween:
	var visual := action.visual as BattleDefenderIdleVisual
	_defender_buff_visual = visual
	_cannibal_pose = action.duplicate(true)
	_sample_defender_buff(0.0)
	var tween := create_tween()
	var roar_seconds := visual.buff_duration()
	tween.tween_method(_sample_defender_buff, 0.0, roar_seconds, roar_seconds)
	# Рёв полностью завершается до прыжка: это авторский активный клип, а не idle.
	tween.tween_callback(_begin_cannibal_jump.bind(action))
	tween.tween_method(_sample_cannibal_jump.bind(action), 0.0, 1.0, POUNCE_JUMP_SECONDS)
	tween.tween_callback(_cannibal_contact.bind(action))
	tween.tween_method(_sample_cannibal_blood, 0.0, 1.0, 0.32)
	tween.tween_callback(_finish_cannibalism)
	return tween

func _begin_cannibal_jump(action: Dictionary) -> void:
	_clear_defender_buff()
	var direction := _world_cell_center(action.cell) - _world_cell_center(action.actor_cell)
	var visual := _presentation_visual(int(action.actor_unit_id))
	if visual != null and not is_zero_approx(direction.x):
		visual.presentation_facing_x = 1 if direction.x > 0.0 else -1

func _sample_cannibal_jump(progress: float, action: Dictionary) -> void:
	var actor_id := int(action.actor_unit_id)
	var visual := _presentation_visual(actor_id)
	if visual == null: return
	var amount := clampf(progress, 0.0, 1.0)
	# Переносим опору и ключ глубины вместе с телом: один action_offset оставлял
	# приземлившегося троглодита под передней плиткой. Дуга остаётся рисунком.
	_presentation_motion(amount, actor_id, action.actor_cell, action.cell)
	_set_action_offset(actor_id, Vector2(0.0, -sin(PI * amount) * 23.0))
	_cannibal_pose["tween_progress"] = amount

func _cannibal_contact(action: Dictionary) -> void:
	# Удаляем только DTO отображения конкретного останка: core уже выполнил команду.
	for index in range(_view_corpses.size() - 1, -1, -1):
		if int(_view_corpses[index].get("id", 0)) == int(action.corpse_id):
			var source_id := int(_view_corpses[index].get("source_unit_id", UnitId.NONE))
			_view_corpses.remove_at(index)
			if source_id > 0 and source_id != int(action.actor_unit_id):
				_consumed_corpse_sources[source_id] = true
				var corpse_visual := _presentation_visual(source_id)
				if corpse_visual != null:
					corpse_visual.hide()
					_cannibal_pose["hidden_source_id"] = source_id
	_rebuild_visuals(true)
	_show_contact_result(action.events)
	_cannibal_blood = BattleCannibalismBlood.new()
	_cannibal_blood.set_meta("cell", action.cell)
	_impacts.add_child(_cannibal_blood)
	_place_impacts()
	_cannibal_blood.sample(0.0)
	queue_redraw()

func _sample_cannibal_blood(progress: float) -> void:
	if is_instance_valid(_cannibal_blood): _cannibal_blood.sample(progress)
	if progress >= 1.0: _finish_cannibal_blood()

func _finish_cannibal_blood() -> void:
	if is_instance_valid(_cannibal_blood): _cannibal_blood.queue_free()
	_cannibal_blood = null

func _finish_cannibalism() -> void:
	if not _cannibal_pose.is_empty():
		var actor_id := int(_cannibal_pose.actor_unit_id)
		# After публикует уже новую клетку, поэтому убираем offset прямо перед границей кадра.
		_set_action_offset(actor_id, Vector2.ZERO)
		var visual := _presentation_visual(actor_id)
		if visual != null: visual.presentation_facing_x = int(_cannibal_pose.get("facing_before", 0))
	_cannibal_pose.clear()

func _restore_cannibalism_view() -> void:
	if _cannibal_pose.is_empty(): return
	var pose := _cannibal_pose
	_cannibal_pose = {}
	_view_corpses.assign(pose.get("before_corpses", []).duplicate(true))
	var actor_id := int(pose.get("actor_unit_id", UnitId.NONE))
	for row: Dictionary in _view_units:
		if row.unit.id == actor_id: row.cell = pose.actor_cell
	var actor := _presentation_visual(actor_id)
	if actor != null:
		_set_action_offset(actor_id, Vector2.ZERO)
		actor.presentation_facing_x = int(pose.get("facing_before", 0))
	var hidden_id := int(pose.get("hidden_source_id", UnitId.NONE))
	if hidden_id > 0:
		var visual := _presentation_visual(hidden_id)
		if visual != null: visual.show()
	_death_playback.reconcile(self)
	_rebuild_visuals(true)

func _death_seconds(id: int, fallback: float = BattleFieldPresentation.DEATH_SECONDS) -> float:
	var visual := _presentation_visual(id) as BattleDefenderIdleVisual
	return visual.death_duration() if visual != null and visual.can_play_death() else fallback

func _resume_skin_shot(strike: Dictionary) -> float:
	if not strike.has("presentation_skin_contact"): return 0.0
	var visual := _presentation_visual(int(strike.actor_unit_id)) as BattleCharacterSkinVisual
	if visual == null or not visual.can_play_buff() or visual.skin_definition == null \
		or visual.skin_definition.id != strike.get("presentation_skin_id", &""): return 0.0
	_defender_buff_visual = visual
	_sample_defender_buff(float(strike.presentation_skin_contact))
	return maxf(0.0, visual.buff_duration() - _defender_buff_elapsed)

func _matching_skin_cast(events: Array, step: Dictionary) -> Dictionary:
	if step.get("status") != &"APPLIED" or step.get("kind") != &"elemental_cast": return {}
	for event: Dictionary in events:
		if event.get("kind") != &"elemental_cast" or int(event.get("command_seq", -1)) != int(step.get("command_seq", -2)): continue
		var actor_id := int(event.get("actor_unit_id", UnitId.NONE))
		if actor_id <= 0 or _view_actor_classes.get(actor_id, &"") != &"mage": continue
		var visual := _presentation_visual(actor_id) as BattleCharacterSkinVisual
		if visual == null or visual.skin_definition == null or not visual.can_play_buff(): continue
		return {"actor_unit_id": actor_id, "actor_cell": _view_unit_cell(actor_id),
			"target_cell": _view_unit_cell(int(event.get("target_unit_id", UnitId.NONE)))}
	return {}

func _matching_obstacle_deaths(events: Array) -> Dictionary:
	var deaths: Dictionary = {}
	for event: Dictionary in events:
		if event.get("kind") not in [&"collision", &"push_blocked"]: continue
		for result: Dictionary in events:
			var id := int(result.get("target_unit_id", UnitId.NONE))
			if result.get("kind") != &"died" or result.get("source", {}).get("kind") != &"collision": continue
			if id not in [int(event.get("target_unit_id", UnitId.NONE)), int(event.get("blocker_unit_id", UnitId.NONE))]: continue
			var seconds := _death_seconds(id, 0.0)
			if seconds > 0.0: deaths[id] = seconds
	return deaths

func _matching_defender_buff(events: Array, step: Dictionary) -> BattleDefenderIdleVisual:
	if step.get("status") != &"APPLIED": return null
	# Общий жест всех текущих защитных усилений; расход/срабатывание защиты не активация.
	var expected: StringName = {&"guard": &"guarded", &"raise_shields": &"raised_shields"}.get(step.get("kind"), &"")
	if expected == &"": return null
	for event: Dictionary in events:
		if event.get("kind") != expected or int(event.get("command_seq", -1)) != int(step.get("command_seq", -2)): continue
		var actor_id := int(event.get("actor_unit_id", UnitId.NONE))
		if actor_id <= 0 or actor_id != int(event.get("target_unit_id", UnitId.NONE)): continue
		var actor_class: StringName = _view_actor_classes.get(actor_id, &"")
		# У разбойника пока нет активного self-buff: жест обслуживает только обычную защиту.
		if actor_class == &"rogue":
			if expected != &"guarded": continue
		elif actor_class not in [&"warrior", &"shieldbearer"]: continue
		var visual := _presentation_visual(actor_id) as BattleDefenderIdleVisual
		if visual != null and visual.can_play_buff(): return visual
	return null

func _sample_defender_buff(elapsed: float) -> void:
	_defender_buff_elapsed = elapsed
	if not is_instance_valid(_defender_buff_visual): return
	# После retire/смены сцены прежний Tween не получает нового бойца с тем же ID.
	if _defender_buff_visual.unit == null or _presentation_visual(_defender_buff_visual.unit.id) != _defender_buff_visual: return
	_defender_buff_visual.sample_buff(elapsed)

func _clear_defender_buff() -> void:
	if is_instance_valid(_defender_buff_visual): _defender_buff_visual.clear_buff()
	if not _skin_cast_facing.is_empty():
		var actor := _presentation_visual(int(_skin_cast_facing.actor_unit_id))
		if actor != null: actor.presentation_facing_x = 0
	_skin_cast_facing.clear()
	_defender_buff_visual = null
	_defender_buff_elapsed = 0.0

func start_trap_tail(event: Dictionary, speed: float) -> void:
	var cell: Vector2i = event.get("cell", Vector2i(-1, -1))
	_blocking_trap_cells.erase(cell)
	_trap_playback.start(event, speed)
	_field_presentation.sample_trap(1.0, self, event.get("cell", Vector2i(-1, -1)),
		String(event.get("trap_kind", "floor")), event.get("direction", Vector2i.ZERO))

func advance_trap_tails(delta: float) -> void:
	for update: Dictionary in _trap_playback.advance(delta * AnimationTiming.SPEED):
		var cell: Vector2i = update.cell
		if bool(update.done):
			var pose: Dictionary = _field_presentation.cells.get(cell, {})
			if pose.get("kind") == &"trap": _field_presentation.cells.erase(cell)
			_reset_trap_overlay(cell)
		else:
			_field_presentation.sample_trap(float(update.progress), self, cell,
				String(update.trap_kind), update.direction)

func set_trap_playback_speed(value: float) -> void:
	_trap_playback.set_speed(value)

func clear_trap_tails() -> void:
	_trap_playback.clear()
	for cell: Vector2i in _field_presentation.cells.keys():
		var pose: Dictionary = _field_presentation.cells[cell]
		if pose.get("kind") != &"trap": continue
		_field_presentation.cells.erase(cell)
		_reset_trap_overlay(cell)

func cancel_trap_tail(cell: Vector2i) -> void:
	_trap_playback.cancel(cell)
	_blocking_trap_cells.erase(cell)
	var pose: Dictionary = _field_presentation.cells.get(cell, {})
	if pose.get("kind") == &"trap": _field_presentation.cells.erase(cell)
	_reset_trap_overlay(cell)

func _reset_trap_overlay(cell: Vector2i) -> void:
	var overlay := _environment_visuals.get(cell) as BattleEnvironmentVisual
	var floor_visual := overlay.get_parent() as BattleDemoIsoVisual if is_instance_valid(overlay) else null
	if floor_visual == null: floor_visual = _terrain_visuals.get(Vector3i(cell.x, cell.y, 0)) as BattleDemoIsoVisual
	if floor_visual == null: return
	var values: Dictionary = _index_environment_view().get(cell, {})
	_add_environment_visual(floor_visual, cell, false, values)

func _restore_trap_tails() -> void:
	for tail: Dictionary in _trap_playback.restore():
		var cell: Vector2i = tail.cell
		if _blocking_trap_cells.has(cell): continue
		var configured := false
		for trap: Dictionary in _view_hazards.get("traps", []):
			if trap.get("cell", Vector2i(-1, -1)) == cell and String(trap.get("kind", "")) == String(tail.trap_kind) and trap.get("direction", Vector2i.ZERO) == tail.direction:
				configured = true
				break
		if not configured or _view_terrain_at(cell) != TerrainType.Type.FLOOR:
			_trap_playback.cancel(cell)
			var pose: Dictionary = _field_presentation.cells.get(cell, {})
			if pose.get("kind") == &"trap": _field_presentation.cells.erase(cell)
			_reset_trap_overlay(cell)
			continue
		_field_presentation.sample_trap(float(tail.progress), self, cell, String(tail.trap_kind), tail.direction)

func _is_presentation_drop(from: Vector2i, to: Vector2i) -> bool:
	return _view_terrain_at(to) == TerrainType.Type.FLOOR and _view_height_steps(from) > _view_height_steps(to)

func _make_reaction_cue(cue: Dictionary) -> BattlePresentationReaction:
	var effect := reaction_scene.instantiate() as BattlePresentationReaction
	_ghosts.add_child(effect)
	effect.set_meta("cue", cue.duplicate(true))
	_reaction_cues.append(effect)
	_sample_reaction_cue(0.0, effect)
	return effect

func _append_reaction_cue(tween: Tween, cue: Dictionary) -> void:
	var effect := _make_reaction_cue(cue)
	effect.visible = false
	tween.tween_method(_sample_reaction_cue.bind(effect), 0.0, 1.0, REACTION_CUE_SECONDS)

func _sample_reaction_cue(progress: float, effect: BattlePresentationReaction) -> void:
	if not is_instance_valid(effect): return
	var cue: Dictionary = effect.get_meta("cue")
	effect.visible = true
	effect.sample(cue.kind, cue.title, progress, _reaction_anchor(int(cue.actor_id)), _reaction_anchor(int(cue.target_id)))

func _reaction_anchor(id: int) -> Vector2:
	var visual := _presentation_visual(id)
	if visual == null: return _world_cell_center(_view_unit_cell(id))
	return visual.position + visual.get_visual_offset() + _effect_anchor(id) * grid_config.tile_size.x / 128.0

func _place_reaction_cues() -> void:
	for effect: BattlePresentationReaction in _reaction_cues:
		if is_instance_valid(effect) and effect.visible: _sample_reaction_cue(effect.progress, effect)

func _matching_mage_cast(events: Array, step: Dictionary) -> Dictionary:
	if step.get("kind") not in [&"mage_cast", &"mage_card_play"]: return {}
	for event: Dictionary in events:
		var source: Dictionary = event.get("source", {})
		if event.get("kind") not in [&"mage_cast", &"mage_card_played"] or int(event.get("actor_unit_id", -1)) != 0: continue
		if int(event.get("command_seq", -1)) != int(step.get("command_seq", -2)): continue
		if event.get("kind") == &"mage_card_played":
			var card := MageCardCatalog.get_card(String(event.get("type_id","")), _mage_catalog_version())
			if step.get("kind") == &"mage_card_play" and card != null and card.effect.begins_with("mage.") and source.get("kind") == &"mage" and source.get("source_instance_id") == card.source_id(): return event
			continue
		var spell := _mage_visual_spell(event)
		var expected_source := AbilityDefinition.mage_source_id(spell) if spell in [&"mage.fire", &"mage.heal", &"mage.test_heal", &"mage.test_summon", &"mage.test_raise", &"mage.shield"] else 0
		if expected_source == 0 or source.get("kind") != &"mage" or int(source.get("source_instance_id", 0)) != expected_source: continue
		return event
	return {}

func _mage_visual_spell(cast: Dictionary) -> StringName:
	if cast.get("kind") == &"mage_card_played":
		var card := MageCardCatalog.get_card(String(cast.get("type_id","")), _mage_catalog_version())
		return StringName(card.effect) if card != null else &""
	return StringName(cast.get("spell_id", &""))

func _mage_catalog_version() -> int:
	if session != null and session.state != null and session.state.deck != null:
		return session.state.deck.catalog_version
	return 1

func _mage_result_matches(event: Dictionary, cast: Dictionary) -> bool:
	var source: Dictionary = event.get("source", {})
	var target_matches := int(event.get("target_unit_id", -1)) == int(cast.get("target_unit_id", -2))
	if AbilityDefinition.is_cell_spell(_mage_visual_spell(cast)):
		var same_spell: bool = event.get("card_type_id") == cast.get("type_id") if cast.get("kind") == &"mage_card_played" else event.get("spell_id") == cast.get("spell_id")
		var same_target: bool = event.get("cell") == cast.get("target_cell") if cast.get("kind") == &"mage_card_played" else int(event.get("anchor_unit_id", event.get("owner_unit_id", -1))) == int(cast.get("target_unit_id", -2))
		target_matches = event.get("kind") == &"mage_summoned" and same_spell and same_target
	return event.get("root_id") == cast.get("root_id") and int(event.get("command_seq", -1)) == int(cast.get("command_seq", -2)) and target_matches and source.get("kind") == &"mage" and int(source.get("source_instance_id", 0)) == int(cast.get("source", {}).get("source_instance_id", -1))

func _animate_mage_frame(events: Array, cast: Dictionary) -> Tween:
	var target_id := int(cast.get("target_unit_id", UnitId.NONE))
	var spell := _mage_visual_spell(cast)
	var contact_kind := &"healed" if spell in [&"mage.heal", &"mage.test_heal"] else &""
	var confirms_contact := false
	_mage_dying = false
	_mage_target_cell = Vector2i(-1, -1)
	for event: Dictionary in events:
		if not _mage_result_matches(event, cast): continue
		if AbilityDefinition.is_cell_spell(spell) and event.get("kind") == &"mage_summoned":
			confirms_contact = true
			_mage_target_cell = event.cell
			_support_kind = &"mage_raise" if int(event.get("corpse_id", 0)) > 0 else &"mage_summon"
			_support_actor_id = UnitId.NONE
			_support_target_id = int(event.get("target_unit_id", UnitId.NONE))
		if spell in [&"mage.heal", &"mage.test_heal"] and event.get("kind") == contact_kind: confirms_contact = true
		if spell == &"mage.shield" and event.get("kind") == &"shield_changed": confirms_contact = true
		if spell == &"mage.fire" and event.get("kind") in [&"hit_resolved", &"damaged", &"healed", &"armor_changed"]: confirms_contact = true
		if spell == &"mage.fire" and event.get("kind") == &"died": _mage_dying = true
	_clear_layer(_ghosts)
	_mage_target_id = target_id
	_mage_spell_id = spell
	_mage_effect = mage_scene.instantiate() as BattlePresentationMage
	_mage_effect.show_target = not AbilityDefinition.is_cell_spell(spell) or confirms_contact
	add_child(_mage_effect)
	_mage_effect.z_index = RenderLayers.z_index_for(RenderLayers.Layer.VFX_OVERLAY) + 1
	_update_mage_geometry()
	var tween := create_tween()
	tween.tween_method(_sample_mage.bind(&"prepare"), 0.0, 1.0, 0.10)
	# Без подтверждённого появления prefix не знает целевую клетку и не выдумывает её.
	if AbilityDefinition.is_cell_spell(spell) and not confirms_contact: return tween
	tween.tween_method(_sample_mage.bind(&"delivery"), 0.0, 1.0, 0.22)
	if confirms_contact:
		if AbilityDefinition.is_cell_spell(spell):
			_create_support_effect(_support_kind, UnitId.NONE, _mage_target_cell, int(cast.get("target_unit_id", UnitId.NONE)))
			_support_started = false
			_support_effect.visible = false
			tween.tween_callback(_begin_support_contact)
			tween.tween_method(_sample_support.bind(&"contact"), 0.0, 1.0, 0.20)
		tween.tween_callback(_mage_contact.bind(cast, spell))
		if spell == &"mage.fire": tween.tween_callback(_show_contact_result.bind(events))
		var contact_seconds := 0.20
		tween.tween_method(_sample_mage.bind(&"contact", contact_seconds), 0.0, 1.0, contact_seconds)
	return tween

func _sample_mage(progress: float, phase: StringName, seconds: float = 0.20) -> void:
	var effect_progress := clampf(progress * seconds / 0.20, 0.0, 1.0) if phase == &"contact" else progress
	if is_instance_valid(_mage_effect): _update_mage_geometry(phase, effect_progress)
	if phase == &"contact" and _mage_spell_id == &"mage.fire":
		_set_action_offset(_mage_target_id, _mage_recoil_direction * 7.0 * sin(effect_progress * PI) * (1.0 - effect_progress))

func _matching_support_action(events: Array, step: Dictionary) -> Dictionary:
	var kind := StringName(step.get("kind", &""))
	var command_seq := int(step.get("command_seq", -1))
	var root_id := -1
	for event: Dictionary in events:
		if int(event.get("command_seq", -2)) == command_seq:
			var event_root := int(event.get("root_id", -1))
			if event_root < 1 or (root_id >= 0 and root_id != event_root): return {}
			root_id = event_root
	if root_id < 0: return {}
	if kind == &"raise_corpse":
		for event: Dictionary in events:
			if event.get("kind") == &"corpse_raised" and int(event.get("root_id", -2)) == root_id and int(event.get("command_seq", -2)) == command_seq:
				return {"kind": &"character_raise", "actor_id": int(event.actor_unit_id), "target_id": int(event.target_unit_id), "cell": event.cell}
		return {}
	if kind != &"use_healing_item" and kind != &"use_summoning_item": return {}
	var used: Dictionary = {}
	for event: Dictionary in events:
		if event.get("kind") == &"item_used" and int(event.get("root_id", -2)) == root_id and int(event.get("command_seq", -2)) == command_seq:
			used = event
			break
	if used.is_empty(): return {}
	var actor_id := int(used.get("actor_unit_id", UnitId.NONE))
	if kind == &"use_healing_item":
		if int(used.get("target_unit_id", UnitId.NONE)) != actor_id: return {}
		var healed := false
		for event: Dictionary in events:
			var source: Dictionary = event.get("source", {})
			if event.get("kind") == &"healed" and int(event.get("root_id", -2)) == root_id and int(event.get("command_seq", -2)) == command_seq and int(event.get("target_unit_id", UnitId.NONE)) == actor_id and source.get("kind") == &"item" and int(source.get("source_instance_id", -1)) == int(used.get("item_instance_id", -2)):
				healed = true
				break
		if not healed: return {}
		return {"kind": &"item_potion", "actor_id": actor_id, "target_id": actor_id, "cell": _view_unit_cell(actor_id)}
	for event: Dictionary in events:
		if event.get("kind") == &"summoned" and int(event.get("root_id", -2)) == root_id and int(event.get("command_seq", -2)) == command_seq and int(event.get("actor_unit_id", UnitId.NONE)) == actor_id and int(event.get("item_instance_id", -1)) == int(used.get("item_instance_id", -2)):
			return {"kind": &"item_seal", "actor_id": actor_id, "target_id": int(event.target_unit_id), "cell": event.cell}
	return {}

func _animate_support_action(frame: Dictionary) -> Tween:
	_create_support_effect(StringName(frame.kind), int(frame.actor_id), frame.cell, int(frame.target_id))
	var tween := create_tween()
	tween.tween_method(_sample_support.bind(&"prepare"), 0.0, 1.0, 0.10)
	tween.tween_method(_sample_support.bind(&"delivery"), 0.0, 1.0, 0.22)
	tween.tween_method(_sample_support.bind(&"contact"), 0.0, 1.0, 0.20)
	return tween

func _create_support_effect(kind: StringName, actor_id: int, cell: Vector2i, target_id: int) -> void:
	if is_instance_valid(_support_effect):
		remove_child(_support_effect)
		_support_effect.free()
	_support_kind = kind
	_support_actor_id = actor_id
	_support_target_cell = cell
	_support_target_id = target_id
	_support_effect = support_effect_scene.instantiate() as BattleSupportEffect
	add_child(_support_effect)
	_support_effect.z_index = RenderLayers.z_index_for(RenderLayers.Layer.VFX_OVERLAY) + 2
	_support_started = kind in [&"item_potion", &"item_seal", &"character_raise"]
	_sample_support(0.0, &"prepare")

func _begin_support_contact() -> void:
	_support_started = true
	if is_instance_valid(_support_effect): _support_effect.visible = true
	_sample_support(0.0, &"contact")

func _sample_support(progress: float, phase: StringName) -> void:
	if not _support_started or not is_instance_valid(_support_effect): return
	var source := Vector2(20.0, 52.0) if _support_kind in [&"mage_summon", &"mage_raise"] else _support_anchor(_support_actor_id)
	var target := world_to_view(_world_cell_center(_support_target_cell))
	if _support_kind == &"item_potion": target = source
	_support_effect.sample(_support_kind, phase, progress, source, target)

func _support_anchor(unit_id: int) -> Vector2:
	var visual := _presentation_visual(unit_id)
	if visual == null: return world_to_view(_world_cell_center(_view_unit_cell(unit_id)))
	return world_to_view(visual.position + visual.get_visual_offset())

func _update_mage_geometry(phase: StringName = &"prepare", progress: float = 0.0) -> void:
	if not is_instance_valid(_mage_effect): return
	var source_point := Vector2(20.0, 52.0)
	var visual := _presentation_visual(_mage_target_id)
	var anchor := visual.get_node_or_null("ArtRoot/EffectAnchor") as Node2D if visual != null else null
	var world_point := _world_cell_center(_view_unit_cell(_mage_target_id)) + ((anchor.position if anchor != null else Vector2(0, -18)) * (visual.get_unit_art_scale() if visual != null else 1.0) * grid_config.tile_size.x / 128.0)
	if _mage_target_cell.x >= 0: world_point = _world_cell_center(_mage_target_cell)
	_mage_effect.spell_id = _mage_spell_id
	_mage_effect.sample(phase, progress, source_point, world_to_view(world_point))

func _mage_contact(cast: Dictionary, spell: StringName) -> void:
	var target_id := int(cast.get("target_unit_id", UnitId.NONE))
	var visual := _presentation_visual(target_id)
	if visual != null and spell == &"mage.fire":
		_mage_recoil_direction = (world_to_view(_world_cell_center(_view_unit_cell(target_id))) - Vector2(20, 52)).normalized()
	if spell == &"mage.fire": _hit_impact(cast, Color("ffb35c"))

static func has_presentation_animation(events: Array) -> bool:
	for event: Dictionary in events:
		if event.get("kind", &"") in [&"moved", &"fell", &"hit_resolved", &"balance_changed", &"balance_broken", &"chain_link", &"push_blocked", &"collision", &"trap_fired", &"trog_scavenged"] or not _presentation_caption(event).is_empty(): return true
	return false

func _ready() -> void:
	if not authored_layout:
		custom_minimum_size = Vector2(520, 520)
		mouse_filter = Control.MOUSE_FILTER_STOP
		# Край области ввода не должен отрезать видимые тайлы и фигуры под HUD.
		clip_contents = false
	_tiles = _layer("TilesLayer", RenderLayers.Layer.TILES)
	_entities = _layer("EntitiesLayer", RenderLayers.Layer.ENTITIES)
	_entities.y_sort_enabled = true
	RenderingServer.frame_pre_draw.connect(_sync_vitals_model_masks)
	_ghosts = _layer("FallingFigures", RenderLayers.Layer.VFX_OVERLAY)
	_impacts = _layer("HitImpacts", RenderLayers.Layer.VFX_OVERLAY)
	_numbers = _layer("ResultNumbers", RenderLayers.Layer.VFX_OVERLAY)
	_overlay = _layer("PathOverlay", RenderLayers.Layer.UI_PREVIEW)
	_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_overlay.draw.connect(_draw_overlay)
	_host_anchor_visual = HostAnchorVisual.new()
	_host_anchor_visual.name = "HostAnchorVisual"
	_overlay.add_child(_host_anchor_visual)
	_pending_marker = PendingMarker.new()
	_overlay.add_child(_pending_marker)
	# Слой клеток синхронизируется с теми же invalidation, оставаясь в terrain Y-sort.
	_overlay.draw.connect(_sync_ground_overlays)
	compact_forecast = get_node_or_null("CompactForecast") as BattleForecastCard
	if compact_forecast == null:
		compact_forecast = BattleForecastCard.new()
		compact_forecast.name = "CompactForecast"
		add_child(compact_forecast)
	mouse_exited.connect(_clear_hover)
	if camera_controls_enabled: _build_camera_controls()
	_rescale_layout()
	_apply_camera()

func _build_camera_controls() -> void:
	var controls := get_node_or_null("CameraControls") as HBoxContainer
	if controls == null:
		controls = (load("res://scenes/demo/battle/camera_controls.tscn") as PackedScene).instantiate() as HBoxContainer
		add_child(controls)
	vitals_hud_controls.append(controls)
	controls.z_index = RenderLayers.z_index_for(RenderLayers.Layer.UI_PREVIEW) + 1
	_camera_reset = controls.get_node("ResetCamera") as Button
	_projection_button = controls.get_node("Projection") as Button
	_sync_projection_button()
	_camera_reset.pressed.connect(reset_camera)
	_projection_button.pressed.connect(func() -> void: set_shallow_projection(not shallow_projection))
	(controls.get_node("ZoomOut") as Button).pressed.connect(func() -> void: zoom_camera(camera_view.zoom / 1.1, size * 0.5))
	(controls.get_node("ZoomIn") as Button).pressed.connect(func() -> void: zoom_camera(camera_view.zoom * 1.1, size * 0.5))

func set_shallow_projection(value: bool) -> bool:
	if execution_pending: return false
	if shallow_projection == value: return true
	camera_view.cancel_wheel_zoom()
	_cancel_camera_gesture()
	shallow_projection = value
	_clear_hover()
	_sync_projection_button()
	_rescale_layout()
	return true

func _sync_projection_button() -> void:
	if _projection_button != null:
		_projection_button.text = "Ракурс 2:1" if shallow_projection else "Ракурс 4:3"
		_projection_button.tooltip_text = "Нажмите, чтобы вернуть прежний ракурс4:3" if shallow_projection else "Нажмите, чтобы попробовать ракурс2:1"
		_projection_button.disabled = execution_pending

func world_to_view(point: Vector2) -> Vector2:
	return camera_view.world_to_view(point)

func view_to_world(point: Vector2) -> Vector2:
	return camera_view.view_to_world(point)

func cell_center(cell: Vector2i) -> Vector2:
	return world_to_view(_world_cell_center(cell))

func zoom_camera(value: float, anchor: Vector2) -> void:
	camera_view.zoom_at(value, anchor)
	_apply_camera()

func pan_camera(delta: Vector2) -> void:
	camera_view.pan(delta)
	_apply_camera()

func reset_camera() -> void:
	_cancel_camera_gesture()
	camera_view.reset()
	if _overview_zoom < 1.0: camera_view.zoom_at(_overview_zoom, size * 0.5)
	_apply_camera()

func _cancel_camera_gesture() -> void:
	_camera_gesture_active = false
	_camera_dragging = false
	_character_card_gesture = false
	_captured_character_card_id = UnitId.NONE
	_camera_press_position = Vector2.ZERO
	_camera_last_position = Vector2.ZERO
	_camera_max_displacement = 0.0

func _apply_camera(wheel_input: bool = false) -> void:
	# Меняется только canvas-преобразование: текущие Tween и показанные узлы живут дальше.
	for layer: Node2D in [_tiles, _entities, _ghosts, _impacts, _numbers, _overlay]:
		if layer != null: layer.transform = camera_view.get_transform()
	if is_inside_tree() and (_terrain_camera_zoom != camera_view.zoom or _terrain_zoom_partial):
		if not wheel_input:
			_sync_terrain_zoom()
		elif not _wheel_terrain_queued:
			# Ввод и выбор уже используют новое преобразование. Для серии импульсов
			# до отрисовки нужна только последняя экранная ширина швов.
			_wheel_terrain_queued = true
			_flush_wheel_terrain.call_deferred()
	if _camera_reset != null: _camera_reset.text = "%d%%" % roundi(camera_view.zoom * 100.0)
	if compact_forecast != null: compact_forecast.place(self)
	_update_mage_geometry(_mage_effect.phase if is_instance_valid(_mage_effect) else &"prepare", _mage_effect.progress if is_instance_valid(_mage_effect) else 0.0)
	_sample_support(_support_effect.progress if is_instance_valid(_support_effect) else 0.0, _support_effect.phase if is_instance_valid(_support_effect) else &"prepare")
	_sync_host_anchor_visual()
	_sync_attack_target_marker()
	_refresh_remains_hover()
	# Линии и наземные метки уже движутся с родителем. Только счётчик останков
	# компенсирует масштаб. При уходе с клетки его стирает _set_remains_hover_cell.
	if _overlay != null and hovered_remains_count() > 0: _overlay.queue_redraw()
	queue_redraw()

func _flush_wheel_terrain() -> void:
	_wheel_terrain_queued = false
	if is_inside_tree() and (_terrain_camera_zoom != camera_view.zoom or _terrain_zoom_partial):
		_sync_terrain_zoom()

func _sync_terrain_zoom() -> void:
	_terrain_camera_zoom = camera_view.zoom
	# Поле рисуется и под прозрачным HUD. Граница Control здесь отсекла бы видимые стыки.
	var region := Rect2()
	if camera_view.is_wheel_zoom_active() and _entities != null:
		var canvas := _entities.get_global_transform_with_canvas()
		if not is_zero_approx(canvas.determinant()):
			region = canvas.affine_inverse() * get_viewport_rect()
	_terrain_zoom_partial = region.has_area()
	for visual: BattleTerrainVisual in _terrain_visuals.values():
		if not is_instance_valid(visual): continue
		if _terrain_zoom_partial: visual.sync_camera_region(_terrain_camera_zoom, region)
		else: visual.sync_camera_scale(_terrain_camera_zoom)

func _camera_input(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed and button.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			# Прогноз получает прежнюю прокрутку первым; Ctrl явно выбирает камеру.
			if (not camera_controls_enabled or not button.ctrl_pressed) and forecast_wheel_handler.is_valid() and bool(forecast_wheel_handler.call(event)): return true
			if not camera_controls_enabled: return false
			var ticks := clampf(button.factor if button.factor > 0.0 else 1.0, 0.05, 8.0)
			camera_view.wheel_zoom_by(pow(1.1, ticks if button.button_index == MOUSE_BUTTON_WHEEL_UP else -ticks), button.position)
			_wheel_input_frame = Engine.get_frames_drawn()
			_apply_camera(true)
			return true
		if camera_controls_enabled and button.button_index == MOUSE_BUTTON_RIGHT:
			if button.pressed:
				camera_view.cancel_wheel_zoom()
				_camera_gesture_active = true
				_camera_dragging = false
				_camera_press_position = button.global_position
				_camera_last_position = button.global_position
				_camera_max_displacement = 0.0
				_character_card_gesture = character_card_input_enabled and not execution_pending
				_captured_character_card_id = _pick_displayed(button.position).unit_id if _character_card_gesture else UnitId.NONE
			return true
	elif camera_controls_enabled and event is InputEventMouseMotion and _camera_gesture_active:
		return true
	return false

func _input(event: InputEvent) -> void:
	if not camera_controls_enabled or not _camera_gesture_active: return
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		var position := motion.global_position
		_camera_max_displacement = maxf(_camera_max_displacement, position.distance_to(_camera_press_position))
		if not _camera_dragging and _camera_max_displacement >= 6.0:
			_camera_dragging = true
			# Первый заметный сдвиг применяет весь путь с точки нажатия, даже если был jitter.
			pan_camera(position - _camera_press_position)
		elif _camera_dragging:
			pan_camera(position - _camera_last_position)
		_camera_last_position = position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and not event.pressed:
		var should_cancel := not _camera_dragging
		var requested_character_id := UnitId.NONE
		if should_cancel and _character_card_gesture and not execution_pending:
			var release_local: Vector2 = get_global_transform_with_canvas().affine_inverse() * (event as InputEventMouseButton).global_position
			if Rect2(Vector2.ZERO, size).has_point(release_local):
				var released_id := _pick_displayed(release_local).unit_id
				if _captured_character_card_id != UnitId.NONE and released_id == _captured_character_card_id:
					requested_character_id = released_id
					should_cancel = false
		_cancel_camera_gesture()
		# Глобальный отпуск завершает жест и вне доски; карточка требует совпавший опубликованный ID.
		if requested_character_id != UnitId.NONE: character_card_requested.emit(requested_character_id)
		elif should_cancel: cancel_requested.emit()

func _layer(label: String, layer: RenderLayers.Layer) -> Node2D:
	var result := Node2D.new()
	result.name = label
	result.z_index = RenderLayers.z_index_for(layer)
	add_child(result)
	return result

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED: _rescale_layout()
	elif what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT]: _cancel_camera_gesture()

func refresh() -> void:
	if execution_pending: return
	prepare_refresh()
	publish_refresh()

## Части одного refresh; между ними оболочка продолжает блокировать боевой ввод.
## Чтение всегда свежее, сборка визуалов использует только захваченные значения.
func prepare_refresh() -> void:
	if execution_pending: return
	var live_board: BattleBoard = session.board if session != null else null
	if live_board != _shown_board:
		reset_camera()
		clear_presentation_feedback()
		_clear_falls()
		_fallen_ids.clear()
		_shown_board = live_board
	_capture_board_view(live_board)
	inspection_cells.clear()
	var inspected := session.board.get_unit_by_id(inspected_id) if session != null and session.board != null else null
	var inspecting_enemy := inspected != null and inspected.is_alive() and inspected.faction == Faction.Type.ENEMY and session is BattleTacticalSession and (session as BattleTacticalSession).can_player_act()
	if inspecting_enemy:
		# Следующий ход ещё не пополнял врага: показываем полную будущую дальность.
		var finder := GridPathfinder.new()
		finder.configure(session.board.get_bounds(), session.board.make_spatial_data_provider(inspected), 1, &"spatial_move_v1")
		inspection_cells = finder.get_reachable_cells(inspected.cell, inspected.get_stat(StatTypes.StatType.MOVE_RANGE))
		_reachable = {}
	else:
		inspected_id = UnitId.NONE
		_reachable = session.reachable_cells() if session != null else {}
	# Состояние ограничивает добровольный путь, но не выбор персонажа и не толчки.
	if inspected != null and ControlRules.action_reason(inspected, true) != &"": inspection_cells.clear()
	if session != null and session.selected_unit() != null and ControlRules.action_reason(session.selected_unit(), true) != &"": _reachable.clear()
	if retreat_mode and (not session is BattleCoreReactionsSession or (session as BattleCoreReactionsSession).retreat_reason() != &""): _reachable.clear()
	if summoning_mode and session is BattleTacticalSession:
		_reachable = {}
		for cell in (session as BattleTacticalSession).summoning_cells(): _reachable[cell] = 0.0
	if raising_mode and session is BattleEnvironmentSession:
		_reachable = {}
		for cell in (session as BattleEnvironmentSession).raise_hint_cells(): _reachable[cell] = 0.0
	if session is BattleCoreCombinationSession and (session as BattleCoreCombinationSession).is_deploying():
		_reachable = (session as BattleCoreCombinationSession).deployment_cells()
	_movement_routes = BattleMovementRouteMap.new()
	var movement_enabled := session != null and not attack_mode and not summoning_mode and not raising_mode and not elemental_mode and inspected_id == UnitId.NONE
	if session is BattleTacticalSession: movement_enabled = movement_enabled and (session as BattleTacticalSession).can_player_act()
	if session is BattleCoreCombinationSession and (session as BattleCoreCombinationSession).is_deploying(): movement_enabled = false
	if movement_enabled: _movement_routes = BattleMovementRouteMap.capture(session, _reachable, retreat_mode)
	_click_attack_routes = BattleClickAttackRouteMap.capture(session) if movement_enabled and click_attack_preview_enabled and not retreat_mode else BattleClickAttackRouteMap.new()
	_refresh_path()

func publish_refresh() -> void:
	if execution_pending: return
	_rebuild_visuals(true)
	queue_redraw()
	if _overlay != null: _overlay.queue_redraw()

func refresh_forecast() -> void:
	if execution_pending: return
	# Наведение меняет только прогноз: сохраняем узлы доски и уже найденную доступность.
	_refresh_path()
	for visual: BattleDemoIsoVisual in _entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.UNIT and visual.unit != null:
			visual.forecast_entry = _forecast_entry(visual.unit.id)
			visual.queue_redraw()
	queue_redraw()
	if _overlay != null: _overlay.queue_redraw()

func reachable_cells() -> Dictionary:
	return inspection_cells if inspected_id != UnitId.NONE else _reachable

func _world_cell_center(cell: Vector2i) -> Vector2:
	var steps := _view_height_steps(cell)
	return IsoGridUtils.grid_to_screen(cell, grid_config, 0) - Vector2(0, float(steps) * 0.5 * grid_config.height_step)

func _sync_host_anchor_visual() -> void:
	if _host_anchor_visual == null: return
	if _view_host_anchor.is_empty() or String(_view_host_anchor.get("kind", "")) == "living":
		_host_anchor_visual.hide()
		return
	var cell: Vector2i = _view_host_anchor.get("cell", Vector2i(-1, -1))
	var height := int(_view_host_anchor.get("height", 0))
	_host_anchor_visual.position = IsoGridUtils.grid_to_screen(cell, grid_config, 0) - Vector2(0, float(height) * 0.5 * grid_config.height_step)
	_host_anchor_visual.configure(String(_view_host_anchor.get("kind", "")), host_glow)

func cell_at(point: Vector2) -> Vector2i:
	if execution_pending or _view_width <= 0 or _view_height <= 0: return Vector2i(-1, -1)
	return displayed_cell_at(point)

## Только опубликованная геометрия, даже когда runtime принадлежит подготовке прогноза.
func displayed_cell_at(point: Vector2) -> Vector2i:
	if _view_width <= 0 or _view_height <= 0: return Vector2i(-1, -1)
	point = view_to_world(point)
	# Те же поверхности, но в обратном порядке их фактической отрисовки.
	for i in range(_entity_visuals.size() - 1, -1, -1):
		if _entity_visuals[i].contains_point(point): return _entity_visuals[i].grid_anchor
	for i in range(_tile_visuals.size() - 1, -1, -1):
		if _tile_visuals[i].contains_point(point): return _tile_visuals[i].grid_anchor
	return Vector2i(-1, -1)

func _pick_displayed(point: Vector2, include_cell: bool = true) -> DisplayedPick:
	var result := DisplayedPick.new()
	var board_has_cells := _view_width > 0 and _view_height > 0
	var world_point := view_to_world(point)
	_sort_visuals()
	# Один проход повторяет глубину отрисовки; пустая верхняя фигура тоже закрывает нижний юнит.
	for index: int in range(_entity_visuals.size() - 1, -1, -1):
		var visual := _entity_visuals[index]
		if not visual.contains_point(world_point): continue
		if board_has_cells: result.cell = visual.grid_anchor
		result.unit_id = visual.unit.id if visual.unit != null else UnitId.NONE
		return result
	if not include_cell or not board_has_cells: return result
	for index: int in range(_tile_visuals.size() - 1, -1, -1):
		var visual := _tile_visuals[index]
		if visual.contains_point(world_point):
			result.cell = visual.grid_anchor
			return result
	return result

func _gui_input(event: InputEvent) -> void:
	if _camera_input(event):
		# Жест камеры не является наведением: прежняя позиция указателя больше не актуальна.
		_has_remains_pointer = false
		_set_remains_hover_cell(Vector2i(-1, -1))
		accept_event()
		return
	if execution_pending:
		# Осмотр использует только опубликованные значения и экранные фигуры.
		if event is InputEventMouseMotion:
			var pick := _pick_displayed(event.position)
			_track_remains_hover(event.position, pick.cell)
			displayed_unit_hovered.emit(pick.unit_id)
			if forecast_preparation_pending:
				if pick.cell != hover_cell:
					hover_cell = pick.cell
					show_immediate_movement_route(pick.cell)
					cell_hovered.emit(pick.cell)
		elif event is InputEventMouseButton and event.pressed:
			if event.button_index == MOUSE_BUTTON_LEFT:
				var pick := _pick_displayed(event.position, forecast_preparation_pending)
				displayed_unit_hovered.emit(pick.unit_id)
				if forecast_preparation_pending:
					if pick.cell.x >= 0: cell_clicked.emit(pick.cell)
			accept_event()
		return
	if event is InputEventMouseMotion:
		var pick := _pick_displayed(event.position)
		_track_remains_hover(event.position, pick.cell)
		displayed_unit_hovered.emit(pick.unit_id)
		var cell := pick.cell
		if cell != hover_cell:
			hover_cell = cell
			show_immediate_movement_route(cell)
			cell_hovered.emit(cell)
			if _overlay != null: _overlay.queue_redraw()
	elif event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed and button.button_index == MOUSE_BUTTON_LEFT:
			var cell := cell_at(button.position)
			if cell.x >= 0: cell_clicked.emit(cell)
			accept_event()
		elif button.pressed and button.button_index == MOUSE_BUTTON_RIGHT:
			cancel_requested.emit()
			accept_event()

func _clear_hover() -> void:
	_has_remains_pointer = false
	_set_remains_hover_cell(Vector2i(-1, -1))
	displayed_unit_hovered.emit(UnitId.NONE)
	hover_cell = Vector2i(-1, -1)
	show_immediate_movement_route(hover_cell)
	cell_hovered.emit(hover_cell)
	refresh_forecast()
	if _overlay != null: _overlay.queue_redraw()

func displayed_unit_at(point: Vector2) -> int:
	point = view_to_world(point)
	_sort_visuals()
	for index in range(_entity_visuals.size() - 1, -1, -1):
		var visual := _entity_visuals[index]
		if not visual.contains_point(point): continue
		return visual.unit.id if visual.unit != null else UnitId.NONE
	return UnitId.NONE

func set_acting_unit(id: int) -> void:
	acting_id = id
	for visual: BattleDemoIsoVisual in _entity_visuals:
		var next := visual.unit != null and visual.unit.alive and visual.unit.id == id
		if visual.acting != next:
			visual.acting = next
			visual.queue_redraw()

func set_defender_cloth_palette(index: int) -> void:
	defender_cloth_palette = DefenderClothPalette.valid_index(index)
	# Меняем только текущую фигуру: полный rebuild сбросил бы непрерывную idle-анимацию.
	for visual: BattleManagedUnitVisual in _unit_visuals.values():
		if visual is BattleDefenderIdleVisual:
			(visual as BattleDefenderIdleVisual).set_cloth_palette(defender_cloth_palette)

func set_hovered_unit(id: int) -> void:
	hovered_unit_id = id
	for visual: BattleDemoIsoVisual in _entity_visuals:
		var next := visual.unit != null and visual.unit.alive and visual.unit.id == id
		if visual.hovered != next:
			visual.hovered = next
			visual.queue_redraw()

func displayed_names() -> Dictionary:
	var result: Dictionary = {}
	for row: Dictionary in _view_units: result[row.unit.id] = row.unit.debug_name
	return result

func displayed_unit_summary(unit_id: int, rich: bool = false) -> String:
	for row: Dictionary in _view_units:
		var value: BattleUnitView = row.unit
		if value.id != unit_id: continue
		var summary := "%s · HP %.1f/%.1f · броня %.1f" % [value.debug_name, value.hp, value.hp_max, float(row.armor.get("current", 0))]
		if unit_id == displayed_selected_id: summary = "Выбран · " + summary
		if unit_id == acting_id: summary = "Действует · " + summary
		if not value.alive: summary += " · погиб"
		if rich: summary = BattleStatusPresentation.escape_bbcode(summary)
		var states := ""
		if value.alive:
			states = BattleStatusPresentation.summary_bbcode(row.get("statuses", []), 16) if rich else BattleStatusPresentation.summary(row.get("statuses", []))
		return summary + ("\n" + states if not states.is_empty() else "")
	return "Наведите на фигуру для осмотра."

func displayed_cell_conditions(cell: Vector2i) -> Array[Dictionary]:
	# Только опубликованная копия: осмотр не читает опережающий runtime/прогноз.
	if cell.x < 0 or cell.y < 0 or cell.x >= _view_width or cell.y >= _view_height: return []
	var values: Dictionary = _index_environment_view().get(cell, {})
	# Сцена использует первую ловушку для старого пресета, но осмотр перечисляет
	# все допустимые грани/виды на клетке, не теряя вторую опасность.
	var traps: Array[Dictionary] = []
	for trap: Dictionary in _view_hazards.get("traps", []):
		if trap.get("cell", Vector2i(-1, -1)) == cell:
			traps.append({"kind": String(trap.get("kind", "")), "direction": trap.get("direction", Vector2i.ZERO), "armed": int(trap.get("armed_team", -1)) >= 0})
	values["traps"] = traps
	return BattleConditionPresentation.cell_entries(_view_terrain_at(cell), values)

func displayed_cell_summary(cell: Vector2i, rich: bool = false) -> String:
	if cell.x < 0 or cell.y < 0 or cell.x >= _view_width or cell.y >= _view_height: return "Наведите на фигуру или клетку для осмотра."
	var labels: PackedStringArray = []
	for entry: Dictionary in displayed_cell_conditions(cell):
		var label := String(entry.title)
		if rich: label = BattleConditionIcons.bbcode(entry.id, 32) + " " + BattleStatusPresentation.escape_bbcode(label)
		labels.append(label)
	if labels.is_empty(): labels.append("Стена" if _view_terrain_at(cell) == TerrainType.Type.WALL else "Пол")
	# Горизонтальное тело/ловушки читаются при32px; одна строка умещается в42px HUD.
	return "Клетка %d:%d%s%s" % [cell.x + 1, cell.y + 1, " · " if rich else "\n", " · ".join(labels)]

func displayed_unit_details(unit_id: int) -> String:
	for row: Dictionary in _view_units:
		var value: BattleUnitView = row.unit
		if value.id != unit_id: continue
		if not value.alive: return "%s · погиб" % value.debug_name
		var lines: PackedStringArray = ["%s · HP %.1f/%.1f" % [value.debug_name, value.hp, value.hp_max],
			"Броня %.1f/%.1f · запас равновесия %s" % [float(row.armor.get("current", 0)), float(row.armor.get("maximum", 0)), BattleBalanceDisplay.value_text(value.balance, value.balance_max)]]
		if value.balance_max <= 0.0:
			lines.append("Невосприимчив к потере равновесия.")
		else:
			lines.append("Полная шкала означает устойчивость. Воздействие тратит запас.")
			if int(row.get("rules_version", 0)) == 9:
				lines.append("После срыва — половина обычного максимума с округлением вверх.")
				lines.append("В начале своего хода восстанавливается до %s равновесия." % BattleEventText.amount_text(row.get("recovery", 0)))
			else:
				lines.append("После пробоя запас вновь полный.")
				lines.append("В начале своего командного хода восстанавливается до 1 ед. равновесия.")
			if int(row.get("rules_version", 0)) != 9 and value.balance >= value.balance_max:
				lines.append("Запас исчерпан; пробой проверяется при следующем воздействии. При переполненном нарушении запас может оставаться нулевым.\nСнижение порога само по себе не вызывает сдвиг.")
		var resources: Dictionary = row.get("resources", {})
		if not resources.is_empty():
			if int(row.get("rules_version", 0)) == 9:
				lines.append("Основное %d · движение %s" % [int(resources.get("main", 0)), BattleEventText.amount_text(resources.get("move", 0))])
			else:
				lines.append("Действия: основное %d · доп. %d · движение %.1f" % [int(resources.get("main", 0)), int(resources.get("bonus", 0)), float(resources.get("move", 0))])
		lines.append(BattleStatusPresentation.details(row.get("statuses", [])))
		if int(row.get("rules_version", 0)) != 9 and bool(row.get("raised_shield", {}).get("active", false)): lines.append("Поднять щиты: блок 90% прямого урона первой атаки; до следующего своего хода.")
		var reaction_details := BattleReactionPresentation.details(row.get("reaction_view", {}), displayed_names())
		if not reaction_details.is_empty(): lines.append(reaction_details)
		return "\n".join(lines)
	return "Наведите на фигуру для осмотра."

func _refresh_path() -> void:
	if execution_pending: return
	_clear_movement_path_markers()
	_clear_attack_target()
	if session is BattleCoreCombinationSession and (session as BattleCoreCombinationSession).is_deploying():
		_path.clear()
		return
	_path.clear()
	if _apply_click_attack_route(hover_cell): return
	if move_forecast_pending:
		_apply_movement_route(hover_cell)
		return
	if move_forecast != null:
		if move_forecast.status == ActionReceipt.APPLIED:
			_path = move_forecast.traversed_path.duplicate()
		elif move_forecast.status == ActionReceipt.INTERRUPTED:
			_path = move_forecast.traversed_path.duplicate()
			_movement_requested_cell = move_forecast.requested_path.back() if not move_forecast.requested_path.is_empty() else Vector2i(-1, -1)
			var actor_result: Dictionary = move_forecast.units.get(move_forecast.actor_id, {})
			var after: Dictionary = actor_result.get("after", {})
			if after.has("cell"): _movement_stop_cell = after["cell"]
			elif not move_forecast.traversed_path.is_empty(): _movement_stop_cell = move_forecast.traversed_path.back()
			_blocked_path = BattleMovementPathStyle.blocked_cells(move_forecast.requested_path, move_forecast.traversed_path)
		return

## Можно вызывать при переданной worker сессии: карта содержит только значения.
func show_immediate_movement_route(cell: Vector2i) -> void:
	move_forecast = null
	_path.clear()
	_clear_movement_path_markers()
	_clear_attack_target()
	if not _apply_click_attack_route(cell): _apply_movement_route(cell)
	if _overlay != null: _overlay.queue_redraw()

func _apply_movement_route(cell: Vector2i) -> void:
	var route: Dictionary = _movement_routes.routes.get(cell, {})
	if route.is_empty(): return
	_path.assign(route.path)
	_blocked_path.assign(route.blocked)
	_movement_stop_cell = route.stop
	if _movement_stop_cell != Vector2i(-1, -1): _movement_requested_cell = cell

func invalidate_movement_routes() -> void:
	_movement_routes = BattleMovementRouteMap.new()
	_click_attack_routes = BattleClickAttackRouteMap.new()
	_clear_attack_target()
	_path.clear()
	_clear_movement_path_markers()
	if _overlay != null: _overlay.queue_redraw()

func _clear_movement_path_markers() -> void:
	_blocked_path.clear()
	_movement_stop_cell = Vector2i(-1, -1)
	_movement_requested_cell = Vector2i(-1, -1)

func _apply_click_attack_route(cell: Vector2i) -> bool:
	if not click_attack_preview_enabled: return false
	var plan: Dictionary = _click_attack_routes.routes.get(cell, {})
	if plan.is_empty(): return false
	_attack_target_id = int(plan.target_id)
	_attack_target_cell = cell
	_path.assign(plan.path)
	# Последняя связь обозначает цель атаки, а не разрешение войти в занятую клетку.
	if not _path.is_empty(): _path.append(cell)
	_sync_attack_target_marker()
	return true

func _clear_attack_target() -> void:
	_attack_target_id = UnitId.NONE
	_attack_target_cell = Vector2i(-1, -1)
	if is_instance_valid(_attack_target_marker): _attack_target_marker.hide()

func _sync_attack_target_marker() -> void:
	if _attack_target_id == UnitId.NONE:
		if is_instance_valid(_attack_target_marker): _attack_target_marker.hide()
		return
	var target := _presentation_visual(_attack_target_id)
	var floor_visual: BattleDemoIsoVisual
	for visual: BattleDemoIsoVisual in _entity_visuals:
		if visual.grid_anchor == _attack_target_cell and visual.role in [BattleDemoIsoVisual.Role.FLOOR, BattleDemoIsoVisual.Role.PLATFORM]:
			floor_visual = visual
			break
	if target == null or floor_visual == null:
		if is_instance_valid(_attack_target_marker): _attack_target_marker.hide()
		return
	if not is_instance_valid(_attack_target_marker):
		_attack_target_marker = BattleAttackTargetMarker.new()
		floor_visual.add_child(_attack_target_marker)
	elif _attack_target_marker.get_parent() != floor_visual:
		_attack_target_marker.reparent(floor_visual, false)
	_attack_target_marker.position = floor_visual.get_visual_offset() + Vector2(0, 0.5)
	_attack_target_marker.configure(grid_config.tile_size.y / grid_config.tile_size.x, target.vitals_screen_bounds())
	_attack_target_marker.show()

func show_pending_target(cell: Vector2i) -> void:
	if _view_index(cell) < 0: return
	var occupied := _view_units.any(func(row: Dictionary) -> bool: return row.cell == cell and row.unit.alive)
	_pending_marker.begin(cell, _world_cell_center(cell), grid_config.tile_size, occupied)

func clear_pending_target() -> void:
	if _pending_marker != null: _pending_marker.finish()

func _rescale_layout() -> void:
	camera_view.cancel_wheel_zoom()
	if _camera_layout_size != Vector2.ZERO: camera_view.recenter_after_resize(_camera_layout_size * 0.5, size * 0.5)
	_camera_layout_size = size
	_sync_layout_geometry()
	if _pending_marker != null and _pending_marker.visible:
		_pending_marker.place(_world_cell_center(_pending_marker.cell), grid_config.tile_size)
	if is_inside_tree():
		if not execution_pending: _clear_falls()
		_rebuild_visuals()
		_place_result_numbers()
		_place_impacts()
		_place_projectiles()
		_place_reaction_cues()
		_apply_camera()
		queue_redraw()
		if _overlay != null: _overlay.queue_redraw()

func _sync_layout_geometry() -> void:
	var dimensions := Vector2i(maxi(_view_width, 8), maxi(_view_height, 8))
	var changed := dimensions != _layout_dimensions
	var was_overview := is_equal_approx(camera_view.zoom, _overview_zoom) and camera_view.world_to_view(size * 0.5).is_equal_approx(size * 0.5)
	_layout_dimensions = dimensions
	var base_size := Vector2(128.0, 64.0) if shallow_projection else IsoGridConfig.DEFAULT_TILE_SIZE
	var span := float(dimensions.x + dimensions.y) * 0.5
	var extent := Vector2(base_size.x * span, base_size.y * span + (128.0 if dimensions.x > 8 or dimensions.y > 8 else 32.0))
	var factor := 1.0 if camera_controls_enabled else maxf(0.1, minf((size.x - 64.0) / extent.x, (size.y - 108.0) / extent.y))
	grid_config.tile_size = base_size * factor
	grid_config.height_step = 32.0 * factor
	var center_cell := Vector2(dimensions - Vector2i.ONE) * 0.5
	var center := Vector2((center_cell.x - center_cell.y) * grid_config.tile_size.x * 0.5,
		(center_cell.x + center_cell.y) * grid_config.tile_size.y * 0.5)
	grid_config.origin_offset = size * 0.5 - center
	var large := dimensions.x > 8 or dimensions.y > 8
	# Прозрачный HUD освобождает всё окно: размер карты не должен возвращать обрезку.
	clip_contents = false
	if camera_controls_enabled and not large: grid_config.origin_offset.y += grid_config.tile_size.x * 0.5
	_overview_zoom = clampf(minf((size.x - 64.0) / extent.x, (size.y - 32.0) / extent.y), 0.1, 1.0) if large else 1.0
	camera_view.minimum_zoom = minf(BattleBoardCamera.MIN_ZOOM, _overview_zoom) if large else BattleBoardCamera.MIN_ZOOM
	if camera_controls_enabled and (changed or was_overview and large):
		camera_view.reset()
		if large: camera_view.zoom_at(_overview_zoom, size * 0.5)
		_apply_camera()

func _clear_layer(layer: Node2D) -> void:
	if layer == null: return
	for child in layer.get_children():
		layer.remove_child(child)
		child.queue_free()

func _terrain_view_key() -> Array:
	return [_terrain_board_id, _view_width, _view_height, tile_visual_scene, environment_visual_scene,
		grid_config.tile_size, grid_config.height_step, grid_config.origin_offset,
		_view_heights, _view_terrain, _view_fires, _view_corpses, _fresh_corpse_units, _view_collapse, _view_hazards,
		_field_presentation.cells.keys()]

func _rebuild_visuals(allow_terrain_reuse: bool = false) -> void:
	if _entities == null: return
	if Vector2i(maxi(_view_width, 8), maxi(_view_height, 8)) != _layout_dimensions: _sync_layout_geometry()
	_tile_visuals.clear()
	_entity_visuals.clear()
	_clear_layer(_tiles)
	var environment_count := _environment_visuals.size()
	_index_fresh_corpse_units()
	_death_playback.reconcile(self)
	_prepare_terrain_rebuild()
	if _view_width <= 0 or _view_height <= 0: return
	var terrain_key := _terrain_view_key()
	var reuse_terrain := allow_terrain_reuse and terrain_key == _terrain_publication_key and not _terrain_draw_order.is_empty() and environment_count == _environment_visuals.size()
	for visual: BattleDemoIsoVisual in _terrain_draw_order:
		if not is_instance_valid(visual) or visual.is_queued_for_deletion() or visual.get_parent() != _entities or not visual is BattleTerrainVisual:
			reuse_terrain = false
			break
	if reuse_terrain:
		# Публикация нового положения бойца не меняет землю. Снимаем лишь позы;
		# активные collapse/trap-семплы ниже восстанавливаются из отделённого показа.
		for visual: BattleDemoIsoVisual in _terrain_draw_order:
			(visual as BattleTerrainVisual).reset_view_pose()
			var values: Dictionary = _terrain_draw_values[visual]
			var floor_tile := int(values.role) != BattleDemoIsoVisual.Role.WALL
			values.reachable = floor_tile and not attack_mode and not elemental_mode and _reachable.has(values.cell)
			values.enemy_range = floor_tile and inspected_id != UnitId.NONE and inspection_cells.has(values.cell)
			# apply сравнивает также фактические свойства: редактор/поза не должны
			# спрятать изменение за равенством входного DTO.
			(visual as BattleTerrainVisual).apply_view(values, grid_config)
			_attach_visual(visual)
		for cell: Vector2i in _environment_visuals:
			var overlay := _environment_visuals[cell] as BattleEnvironmentVisual
			if overlay is BattleManagedEnvironmentVisual:
				(overlay as BattleManagedEnvironmentVisual).reset_view_pose()
				(overlay as BattleManagedEnvironmentVisual).apply_view(_environment_draw_values[cell])
				overlay.position = (overlay.get_parent() as BattleDemoIsoVisual).get_visual_offset() + Vector2(0, 0.5)
				overlay.scale = Vector2.ONE * grid_config.tile_size.x / 128.0
				overlay.sync_ground_projection(grid_config.tile_size)
	else:
		_rebuild_terrain()
		_terrain_draw_order.assign(_entity_visuals)
		# Ключ — копия значений, не revision: изменения коллекций на месте тоже видны.
		_terrain_publication_key = terrain_key.duplicate(true)
	_rebuild_units()
	_sort_visuals()
	_field_presentation.restore(self)
	_restore_trap_tails()
	for id: int in _slide_poses.keys():
		var pose: Dictionary = _slide_poses[id]
		_presentation_slide(pose.progress, id, pose.from, pose.to)
	_sample_defender_buff(_defender_buff_elapsed)
	if not _cannibal_pose.is_empty():
		var amount := float(_cannibal_pose.get("tween_progress", 0.0))
		_sample_cannibal_jump(amount, _cannibal_pose)
	_place_impacts()
	_restore_attack_facings()
	_sync_host_anchor_visual()
	_sync_attack_target_marker()
	_refresh_remains_hover()

func _rebuild_terrain() -> void:
	_terrain_draw_values.clear()
	_environment_draw_values.clear()
	var environment_by_cell := _index_environment_view()
	# Порядок геометрии зависит только от размеров, а не от боевого revision.
	# Диагональный обход сохраняет прежний tie-break по y без сортировки всех клеток.
	var dimensions := Vector2i(_view_width, _view_height)
	if _ordered_cell_size != dimensions:
		_ordered_cell_size = dimensions
		_ordered_cells.clear()
		for diagonal: int in range(_view_width + _view_height - 1):
			for y: int in range(maxi(0, diagonal - _view_width + 1), mini(_view_height - 1, diagonal) + 1):
				_ordered_cells.append(Vector2i(diagonal - y, y))
	for cell in _ordered_cells:
		var steps := _view_height_steps(cell)
		var terrain := _view_terrain_at(cell)
		var floor_visual := _terrain_visual(cell, steps, false)
		var environment: Dictionary = environment_by_cell.get(cell, {})
		var burning: bool = environment.get("burning", false)
		# Видимые поверхности всех высот сортируются вместе: ближний пол закрывает
		# дальнюю грань уступа. Разделение по высоте на два слоя ломает это перекрытие.
		_attach_visual(floor_visual)
		_apply_terrain_view(floor_visual, cell, steps, false, terrain == TerrainType.Type.VOID,
			not attack_mode and not elemental_mode and _reachable.has(cell),
			inspected_id != UnitId.NONE and inspection_cells.has(cell), burning, terrain == TerrainType.Type.DEEP_ACID)
		# Пустая клетка без прежнего overlay/позы не требует проверки его узлов.
		if not environment.is_empty() or floor_visual.burning or _environment_visuals.has(cell) or _field_presentation.cells.has(cell):
			_add_environment_visual(floor_visual, cell, false, environment)
		if terrain == TerrainType.Type.WALL:
			var wall := _terrain_visual(cell, steps, true)
			_attach_visual(wall)
			_apply_terrain_view(wall, cell, steps, true)

func _rebuild_units() -> void:
	for row: Dictionary in _view_units:
		var unit: BattleUnitView = row["unit"]
		var unit_cell: Vector2i = row["cell"]
		if not _unit_row_visible(row): continue
		var visual: BattleDemoIsoVisual = _unit_visuals.get(unit.id)
		if visual == null:
			visual = _make_visual(unit_cell, _view_height_steps(unit_cell), BattleDemoIsoVisual.Role.UNIT)
			_visual_lifecycle.unit_created += 1
			if visual is BattleManagedUnitVisual: _unit_visuals[unit.id] = visual
		if visual is BattleManagedUnitVisual:
			_attach_visual(visual)
			var managed := visual as BattleManagedUnitVisual
			# Участник действия замораживается до сброса позы, чтобы resize не показал idle поверх анимации.
			managed.ambient_animation_paused = _presentation_animation_unit_ids.has(unit.id) or _fresh_corpse_units.has(unit.id) or _death_playback.records.has(unit.id)
			managed.reset_view_pose()
			managed.apply_view(_unit_view_values(row), grid_config)
			if _consumed_corpse_sources.has(unit.id):
				if unit.alive:
					_consumed_corpse_sources.erase(unit.id)
					managed.show()
				elif _fresh_corpse_units.has(unit.id): managed.show()
				else:
					managed.hide()
			if visual is BattleDefenderIdleVisual:
				var defender := visual as BattleDefenderIdleVisual
				# Класс/сторону синхронизирует apply, замену текстуры — её сигнал.
				if defender.cloth_palette != DefenderClothPalette.valid_index(defender_cloth_palette):
					defender.set_cloth_palette(defender_cloth_palette)
			var offset := (_action_offsets.get(unit.id, Vector2.ZERO) as Vector2) * grid_config.tile_size.x / 128.0
			if visual.action_offset != offset: visual.action_offset = offset
			if _death_playback.records.has(unit.id): _death_playback.restore(self, unit.id)
			elif _fresh_corpse_units.has(unit.id): _apply_fresh_corpse_pose(visual)
			continue
		# Не принявшая lifecycle сцена сохраняет прежний путь полной пересборки.
		visual.unit = unit
		visual.visual_class_id = _view_visual_classes.get(unit.id, &"")
		visual.selected = bool(row["selected"]) and unit.alive
		visual.inspected = bool(row["inspected"]) and unit.alive
		visual.hovered = unit.id == hovered_unit_id and unit.alive
		visual.acting = unit.id == acting_id and unit.alive
		visual.forecast_entry = _forecast_entry(unit.id)
		visual.show_rear = bool(row["show_rear"])
		visual.armor_values = (row["armor"] as Dictionary).duplicate(true)
		visual.shield_view = row.get("shield", {}).duplicate(true)
		visual.raised_shield_view = row.get("raised_shield", {}).duplicate(true)
		visual.summon_pending = bool(row.get("pending", false))
		visual.status_entries.assign(row.get("statuses", []).duplicate(true))
		visual.reaction_view = row.get("reaction_view", {}).duplicate(true)
		visual.action_resources_view = (row.get("resources", {}) as Dictionary).duplicate(true)
		visual.status_text = BattleStatusPresentation.summary(visual.status_entries)
		visual.frozen = BattleStatusPresentation.has(visual.status_entries, "frozen")
		visual.stunned = BattleStatusPresentation.has(visual.status_entries, "stunned")
		visual.entangled = BattleStatusPresentation.has(visual.status_entries, "entangled")
		_attach_visual(visual)
		visual.sync_scene_art()
		visual.action_offset = (_action_offsets.get(unit.id, Vector2.ZERO) as Vector2) * grid_config.tile_size.x / 128.0
		if _consumed_corpse_sources.has(unit.id):
			if unit.alive:
				_consumed_corpse_sources.erase(unit.id)
				visual.show()
			elif _fresh_corpse_units.has(unit.id): visual.show()
			else:
				visual.hide()
		if _death_playback.records.has(unit.id): _death_playback.restore(self, unit.id)
		elif _fresh_corpse_units.has(unit.id): _apply_fresh_corpse_pose(visual)

func _index_fresh_corpse_units() -> void:
	_fresh_corpse_units.clear()
	var dead_cells: Dictionary[int, Vector2i] = {}
	for row: Dictionary in _view_units:
		var unit: BattleUnitView = row["unit"]
		if not unit.alive: dead_cells[unit.id] = row["cell"]
	for record: Dictionary in _view_corpses:
		if String(record.get("remains", "fresh")) != "fresh": continue
		var id := int(record.get("source_unit_id", UnitId.NONE))
		var cell: Vector2i = record.get("cell", Vector2i(-1, -1))
		if dead_cells.has(id) and dead_cells[id] == cell and _view_terrain_at(cell) == TerrainType.Type.FLOOR:
			_fresh_corpse_units[id] = cell

func _apply_fresh_corpse_pose(visual: BattleDemoIsoVisual) -> void:
	# Тот же renderer удерживает authored-кадр и его якорь; alive/occupancy не подменяются.
	visual.set_corpse_pose(true)
	visual.action_offset = Vector2.ZERO
	visual.presentation_facing_x = 0
	var animated := visual as BattleDefenderIdleVisual
	if animated != null and animated.can_play_death():
		animated.sample_death(1.0)
		visual.modulate.a = 1.0
	else:
		# У legacy-арты без клипа остаётся терминальная поза штатного процедурного падения.
		visual.death_progress = 1.0
		visual.modulate.a = 0.75
	visual.sync_scene_art()
	visual.set_process(false)

func _unit_row_visible(row: Dictionary) -> bool:
	var unit: BattleUnitView = row["unit"]
	if _death_playback.records.has(unit.id): return true
	if not unit.alive and _fresh_corpse_units.has(unit.id): return true
	if environment_mode and not unit.alive: return false
	return unit.alive or (not _fallen_ids.has(unit.id) and _view_terrain_at(row["cell"]) not in [TerrainType.Type.VOID, TerrainType.Type.HAZARD, TerrainType.Type.DEEP_ACID])

func _unit_view_values(row: Dictionary) -> Dictionary:
	var unit: BattleUnitView = row["unit"]
	var values := {"cell": row["cell"], "half_steps": _view_height_steps(row["cell"]),
		"unit": {"id": unit.id, "faction": int(unit.faction), "name": unit.debug_name,
			"alive": unit.alive, "hp": unit.hp, "hp_max": unit.hp_max,
			"balance": unit.balance, "balance_max": unit.balance_max},
		"visual_class_id": _view_visual_classes.get(unit.id, &""),
		"is_host": unit.id == host_unit_id, "host_glow": host_glow.duplicate(true),
		"visual_skin_id": unit.visual_skin_id if unit.visual_skin_id != &"" else character_skins.get(_view_visual_classes.get(unit.id, &""), &""),
		"selected": bool(row["selected"]) and unit.alive,
		"inspected": bool(row["inspected"]) and unit.alive,
		"hovered": unit.id == hovered_unit_id and unit.alive,
		"acting": unit.id == acting_id and unit.alive,
		"forecast_entry": _forecast_entry(unit.id), "show_rear": bool(row["show_rear"]),
		"armor_values": row["armor"], "shield_view": row.get("shield", {}),
		"raised_shield_view": row.get("raised_shield", {}),
		"summon_pending": bool(row.get("pending", false)),
		"status_entries": row.get("statuses", []), "reaction_view": row.get("reaction_view", {}),
		"action_resources_view": row.get("resources", {})}
	if _fresh_corpse_units.has(unit.id) or _death_playback.records.has(unit.id):
		var empty_statuses: Array[Dictionary] = []
		values.status_entries = empty_statuses
		values.shield_view = {}
		values.raised_shield_view = {}
		values.reaction_view = {}
		values.forecast_entry = {}
		values.show_rear = false
		values.summon_pending = false
	return values

func _retain_unit_visuals(retained: Dictionary[int, bool]) -> void:
	var board_id := _shown_board.get_instance_id() if _shown_board != null else 0
	# Во время worker runtime закрыт для UI; resize использует прежнюю область владения.
	var session_id := session.get_instance_id() if session != null else _unit_session_id
	var dimensions := Vector2i(_view_width, _view_height)
	if board_id != _unit_board_id or session_id != _unit_session_id or dimensions != _unit_size or unit_visual_scene != _unit_scene:
		for visual: BattleManagedUnitVisual in _unit_visuals.values(): _retire_unit_visual(visual)
		_unit_visuals.clear()
	_unit_board_id = board_id
	_unit_session_id = session_id
	_unit_size = dimensions
	_unit_scene = unit_visual_scene
	var visible_ids: Dictionary[int, bool] = {}
	for row: Dictionary in _view_units:
		if _unit_row_visible(row): visible_ids[(row["unit"] as BattleUnitView).id] = true
	for id: int in _unit_visuals.keys():
		var visual := _unit_visuals[id]
		if not visible_ids.has(id) or not is_instance_valid(visual) or visual.is_queued_for_deletion() or visual.get_parent() != _entities:
			_retire_unit_visual(visual)
			_unit_visuals.erase(id)
		else:
			retained[visual.get_instance_id()] = true

func _retire_unit_visual(visual: BattleDemoIsoVisual) -> void:
	if not is_instance_valid(visual): return
	_visual_lifecycle.unit_retired += 1
	if visual is BattleManagedUnitVisual: (visual as BattleManagedUnitVisual).retire_view()
	if visual.get_parent() != null: visual.get_parent().remove_child(visual)
	visual.queue_free()

func _prepare_terrain_rebuild() -> void:
	var board_id := _shown_board.get_instance_id() if _shown_board != null else 0
	var dimensions := Vector2i(_view_width, _view_height)
	if board_id != _terrain_board_id or dimensions != _terrain_size or tile_visual_scene != _terrain_scene:
		_terrain_visuals.clear()
	_terrain_board_id = board_id
	_terrain_size = dimensions
	_terrain_scene = tile_visual_scene
	var retained: Dictionary[int, bool] = {}
	for key: Vector3i in _terrain_visuals.keys():
		var visual := _terrain_visuals[key]
		var cell := Vector2i(key.x, key.y)
		if not is_instance_valid(visual) or visual.is_queued_for_deletion() or visual.get_parent() != _entities or (key.z == 1 and _view_terrain_at(cell) != TerrainType.Type.WALL):
			_terrain_visuals.erase(key)
		else:
			retained[visual.get_instance_id()] = true
	var preserve_overlays := environment_visual_scene == _environment_scene
	for cell: Vector2i in _environment_visuals.keys():
		var overlay := _environment_visuals[cell] as BattleEnvironmentVisual
		var parent := overlay.get_parent() as BattleDemoIsoVisual if is_instance_valid(overlay) else null
		if not preserve_overlays or not overlay is BattleManagedEnvironmentVisual or parent == null or not retained.has(parent.get_instance_id()) or overlay.is_queued_for_deletion():
			_retire_environment_visual(cell)
	_environment_scene = environment_visual_scene
	_retain_unit_visuals(retained)
	for child: Node in _entities.get_children():
		if retained.has(child.get_instance_id()): continue
		if child is BattleDemoIsoVisual and (child as BattleDemoIsoVisual).role != BattleDemoIsoVisual.Role.UNIT:
			_visual_lifecycle.terrain_retired += 1
			if child is BattleTerrainVisual: (child as BattleTerrainVisual).retire_view()
		elif child is BattleDemoIsoVisual:
			_retire_unit_visual(child as BattleDemoIsoVisual)
			continue
		_entities.remove_child(child)
		child.queue_free()

func visual_lifecycle_counts() -> Dictionary:
	return _visual_lifecycle.duplicate()

func _terrain_visual(cell: Vector2i, steps: int, wall: bool) -> BattleDemoIsoVisual:
	var role := BattleDemoIsoVisual.Role.WALL if wall else (BattleDemoIsoVisual.Role.PLATFORM if steps > 0 else BattleDemoIsoVisual.Role.FLOOR)
	var key := Vector3i(cell.x, cell.y, 1 if wall else 0)
	var visual := _terrain_visuals.get(key) as BattleDemoIsoVisual
	if visual == null:
		visual = _make_visual(cell, steps, role)
		_visual_lifecycle.terrain_created += 1
		# Наследование — явное принятие lifecycle; имя/путь PackedScene не участвуют.
		if visual is BattleTerrainVisual:
			(visual as BattleTerrainVisual).board_manages_camera = true
			_terrain_visuals[key] = visual
	return visual

func _apply_terrain_view(visual: BattleDemoIsoVisual, cell: Vector2i, steps: int, wall: bool,
		void_surface: bool = false, can_reach: bool = false, in_enemy_range: bool = false, burning: bool = false, deep_liquid: bool = false) -> void:
	var role := BattleDemoIsoVisual.Role.WALL if wall else (BattleDemoIsoVisual.Role.PLATFORM if steps > 0 else BattleDemoIsoVisual.Role.FLOOR)
	if visual is BattleTerrainVisual:
		var managed := visual as BattleTerrainVisual
		managed.reset_view_pose()
		var values := {"cell": cell, "role": role, "half_steps": steps,
			"is_void": void_surface, "reachable": can_reach, "enemy_range": in_enemy_range,
			"burning": burning, "deep_acid": deep_liquid}
		_terrain_draw_values[visual] = values
		managed.apply_view(values, grid_config)
	else:
		# Legacy-сцены остаются свежими; контракт допуска нового арта их отклоняет.
		visual.grid_config = grid_config
		visual.role = role
		visual.half_steps = steps
		visual.set_grid_anchor(cell)
		visual.burning = burning
		visual.is_void = void_surface
		visual.deep_acid = deep_liquid
		visual.reachable = can_reach
		visual.enemy_range = in_enemy_range
		visual.sync_scene_art()

func _attach_visual(visual: BattleDemoIsoVisual) -> void:
	if visual.get_parent() == null: _entities.add_child(visual)
	# При равной глубине picking и Y-sort должны видеть прежний порядок клеток,
	# даже если стена появилась позже соседнего сохранённого узла.
	var index := _entity_visuals.size()
	if visual.get_index() != index: _entities.move_child(visual, index)
	_entity_visuals.append(visual)

## Индекс живёт одну публикацию: стоимость зависит от числа эффектов + клеток,
## а прямые изменения отделённого DTO видны без revision/долгоживущего кэша.
func _index_environment_view() -> Dictionary:
	var result: Dictionary = {}
	for fire: Dictionary in _view_fires:
		var values := _environment_index_entry(result, fire.cell)
		values["burning" if String(fire.get("effect", "bleeding")) == "burning" else "spikes"] = true
	for corpse: Dictionary in _view_corpses:
		var values := _environment_index_entry(result, corpse.cell)
		if not values.has("corpses"): values["corpses"] = []
		var drawing := corpse.duplicate(true)
		# Пометка живёт только в overlay DTO и не попадает в core/snapshot/schema.
		if _fresh_corpse_units.has(int(corpse.get("source_unit_id", UnitId.NONE))): drawing["character_body"] = true
		values.corpses.append(drawing)
	for cell: Vector2i in _view_collapse: _environment_index_entry(result, cell)["warning"] = true
	for cell: Vector2i in _view_hazards.get("acid", []): _environment_index_entry(result, cell)["acid"] = true
	for trap: Dictionary in _view_hazards.get("traps", []):
		var values := _environment_index_entry(result, trap.get("cell", Vector2i(-1, -1)))
		# Старый поиск выбирал первую запись; порядок сохраняется и для custom DTO.
		if values.has("trap"): continue
		values["trap"] = {"kind": String(trap.get("kind", "")), "direction": trap.get("direction", Vector2i.ZERO), "armed": int(trap.get("armed_team", -1)) >= 0}
	return result

static func _environment_index_entry(index: Dictionary, cell: Vector2i) -> Dictionary:
	if not index.has(cell): index[cell] = {}
	return index[cell]

func _add_environment_visual(floor_visual: BattleDemoIsoVisual, cell: Vector2i, force: bool = false, values_at_cell: Dictionary = {}) -> void:
	if _view_terrain_at(cell) != TerrainType.Type.FLOOR:
		_retire_environment_visual(cell)
		return
	var corpses: Array[Dictionary] = []
	corpses.assign(values_at_cell.get("corpses", []))
	var spikes: bool = values_at_cell.get("spikes", false)
	var warning: bool = values_at_cell.get("warning", false)
	var acid: bool = values_at_cell.get("acid", false)
	var trap: Dictionary = values_at_cell.get("trap", {})
	# Активная поза просит overlay повторно после rebuild, поэтому держим его до restore.
	var has_presentation_pose := _field_presentation.cells.has(cell)
	if not force and not has_presentation_pose and not spikes and not floor_visual.burning and not warning and corpses.is_empty() and not acid and trap.is_empty():
		_retire_environment_visual(cell)
		return
	var overlay := _environment_visuals.get(cell) as BattleEnvironmentVisual
	if not is_instance_valid(overlay) or overlay.is_queued_for_deletion() or overlay.get_parent() != floor_visual:
		_retire_environment_visual(cell)
		overlay = environment_visual_scene.instantiate() as BattleEnvironmentVisual
		floor_visual.add_child(overlay)
		_environment_visuals[cell] = overlay
		_visual_lifecycle.environment_created += 1
	if overlay is BattleManagedEnvironmentVisual:
		(overlay as BattleManagedEnvironmentVisual).reset_view_pose()
	else:
		if overlay.collapse_progress != -1.0: overlay.collapse_progress = -1.0
		if overlay.hazard_progress != -1.0: overlay.hazard_progress = -1.0
		if overlay.trap_progress != -1.0: overlay.trap_progress = -1.0
	var overlay_position := floor_visual.get_visual_offset() + Vector2(0, 0.5)
	var overlay_scale := Vector2.ONE * grid_config.tile_size.x / 128.0
	if overlay.position != overlay_position: overlay.position = overlay_position
	if overlay.scale != overlay_scale: overlay.scale = overlay_scale
	overlay.sync_ground_projection(grid_config.tile_size)
	var burning_fallback := floor_visual.burning and tile_visual_scene == null
	var floor_trap := String(trap.get("kind", "")) == "floor"
	var direction: Vector2i = trap.get("direction", Vector2i.ZERO)
	var armed := bool(trap.get("armed", false))
	if overlay is BattleManagedEnvironmentVisual:
		var values := {"spikes": spikes, "burning": burning_fallback,
			"warning": warning, "corpses": corpses, "acid": acid, "floor_trap": floor_trap,
			"wall_direction": direction, "armed": armed}
		_environment_draw_values[cell] = values.duplicate(true)
		(overlay as BattleManagedEnvironmentVisual).apply_view(values)
	else:
		overlay.configure(spikes, burning_fallback, warning, corpses, acid, floor_trap, direction, armed)
	if overlay.warning_phase != _warning_phase: overlay.warning_phase = _warning_phase

func _retire_environment_visual(cell: Vector2i) -> void:
	var overlay := _environment_visuals.get(cell) as BattleEnvironmentVisual
	_environment_visuals.erase(cell)
	if not is_instance_valid(overlay): return
	_visual_lifecycle.environment_retired += 1
	if overlay is BattleManagedEnvironmentVisual: (overlay as BattleManagedEnvironmentVisual).retire_view()
	if overlay.get_parent() != null: overlay.get_parent().remove_child(overlay)
	overlay.queue_free()

func _trap_at_cell(cell: Vector2i) -> Dictionary:
	for trap: Dictionary in _view_hazards.get("traps", []):
		if trap.get("cell", Vector2i(-1, -1)) == cell:
			return {"kind": String(trap.get("kind", "")), "direction": trap.get("direction", Vector2i.ZERO), "armed": int(trap.get("armed_team", -1)) >= 0}
	return {}

func _ensure_environment_visual(cell: Vector2i) -> BattleEnvironmentVisual:
	if not _environment_visuals.has(cell):
		for visual: BattleDemoIsoVisual in _entity_visuals:
			if visual.grid_anchor == cell and visual.role in [BattleDemoIsoVisual.Role.FLOOR, BattleDemoIsoVisual.Role.PLATFORM]:
				_add_environment_visual(visual, cell, true, _index_environment_view().get(cell, {}))
				break
	return _environment_visuals.get(cell) as BattleEnvironmentVisual

func _layout_overview_vitals(units: Array[BattleDemoIsoVisual], models: Dictionary[int, Array]) -> void:
	var overview := camera_view.zoom < 1.0
	if not overview and _vitals_layout_key.is_empty(): return
	var canvas := get_viewport().get_final_transform()
	var screen := canvas * get_viewport_rect()
	var obstacles: Array[Rect2] = []
	for control: Control in vitals_hud_controls:
		if not is_instance_valid(control) or not control.is_visible_in_tree(): continue
		var extent := control.size
		if control is Label:
			var label := control as Label
			if label.text.is_empty(): continue
			if not label.clip_text: extent.x = minf(extent.x, label.get_combined_minimum_size().x)
		if extent.x > 0.0 and extent.y > 0.0:
			var transform_to_screen := control.get_viewport_transform() * control.get_global_transform()
			obstacles.append((transform_to_screen * Rect2(Vector2.ZERO, extent)).grow(2.0))
	var key: Array = [screen, _entities.get_viewport_transform() * _entities.get_global_transform(), obstacles]
	var bars: Array[Rect2] = []
	var groups: Array[Rect2] = []
	var visible_units: Array[BattleDemoIsoVisual] = []
	var outside_units: Array[BattleDemoIsoVisual] = []
	for visual: BattleDemoIsoVisual in units:
		var bar := visual.vitals_screen_bounds(true)
		if not overview or not bar.has_area() or not visual.is_visible_in_tree() or not bar.intersects(screen):
			visual.place_vitals(Vector2.ZERO)
			outside_units.append(visual)
			continue
		bars.append(bar)
		groups.append(BattleUnitVitalsPainter.with_forecast(bar, visual.unit, visual.forecast_entry))
		visible_units.append(visual)
		key.append(visual.get_instance_id())
	key.append(bars)
	key.append(groups)
	if key == _vitals_layout_key: return
	_vitals_layout_key = key if overview else []
	# Маска известна до раскладки. Берём реальные границы соседей, включая
	# фигуры у края окна. Смена кадра idle сама по себе не двигает выноски.
	var bodies: Array[Rect2] = []
	for group: Array[BattleDemoIsoVisual] in [visible_units, outside_units]:
		for visual: BattleDemoIsoVisual in group:
			var body := Rect2()
			for rect: Rect2 in models[visual.get_instance_id()]:
				body = body.merge(rect) if body.has_area() else rect
			if not body.has_area():
				body.position = visual.get_viewport_transform() * visual.get_global_transform() * visual.get_visual_offset()
			bodies.append(body)
	var layout := BattleVitalsLayout.arrange(bars, groups, bodies, obstacles, screen)
	for index: int in visible_units.size():
		visible_units[index].place_vitals(layout[index].offset, layout[index].start)
	_sync_attack_target_marker()

func _sync_vitals_model_masks() -> void:
	if not is_visible_in_tree(): return
	# После idle/Tween собираем только рисунки фигур: земля не участвует в маске HUD.
	var rectangles_by_owner: Dictionary[int, Array] = {}
	var selected_ids: Array[int] = []
	var units: Array[BattleDemoIsoVisual] = []
	for visual: BattleDemoIsoVisual in _entity_visuals:
		if not is_instance_valid(visual) or visual.role != BattleDemoIsoVisual.Role.UNIT: continue
		units.append(visual)
		var owner := visual.get_instance_id()
		if visual.selected: selected_ids.append(owner)
		rectangles_by_owner[owner] = visual.vitals_body_screen_rects()
	_layout_overview_vitals(units, rectangles_by_owner)
	# Даже в покое проверяем тела после Tween. Порядок важен при переполнении шейдера.
	if selected_ids == _mask_selection and rectangles_by_owner == _mask_rectangles \
			and rectangles_by_owner.keys() == _mask_rectangles.keys(): return
	_mask_rectangles = rectangles_by_owner
	_mask_selection = selected_ids
	for visual: BattleDemoIsoVisual in units:
		visual.set_vitals_model_rects(BattleVitalsOcclusion.other_unit_body_rects(visual.get_instance_id(), rectangles_by_owner))

func _process(delta: float) -> void:
	# Само колесо уже показало первый шаг. Второй до отрисовки только повторяет
	# тесселяцию линий. После рисования либо следующего тика продолжаем по времени.
	if _wheel_input_frame != Engine.get_frames_drawn():
		_advance_camera_wheel_zoom(delta)
	_wheel_input_frame = -1
	if _terrain_zoom_partial and not camera_view.is_wheel_zoom_active():
		# Отмена правой кнопкой возможна без сдвига камеры.
		_sync_terrain_zoom()
	_death_playback.advance(self, delta)
	advance_trap_tails(delta)
	# Смена canvas/stretch не обязана прислать transform notification дочерним узлам.
	var screen_transform := get_screen_transform()
	if screen_transform != _terrain_screen_transform:
		_terrain_screen_transform = screen_transform
		_refresh_remains_hover()
		if _overlay != null: _overlay.queue_redraw()
		for visual: BattleTerrainVisual in _terrain_visuals.values():
			if is_instance_valid(visual): visual.sync_view_transform()
		for overlay: BattleEnvironmentVisual in _environment_visuals.values():
			if overlay is BattleManagedEnvironmentVisual:
				(overlay as BattleManagedEnvironmentVisual).sync_view_transform()
		for visual: BattleDemoIsoVisual in _entity_visuals:
			if is_instance_valid(visual) and visual.role == BattleDemoIsoVisual.Role.UNIT:
				visual.queue_screen_hud_redraw()
	_warning_phase = fmod(_warning_phase + delta * AnimationTiming.SPEED * TAU / 1.8, TAU)
	for cell: Vector2i in _view_collapse:
		var overlay := _environment_visuals.get(cell) as BattleEnvironmentVisual
		if overlay != null: overlay.warning_phase = _warning_phase

func _advance_camera_wheel_zoom(delta: float) -> void:
	if camera_view.advance_wheel_zoom(delta): _apply_camera()

func _sort_visuals() -> void:
	# Сравнение Vector3 выполняет движок: тот же ключ (y, child index),
	# без тысяч переходов из C++ в GDScript-компаратор на каждую публикацию.
	var keys: Array[Vector3] = []
	var ordered_already := true
	var previous := Vector2(-INF, -INF)
	for index: int in _entity_visuals.size():
		var visual := _entity_visuals[index]
		var key := Vector2(visual.position.y, visual.get_index())
		if key < previous: ordered_already = false
		previous = key
		keys.append(Vector3(key.x, key.y, index))
	# Семплы одной цепи часто не меняют глубину. Проверка использует реальные
	# позиции и child index, поэтому не скрывает движение или правку custom-сцены.
	if ordered_already: return
	keys.sort()
	var ordered: Array[BattleDemoIsoVisual] = []
	for key: Vector3 in keys: ordered.append(_entity_visuals[int(key.z)])
	_entity_visuals = ordered

func _make_visual(cell: Vector2i, steps: int, role: BattleDemoIsoVisual.Role) -> BattleDemoIsoVisual:
	var visual: BattleDemoIsoVisual
	var source := unit_visual_scene if role == BattleDemoIsoVisual.Role.UNIT else tile_visual_scene
	if source != null:
		var candidate := source.instantiate()
		visual = candidate as BattleDemoIsoVisual
		if visual == null: candidate.free()
	if visual == null: visual = BattleDemoIsoVisual.new()
	visual.grid_config = grid_config
	visual.role = role
	visual.half_steps = steps
	visual.set_grid_anchor(cell)
	return visual

func _capture_board_view(board: BattleBoard) -> void:
	action_areas.assign(ActionPresentationState.capture_action_areas(session.state) if session is BattleCoreReactionsSession else [])
	_view_actor_classes.clear()
	_view_visual_classes.clear()
	_view_trog_tiers.clear()
	if session is BattleCoreReactionsSession:
		_view_visual_classes.assign((session as BattleCoreReactionsSession).unit_visual_classes)
		for unit_id: Variant in (session as BattleCoreReactionsSession).actor_loadouts:
			var loadout: Variant = (session as BattleCoreReactionsSession).actor_loadouts[unit_id]
			if loadout is Dictionary:
				_view_actor_classes[int(unit_id)] = StringName(loadout.get("class_id", &""))
				# Отдельный рисунок класса не должен менять его игровой loadout.
				if not _view_visual_classes.has(int(unit_id)):
					_view_visual_classes[int(unit_id)] = StringName(loadout.get("class_id", &""))
	# Рендер и resize читают эту копию, чтобы worker не менял уже показанный кадр.
	_view_width = board.width if board != null else 0
	_view_height = board.height if board != null else 0
	_view_heights = PackedInt32Array()
	_view_terrain = PackedByteArray()
	_view_units.clear()
	_view_fires.clear()
	_view_hazards.clear()
	_view_corpses.clear()
	_view_collapse.clear()
	_view_host_anchor.clear()
	if board == null: return
	_view_heights.resize(_view_width * _view_height)
	_view_terrain.resize(_view_width * _view_height)
	for y in _view_height:
		for x in _view_width:
			var cell := Vector2i(x, y)
			var index := y * _view_width + x
			_view_heights[index] = board.get_height_steps(cell)
			_view_terrain[index] = board.get_terrain(cell)
	var selected_id := session.selected_id if session != null else UnitId.NONE
	if session != null and session.state != null:
		_view_host_anchor = ActionPresentationState.capture_host_anchor(session.state)
		host_unit_id = int(_view_host_anchor.get("unit_id", 0))
	displayed_selected_id = selected_id
	var source_units: Array[UnitState] = session.units if session != null else []
	for unit: UnitState in source_units:
		var value := BattleUnitView.capture(unit)
		if value == null: continue
		if TrogKit.owns(unit):
			_view_trog_tiers[unit.id] = TrogKit.tier(unit)
		var armor: Dictionary = {}
		if unit.armor != null:
			var owner := session.state.get_owner(unit.id)
			if owner != null: armor = ArmorRuntime.totals(ArmorRuntime.capture(owner))
		var status_row := {
			"shield": unit.armor.shield.duplicate(true) if unit.armor != null else {},
			"bleeding": unit.bleeding.to_dict() if unit.bleeding != null else {},
			"elemental": unit.elemental.to_dict() if unit.elemental != null else {},
			"control": unit.control.to_dict() if unit.control != null else {}}
		status_row.merge(ActionPresentationState.capture_v09_view(session.state, unit))
		_view_units.append({
			"unit": value, "cell": unit.cell, "selected": unit.id == selected_id,
			"rules_version": unit.rules_version, "recovery": float(status_row.get("recovery", 0.0)),
			"inspected": unit.id == inspected_id,
			"show_rear": session is BattleControlSession or (session is BattleCoreCombinationSession and not session is BattleCoreReactionsSession),
			"armor": armor.duplicate(true),
			"shield": unit.armor.shield.duplicate(true) if unit.armor != null else {}, "pending": session.state.is_summon_pending(unit.id),
			"raised_shield": unit.armor.raised_shield.duplicate(true) if unit.armor != null else {},
			"reaction_view": ActionPresentationState.capture_reaction_view(session.state, unit),
			"statuses": BattleStatusPresentation.entries(status_row),
			"resources": {"main": unit.action_resources.get_main_left() if unit.action_resources != null else 0,
				"bonus": unit.action_resources.get_bonus_left() if unit.action_resources != null else 0,
				"move": unit.move_points_left, "reaction": MeleeThreat.reaction_points(unit)},
		})
	var environment: CombatEnvironmentState = session.state.environment if session != null and session.state != null else null
	if environment != null:
		_view_fires = environment.fires.duplicate(true)
		_view_hazards = environment.hazards.duplicate(true)
		_view_corpses = environment.corpses.duplicate(true)
		_view_collapse.assign(environment.collapse.get("marked", []))

func _view_index(cell: Vector2i) -> int:
	return cell.y * _view_width + cell.x if cell.x >= 0 and cell.y >= 0 and cell.x < _view_width and cell.y < _view_height else -1

func _view_height_steps(cell: Vector2i) -> int:
	var index := _view_index(cell)
	return int(_view_heights[index]) if index >= 0 else 0

func _view_terrain_at(cell: Vector2i) -> TerrainType.Type:
	var index := _view_index(cell)
	return int(_view_terrain[index]) as TerrainType.Type if index >= 0 else TerrainType.Type.VOID

func _view_unit_cell(unit_id: int) -> Vector2i:
	for row: Dictionary in _view_units:
		var unit: BattleUnitView = row["unit"]
		if unit.id == unit_id: return row["cell"]
	return Vector2i(-1, -1)

func _draw() -> void:
	if _view_width <= 0 or _view_height <= 0: return
	draw_set_transform_matrix(camera_view.get_transform())
	var hh := grid_config.tile_size.y * 0.5
	var hw := grid_config.tile_size.x * 0.5
	for n in 8:
		draw_string(ThemeDB.fallback_font, IsoGridUtils.grid_to_screen(Vector2i(n, 0), grid_config, 0) + Vector2(5, -hh - 7), String.chr(65 + n), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, MUTED)
		draw_string(ThemeDB.fallback_font, IsoGridUtils.grid_to_screen(Vector2i(0, n), grid_config, 0) + Vector2(-hw - 17, 4), str(n + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, MUTED)

func area_details(cell: Vector2i) -> String:
	var lines: PackedStringArray = []
	for area: Dictionary in action_areas:
		if not area.ready or (cell != area.origin and not area.cells.has(cell)): continue
		var mode := "Оппортунист: останавливает при выходе из зоны" if area.mode == CombatPerksState.Mode.OPPORTUNIST else "Контратака: отвечает на прямой ближний удар"
		lines.append("%s · %s · реакция готова" % [area.name, mode])
	return "\n".join(lines)

func _draw_cover_links() -> void:
	for row: Dictionary in _view_units:
		var view: Dictionary = row.get("reaction_view", {})
		if not row.unit.alive or int(view.get("mode", 0)) != CombatPerksState.Mode.COVER or not bool(view.get("ready", false)): continue
		var source := _reaction_anchor(int(row.unit.id))
		var target := _reaction_anchor(int(view.get("cover_target_id", 0)))
		_overlay.draw_line(source, target, Color("83a4ae", 0.24), 1.2, true)
		_overlay.draw_arc(target, 9.0, 0.0, TAU, 16, Color("83a4ae", 0.28), 1.2, true)

func _draw_overlay() -> void:
	_draw_cover_links()
	if _view_width <= 0 or _view_height <= 0: return
	# Пунктир связывает две клетки и потому остаётся в общем UI preview слое.
	for area: Dictionary in action_areas:
		var preview: bool = area.owner_id == area_preview_owner
		if (not area.ready and not preview) or not area.cells.has(hover_cell): continue
		var link_color := Color("829985", 0.24) if area.faction == Faction.Type.PLAYER else Color("9b8181", 0.24)
		_overlay.draw_dashed_line(_world_cell_center(area.origin), _world_cell_center(hover_cell), link_color, 1.0, 5.0)
	var projection_ratio := grid_config.tile_size.y / grid_config.tile_size.x
	var blocked_points := PackedVector2Array()
	for cell: Vector2i in _blocked_path: blocked_points.append(_world_cell_center(cell))
	if blocked_points.size() > 1: BattleMovementPathStyle.draw_blocked_path(_overlay, blocked_points)
	var path_points := PackedVector2Array()
	for cell: Vector2i in _path: path_points.append(_world_cell_center(cell))
	if _path.size() > 1:
		var interrupted := _movement_stop_cell != Vector2i(-1, -1)
		if dotted_movement_path:
			BattleMovementPathStyle.draw_path(_overlay, path_points, projection_ratio, not interrupted and _attack_target_id == UnitId.NONE)
		else:
			_overlay.draw_polyline(path_points, Color("202C31", 0.94), 5.0, true)
			_overlay.draw_polyline(path_points, Color("D3AD6A", 0.96), 3.0, true)
			if not interrupted and _attack_target_id == UnitId.NONE:
				BattleMovementPathStyle.draw_endpoint_ring(_overlay, path_points[path_points.size() - 1], projection_ratio, Color("ffcb70"))
	if _movement_stop_cell != Vector2i(-1, -1):
		var stop_point := _world_cell_center(_movement_stop_cell)
		var requested_point := stop_point if _movement_requested_cell == Vector2i(-1, -1) else _world_cell_center(_movement_requested_cell)
		BattleMovementPathStyle.draw_interrupted_markers(_overlay, stop_point, requested_point, blocked_points, path_points, projection_ratio)
	if forecast != null and forecast.status == &"APPLIED":
		var chain_preview := forecast.events.any(func(value: Dictionary) -> bool: return value.get("kind") == &"chain_link")
		for event_variant in forecast.events:
			var event := event_variant as Dictionary
			var kind := StringName(event.get("kind", &""))
			if kind not in [&"moved", &"push_blocked", &"collision", &"fell"]: continue
			var from_cell := Vector2i(-1, -1)
			if event.has("from_cell"): from_cell = event["from_cell"] as Vector2i
			var to_cell := from_cell
			if event.has("to_cell"): to_cell = event["to_cell"] as Vector2i
			elif event.has("attempted_cell"): to_cell = event["attempted_cell"] as Vector2i
			if _view_index(from_cell) < 0: continue
			var start := _world_cell_center(from_cell)
			var finish := _world_cell_center(to_cell) if _view_index(to_cell) >= 0 else start + IsoGridUtils.grid_to_screen(to_cell, grid_config, 0) - IsoGridUtils.grid_to_screen(from_cell, grid_config, 0)
			# Переданный импульс не означает движения промежуточного тела.
			if chain_preview and kind != &"moved":
				_overlay.draw_dashed_line(start, finish, Color("b1a17f", 0.30), 1.5, 5.0, true)
				if kind in [&"push_blocked", &"fell"]:
					_overlay.draw_line(finish - Vector2(5, 5), finish + Vector2(5, 5), Color("b58a8a", 0.38), 1.5, true)
					_overlay.draw_line(finish - Vector2(5, -5), finish + Vector2(5, -5), Color("b58a8a", 0.38), 1.5, true)
				continue
			_overlay.draw_line(start, finish, Color("b58a8a", 0.34), 2.0, true)
			var direction := (finish - start).normalized()
			_overlay.draw_line(finish, finish - direction.rotated(0.5) * 10.0, Color("b58a8a", 0.34), 2.0, true)
			_overlay.draw_line(finish, finish - direction.rotated(-0.5) * 10.0, Color("b58a8a", 0.34), 2.0, true)
			_overlay.draw_arc(finish, 6.0, 0, TAU, 16, Color("b58a8a", 0.34), 1.3, true)
			if kind in [&"push_blocked", &"collision"]:
				_overlay.draw_line(finish - Vector2(4, 4), finish + Vector2(4, 4), Color(0.82, 0.86, 0.88, 0.38), 1.5, true)
				_overlay.draw_line(finish - Vector2(4, -4), finish + Vector2(4, -4), Color(0.82, 0.86, 0.88, 0.38), 1.5, true)

	_draw_remains_hover_badge()

func _track_remains_hover(view_point: Vector2, cell: Vector2i) -> void:
	# Отдельный hover остаётся доступен во время playback/worker без запуска live-прогноза.
	_has_remains_pointer = true
	_remains_pointer_canvas = get_global_transform_with_canvas() * view_point
	_set_remains_hover_cell(cell)

func _set_remains_hover_cell(cell: Vector2i) -> void:
	if _remains_hover_cell == cell: return
	_remains_hover_cell = cell
	if _overlay != null: _overlay.queue_redraw()

func _refresh_remains_hover() -> void:
	if not _has_remains_pointer: return
	var local_pointer := get_global_transform_with_canvas().affine_inverse() * _remains_pointer_canvas
	_set_remains_hover_cell(_pick_displayed(local_pointer).cell)

func hovered_remains_count() -> int:
	if _view_index(_remains_hover_cell) < 0: return 0
	var count := 0
	# Считаем все записи опубликованного DTO, а не только три видимые кучки.
	for remains: Dictionary in _view_corpses:
		if remains.get("cell", Vector2i(-1, -1)) == _remains_hover_cell: count += 1
	return count

func remains_badge_anchor() -> Vector2:
	return _world_cell_center(_remains_hover_cell) + grid_config.tile_size * 0.25

func _draw_remains_hover_badge() -> void:
	var count := hovered_remains_count()
	if count > 0: _corpse_count_badge.draw(_overlay, remains_badge_anchor(), count)

func _sync_ground_overlays() -> void:
	var marks_by_cell := _ground_mark_map()
	for visual: BattleDemoIsoVisual in _entity_visuals:
		if visual.role == BattleDemoIsoVisual.Role.UNIT: continue
		var cell := visual.grid_anchor
		# У стены контур принадлежит верхней стеновой поверхности, а не полу под ней.
		var is_top := (_view_terrain_at(cell) == TerrainType.Type.WALL) == (visual.role == BattleDemoIsoVisual.Role.WALL)
		var marks: Array[Dictionary] = []
		if is_top: marks.assign(marks_by_cell.get(cell, []))
		var can_reach := is_top and (not attack_mode and not elemental_mode and _reachable.has(cell))
		var enemy_range := is_top and inspected_id != UnitId.NONE and inspection_cells.has(cell)
		if visual.ground_overlay_enabled == is_top and visual.ground_marks == marks \
			and visual.reachable == can_reach and visual.enemy_range == enemy_range: continue
		visual.ground_overlay_enabled = is_top
		visual.ground_marks = marks
		visual.reachable = can_reach
		visual.enemy_range = enemy_range
		visual.queue_ground_overlay_redraw()

func _ground_mark_map() -> Dictionary:
	# Собираем метки по затронутым клеткам один раз: поле не должно заново
	# обходить всех бойцов/области на каждом из сотен тайлов при hover и контакте.
	var result: Dictionary = {}
	for cell: Vector2i in reaction_zone_cells:
		if result.has(cell): continue
		_append_ground_mark(result, cell, {"kind": "reaction_zone"})
	for id: int in cover_target_ids:
		_append_ground_mark(result, _view_unit_cell(id), {"kind": "cover_target"})
	for id: int in sneak_threat_ids:
		_append_ground_mark(result, _view_unit_cell(id), {"kind": "sneak"})
	for area: Dictionary in action_areas:
		var preview: bool = area.owner_id == area_preview_owner
		if not area.ready and not preview: continue
		var color := Color("64cb8c") if area.faction == Faction.Type.PLAYER else Color("e97979")
		var inset := 0.42 if area.faction == Faction.Type.PLAYER else 0.48
		var seen: Dictionary = {}
		for cell: Vector2i in area.cells:
			if seen.has(cell): continue
			seen[cell] = true
			_append_ground_mark(result, cell, {"kind": "action_area", "fill": bool(area.ready), "preview": preview, "inset": inset, "color": color})
		_append_ground_mark(result, area.origin, {"kind": "action_origin", "color": color})
	var hover_color := Color("a99b79") if attack_mode or elemental_mode or inspected_id != UnitId.NONE else (Color("b58a8a") if raising_mode else Color("829fa5"))
	_append_ground_mark(result, hover_cell, {"kind": "hover", "color": hover_color})
	return result

static func _append_ground_mark(result: Dictionary, cell: Vector2i, mark: Dictionary) -> void:
	if not result.has(cell): result[cell] = []
	(result[cell] as Array).append(mark)

func _ground_marks_for(cell: Vector2i) -> Array[Dictionary]:
	var marks: Array[Dictionary] = []
	if reaction_zone_cells.has(cell): marks.append({"kind": "reaction_zone"})
	for id: int in cover_target_ids:
		if _view_unit_cell(id) == cell: marks.append({"kind": "cover_target"})
	for id: int in sneak_threat_ids:
		if _view_unit_cell(id) == cell: marks.append({"kind": "sneak"})
	for area: Dictionary in action_areas:
		var preview: bool = area.owner_id == area_preview_owner
		if not area.ready and not preview: continue
		var color := Color("64cb8c") if area.faction == Faction.Type.PLAYER else Color("e97979")
		var inset := 0.42 if area.faction == Faction.Type.PLAYER else 0.48
		if area.cells.has(cell): marks.append({"kind": "action_area", "fill": bool(area.ready), "preview": preview, "inset": inset, "color": color})
		if area.origin == cell:
			marks.append({"kind": "action_origin", "color": color})
	if cell == hover_cell:
		var hover_color := Color("a99b79") if attack_mode or elemental_mode or inspected_id != UnitId.NONE else (Color("b58a8a") if raising_mode else Color("829fa5"))
		marks.append({"kind": "hover", "color": hover_color})
	return marks

func _forecast_entry(unit_id: int) -> Dictionary:
	if move_forecast != null and move_forecast.status in [ActionReceipt.APPLIED, ActionReceipt.INTERRUPTED]:
		return move_forecast.units.get(unit_id, {})
	if forecast == null or forecast.status != ActionReceipt.APPLIED: return {}
	var units: Dictionary = forecast.units
	var entry: Variant = units.get(unit_id, {})
	return entry as Dictionary if entry is Dictionary else {}

func animate_fall(unit: UnitState, origin: Vector2i, destination: Vector2i) -> void:
	if execution_pending or unit == null or _ghosts == null: return
	# Команда анимации приходит после завершения worker; отделяем значения до создания tween.
	var unit_view := BattleUnitView.capture(unit)
	if unit_view == null or _falling.has(unit_view.id): return
	# При вылете за границу ядро сохраняет последнюю клетку, но фигура уже упала.
	_fallen_ids[unit_view.id] = true
	_rebuild_visuals()
	var center := _world_cell_center(destination)
	var hw := grid_config.tile_size.x * 0.5
	var hh := grid_config.tile_size.y * 0.5
	var mask := Polygon2D.new()
	mask.position = center
	mask.polygon = PackedVector2Array([Vector2(-hw, -160), Vector2(hw, -160), Vector2(hw, 0), Vector2(0, hh), Vector2(-hw, 0)])
	mask.color = Color.TRANSPARENT
	_ghosts.add_child(mask)
	var ghost := BattleDemoIsoVisual.new()
	ghost.grid_config = grid_config
	ghost.role = BattleDemoIsoVisual.Role.UNIT
	ghost.transient_label = unit_view.debug_name
	ghost.transient_tint = CYAN if unit_view.faction == Faction.Type.PLAYER else GOLD
	mask.add_child(ghost)
	ghost.position = _world_cell_center(origin) - center
	_falling[unit_view.id] = mask
	var tween := mask.create_tween()
	tween.set_speed_scale(AnimationTiming.SPEED)
	tween.tween_property(ghost, "position", Vector2.ZERO, 0.18)
	# После входа в провал передняя кромка скрывает нижнюю часть фигуры.
	tween.tween_callback(func() -> void:
		mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		mask.color = Color.WHITE)
	tween.tween_property(ghost, "fall_drop", grid_config.tile_size.y * 1.4, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(ghost, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_finish_fall.bind(unit_view.id, mask))

func is_fall_animating(unit_id: int) -> bool:
	return _falling.has(unit_id)

func _finish_fall(unit_id: int, mask: Polygon2D) -> void:
	_falling.erase(unit_id)
	if is_instance_valid(mask): mask.queue_free()

func _clear_falls() -> void:
	_falling.clear()
	_clear_layer(_ghosts)
