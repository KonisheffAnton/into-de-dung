extends SceneTree

const PlayerTurnFixture = preload("res://tests/fixtures/player_turn_fixture.gd")
const PresentationState = preload("res://scripts/core/actions/action_presentation_state.gd")

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	call_deferred("_run")

func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL PRESENTATION CAPTURE: " + label)

func _snapshot(session: Variant) -> Dictionary:
	var result := ItemSimulationSnapshot.capture(session.state, [])
	return result.snapshot.to_dict() if result.code == ItemSnapshotResult.Code.OK and result.snapshot != null else {}

func _brute_force_action_areas(state: ItemSimulationState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if state == null or (state.abilities != null and state.abilities.stage in ["setup", "terminal"]): return result
	var board := state.get_board()
	for unit: UnitState in board.get_all_units():
		if not unit.is_alive() or state.is_summon_pending(unit.id) or ControlRules.action_reason(unit) != &"": continue
		var stats := StatsBag.from_snapshot_dict(unit.stats.to_snapshot_dict()) if unit.stats != null else null
		if stats == null: continue
		var reach := stats.get_value(StatTypes.StatType.ATTACK_RANGE)
		var cells: Array[Vector2i] = []
		for y: int in board.height:
			for x: int in board.width:
				var cell := Vector2i(x, y)
				if cell != unit.cell and board.is_terrain_walkable(cell) and AttackReachCheck.inspect_spatial_cells(board, unit.cell, unit.faction, cell, reach) == &"": cells.append(cell)
		var mode := unit.combat_perks.mode if unit.combat_perks != null else CombatPerksState.Mode.NONE
		if MeleeThreat.has_passive_opportunist(unit): mode = CombatPerksState.Mode.OPPORTUNIST
		var ready := mode in [CombatPerksState.Mode.OPPORTUNIST, CombatPerksState.Mode.COUNTERATTACK] and MeleeThreat.reaction_ready_state(state, unit, mode)
		result.append({"owner_id": unit.id, "name": unit.debug_name, "faction": int(unit.faction), "origin": unit.cell, "cells": cells, "mode": mode, "ready": ready})
	return result

func _stats_cache_signature(session: BattleCoreReactionsSession) -> Dictionary:
	var result: Dictionary = {}
	for unit: UnitState in session.units:
		var stats: Dictionary = {}
		if unit.stats != null:
			for stat_type: Variant in unit.stats._stats:
				var stat: Stat = unit.stats._stats[stat_type]
				stats[stat_type] = [stat._cache_dirty, stat._cached_value]
		result[unit.id] = stats
	return result

func _area_observation(session: BattleCoreReactionsSession) -> Dictionary:
	var cells: Array[Vector2i] = []
	for unit: UnitState in session.units: cells.append(unit.cell)
	return {"snapshot": _snapshot(session), "cache": _stats_cache_signature(session),
		"board_version": session.board.board_version, "unit_cells": cells,
		"rng": session.context.get_rng().to_dict(), "counters": session.context.simulation_counters()}

func _cache_signatures_equal(left: Dictionary, right: Dictionary) -> bool:
	if left.keys().size() != right.keys().size(): return false
	for unit_id: Variant in left:
		if not right.has(unit_id): return false
		var left_stats: Dictionary = left[unit_id]
		var right_stats: Dictionary = right[unit_id]
		if left_stats.keys().size() != right_stats.keys().size(): return false
		for stat_type: Variant in left_stats:
			if not right_stats.has(stat_type): return false
			var left_entry: Array = left_stats[stat_type]
			var right_entry: Array = right_stats[stat_type]
			if left_entry[0] != right_entry[0]: return false
			var left_value := float(left_entry[1])
			var right_value := float(right_entry[1])
			if is_nan(left_value) != is_nan(right_value): return false
			if not is_nan(left_value) and left_value != right_value: return false
	return true

func _area_observations_equal(left: Dictionary, right: Dictionary) -> bool:
	return left.snapshot == right.snapshot and _cache_signatures_equal(left.cache, right.cache) \
		and left.board_version == right.board_version and left.unit_cells == right.unit_cells \
		and left.rng == right.rng and left.counters == right.counters

func _check_action_area_oracle(session: BattleCoreReactionsSession, label: String) -> void:
	var before := _area_observation(session)
	var expected := _brute_force_action_areas(session.state)
	var actual := PresentationState.capture_action_areas(session.state)
	var after := _area_observation(session)
	check(actual == expected, "%s preserves brute-force action-area DTO" % label)
	check(_area_observations_equal(after, before), "%s leaves live state, stat cache, board, RNG, and counters unchanged" % label)
	var before_capture := PresentationState.capture(session.state)
	var after_capture := PresentationState.capture(session.state)
	check(before_capture.action_areas == after_capture.action_areas and after_capture.action_areas == expected,
		"%s full capture keeps the same action-area DTO" % label)

func _clone_stats_dto(unit: UnitState) -> Dictionary:
	# Эталон воспроизводит прежний путь: сериализация StatsBag, её копия и чтение через get_value().
	var copy: StatsBag = StatsBag.from_snapshot_dict(unit.stats.to_snapshot_dict()) if unit.stats != null else null
	var hp_max: float = copy.get_value(StatTypes.StatType.HP_MAX) if copy != null else 0.0
	var balance_max: float = copy.get_value(StatTypes.StatType.BALANCE_MAX) if copy != null else 0.0
	return {"hp_max": hp_max, "balance_max": ControlRules.balance_maximum(unit, balance_max),
		"attack_range": copy.get_value(StatTypes.StatType.ATTACK_RANGE) if copy != null else 1.0}

func _check_stats_capture_matches_clone(session: BattleCoreReactionsSession, label: String) -> void:
	var before := _stats_cache_signature(session)
	var actual := PresentationState.capture(session.state)
	var after := _stats_cache_signature(session)
	check(after == before, "%s full capture leaves every live Stat cache unchanged" % label)
	for unit: UnitState in session.units:
		var expected := _clone_stats_dto(unit)
		var actual_unit: Dictionary = actual.units[unit.id]
		check(actual_unit.hp_max == expected.hp_max and actual_unit.balance_max == expected.balance_max
			and actual_unit.attack_range == expected.attack_range,
			"%s stat fields match the cloned StatsBag oracle for unit %d" % [label, unit.id])
	var areas_before := _stats_cache_signature(session)
	var actual_areas := PresentationState.capture_action_areas(session.state)
	var expected_areas := _brute_force_action_areas(session.state)
	check(actual_areas == expected_areas, "%s action-area DTO matches cloned-stat oracle" % label)
	check(_stats_cache_signature(session) == areas_before, "%s action-area capture leaves live Stat caches unchanged" % label)

func _stats_snapshot_read_oracle() -> void:
	var session := PlayerTurnFixture.create()
	var actor: UnitState = session.units[0]
	var type := StatTypes.StatType.ATTACK_RANGE
	var stat: Stat = actor.stats._stats[type]
	stat.base_value = 0.0
	actor.stats.add_modifier(type, StatModifier.new(&"order_a", StatModifier.Operation.ADD_FLAT, 1e16))
	actor.stats.add_modifier(type, StatModifier.new(&"order_b", StatModifier.Operation.ADD_FLAT, -1e16))
	actor.stats.add_modifier(type, StatModifier.new(&"order_c", StatModifier.Operation.ADD_FLAT, 1.0))
	actor.stats.add_modifier(type, StatModifier.new(&"percent", StatModifier.Operation.ADD_PERCENT, 0.5))
	actor.stats.add_modifier(type, StatModifier.new(&"multiply", StatModifier.Operation.MULTIPLY, 2.0))
	stat._cache_dirty = true
	var dirty_signature := _stats_cache_signature(session)
	_check_stats_capture_matches_clone(session, "dirty ordered modifiers")
	check(stat._cache_dirty and stat.snapshot_value_unchecked() == 3.0,
		"flat evaluation order survives snapshot cloning before percent and multiply stages")
	check(_stats_cache_signature(session) == dirty_signature, "capture preserves dirty cached value and flag exactly")
	check(is_equal_approx(stat.get_value(), 3.0), "live get_value warms only the runtime cache")
	var clean_signature := _stats_cache_signature(session)
	_check_stats_capture_matches_clone(session, "clean ordered modifiers")
	check(_stats_cache_signature(session) == clean_signature, "clean cache stays warm and unchanged after capture")

	var saved_stats := actor.stats
	actor.stats = null
	_check_stats_capture_matches_clone(session, "missing stats")
	var missing_capture := PresentationState.capture(session.state)
	var missing_dto: Dictionary = missing_capture.units[actor.id]
	check(missing_dto.hp_max == 0.0 and missing_dto.balance_max == 0.0 and missing_dto.attack_range == 1.0,
		"missing StatsBag retains the legacy fallback DTO values")
	actor.stats = saved_stats
	var invalid_modifier: StatModifier = actor.stats._stats[type]._modifiers[0]
	var saved_value: float = invalid_modifier.value
	invalid_modifier.value = NAN
	_check_stats_capture_matches_clone(session, "invalid stats graph")
	var invalid_capture := PresentationState.capture(session.state)
	var invalid_dto: Dictionary = invalid_capture.units[actor.id]
	check(invalid_dto.hp_max == 0.0 and invalid_dto.attack_range == 1.0,
		"invalid StatsBag uses the same fallback stat fields as the old clone path")
	invalid_modifier.value = saved_value
	session.close()

func _action_area_candidate_parity() -> void:
	var session := PlayerTurnFixture.create()
	var actor: UnitState = session.units[0]
	var ally: UnitState = session.units[2]
	var enemy: UnitState = session.units[1]
	var other_ally: UnitState = session.units[3]
	check(actor.is_friendly_to(ally) and not actor.is_friendly_to(enemy), "area fixture has both friendly and enemy blockers")
	check(session.board.move_unit(other_ally, Vector2i(1, 5)), "area fixture clears central ally cell")
	check(session.board.move_unit(actor, Vector2i(3, 3)), "area fixture moves actor to center")
	check(session.board.move_unit(ally, Vector2i(3, 5)), "area fixture places friendly line blocker")
	check(session.board.move_unit(enemy, Vector2i(5, 3)), "area fixture places enemy line blocker")
	session.board.set_terrain(Vector2i(1, 3), TerrainType.Type.WALL)
	session.board.set_terrain(Vector2i(0, 3), TerrainType.Type.FLOOR)
	session.board.set_terrain(Vector2i(3, 1), TerrainType.Type.VOID)
	session.board.set_terrain(Vector2i(3, 0), TerrainType.Type.FLOOR)
	session.board.set_terrain(Vector2i(6, 3), TerrainType.Type.FLOOR)
	session.board.set_height_steps(Vector2i(3, 2), 3)
	session.board.set_height_steps(Vector2i(3, 4), 2)
	actor.control = ControlState.new()
	_check_frame_geometry(session, actor, enemy)
	for reach: float in [1.0, 2.0, 7.0, 4096.0, 1.5, 0.0, -1.0, INF, NAN, 4097.0]:
		actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, reach)
		_check_action_area_oracle(session, "reach %s" % reach)
		if not is_finite(reach) or reach != floorf(reach) or reach < 1.0 or reach > 4096.0:
			var invalid_candidates := PresentationState._action_area_candidates(session.board, actor.cell, reach)
			check(invalid_candidates.is_empty(), "invalid reach %s enumerates no area candidates" % reach)
			var invalid_area_found := false
			for area: Dictionary in PresentationState.capture_action_areas(session.state):
				if int(area.owner_id) == actor.id:
					invalid_area_found = true
					check((area.cells as Array).is_empty(), "invalid reach %s retains owner row with empty cells" % reach)
			if is_finite(reach):
				check(invalid_area_found, "invalid finite reach %s retains an empty action-area owner row" % reach)
			else:
				check(not invalid_area_found, "nonfinite stats graph keeps the legacy invalid-owner omission")
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 7.0)
	actor.control.stunned_turns = 1
	_check_action_area_oracle(session, "stunned actor")
	actor.control.stunned_turns = 0
	check(session.board.move_unit(actor, Vector2i.ZERO), "area fixture moves actor to board edge")
	_check_action_area_oracle(session, "board edge")
	var valid_origin := actor.cell
	actor.cell = Vector2i(-1, 0)
	_check_action_area_oracle(session, "out-of-bounds origin")
	check(PresentationState._action_area_candidates(session.board, actor.cell, 1.0).is_empty(),
		"out-of-bounds origin enumerates no area candidates")
	var out_of_bounds_area_found := false
	for area: Dictionary in PresentationState.capture_action_areas(session.state):
		if int(area.owner_id) == actor.id:
			out_of_bounds_area_found = true
			check((area.cells as Array).is_empty(), "out-of-bounds origin retains owner row with empty cells")
	check(out_of_bounds_area_found, "out-of-bounds origin retains an action-area owner row")
	actor.cell = valid_origin
	session.close()

