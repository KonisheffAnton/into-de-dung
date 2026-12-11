extends RefCounted
class_name ActionPresentationState

# Живёт только внутри одного submit. Ни revision, ни board_version не гарантируют,
# что callback не поменял клетки, высоты или фракцию преграды напрямую.
class FrameGeometry extends RefCounted:
	var size := Vector2i(-1, -1)
	var whole := PackedInt32Array()
	var half := PackedByteArray()
	var terrain := PackedByteArray()
	var heights := PackedInt32Array()
	var blockers: Dictionary[Vector2i, int] = {}
	var areas: Dictionary[int, Dictionary] = {}

	func sync(board: BattleBoard) -> bool:
		if board.get_script() != BattleBoard: return false
		var count := board.width * board.height
		if board._heights.size() != count or board._height_half_steps.size() != count or board._terrain.size() != count:
			return false
		var factions: Dictionary[Vector2i, int] = {}
		for cell: Variant in board._occupancy:
			if typeof(cell) != TYPE_VECTOR2I or typeof(board._occupancy[cell]) != TYPE_INT: return false
			var body := board.get_unit_by_id(board._occupancy[cell])
			if body != null and (body.get_script() != UnitState or body.vitals == null or body.vitals.get_script() != Vitals):
				return false
			var occupant := board.occupant_at(cell)
			if occupant != null: factions[cell] = occupant.faction
		var dimensions := Vector2i(board.width, board.height)
		if dimensions != size or whole != board._heights or half != board._height_half_steps or terrain != board._terrain:
			size = dimensions
			whole = board._heights.duplicate()
			half = board._height_half_steps.duplicate()
			terrain = board._terrain.duplicate()
			heights.resize(board.width * board.height)
			for y: int in board.height:
				for x: int in board.width:
					heights[y * board.width + x] = board.get_height_steps(Vector2i(x, y))
			areas.clear()
		if factions != blockers:
			blockers = factions
			areas.clear()
		return true

static func capture(state: ItemSimulationState, geometry: FrameGeometry = null) -> Dictionary:
	if state == null or state.get_board() == null:
		return {}
	var board := state.get_board()
	var heights := PackedInt32Array()
	var terrain := PackedByteArray()
	if geometry != null and geometry.sync(board):
		heights = geometry.heights.duplicate()
		terrain = geometry.terrain.duplicate()
	else:
		geometry = null
		heights.resize(board.width * board.height)
		terrain.resize(board.width * board.height)
		for y: int in board.height:
			for x: int in board.width:
				var index := y * board.width + x
				heights[index] = board.get_height_steps(Vector2i(x, y))
				terrain[index] = board.get_terrain(Vector2i(x, y))
	var units: Dictionary = {}
	var ranges: Dictionary[UnitState, float] = {}
	for unit: UnitState in board.get_all_units():
		if unit == null:
			continue
		# Та же проверка графа, но без сериализации и создания Stat/модификаторов для каждого кадра.
		var stats_valid := unit.stats != null and unit.stats.snapshot_runtime_valid()
		if stats_valid: ranges[unit] = unit.stats.snapshot_value_unchecked(StatTypes.StatType.ATTACK_RANGE)
		var hp_max := unit.stats.snapshot_value_unchecked(StatTypes.StatType.HP_MAX) if stats_valid else 0.0
		var balance_max := unit.stats.snapshot_value_unchecked(StatTypes.StatType.BALANCE_MAX) if stats_valid else 0.0
		balance_max = ControlRules.balance_maximum(unit, balance_max)
		var armor: Dictionary = {}
		if unit.armor != null:
			armor = ArmorRuntime.totals(ArmorRuntime.capture(state.get_owner(unit.id)))
		var actions := unit.action_resources
		var bleeding: Dictionary = unit.bleeding.to_dict().duplicate(true) if unit.bleeding != null else {}
		var elemental: Dictionary = unit.elemental.to_dict().duplicate(true) if unit.elemental != null else {}
		var control: Dictionary = unit.control.to_dict().duplicate(true) if unit.control != null else {}
		units[unit.id] = {
			"id": unit.id, "name": unit.debug_name, "creature_kind": String(unit.creature_kind), "archetype_id": String(unit.archetype_id), "faction": int(unit.faction),
			"cell": unit.cell, "alive": unit.is_alive(),
			"hp": unit.vitals.get_hp() if unit.vitals != null else 0.0,
			"hp_max": hp_max,
			"attack_range": ranges.get(unit, 1.0),
			"balance": unit.vitals.get_balance() if unit.vitals != null else 0.0,
			"balance_max": balance_max, "armor": armor.duplicate(true),
			"shield": unit.armor.shield.duplicate(true) if unit.armor != null else {}, "pending": state.is_summon_pending(unit.id),
			"raised_shield": unit.armor.raised_shield.duplicate(true) if unit.armor != null else {},
			"bleeding": bleeding, "elemental": elemental, "control": control,
			"main": actions.get_main_left() if actions != null else 0,
			"bonus": actions.get_bonus_left() if actions != null else 0,
			"move": unit.move_points_left, "guard": unit.guard_stance,
			"reaction": MeleeThreat.reaction_points(unit),
			"reaction_view": capture_reaction_view(state, unit),
		}
		if unit.rules_version == 9:
			units[unit.id].merge(_v09_view(state, unit, stats_valid, ranges.get(unit, 0.0)))
	var environment := state.environment
	var abilities: Dictionary = state.abilities.to_dict().duplicate(true) if state.abilities != null else {}
	var result := {
		"width": board.width, "height": board.height,
		"heights": heights, "terrain": terrain, "units": units,
		"fires": environment.fires.duplicate(true) if environment != null else [],
		"corpses": environment.corpses.duplicate(true) if environment != null else [],
		"collapse": environment.collapse.duplicate(true) if environment != null else {},
		"abilities": abilities,
		"action_areas": _capture_action_areas(state, geometry, ranges),
	}
	result["host_anchor"] = capture_host_anchor(state)
	if state.deck != null:
		result["deck"] = state.deck.to_dict(); result["card_effects"] = state.card_effects.to_dict()
	if environment != null and not environment.hazards.is_empty(): result["hazards"] = BattleHazards.canonical(environment.hazards)
	return result

