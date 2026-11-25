extends SceneTree

const PlayerTurnFixture = preload("res://tests/fixtures/player_turn_fixture.gd")

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL MOVEMENT ROUTE MAP: " + label)

func _run() -> void:
	_test_threat_segment_parity()
	_test_zero_progress_and_transit()
	_test_reaction_filters_and_retreat()
	_test_projected_long_range_line_of_sight()
	_test_detached_capture_and_rebuild()
	print("MOVEMENT ROUTE MAP RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _fixture() -> BattleCoreReactionsSession:
	var session := PlayerTurnFixture.create()
	session.state.environment.fires.clear()
	for y: int in session.board.height:
		for x: int in session.board.width:
			var cell := Vector2i(x, y)
			session.board.set_terrain(cell, TerrainType.Type.FLOOR)
			session.board.set_height_steps(cell, 0)
	for index: int in session.units.size():
		# Мёртвые записи сохраняются для снимка, но не должны попадать в occupancy.
		if not session.units[index].is_alive(): continue
		session.board.move_unit(session.units[index], Vector2i(index, 0))
		session.units[index].height = 0
		if session.units[index].control == null: session.units[index].control = ControlState.new()
		session.units[index].control.stunned_turns = 0
		session.units[index].control.entangled_turns = 0
	session.board.move_unit(session.units[0], Vector2i(0, 2))
	session.select_unit(session.units[0].id)
	session.selected_unit().move_points_left = 5.0
	return session

func _arm_threat(session: BattleCoreReactionsSession, unit: UnitState, cell: Vector2i, attack_range: float = 1.0) -> void:
	unit.combat_perks.definition.tank_reactions = true
	unit.combat_perks.mode = CombatPerksState.Mode.OPPORTUNIST
	unit.guard_stance = true
	unit.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, attack_range)
	if unit.control == null: unit.control = ControlState.new()
	unit.control.stunned_turns = 0
	unit.control.entangled_turns = 0
	_set_reaction_charge(unit, 1)
	session.board.set_terrain(cell, TerrainType.Type.FLOOR)
	session.board.move_unit(unit, cell)

func _set_reaction_charge(unit: UnitState, amount: int) -> void:
	if unit.combat_perks.uses_bonus_actions:
		unit.action_resources._set_for_refill(unit.action_resources.get_main_left(), amount)
	else:
		unit.combat_perks.reaction_left = amount

func _snapshot(session: BattleCoreReactionsSession, label: String) -> Dictionary:
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	_check(captured.code == ItemSnapshotResult.Code.OK, label + " snapshot admission: " + captured.reason)
	return captured.snapshot.to_dict() if captured.snapshot != null else {}

func _route_map(session: BattleCoreReactionsSession, retreat: bool = false) -> BattleMovementRouteMap:
	return BattleMovementRouteMap.capture(session, session.reachable_cells(), retreat)

func _test_threat_segment_parity() -> void:
	var session := _fixture()
	var threat := session.units[1]
	_arm_threat(session, threat, Vector2i(3, 3))
	session.board.set_terrain(Vector2i(3, 3), TerrainType.Type.FLOOR)
	var live_before := _snapshot(session, "threat route precheck")
	var destination := Vector2i(5, 2)
	var routes := _route_map(session)
	_check(routes.routes.has(destination), "reachable requested route is cached")
	var route: Dictionary = routes.routes[destination]
	var forecast := session.preview_move(destination)
	var requested: Array[Vector2i] = route["requested"]
	var allowed: Array[Vector2i] = route["path"]
	var blocked: Array[Vector2i] = route["blocked"]
	_check(forecast.status == ActionReceipt.INTERRUPTED, "real preview reacts after exiting threat range")
	_check(requested == forecast.requested_path and allowed == forecast.traversed_path, "route map matches movement preview request and executed prefix")
	_check(route["stop"] == Vector2i(3, 2) and blocked == requested.slice(3), "route stops at the last threatened cell after several safe steps")
	_check(int(route["threat_id"]) == threat.id, "route identifies the reacting threat")
	_check(_snapshot(session, "threat route postcheck") == live_before, "capture and synchronous preview preserve live snapshot")
	session.close()

func _test_zero_progress_and_transit() -> void:
	var session := _fixture()
	var actor := session.selected_unit()
	var threat := session.units[1]
	_arm_threat(session, threat, Vector2i(3, 3))
	session.board.set_terrain(Vector2i(3, 3), TerrainType.Type.FLOOR)
	session.board.move_unit(actor, Vector2i(3, 2))
	var destination := Vector2i(5, 2)
	var route: Dictionary = _route_map(session).routes[destination]
	var forecast := session.preview_move(destination)
	var requested: Array[Vector2i] = route["requested"]
	var allowed: Array[Vector2i] = route["path"]
	_check(route["stop"] == actor.cell and allowed == [actor.cell] and forecast.traversed_path == [actor.cell], "threat can stop movement before the first edge")
	_check(route["blocked"] == requested and forecast.status == ActionReceipt.INTERRUPTED, "zero-progress route records all requested cells as blocked")
	session.close()

	session = _fixture()
	actor = session.selected_unit()
	var ally := session.units[2]
	session.board.move_unit(ally, Vector2i(1, 2))
	threat = session.units[1]
	_arm_threat(session, threat, Vector2i(3, 3))
	session.board.set_terrain(Vector2i(3, 3), TerrainType.Type.FLOOR)
	route = _route_map(session).routes[destination]
	forecast = session.preview_move(destination)
	requested = route["requested"]
	allowed = route["path"]
	var transit_index := requested.find(ally.cell)
	_check(transit_index > 0 and allowed.has(ally.cell), "route includes the allied transit cell")
	_check(route["stop"] == Vector2i(3, 2) and route["stop"] != ally.cell, "opportunity stop is a free endpoint after allied transit")
	_check(allowed == forecast.traversed_path and forecast.status == ActionReceipt.INTERRUPTED, "allied transit prefix matches actual preview")
	session.close()

