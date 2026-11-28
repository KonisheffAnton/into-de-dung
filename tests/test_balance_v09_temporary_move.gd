extends "res://tests/test_host_cards.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 TEMPORARY MOVE: " + label)


func _fixture_v09() -> BattleCoreReactionsSession:
	var session := arranged()
	for unit: UnitState in session.units:
		unit.rules_version = 9
		unit.status_order.clear()
		unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
		unit.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 5.0)
		unit.vitals.set_balance(0.0)
		unit.control = ControlState.new()
		unit.elemental = ElementalState.new()
		unit.bleeding = BleedingState.new()
		unit.bleeding.stacked = true
		unit.combat_perks = CombatPerksState.new()
		unit.armor.fractional = false
		unit.armor.natural = {"physical": 0, "fire": 0}
		unit.armor.perks.clear()
		unit.armor.shield.clear()
		unit.armor.raised_shield.clear()
	# Полный каталог9 теперь задаёт режим карт; прежний смешанный стенд не нужен.
	var cards: Array = []
	for card: MageCardDefinition in MageCardCatalog.all(9):
		cards.append({"id": cards.size() + 1, "type_id": card.id, "origin": "base" if cards.size() < 10 else "found"})
	session.state.deck = BattleDeckState.create(cards, 88, 9)
	session.state.deck.mulligan_done = true
	session.state.card_effects.rules_version = 9
	check(not snapshot(session).is_empty(), "v09 deck fixture captures")
	return session


func _host(session: BattleCoreReactionsSession) -> UnitState:
	return session.board.get_unit_by_id(session.state.card_effects.host_unit_id)


func _light_step(session: BattleCoreReactionsSession, host: UnitState, verify_forecast: bool = false) -> ActionReceipt:
	var card_id := card_in_hand(session, "card.light_step")
	check(card_id > 0, "Light Step card in hand")
	var command := PlayMageCardCommand.new(card_id, host.id, Vector2i(-1, -1), session.context.get_revision())
	if not verify_forecast:
		return session._queue.submit(command, session.context)
	var before := snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var ordinary := ForecastSimulation.run_prepared(ForecastSimulation.prepare(session.context, session._queue, command))
	var prepared := ForecastSimulation.prepare(session.context, session._queue, command, true)
	check(prepared.reason == &"" and prepared.cloned_state != null, "checked board clone prepared")
	var cloned := ForecastSimulation.run_prepared(prepared)
	check(ordinary.status == ActionReceipt.APPLIED and cloned.status == ordinary.status and cloned.reason == ordinary.reason, "snapshot and clone forecasts apply")
	check(cloned.snapshot_after == ordinary.snapshot_after and cloned.events == ordinary.events and cloned.steps == ordinary.steps and cloned.rng_after == ordinary.rng_after and cloned.counters_after == ordinary.counters_after, "checked clone gives exact card forecast")
	check(snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and UnitId.get_counter() == allocator, "both forecasts leave live graph RNG counters and allocator")
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == ordinary.status and receipt.reason == ordinary.reason and receipt.get_events() == ordinary.events and receipt.get_steps() == ordinary.steps, "live Light Step events and steps match forecast")
	check(snapshot(session) == ordinary.snapshot_after and session.context.get_rng().to_dict() == ordinary.rng_after and session.context.simulation_counters() == ordinary.counters_after, "live card state RNG and counters match forecast")
	return receipt


func _end_player(session: BattleCoreReactionsSession) -> void:
	var serial: int = session.state.abilities.serials[Faction.Type.PLAYER]
	var close := session._queue.submit(AbilityBoundaryCommand.new(&"close", Faction.Type.PLAYER, serial, session.context.get_revision()), session.context)
	check(close.status == ActionReceipt.APPLIED, "close own turn: " + String(close.reason))
	var end := session._queue.submit(AbilityBoundaryCommand.new(&"end", Faction.Type.PLAYER, serial, session.context.get_revision()), session.context)
	check(end.status == ActionReceipt.APPLIED, "end own turn: " + String(end.reason))


func _move_with_forecast(session: BattleCoreReactionsSession, host: UnitState, spent: int) -> void:
	if spent == 0: return
	var path: Array[Vector2i] = [host.cell]
	for y: int in range(1, spent + 1): path.append(Vector2i(0, y))
	var command := MoveCommand.new(host.id, path, session.context.get_revision())
	var before := snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var forecast := ForecastSimulation.run(session.context, session._queue, command)
	check(forecast.status == ActionReceipt.APPLIED, "real movement forecast applies: " + String(forecast.reason))
	check(snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and UnitId.get_counter() == allocator, "movement forecast leaves live graph RNG counters and allocator")
	var live := session._queue.submit(command, session.context)
	check(live.status == forecast.status and live.reason == forecast.reason and live.get_events() == forecast.events and live.get_steps() == forecast.steps, "movement live events and steps match forecast")
	check(snapshot(session) == forecast.snapshot_after and session.context.get_rng().to_dict() == forecast.rng_after and session.context.simulation_counters() == forecast.counters_after, "movement snapshot RNG and counters match forecast")
	check(host.cell == Vector2i(0, spent), "real movement reaches vertical destination")


