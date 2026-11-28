extends "res://tests/test_balance_v09_cards.gd"


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else: failed += 1; printerr("FAIL BALANCE V09 CARD EDGES: " + label)


func _add_found(session: BattleCoreReactionsSession, type_id: String) -> int:
	var values: Array = session.state.deck.cards.duplicate(true)
	var new_id: int = values.size() + 1
	values.append({"id": new_id, "type_id": type_id, "origin": "found"})
	var deck := BattleDeckState.create(values, 88, 9)
	check(deck != null, "extra found v9 card forms valid deck: " + type_id)
	if deck != null:
		deck.mulligan_done = true
		session.state.deck = deck
	return new_id


func _mana_and_armor_gates() -> void:
	var poor := _cards_fixture()
	var enemy := poor.board.get_unit_by_id(poor.living_ids(Faction.Type.ENEMY)[0])
	var fire_id := _hand(poor, "card.fire")
	poor.state.abilities.mana = 0
	var before := snapshot(poor)
	var command := PlayMageCardCommand.new(fire_id, enemy.id, Vector2i(-1, -1), poor.context.get_revision())
	var refused := poor.play_mage_card(fire_id, enemy.id, Vector2i(-1, -1))
	check(poor.mage_card_reason(fire_id) == &"mage_card/insufficient_mana" and command.validate(poor.context) == &"mage_card/insufficient_mana" and refused.status == ActionReceipt.REJECTED and refused.reason == &"mage_card/insufficient_mana", "UI and command agree on insufficient v9 mana")
	check(snapshot(poor) == before and not poor.state.deck.spent_ids.has(fire_id), "mana refusal preserves deck, resources and target")
	poor.close()

	var armored := _cards_fixture()
	enemy = armored.board.get_unit_by_id(armored.living_ids(Faction.Type.ENEMY)[0])
	for item: ItemInstance in armored.state.get_owner(enemy.id)._items.values():
		if item.get_definition().armor_max > 0: item.armor_remaining = item.get_definition().armor_max
	var hp_before := enemy.vitals.get_hp()
	var poison := await _card_parity(armored, _hand(armored, "card.poison"), enemy.id)
	check(poison.status == ActionReceipt.APPLIED and enemy.vitals.get_hp() == hp_before and enemy.elemental.poison_queue.is_empty(), "full ordinary armor absorbs poison's physical three and prevents FIFO stacks")
	armored.close()

	var blocked := _cards_fixture()
	enemy = blocked.board.get_unit_by_id(blocked.living_ids(Faction.Type.ENEMY)[0])
	enemy.elemental.wet_turns = 1
	for item: ItemInstance in blocked.state.get_owner(enemy.id)._items.values():
		if item.get_definition().armor_max > 0: item.armor_remaining = item.get_definition().armor_max
	var freeze_id := _hand(blocked, "card.freeze")
	before = snapshot(blocked)
	var mana_before: int = blocked.state.abilities.mana
	refused = blocked.play_mage_card(freeze_id, enemy.id, Vector2i(-1, -1))
	check(refused.status == ActionReceipt.REJECTED and refused.reason == &"status/armor_gate" and blocked.state.abilities.mana == mana_before and not blocked.state.deck.spent_ids.has(freeze_id) and snapshot(blocked) == before, "high armor freezes neither wet target nor payment")
	blocked.close()

	var dry := _cards_fixture()
	enemy = dry.board.get_unit_by_id(dry.living_ids(Faction.Type.ENEMY)[0])
	var fallback := await _card_parity(dry, _hand(dry, "card.freeze"), enemy.id)
	check(fallback.status == ActionReceipt.APPLIED and enemy.elemental.wet_turns == 3 and enemy.elemental.frozen_turns == 0, "dry low-armor freeze card only wets target")
	dry.close()


