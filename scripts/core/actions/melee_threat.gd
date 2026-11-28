extends RefCounted
class_name MeleeThreat

static func has_sneak(unit: UnitState) -> bool:
	return unit != null and unit.combat_perks != null and unit.combat_perks.definition.sneak_attack

static func has_tank(unit: UnitState) -> bool:
	return unit != null and unit.combat_perks != null and unit.combat_perks.definition.tank_reactions

static func has_counterattack(unit: UnitState) -> bool:
	return unit != null and unit.combat_perks != null and unit.combat_perks.definition.counterattack

static func has_passive_opportunist(unit: UnitState) -> bool:
	return unit != null and unit.combat_perks != null and unit.combat_perks.definition.passive_opportunist

static func has_reactions(unit: UnitState) -> bool:
	return has_tank(unit) or has_counterattack(unit) or has_passive_opportunist(unit)

## V9 оплачивает каждую реакцию движением; старые снимки сохраняют прежний ресурс.
static func reaction_points(unit: UnitState) -> int:
	if not has_reactions(unit): return 0
	if unit.rules_version == 9:
		if not is_finite(unit.move_points_left) or unit.move_points_left < 2.0 or unit.move_points_left > ArmorRuntime.MAX_EXACT_HP: return 0
		return int(floorf(unit.move_points_left / 2.0))
	if not unit.combat_perks.uses_bonus_actions: return unit.combat_perks.reaction_left
	var resources := unit.action_resources
	if resources == null or resources.get_script() != ActionResources or resources.validate(unit.id) != &"": return 0
	return resources.get_bonus_left()

static func reaches(board: BattleBoard, unit: UnitState, cell: Vector2i) -> bool:
	var reach := ActionHpExecutor._stat_value(unit, StatTypes.StatType.ATTACK_RANGE)
	return AttackReachCheck.inspect_spatial_cells(board, unit.cell, unit.faction, cell, reach) == &""

static func threatens(context: ActionContext, unit: UnitState, target: UnitState) -> bool:
	if unit == null or target == null or not unit.is_alive() or not target.is_alive() or not unit.is_hostile_to(target): return false
	if ControlRules.action_reason(unit) != &"" or context.get_state().is_summon_pending(unit.id): return false
	var rules := context.get_attack_rules()
	if rules == null or not rules.allows(unit.id, target.id): return false
	var board := context.get_state().get_board()
	return board.occupant_at(unit.cell) == unit and board.occupant_at(target.cell) == target and reaches(board, unit, target.cell)

static func participants(context: ActionContext, target: UnitState) -> Array[int]:
	var result: Array[int] = []
	var board := context.get_state().get_board()
	for unit: UnitState in board.get_all_units():
		if not threatens(context, unit, target): continue
		# Скрытая атака требует соседства по стороне, даже если оружие угрозы дальнобойное.
		if AttackReachCheck.inspect_spatial_cells(board, unit.cell, unit.faction, target.cell, 1.0) == &"":
			result.append(unit.id)
	result.sort()
	return result

static func surrounding_allies(context: ActionContext, actor: UnitState, target: UnitState) -> Array[int]:
	if context == null or actor == null or target == null: return []
	if context.get_state() == null or context.get_state().get_board() == null: return []
	# Общий бонус доступен лишь участнику той же ближней группы; самого себя не считаем.
	var all_participants := participants(context, target)
	if not all_participants.has(actor.id): return []
	var result: Array[int] = []
	for unit_id: int in all_participants:
		if unit_id == actor.id: continue
		var unit := context.get_state().get_board().get_unit_by_id(unit_id)
		if unit != null and unit.is_friendly_to(actor): result.append(unit_id)
	result.sort()
	return result

static func reaction_ready(context: ActionContext, unit: UnitState, mode: int) -> bool:
	return reaction_ready_state(context.get_state(), unit, mode)

static func reaction_ready_state(state: ItemSimulationState, unit: UnitState, mode: int) -> bool:
	if unit == null or unit.combat_perks == null: return false
	if unit.rules_version == 9 and ClassV09Effects.blinded(unit.class_effects_v09): return false
	var passive_opportunist: bool = mode == CombatPerksState.Mode.OPPORTUNIST and has_passive_opportunist(unit)
	var owned: bool = has_counterattack(unit) if mode == CombatPerksState.Mode.COUNTERATTACK else has_tank(unit)
	if mode == CombatPerksState.Mode.COVER or mode == CombatPerksState.Mode.COUNTERATTACK: passive_opportunist = false
	if not (owned or passive_opportunist) or not unit.is_alive() or reaction_points(unit) <= 0 or ControlRules.action_reason(unit) != &"" or state.is_summon_pending(unit.id): return false
	# Пассивный перк запускает только уход от угрозы и потому не зависит от оплаченной стойки.
	if passive_opportunist: return true
	return unit.guard_stance and unit.combat_perks.mode == mode

static func cover_eligible(context: ActionContext, tank: UnitState, ally: UnitState) -> bool:
	if tank == null or ally == null or tank == ally or not tank.is_alive() or not ally.is_alive() or not tank.is_friendly_to(ally): return false
	var board := context.get_state().get_board()
	return board.occupant_at(tank.cell) == tank and board.occupant_at(ally.cell) == ally and absi(tank.cell.x - ally.cell.x) + absi(tank.cell.y - ally.cell.y) == 1 and reaches(board, tank, ally.cell)

static func cover_for(context: ActionContext, target: UnitState) -> UnitState:
	var result: UnitState = null
	for unit: UnitState in context.get_state().get_board().get_all_units():
		if reaction_ready(context, unit, CombatPerksState.Mode.COVER) and unit.combat_perks.cover_target_id == target.id and cover_eligible(context, unit, target):
			if result == null or unit.id < result.id: result = unit
	return result

static func departure(context: ActionContext, mover: UnitState, endpoint: Vector2i) -> UnitState:
	return departure_from(context, mover, mover.cell, endpoint)

## Те же условия перехвата для планируемой позиции; occupancy и RNG не меняются.
static func departure_from(context: ActionContext, mover: UnitState, origin: Vector2i, endpoint: Vector2i) -> UnitState:
	var result: UnitState = null
	var board := context.get_state().get_board()
	if mover == null or not mover.is_alive() or board.occupant_at(mover.cell) != mover: return null
	for unit: UnitState in board.get_all_units():
		if not reaction_ready(context, unit, CombatPerksState.Mode.OPPORTUNIST): continue
		if not unit.is_hostile_to(mover) or board.occupant_at(unit.cell) != unit: continue
		var rules := context.get_attack_rules()
		if rules == null or not rules.allows(unit.id, mover.id): continue
		var reach := ActionHpExecutor._stat_value(unit, StatTypes.StatType.ATTACK_RANGE)
		# Перехват V9 следит за выходом из соседства, даже при дальнобойном оружии.
		if unit.rules_version == 9: reach = minf(reach, 1.0)
		if AttackReachCheck.inspect_spatial_cells(board, unit.cell, unit.faction, origin, reach, mover, origin) != &"": continue
		if AttackReachCheck.inspect_spatial_cells(board, unit.cell, unit.faction, endpoint, reach, mover, origin) == &"": continue
		if result == null or unit.id < result.id: result = unit
	return result