func _check_frame_geometry(session: BattleCoreReactionsSession, actor: UnitState, enemy: UnitState) -> void:
	var board := session.board
	var index := 3 * board.width + 4
	var version := board.board_version
	var geometry := PresentationState.FrameGeometry.new()
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 7.0)
	var before := _area_observation(session)
	var original := PresentationState.capture(session.state)
	var detached := PresentationState.capture(session.state, geometry)
	check(detached == original and not geometry.areas.is_empty(), "first cached frame matches standalone capture")
	detached.heights[index] += 5
	detached.terrain[index] = TerrainType.Type.VOID
	detached.action_areas[0].cells.clear()
	check(PresentationState.capture(session.state, geometry) == original,
		"published frame does not alias cached cells, terrain or heights")
	var faction := enemy.faction
	enemy.faction = actor.faction
	var friendly := PresentationState.capture(session.state, geometry)
	check(friendly.action_areas == _brute_force_action_areas(session.state)
		and friendly.action_areas != original.action_areas, "changed blocker faction invalidates sight lines")
	enemy.faction = faction
	var occupant_id: int = board._occupancy[enemy.cell]
	board._occupancy.erase(enemy.cell)
	check(PresentationState.capture(session.state, geometry).action_areas == _brute_force_action_areas(session.state),
		"raw occupancy removal without version change")
	board._occupancy[enemy.cell] = occupant_id
	var terrain := board._terrain[index]
	board._terrain[index] = TerrainType.Type.WALL
	check(PresentationState.capture(session.state, geometry) == PresentationState.capture(session.state),
		"raw wall changes both the surface and available cells")
	board._terrain[index] = terrain
	var half := board._height_half_steps[index]
	board._height_half_steps[index] = 1 - half
	check(PresentationState.capture(session.state, geometry) == PresentationState.capture(session.state),
		"half height changes without revision")
	board._height_half_steps[index] = half
	var height := board._heights[index]
	board._heights[index] = 9
	check(PresentationState.capture(session.state, geometry) == PresentationState.capture(session.state),
		"whole height changes without revision")
	board._heights[index] = height
	check(board.board_version == version and PresentationState.capture(session.state, geometry) == original
		and _area_observations_equal(before, _area_observation(session)), "restoring raw board restores exact frame and live graph")
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 1.0)
	check(PresentationState.capture(session.state, geometry) == PresentationState.capture(session.state),
		"reach is part of area geometry")
	actor.control.stunned_turns = 1
	check(PresentationState.capture(session.state, geometry) == PresentationState.capture(session.state),
		"status and availability remain live on a geometry hit")
	actor.control.stunned_turns = 0

