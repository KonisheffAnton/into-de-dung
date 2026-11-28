extends "res://tests/test_balance_v09_temporary_move.gd"


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else: failed += 1; printerr("FAIL BALANCE V09 CARDS: " + label)


func _cards_fixture() -> BattleCoreReactionsSession:
	var session := _fixture_v09()
	var values: Array = []
	for card: MageCardDefinition in MageCardCatalog.all(9):
		values.append({"id":values.size() + 1,"type_id":card.id,"origin":"base" if values.size() < 10 else "found"})
	values.append({"id":16,"type_id":"card.fire_imbue","origin":"found"})
	session.state.deck = BattleDeckState.create(values, 88, 9)
	session.state.deck.mulligan_done = true
	session.state.card_effects.rules_version = 9
	session.state.abilities.serials = [8, 8]
	session.state.abilities.ended = [7, 8]
	session.state.abilities.maximum = 9
	session.state.abilities.mana = 9
	check(MageDeckRules.references_valid(session.context) and not snapshot(session).is_empty(), "explicit V9 deck and effects capture")
	return session


func _hand(session: BattleCoreReactionsSession, type_id: String) -> int:
	var deck := session.state.deck
	for card: Dictionary in deck.cards:
		if card.type_id != type_id or deck.spent_ids.has(card.id): continue
		if not deck.hand_ids.has(card.id):
			var index := deck.draw_ids.find(card.id)
			if deck.hand_ids.is_empty():
				deck.draw_ids.remove_at(index); deck.hand_ids.append(card.id)
			else:
				var old: int = deck.hand_ids[0]
				deck.hand_ids[0] = card.id; deck.draw_ids[index] = old
		return card.id
	return 0


func _card_parity(session: BattleCoreReactionsSession, id: int, target: int, cell: Vector2i = Vector2i(-1, -1)) -> ActionReceipt:
	var before := snapshot(session)
	var rng := session.context.get_rng().to_dict()
	var counters := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var command := PlayMageCardCommand.new(id, target, cell, session.context.get_revision())
	var forecast := ForecastSimulation.run_prepared(ForecastSimulation.prepare(session.context, session._queue, command))
	check(forecast.status == ActionReceipt.APPLIED, "card forecast: " + String(forecast.reason))
	var prepared := ForecastSimulation.prepare(session.context, session._queue, command, true)
	check(prepared.reason == &"" and prepared.cloned_state != null, "checked clone prepared")
	var cloned := ForecastSimulation.run_prepared(prepared)
	check(cloned.snapshot_after == forecast.snapshot_after and cloned.events == forecast.events and cloned.steps == forecast.steps and cloned.rng_after == forecast.rng_after and cloned.counters_after == forecast.counters_after, "checked clone exact parity")
	var worker := ActionForecastWorker.new()
	worker.start(ForecastSimulation.prepare(session.context, session._queue, command))
	var background: ForecastSimulation = worker.take_finished()
	while background == null:
		await process_frame
		background = worker.take_finished()
	check(background.status == forecast.status and background.snapshot_after == forecast.snapshot_after and background.events == forecast.events and background.rng_after == forecast.rng_after and background.counters_after == forecast.counters_after, "actual forecast worker parity")
	check(snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and UnitId.get_counter() == allocator, "all previews preserve live graph RNG counters allocator")
	var receipt := session.play_mage_card(id, target, cell)
	check(receipt.status == ActionReceipt.APPLIED, "card live: " + String(receipt.reason))
	check(snapshot(session) == forecast.snapshot_after and receipt.get_events() == forecast.events and receipt.get_steps() == forecast.steps and session.context.get_rng().to_dict() == forecast.rng_after and session.context.simulation_counters() == forecast.counters_after and SummonAdmission.values(session.context) == forecast.admission_after, "live full parity")
	return receipt


