extends "res://tests/test_balance_v09_cards.gd"

func run() -> void:
	for type_id: String in ["card.wet", "card.freeze", "card.burning", "card.bleeding", "card.roots", "card.stun"]:
		var session := _cards_fixture()
		var enemy := session.board.get_unit_by_id(session.living_ids(Faction.Type.ENEMY)[0])
		enemy.control = null
		check(not snapshot(session).is_empty(), type_id + " valid target has optional control absent")
		await _card_parity(session, _hand(session, type_id), enemy.id)
		if type_id == "card.roots": check(enemy.control != null and enemy.control.entangled_turns == 1, "roots creates control")
		elif type_id == "card.stun": check(enemy.control != null and enemy.control.stunned_turns == 1, "stun creates control")
		else: check(enemy.control == null, "non-control card leaves absent control absent")
		session.close()
	var unbound := _cards_fixture()
	unbound.state.card_effects.host_unit_id = 0
	var ally := unbound.board.get_unit_by_id(unbound.living_ids(Faction.Type.PLAYER)[1])
	check(not snapshot(unbound).is_empty(), "V9 graph without host is valid before selected LightStep")
	await _card_parity(unbound, _hand(unbound, "card.light_step"), ally.id)
	check(ally.temporary_move_left == 2.0 and unbound.state.card_effects.light_step_serial == unbound.state.abilities.serials[0], "selected LightStep does not need host binding")
	_end_player(unbound)
	check(ally.temporary_move_left == 0.0, "unbound selected LightStep expires at own end")
	unbound.close()
	var hybrid := _cards_fixture()
	var values: Array = []
	for card: MageCardDefinition in MageCardCatalog.all():
		values.append({"id":values.size() + 1,"type_id":card.id,"origin":"base" if values.size() < 10 else "found"})
	hybrid.state.deck = BattleDeckState.create(values, 88)
	hybrid.state.deck.mulligan_done = true
	hybrid.state.card_effects.rules_version = 0
	var old_id := _hand(hybrid, "card.return_to_life")
	check(not MageDeckRules.live_valid(hybrid.state), "V1 deck cannot admit Unit9")
	check(ItemSimulationSnapshot.capture(hybrid.state, []).code != ItemSnapshotResult.Code.OK, "reverse mixed graph cannot serialize")
	check(PlayMageCardCommand.new(old_id, 0, Vector2i(0, 1), hybrid.context.get_revision()).validate(hybrid.context) == &"mage_card/capability_required", "legacy ReturnLife unavailable on Unit9")
	hybrid.close()
	for no_armor: bool in [false, true]:
		for type_id: String in ["card.roots", "card.stun"]:
			var bare := _cards_fixture()
			bare.state.environment = null
			var target := bare.board.get_unit_by_id(bare.living_ids(Faction.Type.ENEMY)[0])
			target.elemental = null; target.bleeding = null; target.control = null
			if no_armor:
				for owner: ItemOwnerState in bare.state.get_owners():
					for definition: ItemDef in owner._definitions.values():
						definition.armor_max = 0
						definition.armor_resistances = {"physical":0,"fire":0}
					for item: ItemInstance in owner._items.values(): item.armor_remaining = 0
				target.armor = null
			check(not snapshot(bare).is_empty(), "pure control target without status capabilities is valid")
			await _card_parity(bare, _hand(bare, type_id), target.id)
			check(target.control != null and target.elemental == null and target.bleeding == null, "pure control creates only control capability")
			bare.close()
	var guarded := _cards_fixture()
	var rooted := guarded.board.get_unit_by_id(guarded.living_ids(Faction.Type.ENEMY)[0])
	rooted.control = null; rooted.vitals.set_balance(2.0)
	var root_id := _hand(guarded, "card.roots")
	var mana_before := guarded.state.abilities.mana
	var observed: Array[bool] = [false]
	var mutate := func(_before: float, _after: float) -> void:
		observed[0] = rooted.control != null and rooted.control.entangled_turns == 1 and rooted.vitals.get_balance() == 4.0
		rooted.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 6.0)
	rooted.vitals.balance_changed.connect(mutate)
	var faulted := guarded.play_mage_card(root_id, rooted.id, Vector2i(-1, -1))
	rooted.vitals.balance_changed.disconnect(mutate)
	check(faulted.status == ActionReceipt.FAULTED and observed[0], "created control and doubled D precede callback; stat mutation faults")
	check(guarded.state.abilities.mana == mana_before - 4 and guarded.state.deck.spent_ids.has(root_id), "callback fault keeps completed payment")
	guarded.close()
	print("BALANCE V09 CARD CONTROL OPTIONAL RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
