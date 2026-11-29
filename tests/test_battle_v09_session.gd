extends "res://tests/test_battle_v09_actions.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BATTLE V09 SESSION: " + label)


func _open(fixture: Dictionary) -> bool:
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	session.phase = BattleTacticalSession.Phase.PLAYER_TURN
	return session.select_unit(actor.id) and session.selected_unit() == actor


func _snapshot(session: BattleCoreReactionsSession) -> Dictionary:
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	check(captured.code == ItemSnapshotResult.Code.OK, "session graph captures full V9 snapshot: " + captured.reason)
	return captured.snapshot.to_dict() if captured.snapshot != null else {}


func _place_pair(session: BattleCoreReactionsSession, actor: UnitState, target: UnitState) -> bool:
	var board: BattleBoard = session.board
	for y: int in range(2, board.height - 2):
		for x: int in range(2, board.width - 3):
			var actor_cell := Vector2i(x, y)
			var target_cell := actor_cell + Vector2i.RIGHT
			if board.get_terrain(actor_cell) != TerrainType.Type.FLOOR or board.get_terrain(target_cell) != TerrainType.Type.FLOOR: continue
			if board.get_height_steps(actor_cell) != 0 or board.get_height_steps(target_cell) != 0: continue
			if board.occupant_at(actor_cell) != null or board.occupant_at(target_cell) != null: continue
			var clear: bool = true
			for other: UnitState in session.units:
				if other == actor or other == target: continue
				if absi(other.cell.x - target_cell.x) + absi(other.cell.y - target_cell.y) <= 2:
					clear = false
					break
			if not clear: continue
			return board.move_unit(actor, actor_cell) and board.move_unit(target, target_cell)
	return false


func _enemy(session: BattleCoreReactionsSession) -> UnitState:
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.ENEMY and unit.is_alive(): return unit
	return null


func _descriptors_and_reasons() -> void:
	var classes: Array[StringName] = [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]
	var choices: int = 0
	for class_id: StringName in classes:
		for selected: StringName in ClassV09Catalog.random_pool(class_id):
			choices += 1
			var fixture: Dictionary = _fixture(class_id, selected, 88100 + choices)
			check(not fixture.is_empty(), "session fixture builds " + String(selected))
			if fixture.is_empty(): continue
			var session: BattleCoreReactionsSession = fixture.session
			var actor: UnitState = fixture.actor
			check(_open(fixture), "session selects active V9 actor " + String(selected))
			var expected: Array[StringName] = [ClassV09Catalog.fixed(class_id), selected]
			var available: Array[Dictionary] = BattleActionDescriptors.build(session, session, false, false,
				func(reason: StringName) -> String: return String(reason))
			var visible: Array[Dictionary] = session.visible_action_descriptors(available)
			var ids: Array[StringName] = []
			for descriptor: Dictionary in visible: ids.append(StringName(descriptor.get("action_id", "")))
			check(ids == expected and available.size() == 2,
				"session exposes exactly fixed and saved random actions, without legacy slots: " + String(selected))
			check(not ids.has(&"entangling_strike") and not ids.has(&"stunning_strike") and not ids.has(&"restore_armor"),
				"V9 session visible actions exclude old class abilities: " + String(selected))
			check(session.selected_unit() == actor and session.class_action_reason(&"unit.unknown") == &"class/not_owned",
				"session refuses an unowned class action: " + String(selected))
			session.close()
	check(choices == 15, "all fifteen saved random choices reached the session descriptor bridge")


func _movement_reasons() -> void:
	var kick_fixture: Dictionary = _fixture(&"fighter", &"attack:warrior_kick", 88221)
	check(not kick_fixture.is_empty(), "Kick session fixture exists")
	if not kick_fixture.is_empty():
		var kick_session: BattleCoreReactionsSession = kick_fixture.session
		var fighter: UnitState = kick_fixture.actor
		check(_open(kick_fixture), "Kick actor is selected during own active turn")
		fighter.action_resources._set_for_refill(0, 0)
		fighter.move_points_left = 2.0
		check(kick_session.class_action_reason(&"attack:warrior_kick") == &"",
			"Kick remains available with no main and two movement")
		kick_session.close()
	var retreat_fixture: Dictionary = _fixture(&"rogue", &"attack:v09_throw", 88222)
	check(not retreat_fixture.is_empty(), "Rogue Retreat session fixture exists")
	if not retreat_fixture.is_empty():
		var retreat_session: BattleCoreReactionsSession = retreat_fixture.session
		var rogue: UnitState = retreat_fixture.actor
		check(_open(retreat_fixture), "Rogue is selected during own active turn")
		rogue.action_resources._set_for_refill(0, 0)
		rogue.move_points_left = 3.0
		check(retreat_session.class_action_reason(&"safe_retreat") == &"",
			"Safe Retreat remains available with no main and three movement")
		retreat_session.close()


