extends RefCounted
class_name BattleClickAttackRouteMap

## Намерение обычной атаки: геометрия и блокировка угрозой, без прогноза урона.
## Как BattleMovementRouteMap, хранит только значения для мгновенного hover.
var routes: Dictionary = {}
var capture_usec: int = 0

static func capture(session: BattleDemoSession) -> BattleClickAttackRouteMap:
	var result := BattleClickAttackRouteMap.new()
	if not session is BattleTacticalSession: return result
	var tactical := session as BattleTacticalSession
	if not tactical.can_player_act(): return result
	var actor := session.selected_unit()
	if actor == null or actor.action_resources == null or actor.action_resources.get_main_left() < 1: return result
	if ControlRules.action_reason(actor) != &"": return result
	var started := Time.get_ticks_usec()
	if not AbilityCatalog.attack_references_valid(session.context) or not MageDeckRules.references_valid(session.context): return result
	if session.state.artifacts != null and not BattleArtifactRules.references_valid(session.context): return result
	var rules := session.context.get_attack_rules()
	if rules == null or rules.validate() != &"": return result
	var move_rules := session.context.get_move_rules()
	var movement_admitted := move_rules != null and move_rules.validate() == &"" and move_rules.get_profile() == &"spatial_move_v1" and move_rules.allows(actor.id)
	var definitions: Dictionary = {}
	var provider := session.board.make_spatial_data_provider(actor)
	var original_walkable := provider.is_walkable
	provider.is_walkable = func(cell: Vector2i) -> bool: return not session.board.is_lethal(cell) and bool(original_walkable.call(cell))
	var finder := GridPathfinder.new()
	finder.configure(session.board.get_bounds(), provider, 1, &"spatial_move_v1")
	var reachable := finder.get_reachable_cells(actor.cell, actor.move_points_left)
	var departures: Dictionary = {}
	for target: UnitState in session.units:
		if not target.is_alive() or not actor.is_hostile_to(target): continue
		if not rules.allows(actor.id, target.id): continue
		var attack := (session as BattleBleedingSession)._command_for(target.id) if session is BattleBleedingSession else AttackCommand.new(actor.id, target.id, actor.cell, target.cell, &"demo_strike", session.context.get_revision())
		if attack == null: continue
		var attack_id := attack.get_attack_definition_id()
		if not definitions.has(attack_id): definitions[attack_id] = rules.get_definition(attack_id)
		var definition: AttackDefinition = definitions[attack_id]
		if definition == null or definition.reaction_strike or WarriorKit.admission(session.context, actor, attack_id) != &"": continue
		var reach := 1.0 if WarriorKit.is_skill(attack.get_attack_definition_id()) else actor.get_stat(StatTypes.StatType.ATTACK_RANGE)
		var direct := AttackReachCheck.inspect_spatial_cells(session.board, actor.cell, actor.faction, target.cell, reach) == &""
		var candidates: Array[Vector2i] = []
		if not direct:
			if not movement_admitted: continue
			if ControlRules.action_reason(actor, true) != &"": continue
			candidates = BattleClickAttack.candidate_cells_for(tactical, attack, reachable)
			if candidates.is_empty(): continue
		# Полная validate здесь строит урон/реакции; подсказке намерения нужны
		# доступность действия и геометрия, как кнопке обычной атаки.
		if direct:
			result.routes[target.cell] = {"target_id": target.id, "path": []}
			continue
		for cell: Vector2i in candidates:
			var path := finder.find_path(actor.cell, cell)
			if path.size() < 2 or path.size() > MoveCommand.MAX_PATH_CELLS or _blocked_by_threat(session, actor, path, provider, departures): continue
			result.routes[target.cell] = {"target_id": target.id, "path": path.duplicate()}
			break
	result.capture_usec = Time.get_ticks_usec() - started
	return result

static func _blocked_by_threat(session: BattleDemoSession, actor: UnitState, path: Array[Vector2i], provider: GridDataProvider, departures: Dictionary = {}) -> bool:
	if session.context.get_move_rules().get_profile() != &"spatial_move_v1": return false
	var origin_index := 0
	while origin_index < path.size() - 1:
		var end_index := MoveCommand.spatial_segment_end(path, origin_index + 1, provider)
		var origin := path[origin_index]
		var endpoint := path[end_index]
		var key := Vector4i(origin.x, origin.y, endpoint.x, endpoint.y)
		if not departures.has(key): departures[key] = MeleeThreat.departure_from(session.context, actor, origin, endpoint) != null
		if departures[key]: return true
		origin_index = end_index
	return false
