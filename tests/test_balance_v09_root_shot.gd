extends "res://tests/test_balance_v09_class_passives.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 ROOT SHOT: " + label)


func _root_fixture(selected: StringName = &"attack:v09_long_shot") -> BattleArmorSession:
	var session := _base(&"archer")
	var archer := session.units[0]
	archer.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 4.0)
	archer.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 5.0)
	archer.combat_perks.class_v09 = ClassV09State.make(&"archer", selected)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true, true))
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	session.state.abilities = clock
	check(ClassV09State.valid_for(&"archer", archer.combat_perks.class_v09) and clock.definition(&"unit.root_shot") != null and BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "Archer fixed Root Shot has a valid class clock and snapshot")
	return session


func _shot(session: BattleArmorSession, target: UnitState) -> ClassV09SupportCommand:
	return ClassV09SupportCommand.new(session.units[0].id, target.id, &"unit.root_shot", session.context.get_revision())


func _own_serial(session: BattleArmorSession, serial: int) -> void:
	var clock := session.state.abilities
	clock.serials = [serial, serial]
	clock.ended = [serial - 1, serial]
	check(BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "Root Shot own serial %d has a valid clock" % serial)
	var refill := session._queue.submit(BattleTurnRefill.new(session.living_ids(Faction.Type.PLAYER), session.context.get_revision(), Faction.Type.PLAYER), session.context)
	check(refill.status == ActionReceipt.APPLIED, "Root Shot own serial %d refills actor resources" % serial)


func _paid(receipt: ActionReceipt, actor: UnitState, target: UnitState, ready: int) -> void:
	var used := _events(receipt, &"class_ability_used")
	var controls := _events(receipt, &"control_changed")
	check(receipt.status == ActionReceipt.APPLIED and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get("unit.root_shot", -1) == ready, "Root Shot pays one main and records CD2 ready serial %d" % ready)
	check(used.size() == 1 and used[0].get("actor_unit_id") == actor.id and used[0].get("target_unit_id") == target.id and used[0].get("ready_turn") == ready and controls.size() == 1, "Root Shot publishes paid ability and control events")


func _root_and_expire() -> void:
	var session := _root_fixture()
	var archer := session.units[0]
	var target := session.units[1]
	target.vitals.set_balance(2.0)
	for item: ItemInstance in session.state.get_owner(target.id)._items.values():
		if item.get_definition().armor_max > 0: item.armor_remaining = item.get_definition().armor_max
	var armor_before := ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(target.id)))
	var hp_before := target.vitals.get_hp()
	var mana_before := session.state.abilities.mana
	var receipt := _parity(session, _shot(session, target), ActionReceipt.APPLIED, "Archer Root Shot against full armor")
	_paid(receipt, archer, target, 4)
	check(target.control.entangled_turns == 1 and target.vitals.get_balance() == 4.0 and not target.control.broken_while_entangled, "Root Shot doubles D2 to D4 in effective B10 without break history")
	check(target.vitals.get_hp() == hp_before and ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(target.id))) == armor_before and session.state.abilities.mana == mana_before and _events(receipt, &"attacked").is_empty(), "Root Shot bypasses full armor without HP, attack or mana effects")
	var ended := session._queue.submit(ControlTurnEndCommand.new(target.faction, session.context.get_revision()), session.context)
	check(ended.status == ActionReceipt.APPLIED and target.control.entangled_turns == 0 and target.vitals.get_balance() == 2.0, "target-team end returns unbroken rooted D4 to D2")
	session.close()


func _refresh_and_cooldown() -> void:
	var session := _root_fixture(&"attack:v09_push_shot")
	var archer := session.units[0]
	var target := session.units[1]
	target.vitals.set_balance(2.0)
	_parity(session, _shot(session, target), ActionReceipt.APPLIED, "Root Shot fixed ability works with different selected random skill")
	check(target.vitals.get_balance() == 4.0 and target.control.entangled_turns == 1, "first roots double accumulated disruption")
	for serial: int in [2, 3]:
		_own_serial(session, serial)
		var before := _snapshot(session)
		var refused := _parity(session, _shot(session, target), ActionReceipt.REJECTED, "Root Shot CD2 own serial %d" % serial)
		check(refused.status == ActionReceipt.REJECTED and _snapshot(session) == before and archer.action_resources.get_main_left() == 1, "Root Shot CD2 refuses before main payment at serial %d" % serial)
	_own_serial(session, 4)
	var refreshed := _parity(session, _shot(session, target), ActionReceipt.APPLIED, "Root Shot refreshes existing roots at ready serial four")
	_paid(refreshed, archer, target, 7)
	check(target.control.entangled_turns == 1 and target.vitals.get_balance() == 4.0, "refresh keeps one-turn roots without doubling D again")
	session.close()