func _spend_and_expire() -> void:
	for spent: int in [0, 1, 2, 3]:
		var session := _fixture_v09()
		var host := _host(session)
		for y: int in range(1, 4):
			session.board.set_terrain(Vector2i(0, y), TerrainType.Type.FLOOR)
			session.board.set_height_steps(Vector2i(0, y), 0)
		host.move_points_left = 1.0
		check(_light_step(session, host, spent == 1).status == ActionReceipt.APPLIED, "Light Step grants temporary move")
		check(host.move_points_left == 3.0 and host.temporary_move_left == 2.0, "grant raises total and tagged subset by two")
		var copy_id := session.state.deck.cards.size() + 1
		session.state.deck.cards.append({"id": copy_id, "type_id": "card.light_step", "origin": "found"})
		session.state.deck.hand_ids.append(copy_id)
		var before := snapshot(session)
		var repeat := session.play_mage_card(copy_id, host.id, Vector2i(-1, -1))
		check(repeat.status == ActionReceipt.REJECTED and repeat.reason == &"host_card/already_used" and snapshot(session) == before, "second Light Step copy cannot grant again")
		_move_with_forecast(session, host, spent)
		check(host.move_points_left == float(3 - spent) and host.temporary_move_left == float(maxi(0, 2 - spent)), "movement spends temporary part first: " + str(spent))
		_end_player(session)
		check(host.temporary_move_left == 0.0 and host.move_points_left == float(maxi(0, 1 - maxi(0, spent - 2))), "own end removes only unused temporary part: " + str(spent))
		check(not host.to_snapshot_dict().has("temporary_move_left"), "zero temporary marker omitted")
		if spent == 0:
			var begin := session._queue.submit(AbilityBoundaryCommand.new(&"begin", Faction.Type.PLAYER, session.state.abilities.serials[Faction.Type.PLAYER], session.context.get_revision()), session.context)
			var open := session._queue.submit(AbilityBoundaryCommand.new(&"open", Faction.Type.ENEMY, session.state.abilities.serials[Faction.Type.ENEMY], session.context.get_revision()), session.context)
			check(begin.status == ActionReceipt.APPLIED and open.status == ActionReceipt.APPLIED and session.state.abilities.team == Faction.Type.ENEMY and host.temporary_move_left == 0.0 and host.move_points_left == 1.0, "opponent active phase cannot carry unused Light Step")
		session.close()