func _test_reaction_filters_and_retreat() -> void:
	var session := _fixture()
	var threat := session.units[1]
	_arm_threat(session, threat, Vector2i(3, 3))
	session.board.set_terrain(Vector2i(3, 3), TerrainType.Type.FLOOR)
	var destination := Vector2i(5, 2)
	_set_reaction_charge(threat, 0)
	var no_charge: Dictionary = _route_map(session).routes[destination]
	var no_charge_forecast := session.preview_move(destination)
	_check(no_charge["stop"] == Vector2i(-1, -1) and int(no_charge["threat_id"]) == UnitId.NONE, "empty reaction charge does not restrict route")
	_check(no_charge["path"] == no_charge_forecast.traversed_path and no_charge_forecast.status == ActionReceipt.APPLIED, "empty charge route matches full movement preview")
	_set_reaction_charge(threat, 1)
	threat.control.stunned_turns = 1
	var stunned: Dictionary = _route_map(session).routes[destination]
	_check(stunned["stop"] == Vector2i(-1, -1), "stunned reactor does not restrict route")
	threat.control.stunned_turns = 0
	var second := session.units[3]
	_arm_threat(session, second, Vector2i(3, 1))
	session.board.set_terrain(Vector2i(3, 1), TerrainType.Type.FLOOR)
	var multiple: Dictionary = _route_map(session).routes[destination]
	_check(int(multiple["threat_id"]) == mini(threat.id, second.id), "multiple reactors select the lowest unit ID")
	var retreat_map := _route_map(session, true)
	var retreat: Dictionary = retreat_map.routes[destination]
	var retreat_forecast := session.preview_retreat(destination)
	var retreat_blocked: Array = retreat["blocked"]
	_check(int(retreat["threat_id"]) == UnitId.NONE and retreat_blocked.is_empty(), "safe retreat ignores opportunity restrictions")
	_check(retreat["path"] == retreat_forecast.traversed_path and retreat_forecast.status == ActionReceipt.APPLIED, "retreat route matches safe retreat preview")
	session.close()

func _test_projected_long_range_line_of_sight() -> void:
	var session := _fixture()
	var actor := session.selected_unit()
	session.board.move_unit(actor, Vector2i(2, 2))
	var threat := session.units[1]
	_arm_threat(session, threat, Vector2i(0, 2), 4.0)
	session.board.set_terrain(Vector2i(0, 2), TerrainType.Type.FLOOR)
	var destination := Vector2i(6, 2)
	var route: Dictionary = _route_map(session).routes[destination]
	var forecast := session.preview_move(destination)
	var route_path: Array[Vector2i] = route["path"]
	var blocked_path: Array[Vector2i] = route["blocked"]
	var requested_path: Array[Vector2i] = route["requested"]
	_check(route["stop"] == actor.cell and route_path == [actor.cell], "long-range LOS stop occurs before the first edge")
	_check(blocked_path == requested_path and forecast.traversed_path == [actor.cell] and forecast.status == ActionReceipt.INTERRUPTED, "virtual origin blocking matches the movement preview")
	var hypothetical := MeleeThreat.departure_from(session.context, actor, Vector2i(3, 2), Vector2i(4, 2))
	_check(hypothetical == threat, "projected origin removes the live old cell and blocks the outgoing endpoint")
	session.close()

func _test_detached_capture_and_rebuild() -> void:
	var session := _fixture()
	var threat := session.units[1]
	_arm_threat(session, threat, Vector2i(3, 3))
	session.board.set_terrain(Vector2i(3, 3), TerrainType.Type.FLOOR)
	var destination := Vector2i(5, 2)
	var before := _snapshot(session, "before capture")
	var rng := session.context.get_rng().to_dict()
	var counters := session.context.simulation_counters()
	var board_version: int = session.board.board_version
	var unit_counter: int = UnitId.get_counter()
	var revision: int = session.context.get_revision()
	var captured := _route_map(session)
	var frozen_route: Dictionary = (captured.routes[destination] as Dictionary).duplicate(true)
	_check(_snapshot(session, "after capture") == before, "capture preserves complete live snapshot")
	_check(session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and UnitId.get_counter() == unit_counter, "capture preserves RNG, simulation counters, and unit IDs")
	_check(session.board.board_version == board_version, "capture does not mutate board version")
	_set_reaction_charge(threat, 0)
	_check(session.context.get_revision() == revision, "direct reaction change leaves context revision unchanged")
	_check(captured.routes[destination] == frozen_route, "captured route remains detached after live state changes")
	var rebuilt := _route_map(session)
	_check(int(rebuilt.routes[destination]["threat_id"]) == UnitId.NONE and rebuilt.routes[destination]["blocked"].is_empty(), "fresh capture observes same-revision reaction change")
	session.close()
