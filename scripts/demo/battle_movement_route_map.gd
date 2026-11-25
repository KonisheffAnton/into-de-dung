extends RefCounted
class_name BattleMovementRouteMap

## Отделённая геометрия одного опубликованного состояния. Hover не читает live session.
## Это ограничения пути угрозой; урон/смерть/предметы уточняет настоящий MoveForecast.
var routes: Dictionary = {}

static func capture(session: BattleDemoSession, reachable: Dictionary, retreat: bool) -> BattleMovementRouteMap:
	var result := BattleMovementRouteMap.new()
	if session == null or session.context == null or session.board == null or reachable.is_empty(): return result
	var actor := session.selected_unit()
	if actor == null: return result
	var provider := session.board.make_spatial_data_provider(actor)
	var finder := GridPathfinder.new()
	finder.configure(session.board.get_bounds(), provider, 1, &"spatial_move_v1")
	var paths := finder.get_reachable_paths(actor.cell, actor.move_points_left)
	var departures: Dictionary = {}
	var check_threats := not retreat and session.context.get_move_rules().get_profile() == &"spatial_move_v1"
	for cell: Vector2i in reachable:
		var path: Array[Vector2i] = []
		path.assign(paths.get(cell, []))
		if path.size() < 2 or path.size() > MoveCommand.MAX_PATH_CELLS: continue
		var stop_index := -1
		var threat_id := UnitId.NONE
		var origin_index := 0
		while check_threats and origin_index < path.size() - 1:
			var end_index := MoveCommand.spatial_segment_end(path, origin_index + 1, provider)
			var origin := path[origin_index]
			var endpoint := path[end_index]
			var key := Vector4i(origin.x, origin.y, endpoint.x, endpoint.y)
			if not departures.has(key):
				var threat := MeleeThreat.departure_from(session.context, actor, origin, endpoint)
				departures[key] = threat.id if threat != null else UnitId.NONE
			threat_id = int(departures[key])
			if threat_id != UnitId.NONE:
				stop_index = origin_index
				break
			origin_index = end_index
		var blocked: Array[Vector2i] = []
		if stop_index >= 0: blocked.assign(path.slice(stop_index))
		result.routes[cell] = {"requested": path, "path": path.slice(0, stop_index + 1) if stop_index >= 0 else path.duplicate(),
			"blocked": blocked,
			"stop": path[stop_index] if stop_index >= 0 else Vector2i(-1, -1), "threat_id": threat_id}
	return result