func _independent_shields() -> void:
	var session := _cards_fixture()
	_add_found(session, "card.shield")
	var ally := session.board.get_unit_by_id(session.living_ids(Faction.Type.PLAYER)[1])
	var first_id := _hand(session, "card.shield")
	var first := await _card_parity(session, first_id, ally.id)
	var prior: Dictionary = ally.armor.protection_v09.duplicate(true)
	var second_id := _hand(session, "card.shield")
	var second := await _card_parity(session, second_id, ally.id)
	var layers: Array = ally.armor.protection_v09.shield_layers
	check(first.status == ActionReceipt.APPLIED and second.status == ActionReceipt.APPLIED and first_id != second_id and layers.size() == 2, "two found/initial shield cards form separate protection layers")
	if layers.size() == 2:
		check(layers[0].id == prior.shield_layers[0].id and layers[0].remaining == 5 and layers[1].id > layers[0].id and layers[1].remaining == 5 and layers[0].expires_turn == layers[1].expires_turn, "new shield keeps earlier layer, amount and independent ID/expiry")
	session.close()


func _selected_light_step_and_expiry() -> void:
	var session := _cards_fixture()
	_add_found(session, "card.light_step")
	var host := _host(session)
	var ally := session.board.get_unit_by_id(session.living_ids(Faction.Type.PLAYER)[1])
	var host_before := host.move_points_left
	var ally_before := ally.move_points_left
	var first_id := _hand(session, "card.light_step")
	var applied := await _card_parity(session, first_id, ally.id)
	check(applied.status == ActionReceipt.APPLIED and ally.move_points_left == ally_before + 2.0 and ally.temporary_move_left == 2.0 and host.move_points_left == host_before, "Light Step gives selected non-host ally two temporary movement points")
	var second_id := _hand(session, "card.light_step")
	var before := snapshot(session)
	var mana_before: int = session.state.abilities.mana
	var refused := session.play_mage_card(second_id, host.id, Vector2i(-1, -1))
	check(refused.status == ActionReceipt.REJECTED and snapshot(session) == before and session.state.abilities.mana == mana_before and not session.state.deck.spent_ids.has(second_id), "second Light Step refuses globally in same team turn without payment")
	_end_player(session)
	check(ally.temporary_move_left == 0.0 and ally.move_points_left == ally_before and host.move_points_left == host_before, "actual close and end boundary removes only remaining selected ally temporary movement")
	session.close()


func _dead_host_buff_refusals() -> void:
	var session := _cards_fixture()
	_add_found(session, "card.shield")
	var host := _host(session)
	var imbue := session.play_mage_card(_hand(session, "card.fire_imbue"), host.id, Vector2i(-1, -1))
	var shield := session.play_mage_card(_hand(session, "card.shield"), host.id, Vector2i(-1, -1))
	check(imbue.status == ActionReceipt.APPLIED and shield.status == ActionReceipt.APPLIED and session.state.card_effects.fire_imbues.size() == 1 and host.armor.protection_v09.shield_layers.size() == 1, "living host receives V9 imbue and shield before death")
	var death := session._queue.submit(DeathCommand.new(host.id, DamageSource.new(&"test", 0, host.cell)), session.context)
	check(death.status == ActionReceipt.APPLIED and not host.is_alive() and session.state.card_effects.fire_imbues.is_empty() and host.armor.protection_v09.shield_layers.is_empty() and not snapshot(session).is_empty(), "host death clears V9 imbue and shield layers with valid snapshot")
	for type_id: String in ["card.shield", "card.fire_imbue", "card.light_step"]:
		var card_id: int = _hand(session, type_id)
		var before := snapshot(session)
		var mana_before: int = session.state.abilities.mana
		var command := PlayMageCardCommand.new(card_id, host.id, Vector2i(-1, -1), session.context.get_revision())
		var reason: StringName = command.validate(session.context)
		var refused := session._queue.submit(command, session.context)
		check(reason == &"mage/invalid_target" and refused.status == ActionReceipt.REJECTED and refused.reason == reason and snapshot(session) == before and session.state.abilities.mana == mana_before and not session.state.deck.spent_ids.has(card_id), "dead host refuses " + type_id + " before payment")
	session.close()