func _codec_and_refill() -> void:
	var session := _fixture_v09()
	var host := _host(session)
	host.move_points_left = 1.0
	check(_light_step(session, host).status == ActionReceipt.APPLIED, "codec card grants")
	var dto := host.to_snapshot_dict()
	check(dto.get("temporary_move_left") == 2.0 and typeof(dto.get("temporary_move_left")) == TYPE_FLOAT, "positive marker serialized as float")
	var unit_copy := UnitState.from_snapshot_dict(dto)
	check(unit_copy != null and unit_copy.temporary_move_left == 2.0 and unit_copy.move_points_left == 3.0, "unit marker roundtrip")
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	check(captured.code == ItemSnapshotResult.Code.OK, "whole snapshot with temporary move")
	if captured.snapshot != null:
		var full := captured.snapshot.to_dict()
		var without_clock := full.duplicate(true)
		without_clock.erase("abilities")
		without_clock.erase("deck")
		without_clock.erase("card_effects")
		var absent := ItemSimulationSnapshot.from_dict(without_clock)
		check(absent.code == ItemSnapshotResult.Code.SNAPSHOT_INVALID and absent.reason == "ability/temporary_move_capability", "temporary move in full snapshot requires ability clock")
		var clock := BattleAbilityState.from_dict(full.abilities)
		check(clock != null, "captured ability clock restores")
		if clock != null:
			for operation: StringName in [&"close", &"end"]:
				var closed_state := clock.boundary(operation, clock.team, clock.serials[clock.team])
				check(not closed_state.is_empty(), "derive valid " + String(operation) + " clock")
				if not closed_state.is_empty(): clock.apply_values(closed_state)
			var ended_snapshot := full.duplicate(true)
			ended_snapshot["abilities"] = clock.to_dict()
			var ended_result := ItemSimulationSnapshot.from_dict(ended_snapshot)
			check(ended_result.code == ItemSnapshotResult.Code.SNAPSHOT_INVALID and ended_result.reason == "ability/temporary_move_expired", "ended own team cannot retain temporary move")
			for operation: StringName in [&"begin", &"open"]:
				var opponent_state := clock.boundary(operation, clock.team, clock.serials[clock.team])
				check(not opponent_state.is_empty(), "derive valid " + String(operation) + " opponent clock")
				if not opponent_state.is_empty(): clock.apply_values(opponent_state)
			var opponent_snapshot := full.duplicate(true)
			opponent_snapshot["abilities"] = clock.to_dict()
			var opponent_result := ItemSimulationSnapshot.from_dict(opponent_snapshot)
			check(opponent_result.code == ItemSnapshotResult.Code.SNAPSHOT_INVALID and opponent_result.reason == "ability/temporary_move_expired", "opponent active clock cannot carry player temporary move")
		var definitions: Dictionary = {}
		for owner: ItemOwnerState in session.state.get_owners():
			for id: StringName in owner._definitions:
				definitions[id] = owner._definitions[id].duplicate(true)
		var restored := captured.snapshot.instantiate(definitions)
		check(restored.code == ItemSnapshotResult.Code.OK and restored.state != null, "whole snapshot restores")
		if restored.state != null:
			var restored_host := restored.state.get_board().get_unit_by_id(host.id)
			check(restored_host.temporary_move_left == 2.0 and restored_host.move_points_left == 3.0, "whole snapshot keeps tag and total")
			restored_host.spend_move_points(1.0)
			check(host.temporary_move_left == 2.0 and host.move_points_left == 3.0, "restored unit is independent")
			ForecastSimulation.close(restored.state)
	for bad: Variant in [-1.0, NAN, 3.0, 2, "2"]:
		var invalid := dto.duplicate(true)
		invalid["temporary_move_left"] = bad
		check(not UnitState.validate_snapshot_dict(invalid) and UnitState.from_snapshot_dict(invalid) == null, "invalid temporary DTO: " + str(bad))
	var above_total := dto.duplicate(true)
	above_total["move_points_left"] = 1.0
	check(not UnitState.validate_snapshot_dict(above_total), "temporary cannot exceed total")
	var legacy := dto.duplicate(true)
	legacy.erase("rules_version")
	check(not UnitState.validate_snapshot_dict(legacy), "legacy unit rejects temporary field")
	var omitted := dto.duplicate(true)
	omitted.erase("temporary_move_left")
	var no_marker := UnitState.from_snapshot_dict(omitted)
	check(no_marker != null and no_marker.temporary_move_left == 0.0, "omitted marker defaults to zero")
	var explicit_zero := dto.duplicate(true)
	explicit_zero["temporary_move_left"] = 0.0
	check(not UnitState.validate_snapshot_dict(explicit_zero), "explicit zero is not canonical")
	var fractional := dto.duplicate(true)
	fractional["temporary_move_left"] = 1.5
	check(UnitState.validate_snapshot_dict(fractional), "positive fractional temporary subset is allowed")
	var refill := session._queue.submit(BattleTurnRefill.new([host.id], session.context.get_revision(), Faction.Type.PLAYER), session.context)
	check(refill.status == ActionReceipt.APPLIED and host.temporary_move_left == 0.0 and host.move_points_left == host.get_stat(StatTypes.StatType.MOVE_RANGE), "turn refill clears temporary subset")
	session.close()


func _terminal_keeps_history() -> void:
	var session := _fixture_v09()
	var host := _host(session)
	host.move_points_left = 1.0
	check(_light_step(session, host).status == ActionReceipt.APPLIED, "terminal fixture card grants")
	var enemies: Array[int] = session.living_ids(Faction.Type.ENEMY)
	var finish := session._queue.submit(TerminalDeaths.new(enemies), session.context)
	check(finish.status == ActionReceipt.APPLIED and session.state.abilities.stage == "terminal", "real terminal enemy deaths close ability clock")
	check(host.move_points_left == 3.0 and host.temporary_move_left == 2.0 and not snapshot(session).is_empty(), "terminal snapshot may retain historical own-team grant")
	session.close()


func _rebound_host_expiry() -> void:
	var session := _fixture_v09()
	var old_host := _host(session)
	old_host.move_points_left = 1.0
	check(_light_step(session, old_host).status == ActionReceipt.APPLIED, "old host receives temporary move")
	var ally_id: int = session.living_ids(Faction.Type.PLAYER)[1]
	session.state.card_effects.host_unit_id = ally_id
	check(not snapshot(session).is_empty(), "host rebind leaves valid captured deck")
	_end_player(session)
	check(old_host.temporary_move_left == 0.0 and old_host.move_points_left == 1.0, "old host loses remaining temporary move after rebind")
	check(session.board.get_unit_by_id(ally_id).temporary_move_left == 0.0, "new host receives no stale grant")
	session.close()