func _all_cards() -> void:
	for card: MageCardDefinition in MageCardCatalog.all(9):
		var session := _cards_fixture()
		var host := _host(session)
		var ally := session.board.get_unit_by_id(session.living_ids(Faction.Type.PLAYER)[1])
		var enemy := session.board.get_unit_by_id(session.living_ids(Faction.Type.ENEMY)[0])
		var target := enemy if card.target_policy in ["enemy_unit", "living_unit"] else ally
		var cell := Vector2i(-1, -1)
		if card.id == "card.heal": target.archetype_id = &"fighter"
		if card.id == "card.freeze":
			var wet := session.play_mage_card(_hand(session, "card.wet"), enemy.id, cell)
			check(wet.status == ActionReceipt.APPLIED, "wet before freeze")
		if card.target_policy in ["valid_cell", "corpse_cell"]:
			cell = Vector2i(0, 1)
			session.board.set_terrain(cell, TerrainType.Type.FLOOR)
			session.board.set_height_steps(cell, 0)
			if card.id == "card.raise":
				check(session.board.move_unit(enemy, cell), "corpse position")
				var death := session._queue.submit(DeathCommand.new(enemy.id, DamageSource.new(&"test", 0, cell)), session.context)
				check(death.status == ActionReceipt.APPLIED and not enemy.is_alive(), "real corpse created")
		var id := _hand(session, card.id)
		var target_id: int = 0 if card.target_policy in ["valid_cell", "corpse_cell"] else target.id
		var hp_before := target.vitals.get_hp()
		var mana_before := session.state.abilities.mana
		var main_before := target.action_resources.get_main_left()
		var host_move := host.move_points_left
		var target_move := target.move_points_left
		var receipt := await _card_parity(session, id, target_id, cell)
		check(session.state.abilities.mana == mana_before - card.mana_cost and session.state.deck.spent_ids.has(id), card.id + " pays canonical V9 mana once")
		var played: Array = receipt.get_events().filter(func(event: Dictionary) -> bool: return event.kind == &"mage_card_played")
		check(played.size() == 1 and played[0].get("catalog_version") == 9, "versioned played event")
		if not played.is_empty():
			var draft: Dictionary = played[0].duplicate(true)
			for key: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: draft.erase(key)
			check(PlayMageCardCommand.valid_draft(draft), "canonical event admitted")
			draft.catalog_version = 9.0
			check(not PlayMageCardCommand.valid_draft(draft), "float event version rejected")
		match card.id:
			"card.fire": check(_damage(receipt, target.id) == 4.0 and target.elemental.burning_stacks == 0, "impulse4 without burn")
			"card.poison": check(_damage(receipt, target.id) == 3.0 and target.elemental.poison_queue.size() == 2, "poison3 and two FIFO stacks")
			"card.heal": check(target.vitals.get_hp() == hp_before + 6.0, "Fighter heal5+1")
			"card.shield": check(target.armor.protection_v09.shield_layers.size() == 1 and target.armor.protection_v09.shield_layers[0].remaining == 5, "shield layer5")
			"card.burning": check(target.elemental.burning_stacks == 1 and target.elemental.burning_ticks == 2, "burn one stack two ticks")
			"card.bleeding": check(target.bleeding.stacks == 1 and target.bleeding.ticks_left == 3, "bleed one stack three ticks")
			"card.wet": check(target.elemental.wet_turns == 3, "wet three own turns")
			"card.freeze": check(target.elemental.frozen_turns == 1, "wet freeze one turn")
			"card.stun": check(target.control.stunned_turns == 1, "stun one turn")
			"card.roots": check(target.control.entangled_turns == 1, "roots one turn")
			"card.fire_imbue": check(MageDeckRules.ordinary_bonus_amount(session.state, target.id, &"demo_strike") == 2, "one ordinary imbue layer")
			"card.light_step": check(target.move_points_left == target_move + 2.0 and target.temporary_move_left == 2.0 and host.move_points_left == host_move and target.action_resources.get_main_left() == main_before, "selected non-host ally receives movement only")
			"card.binding_thread":
				for enemy_id: int in session.living_ids(Faction.Type.ENEMY).slice(0, 2): check(_damage(receipt, enemy_id) == 3.0, "thread3 for each intervening enemy")
			"card.summon", "card.raise":
				var helper := session.board.occupant_at(cell)
				check(helper != null and helper.rules_version == 9 and session.state.is_summon_pending(helper.id), "new V9 helper pending")
				if helper != null:
					check(helper.vitals.get_hp() == (5.0 if card.id == "card.raise" else 6.0) and helper.get_stat(StatTypes.StatType.STRENGTH) == (2.0 if card.id == "card.raise" else 3.0), "helper HP and A")
					check(helper.get_stat(StatTypes.StatType.BALANCE_MAX) == 3.0 and helper.get_stat(StatTypes.StatType.RECOVERY) == 2.0 and helper.get_stat(StatTypes.StatType.MOVE_RANGE) == 3.0 and helper.get_stat(StatTypes.StatType.IMPACT_POWER) == 1.0 and helper.get_stat(StatTypes.StatType.WEAPON_DAMAGE) == 0.0, "helper B3 R2 M3 I1 no weapon add")
					check(helper.archetype_id == &"" and helper.combat_perks == null and helper.control != null and session.state.get_owner(helper.id)._items.is_empty(), "helper no class/perks/equipment but accepts control")
					if card.id == "card.raise": check(not enemy.is_alive() and helper.id != enemy.id, "raising leaves mercenary dead")
		session.close()