func _helper_next_own_refill() -> void:
	var session := _cards_fixture()
	var cell := Vector2i(0, 1)
	session.board.set_terrain(cell, TerrainType.Type.FLOOR)
	session.board.set_height_steps(cell, 0)
	var played := await _card_parity(session, _hand(session, "card.summon"), 0, cell)
	var helper := session.board.occupant_at(cell)
	check(played.status == ActionReceipt.APPLIED and helper != null and session.state.is_summon_pending(helper.id), "summoned helper is pending after card play")
	if helper != null:
		var clock := session.state.abilities
		clock.serials = [9, 9]; clock.ended = [8, 9]; clock.team = Faction.Type.PLAYER; clock.stage = "active"; clock.mage_allowed = true
		var refill := session._queue.submit(BattleTurnRefill.new(session.living_ids(Faction.Type.PLAYER), session.context.get_revision(), Faction.Type.PLAYER), session.context)
		check(refill.status == ActionReceipt.APPLIED and not session.state.is_summon_pending(helper.id) and helper.action_resources.get_main_left() == 1, "next own-turn BattleTurnRefill activates pending helper")
	session.close()


func _imbue_critical_uses_flat_layers() -> void:
	var baseline := _cards_fixture()
	var base_host := _host(baseline)
	var base_enemy := baseline.board.get_unit_by_id(baseline.living_ids(Faction.Type.ENEMY)[0])
	base_host.stats.set_base_value(StatTypes.StatType.STRENGTH, 5.0)
	base_host.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
	base_host.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	base_host.action_resources._set_for_refill(1, 0)
	base_enemy.control.entangled_turns = 1
	var base_hp := base_enemy.vitals.get_hp()
	var base_attack := baseline._queue.submit(AttackCommand.new(base_host.id, base_enemy.id, base_host.cell, base_enemy.cell, &"demo_strike", baseline.context.get_revision()), baseline.context)
	var base_loss := base_hp - base_enemy.vitals.get_hp()
	check(base_attack.status == ActionReceipt.APPLIED and base_loss > 0.0, "unimbued rooted target receives real ordinary critical attack")
	baseline.close()

	var imbued := _cards_fixture()
	var host := _host(imbued)
	var enemy := imbued.board.get_unit_by_id(imbued.living_ids(Faction.Type.ENEMY)[0])
	host.stats.set_base_value(StatTypes.StatType.STRENGTH, 5.0)
	host.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
	host.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	host.action_resources._set_for_refill(1, 0)
	enemy.control.entangled_turns = 1
	await _card_parity(imbued, _hand(imbued, "card.fire_imbue"), host.id)
	await _card_parity(imbued, _hand(imbued, "card.fire_imbue"), host.id)
	check(imbued.state.card_effects.fire_imbues.size() == 2 and MageDeckRules.ordinary_bonus_amount(imbued.state, host.id, &"demo_strike") == 4, "two independent imbue cards provide flat four to ordinary attack")
	check(MageDeckRules.ordinary_bonus_amount(imbued.state, host.id, ClassV09Kit.FIRE_ARROW) == 0 and MageDeckRules.ordinary_bonus_amount(imbued.state, host.id, &"opportunity_strike") == 0, "imbue excludes class and reaction attack IDs")
	var hp_before := enemy.vitals.get_hp()
	var attack := imbued._queue.submit(AttackCommand.new(host.id, enemy.id, host.cell, enemy.cell, &"demo_strike", imbued.context.get_revision()), imbued.context)
	var attacks: Array[Dictionary] = []
	for event: Dictionary in attack.get_events():
		if event.get("kind") == &"attacked": attacks.append(event)
	check(attack.status == ActionReceipt.APPLIED and attacks.size() == 1 and attacks[0].get("modifiers", {}).get("critical") == true, "two-layer ordinary attack executes one critical packet")
	check(hp_before - enemy.vitals.get_hp() == base_loss + 4.0, "critical doubles ordinary base while two independent fire layers add flat four afterward")
	imbued.close()


func run() -> void:
	await _mana_and_armor_gates()
	await _independent_shields()
	await _selected_light_step_and_expiry()
	await _dead_host_buff_refusals()
	await _helper_next_own_refill()
	await _imbue_critical_uses_flat_layers()
	print("BALANCE V09 CARD EDGES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