func _optional_target_state() -> void:
	for missing: String in ["control", "armor"]:
		var session := _root_fixture()
		var target := session.units[1]
		target.vitals.set_balance(2.0)
		if missing == "control": target.control = null
		else:
			# Без ArmorState owner definitions тоже должны быть без armor capability.
			# Общие item IDs сохраняют одинаковые определения во всех владельцах.
			for owner: ItemOwnerState in session.state.get_owners():
				for definition: ItemDef in owner._definitions.values():
					definition.armor_max = 0
					definition.armor_resistances = {"physical": 0, "fire": 0}
				for item: ItemInstance in owner._items.values(): item.armor_remaining = 0
			target.armor = null
			target.elemental = null
			target.bleeding = null
			target.status_order.clear()
		check(not _snapshot(session).is_empty(), "Root Shot permits optional target " + missing + " in a valid snapshot")
		var receipt := _parity(session, _shot(session, target), ActionReceipt.APPLIED, "Root Shot target without " + missing)
		check(receipt.status == ActionReceipt.APPLIED and target.control != null and target.control.entangled_turns == 1 and target.vitals.get_balance() == 4.0, "Root Shot creates roots with optional target " + missing)
		session.close()


func _admission() -> void:
	for case_name: String in ["immune", "range", "wall", "wrong_class", "wrong_team"]:
		var session := _root_fixture()
		var actor := session.units[0]
		var target := session.units[1]
		match case_name:
			"immune": target.combat_perks.definition.entangle_immune = true
			"range":
				check(session.board.move_unit(target, Vector2i(7, 0)), "Root Shot range fixture moves enemy beyond four")
			"wall": pass
			"wrong_class":
				actor.archetype_id = &"mage"
				actor.combat_perks.class_v09 = ClassV09State.make(&"mage", &"unit.wet")
			"wrong_team": target = session.units[2]
		if case_name == "wall":
			check(session.board.move_unit(target, Vector2i(5, 3)), "Root Shot wall fixture places target behind obstacle")
			session.board.set_terrain(Vector2i(4, 3), TerrainType.Type.WALL)
		var before := _snapshot(session)
		var refused := _parity(session, _shot(session, target), ActionReceipt.REJECTED, "Root Shot admission " + case_name)
		check(refused.status == ActionReceipt.REJECTED and _snapshot(session) == before and actor.action_resources.get_main_left() == 1, "Root Shot refuses " + case_name + " before main/CD payment")
		session.close()


func _callback_prefix() -> void:
	var session := _root_fixture()
	var actor := session.units[0]
	var target := session.units[1]
	target.control = null
	target.vitals.set_balance(2.0)
	var flip := func(_old: float, _after: float) -> void: actor.rules_version = 0
	target.vitals.balance_changed.connect(flip)
	var receipt := session._queue.submit(_shot(session, target), session.context)
	target.vitals.balance_changed.disconnect(flip)
	check(receipt.status == ActionReceipt.FAULTED and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get("unit.root_shot", -1) == 4, "balance callback marker mutation faults after paid main and CD")
	check(target.control != null and target.control.entangled_turns == 1 and target.vitals.get_balance() == 4.0, "callback fault retains created control and D4 actual prefix")
	check(_events(receipt, &"class_ability_used").size() == 1 and _events(receipt, &"control_changed").size() == 1, "callback fault retains paid and control changed prefix events")
	session.close()
	var changed_range := _root_fixture()
	var ranged_actor := changed_range.units[0]
	var rooted_target := changed_range.units[1]
	rooted_target.vitals.set_balance(2.0)
	var shorten := func(_old: float, _after: float) -> void: ranged_actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 1.0)
	rooted_target.vitals.balance_changed.connect(shorten)
	var range_receipt := changed_range._queue.submit(_shot(changed_range, rooted_target), changed_range.context)
	rooted_target.vitals.balance_changed.disconnect(shorten)
	check(range_receipt.status == ActionReceipt.FAULTED, "range input mutation during root write faults")
	check(ranged_actor.action_resources.get_main_left() == 0 and ranged_actor.combat_perks.class_v09.ready_turns.get("unit.root_shot", -1) == 4 and rooted_target.control.entangled_turns == 1 and rooted_target.vitals.get_balance() == 4.0, "range mutation retains completed main, CD and roots prefix")
	check(_events(range_receipt, &"class_ability_used").size() == 1 and _events(range_receipt, &"control_changed").size() == 1, "range mutation retains completed events prefix")
	changed_range.close()


func run() -> void:
	_root_and_expire()
	_refresh_and_cooldown()
	_optional_target_state()
	_admission()
	_callback_prefix()
	print("BALANCE V09 ROOT SHOT RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