func _damage(receipt: ActionReceipt, id: int) -> float:
	var result := 0.0
	for event: Dictionary in receipt.get_events():
		if event.kind == &"damaged" and event.target_unit_id == id: result += float(event.amount)
	return result


func _layers_and_codecs() -> void:
	var session := _cards_fixture()
	var host := _host(session)
	await _card_parity(session, _hand(session, "card.fire_imbue"), host.id)
	await _card_parity(session, _hand(session, "card.fire_imbue"), host.id)
	check(session.state.card_effects.fire_imbues.size() == 2 and MageDeckRules.ordinary_bonus_amount(session.state, host.id, &"demo_strike") == 4, "two cards stack +4 independently")
	check(MageDeckRules.ordinary_bonus_amount(session.state, host.id, ClassV09Kit.FIRE_ARROW) == 0, "special attack gets no imbue")
	var effects := session.state.card_effects
	check(effects.imbue(host.id, effects.fire_imbues[0].source_card_id, 2).is_empty(), "same spent card cannot create another layer")
	var dto := snapshot(session)
	check(ItemSimulationSnapshot.from_dict(dto).code == ItemSnapshotResult.Code.OK, "layered full snapshot roundtrip")
	var bad := dto.duplicate(true)
	bad.card_effects.fire_imbues.append(bad.card_effects.fire_imbues[0].duplicate(true))
	check(ItemSimulationSnapshot.from_dict(bad).code != ItemSnapshotResult.Code.OK, "duplicate source layer rejected")
	bad = dto.duplicate(true); bad.card_effects.rules_version = 0
	check(ItemSimulationSnapshot.from_dict(bad).code != ItemSnapshotResult.Code.OK, "hybrid effect version rejected")
	bad = dto.duplicate(true); bad.deck.catalog_version = 1
	check(ItemSimulationSnapshot.from_dict(bad).code != ItemSnapshotResult.Code.OK, "hybrid catalog rejected")
	bad = dto.duplicate(true); bad.deck.cards[0].type_id = "card.return_to_life"
	check(ItemSimulationSnapshot.from_dict(bad).code != ItemSnapshotResult.Code.OK, "ReturnLife absent from V9 saved deck")
	bad = dto.duplicate(true); bad.board_snapshot.board.units[0].erase("rules_version")
	check(ItemSimulationSnapshot.from_dict(bad).code != ItemSnapshotResult.Code.OK, "legacy participant in V9 battle rejected")
	var independent := BattleCardEffectState.new(); independent.rules_version = 9
	check(independent.apply_values(independent.imbue(1, 10, 1).after), "first independent layer")
	check(independent.apply_values(independent.imbue(1, 11, 2).after), "next-turn layer")
	check(independent.apply_values(independent.expire(3, [1]).after) and independent.fire_imbues.size() == 1 and independent.fire_imbues[0].source_card_id == 11, "end s+2 expires old layer only")
	check(independent.apply_values(independent.expire(4, [1]).after) and independent.fire_imbues.is_empty(), "next end expires later layer")
	session.close()


func run() -> void:
	await _all_cards()
	await _layers_and_codecs()
	print("BALANCE V09 CARDS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