func _contains_runtime_ref(value: Variant) -> bool:
	if typeof(value) in [TYPE_OBJECT, TYPE_CALLABLE, TYPE_SIGNAL]:
		return true
	if typeof(value) == TYPE_DICTIONARY:
		for key: Variant in value:
			if _contains_runtime_ref(key) or _contains_runtime_ref(value[key]):
				return true
	elif typeof(value) == TYPE_ARRAY:
		for item: Variant in value:
			if _contains_runtime_ref(item):
				return true
	return false

func _attack_capture_parity() -> void:
	var session := PlayerTurnFixture.create()
	var actor: UnitState = session.units[0]
	var target: UnitState = session.units[3]
	check(session.board.move_unit(actor, Vector2i(2, 2)), "attack fixture places actor")
	check(session.board.move_unit(target, Vector2i(3, 2)), "attack fixture places adjacent target")
	var command := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, &"demo_strike", session.context.get_revision())
	# Forecast использует отдельную очередь с capture_presentation=false и даёт полные значения parity.
	var expected := ForecastSimulation.run(session.context, session._queue, command)
	session._queue.capture_presentation = true
	var receipt := session._queue.submit(command, session.context)
	var frames := receipt.get_presentation_frames()
	check(receipt.status == expected.status and receipt.reason == expected.reason, "attack status matches capture-off forecast")
	check(_snapshot(session) == expected.snapshot_after, "attack snapshot matches capture-off forecast")
	check(receipt.get_events() == expected.events and receipt.get_steps() == expected.steps, "attack events and steps match capture-off forecast")
	check(session.context.get_rng().to_dict() == expected.rng_after and session.context.simulation_counters() == expected.counters_after, "attack RNG and counters match capture-off forecast")
	check(frames.size() == receipt.get_steps().size() and not frames.is_empty(), "attack captures every executed step")
	check(frames.size() > 0 and frames[-1].after == PresentationState.capture(session.state), "attack final frame matches live after state")