func _cast_bridge(class_id: StringName, selected: StringName, seed_value: int) -> void:
	var fixture: Dictionary = _fixture(class_id, selected, seed_value)
	check(not fixture.is_empty(), "cast bridge creates selected " + String(selected))
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = _enemy(session)
	var ready: bool = _open(fixture) and target != null and _place_pair(session, actor, target)
	check(ready,
		"cast bridge selects actor and adjacent enemy for " + String(selected))
	if not ready:
		session.close(); return
	session.elemental_selected = selected
	check(session.class_action_reason(selected) == &"", "selected support/effect is admitted before cast: " + String(selected))
	var before: Dictionary = _snapshot(session)
	var rng_before: Dictionary = session.context.get_rng().to_dict().duplicate(true)
	var counters_before: Dictionary = session.context.simulation_counters()
	var allocator_before: int = UnitId.get_counter()
	var prepared: ForecastSimulation.Prepared = session.prepare_cast_forecast(target.id)
	check(prepared != null and prepared.reason == &"", "session prepares selected cast forecast: " + String(selected))
	var forecast: ForecastSimulation = ForecastSimulation.run_prepared(prepared)
	check(forecast.status == ActionReceipt.APPLIED, "session cast forecast applies: " + String(selected) + " " + String(forecast.reason))
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before
		and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator_before,
		"cast forecast leaves live state, RNG and counters untouched: " + String(selected))
	var live: ActionReceipt = session.cast_unit(target.id)
	check(live.status == ActionReceipt.APPLIED and live.status == forecast.status and live.reason == forecast.reason
		and live.get_events() == forecast.events and live.get_steps() == forecast.steps,
		"session cast receipt matches prepared forecast: " + String(selected))
	check(_snapshot(session) == forecast.snapshot_after and session.context.get_rng().to_dict() == forecast.rng_after
		and session.context.simulation_counters() == forecast.counters_after,
		"session cast snapshot, RNG and counters match forecast: " + String(selected))
	check(actor.action_resources.get_main_left() == 0 and (target.elemental.wet_turns == 3 if selected == &"unit.wet" else ClassV09Effects.blinded(target.class_effects_v09)),
		"selected support or effect pays main and updates the target: " + String(selected))
	session.close()


func _attack_selection() -> void:
	var fixture: Dictionary = _fixture(&"fighter", &"attack:v09_sweep", 88301)
	check(not fixture.is_empty(), "series session fixture exists")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	check(_open(fixture), "series actor selected for attack construction")
	var actor: UnitState = fixture.actor
	var enemies: Array[int] = _targets(session, actor, &"attack:v09_sweep")
	session.warrior_selected = ClassV09Kit.SWEEP
	session.series_targets.assign([enemies[0]])
	var first: AttackCommand = session._command_for(enemies[0])
	var second: AttackCommand = session._command_for(enemies[1])
	check(first != null and first.get_series_target_ids() == [enemies[0]]
		and second != null and second.get_series_target_ids() == enemies,
		"series click on first target does not duplicate it; second target keeps selection order")
	session.warrior_selected = WarriorKit.CLEAVE
	session.series_targets.clear()
	var cleave: AttackCommand = session._command_for(enemies[0])
	check(cleave != null and cleave.get_series_target_ids() == [enemies[0]],
		"session maps fixed Warrior Cleave to the canonical attack command")
	session.close()


func _legacy_command_fences() -> void:
	var fixture: Dictionary = _fixture(&"mage", &"unit.wet", 88401)
	check(not fixture.is_empty(), "V9 factory deck fixture exists for old command fences")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	check(_open(fixture), "old command fence actor selected")
	var body: ItemInstance = session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.ARMOR)
	if body != null: body.armor_remaining -= 1
	var before: Dictionary = _snapshot(session)
	var rng_before: Dictionary = session.context.get_rng().to_dict().duplicate(true)
	var counters_before: Dictionary = session.context.simulation_counters()
	var mage_cast: ActionReceipt = session._queue.submit(MageCastCommand.new(&"mage.shield", actor.id, session.context.get_revision()), session.context)
	var old_restore: ActionReceipt = session._queue.submit(RestoreArmorCommand.new(actor.id, 5, session.context.get_revision()), session.context)
	check(mage_cast.status == ActionReceipt.REJECTED and old_restore.status == ActionReceipt.REJECTED
		and mage_cast.get_events().is_empty() and old_restore.get_events().is_empty(),
		"old MageCast and RestoreArmor commands reject in V9 factory deck before payment")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before
		and session.context.simulation_counters() == counters_before and actor.action_resources.get_main_left() == 1,
		"rejected old abilities preserve battle state, main, RNG and counters")
	session.close()


func run() -> void:
	_descriptors_and_reasons()
	_movement_reasons()
	_cast_bridge(&"mage", &"unit.wet", 88251)
	_cast_bridge(&"rogue", &"unit.blind", 88252)
	_attack_selection()
	_legacy_command_fences()
	print("BATTLE V09 SESSION RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