## Дополнение кадра содержит только копии значений; UI не читает будущий live-граф.
static func capture_v09_view(state: ItemSimulationState, unit: UnitState) -> Dictionary:
	if state == null or unit == null or unit.rules_version != 9: return {}
	var stats_valid := unit.stats != null and unit.stats.snapshot_runtime_valid()
	var reach := unit.stats.snapshot_value_unchecked(StatTypes.StatType.ATTACK_RANGE) if stats_valid else 0.0
	return _v09_view(state, unit, stats_valid, reach)

static func _v09_view(state: ItemSimulationState, unit: UnitState, stats_valid: bool, reach: float) -> Dictionary:
	const VALUES := {"attack": StatTypes.StatType.STRENGTH, "impact": StatTypes.StatType.IMPACT_POWER,
		"movement_max": StatTypes.StatType.MOVE_RANGE, "recovery": StatTypes.StatType.RECOVERY}
	var result := {"rules_version": 9, "temporary_move": unit.temporary_move_left,
		"protection_v09": unit.armor.protection_v09.duplicate(true) if unit.armor != null else {},
		"class_effects_v09": unit.class_effects_v09.duplicate(true),
		"cover_v09": unit.combat_perks.cover_v09.duplicate(true) if unit.combat_perks != null else {},
		"equipment_shield": ClassV09EquipmentRuntime.shield(state.get_owner(unit.id)),
		"team_serials": state.abilities.serials.duplicate() if state.abilities != null else [0, 0],
		"team_serial": 0, "fire_imbues": [], "cover_ready": false, "cover_target_name": ""}
	for key: String in VALUES:
		result[key] = unit.stats.snapshot_value_unchecked(VALUES[key]) if stats_valid else 0.0
	result["attack_range"] = reach
	if unit.faction in [Faction.Type.PLAYER, Faction.Type.ENEMY]:
		result.team_serial = result.team_serials[unit.faction]
	if state.card_effects != null:
		for effect: Dictionary in state.card_effects.fire_imbues:
			if effect.unit_id == unit.id: result.fire_imbues.append(effect.duplicate(true))
	if BalanceV09CoverRules.active(unit):
		var target := state.get_board().get_unit_by_id(unit.combat_perks.cover_v09.target_id)
		if target != null:
			result.cover_target_name = target.debug_name
			result.cover_ready = unit.is_alive() and target.is_alive() and unit.is_friendly_to(target) \
				and unit != target and target.rules_version == 9 and not state.is_summon_pending(unit.id) \
				and ControlRules.action_reason(unit) == &"" and not ClassV09Effects.blinded(unit.class_effects_v09) \
				and unit.move_points_left >= 2.0 and result.team_serial < unit.combat_perks.cover_v09.expires_turn \
				and state.get_board().occupant_at(unit.cell) == unit and state.get_board().occupant_at(target.cell) == target \
				and absi(unit.cell.x - target.cell.x) + absi(unit.cell.y - target.cell.y) == 1 \
				and MeleeThreat.reaches(state.get_board(), unit, target.cell)
	return result

## Worker-показ получает только значения: live UnitState не утекает в кадр.
static func capture_host_anchor(state: ItemSimulationState) -> Dictionary:
	if state == null or HostBinding.party_dead(state): return {}
	var anchor := HostBinding.anchor(state)
	if anchor.is_empty(): return {}
	return {"unit_id": int(anchor.get("unit_id", 0)), "cell": anchor.get("cell", Vector2i(-1, -1)),
		"height": int(anchor.get("height", 0)), "kind": String(anchor.get("kind", ""))}