func _faulted_prefix() -> void:
	var session := PlayerTurnFixture.create()
	var actor: UnitState = session.units[0]
	var target: UnitState = session.units[3]
	check(session.board.move_unit(actor, Vector2i(2, 2)), "fault fixture places actor")
	check(session.board.move_unit(target, Vector2i(3, 2)), "fault fixture places adjacent target")
	var command := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, &"demo_strike", session.context.get_revision())
	session._queue = ActionQueue.new(256, 1)
	session._queue.capture_presentation = true
	var receipt := session._queue.submit(command, session.context)
	var frames := receipt.get_presentation_frames()
	check(receipt.status == ActionReceipt.FAULTED and receipt.reason == &"event_limit", "event limit faults after the committed command prefix")
	check(frames.size() == receipt.get_steps().size() and not frames.is_empty(), "faulted command step remains represented in prefix frames")
	check(not frames.is_empty() and frames[-1].step == receipt.get_steps()[-1], "faulted frame preserves final executed step")
	check(not frames.is_empty() and frames[-1].after == PresentationState.capture(session.state), "faulted final frame matches retained live prefix")

func _eventless_ability_boundary() -> void:
	var session := BattleCoreReactionsSession.new()
	var ability: BattleAbilityState = session.state.abilities
	var command := AbilityBoundaryCommand.new(&"close", ability.team, ability.serials[ability.team], session.context.get_revision())
	session._queue.capture_presentation = true
	var receipt := session._queue.submit(command, session.context)
	var frames := receipt.get_presentation_frames()
	check(receipt.status == ActionReceipt.APPLIED and frames.size() == 1, "ability boundary directly captures its executed command")
	check(not frames.is_empty() and (frames[0].events as Array).is_empty(), "ability boundary frame has no events")
	check(not frames.is_empty() and frames[0].after.abilities == ability.to_dict(), "eventless frame records the boundary state")