func _guard_detects_tag_change() -> void:
	var session := _fixture_v09()
	var host := _host(session)
	host.move_points_left = 1.0
	check(_light_step(session, host).status == ActionReceipt.APPLIED, "guard fixture card applies")
	var guard := SpatialRules.capture_guard(session.context, [host], [host.cell], {})
	check(guard != null and guard.check(session.context), "guard accepts unchanged temporary move")
	if guard != null:
		var hp_after := host.vitals.get_hp() - 1.0
		var expected := guard.hit_hp_phase(host.id, hp_after, false)
		var mutate := func(_old: float, _new: float) -> void: host.temporary_move_left = 1.0
		host.vitals.hp_changed.connect(mutate)
		host.vitals.set_hp(hp_after)
		host.vitals.hp_changed.disconnect(mutate)
		check(host.vitals.get_hp() == hp_after and host.move_points_left == 3.0 and host.temporary_move_left == 1.0 and not expected.check(session.context), "HP callback changes only temporary tag and faults expected guard")
	session.close()


func _cover_and_reaction_budget() -> void:
	var session := _fixture_v09()
	var host := _host(session)
	var ally := session.board.get_unit_by_id(session.living_ids(Faction.Type.PLAYER)[1])
	session.board.set_terrain(Vector2i(0, 1), TerrainType.Type.FLOOR)
	session.board.set_height_steps(Vector2i(0, 1), 0)
	check(session.board.move_unit(ally, Vector2i(0, 1)), "move cover ally adjacent")
	host.archetype_id = &"shieldbearer"
	host.combat_perks.cover_v09 = BalanceV09Cover.make()
	session.state.abilities.catalog.append(BalanceV09CoverRules.definition())
	session.state.abilities.catalog.sort_custom(func(a: AbilityDefinition, b: AbilityDefinition) -> bool: return String(a.ability_id) < String(b.ability_id))
	host.move_points_left = 1.0
	check(_light_step(session, host).status == ActionReceipt.APPLIED, "cover fixture receives temporary move")
	var activation := session._queue.submit(GuardCommand.new(host.id, session.context.get_revision(), CombatPerksState.Mode.COVER, ally.id), session.context)
	check(activation.status == ActionReceipt.APPLIED, "real Cover activation during own turn: " + String(activation.reason))
	var guard := SpatialRules.capture_guard(session.context, [ally, host], [ally.cell, host.cell], {})
	check(guard != null and BalanceV09CoverRules.eligible(session.context, host, ally), "active Cover can pay during own turn")
	if guard != null:
		var use := BalanceV09CoverRules.spend(session.context, ally, [{"unit_id": host.id, "absorbed": 3}], guard, func() -> bool: return true)
		check(use.result.status == CommandStepResult.APPLIED and use.result.events.size() == 1, "Cover reaction spends through real writer")
		check(host.move_points_left == 1.0 and host.temporary_move_left == 0.0, "Cover reaction consumes tagged two movement first")
	check(MeleeThreat.reaction_points(host) == 0, "spent Cover budget leaves no opportunity budget")
	session.close()

	# Оба типа реакций расходуют тот же ресурс через UnitState.spend_move_points.
	session = _fixture_v09()
	host = _host(session)
	host.combat_perks.definition.passive_opportunist = true
	host.combat_perks.uses_bonus_actions = true
	host.move_points_left = 1.0
	check(_light_step(session, host).status == ActionReceipt.APPLIED, "reaction fixture receives temporary move")
	check(MeleeThreat.reaction_points(host) == 1, "temporary movement is eligible for reaction budget")
	host.spend_move_points(2.0)
	check(host.move_points_left == 1.0 and host.temporary_move_left == 0.0 and MeleeThreat.reaction_points(host) == 0, "reaction price consumes tagged movement first")
	session.close()


func _dead_host_expiry() -> void:
	var session := _fixture_v09()
	var host := _host(session)
	host.move_points_left = 1.0
	check(_light_step(session, host).status == ActionReceipt.APPLIED, "dead host fixture receives temporary move")
	var death := session._queue.submit(DeathCommand.new(host.id, DamageSource.new(&"test", 0, host.cell)), session.context)
	check(death.status == ActionReceipt.APPLIED and not host.is_alive(), "host death keeps temporary marker until boundary")
	_end_player(session)
	check(host.temporary_move_left == 0.0 and host.move_points_left == 1.0, "own end removes unused temporary move from dead former host")
	session.close()


func run() -> void:
	_spend_and_expire()
	_codec_and_refill()
	_terminal_keeps_history()
	_rebound_host_expiry()
	_guard_detects_tag_change()
	_cover_and_reaction_budget()
	_dead_host_expiry()
	print("BALANCE V09 TEMPORARY MOVE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