## Только значения для показа: выбранный режим переживает снятие стойки.
## Готовность режима не обещает допустимость конкретного будущего удара.
static func capture_reaction_view(state: ItemSimulationState, unit: UnitState) -> Dictionary:
	var perks := unit.combat_perks
	var mode := perks.mode if perks != null else CombatPerksState.Mode.NONE
	if MeleeThreat.has_passive_opportunist(unit): mode = CombatPerksState.Mode.OPPORTUNIST
	var target_id := perks.cover_target_id if perks != null else UnitId.NONE
	var ready := mode != CombatPerksState.Mode.NONE and MeleeThreat.reaction_ready_state(state, unit, mode)
	var cover_valid := false
	if mode == CombatPerksState.Mode.COVER:
		var board := state.get_board()
		var ally := board.get_unit_by_id(target_id)
		cover_valid = ally != null and ally != unit and unit.is_alive() and ally.is_alive() and unit.is_friendly_to(ally) and board.occupant_at(unit.cell) == unit and board.occupant_at(ally.cell) == ally and absi(unit.cell.x - ally.cell.x) + absi(unit.cell.y - ally.cell.y) == 1 and MeleeThreat.reaches(board, unit, ally.cell)
		ready = ready and cover_valid
	var result := {"guard": unit.guard_stance, "mode": mode, "charge": MeleeThreat.reaction_points(unit),
		"uses_bonus": perks != null and perks.uses_bonus_actions,
		"owned": MeleeThreat.has_reactions(unit), "ready": ready, "cover_target_id": target_id, "cover_valid": cover_valid}
	if MeleeThreat.has_passive_opportunist(unit): result["passive_opportunist"] = true
	if unit.rules_version == 9: result["rules_version"] = 9
	return result

## Область — геометрия действия, не обещание попадания по любой цели внутри неё.
static func capture_action_areas(state: ItemSimulationState) -> Array[Dictionary]:
	return _capture_action_areas(state, null, {})

static func _capture_action_areas(state: ItemSimulationState, geometry: FrameGeometry, ranges: Dictionary[UnitState, float]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if state == null or (state.abilities != null and state.abilities.stage in ["setup", "terminal"]): return result
	var board := state.get_board()
	for unit: UnitState in board.get_all_units():
		if not unit.is_alive() or state.is_summon_pending(unit.id) or ControlRules.action_reason(unit) != &"": continue
		# Внутри одного синхронного снимка у владельца и зоны одна дальность.
		# Отдельные запросы и следующий кадр снова проверяют живые статы.
		if not ranges.has(unit):
			if unit.stats == null or not unit.stats.snapshot_runtime_valid(): continue
			ranges[unit] = unit.stats.snapshot_value_unchecked(StatTypes.StatType.ATTACK_RANGE)
		var reach := ranges[unit]
		var cells: Array[Vector2i] = []
		var previous: Dictionary = geometry.areas.get(unit.id, {}) if geometry != null else {}
		if not previous.is_empty() and previous.origin == unit.cell and previous.faction == unit.faction and previous.reach == reach:
			cells = previous.cells.duplicate()
		else:
			for cell: Vector2i in _action_area_candidates(board, unit.cell, reach):
				if board.is_terrain_walkable(cell) and AttackReachCheck.inspect_spatial_cells(board, unit.cell, unit.faction, cell, reach) == &"": cells.append(cell)
			if geometry != null:
				# Владелец и готовность перечитываются даже при неизменной геометрии.
				geometry.areas[unit.id] = {"origin": unit.cell, "faction": unit.faction, "reach": reach, "cells": cells.duplicate()}
		var mode := unit.combat_perks.mode if unit.combat_perks != null else CombatPerksState.Mode.NONE
		if MeleeThreat.has_passive_opportunist(unit): mode = CombatPerksState.Mode.OPPORTUNIST
		var ready := mode in [CombatPerksState.Mode.OPPORTUNIST, CombatPerksState.Mode.COUNTERATTACK] and MeleeThreat.reaction_ready_state(state, unit, mode)
		result.append({"owner_id": unit.id, "name": unit.debug_name, "faction": int(unit.faction), "origin": unit.cell, "cells": cells, "mode": mode, "ready": ready})
	return result

static func _action_area_candidates(board: BattleBoard, origin: Vector2i, reach: float) -> Array[Vector2i]:
	var candidates: Array[Vector2i] = []
	# Недопустимая дальность или начало вне доски оставляют пустую область, но вызывающий код всё равно создаёт DTO-владельца.
	if board == null or not board.is_in_bounds(origin) or not is_finite(reach) \
		or reach != floorf(reach) or reach < 1.0 or reach > 4096.0:
		return candidates
	var radius := int(reach)
	var min_y := maxi(0, origin.y - radius)
	var max_y := mini(board.height - 1, origin.y + radius)
	for y: int in range(min_y, max_y + 1):
		if y == origin.y:
			var min_x := maxi(0, origin.x - radius)
			var max_x := mini(board.width - 1, origin.x + radius)
			for x: int in range(min_x, max_x + 1):
				var cell := Vector2i(x, y)
				if cell != origin: candidates.append(cell)
		elif absi(y - origin.y) <= radius:
			candidates.append(Vector2i(origin.x, y))
	return candidates