func _run() -> void:
	var session := PlayerTurnFixture.create()
	var actor: UnitState = session.units[0]
	var from_cell := actor.cell
	var to_cell := from_cell + Vector2i(0, 1)
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 4.0)
	var stats_before := actor.stats.to_snapshot_dict()
	var before: Dictionary = PresentationState.capture(session.state)
	check(before.units[actor.id].attack_range == 4.0 and actor.stats.to_snapshot_dict() == stats_before, "range is captured without warming dirty live stats")
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 3.0)
	check(before.units[actor.id].attack_range == 4.0, "captured range does not follow later live changes")
	var command := MoveCommand.new(actor.id, [from_cell, to_cell], session.context.get_revision())
	var predicted := ForecastSimulation.run(session.context, session._queue, command)
	var snapshot_before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict()
	var counters_before := session.context.simulation_counters()
	session._queue.capture_presentation = true
	var receipt := session._queue.submit(command, session.context)
	var frames := receipt.get_presentation_frames()
	check(receipt.status == ActionReceipt.APPLIED and frames.size() == receipt.get_steps().size(), "one frame per executed step")
	check(not frames.is_empty() and frames[0].get("step") == receipt.get_steps()[0], "frame step is a value copy of its receipt step")
	check(not frames.is_empty() and frames[0].get("events") == receipt.get_events(), "frame holds only this call's events")
	check(not _contains_runtime_ref(frames), "frames contain values without runtime references")
	check(not frames.is_empty() and frames[-1].get("after") == PresentationState.capture(session.state), "last frame matches live state")
	check(not frames.is_empty() and frames[0].after.units[actor.id].cell == to_cell, "movement is visible in its executed frame")
	check(before.units[actor.id].cell == from_cell, "initial captured values stay unchanged")
	check(_snapshot(session) == predicted.snapshot_after and receipt.get_events() == predicted.events and receipt.get_steps() == predicted.steps, "capture preserves execution and preview parity")
	check(snapshot_before != _snapshot(session) and rng_before == predicted.rng_after and counters_before != session.context.simulation_counters() and session.context.simulation_counters() == predicted.counters_after, "capture adds no RNG or counter changes beyond normal execution")
	frames[0].after.units[actor.id].cell = Vector2i(99, 99)
	check(receipt.get_presentation_frames()[0].after.units[actor.id].cell == to_cell, "getter returns detached nested values")
	var simulation_copy := session._queue.copy_for_simulation()
	check(simulation_copy != null and not simulation_copy.capture_presentation, "simulation queue defaults capture off")
	var no_capture := PlayerTurnFixture.create()
	no_capture._queue.capture_presentation = false
	check(no_capture._queue.submit(GuardCommand.new(no_capture.units[0].id, no_capture.context.get_revision()), no_capture.context).get_presentation_frames().is_empty(), "capture off keeps no frames")
	var refill := PlayerTurnFixture.create()
	refill._queue.capture_presentation = true
	var refill_receipt := refill._queue.submit(BattleTurnRefill.new(refill.living_ids(Faction.Type.PLAYER), refill.context.get_revision(), Faction.Type.PLAYER), refill.context)
	var refill_frames := refill_receipt.get_presentation_frames()
	check(refill_receipt.status == ActionReceipt.APPLIED and not refill_frames.is_empty(), "eventless refill still publishes executed frames")
	var refill_has_eventless_frame := false
	for frame: Dictionary in refill_frames:
		if (frame["events"] as Array).is_empty():
			refill_has_eventless_frame = true
	check(refill_has_eventless_frame, "refill frame may contain an empty event list")
	_attack_capture_parity()
	_faulted_prefix()
	_eventless_ability_boundary()
	_action_area_candidate_parity()
	_stats_snapshot_read_oracle()
	print("PRESENTATION CAPTURE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
