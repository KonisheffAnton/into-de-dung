extends "res://tests/test_balance_v09_class_series.gd"

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 SERIES EDGES: " + label)

func _cascade_and_death() -> void:
	for lethal: bool in [false, true]:
		var session := _series_fixture(ClassV09Kit.SWEEP)
		var first := session.units[1]
		var second := session.units[3]
		if lethal: first.vitals.set_hp(2.0)
		else:
			first.control.entangled_turns = 1
			first.vitals.set_balance(9.0)
		var receipt := _parity(session, _series(session, ClassV09Kit.SWEEP, [first, second]), ActionReceipt.APPLIED, "series drains first target push/death before second")
		var hits := _events(receipt, &"attacked")
		check(hits.size() == 2 and second.vitals.get_hp() == 47.0, "second selected enemy receives a full hit after first cascade")
		var consequence := _events(receipt, &"died" if lethal else &"control_changed")
		check(not consequence.is_empty() and hits.size() == 2 and consequence[-1].event_seq < hits[1].event_seq, "death or unroot completes before second attacked event")
		if not lethal: check(first.cell == Vector2i(5, 3) and first.control.entangled_turns == 0 and first.vitals.get_hp() == 44.0, "critical first hit pushes and clears roots before independent second hit")
		else: check(not first.is_alive(), "dead first target is not hit again or replaced")
		session.close()

func _counter_after_whole_series() -> void:
	var session := _series_fixture(ClassV09Kit.SWEEP)
	var actor := session.units[0]
	for target: UnitState in _two_targets(session):
		target.combat_perks.definition.counterattack = true
		target.combat_perks.mode = CombatPerksState.Mode.COUNTERATTACK
		target.guard_stance = true
		target.move_points_left = 4.0
	actor.combat_perks.definition.counterattack = true
	actor.combat_perks.mode = CombatPerksState.Mode.COUNTERATTACK
	var receipt := _parity(session, _series(session, ClassV09Kit.SWEEP, _two_targets(session)), ActionReceipt.APPLIED, "both original targets can counter only after complete series")
	var attacks := _events(receipt, &"attacked")
	var counters := _events(receipt, &"counterattacked")
	check(attacks.size() == 2 and counters.size() == 2 and counters[0].event_seq > attacks[1].event_seq and counters[1].event_seq > counters[0].event_seq, "each attacked defender answers once after both hits in selected order")
	check(actor.vitals.get_hp() == 40.0 and actor.move_points_left == 4.0 and session.units[1].move_points_left == 2.0 and session.units[3].move_points_left == 2.0, "two counter responses spend defenders move2 each with no recursive counter chain")
	session.close()

func _internal_and_fault_prefix() -> void:
	var session := _series_fixture(ClassV09Kit.VOLLEY)
	var command := _series(session, ClassV09Kit.VOLLEY, _two_targets(session))
	var copied := command.copy_for_queue() as AttackCommand
	var leaked := copied.get_series_target_ids()
	leaked.clear()
	check(command.get_series_target_ids().size() == 2 and copied.get_series_target_ids().size() == 2, "series copied selection and getter do not alias")
	var before := _snapshot(session)
	var refused := session._queue.submit(command.series_followup(session.context, session.units[3].id), session.context)
	check(refused.status == ActionReceipt.REJECTED and refused.reason == &"class/internal_series" and _snapshot(session) == before, "external free series continuation is refused before payment")
	var forged := command.copy_for_queue() as AttackCommand
	forged._application_group = 1
	var forged_receipt := session._queue.submit(forged, session.context)
	check(forged_receipt.status == ActionReceipt.REJECTED and forged_receipt.reason == &"attack/invalid_group" and _snapshot(session) == before, "external application group override is refused without mutation")
	var actor := session.units[0]
	var first := session.units[1]
	var sabotage := func(_old: float, _after: float) -> void: actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 99.0)
	first.vitals.hp_changed.connect(sabotage)
	var receipt := session._queue.submit(command, session.context)
	first.vitals.hp_changed.disconnect(sabotage)
	check(receipt.status == ActionReceipt.FAULTED and first.vitals.get_hp() == 47.0 and session.units[3].vitals.get_hp() == 50.0, "first hit callback fault retains first HP prefix and prevents second")
	check(actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get("attack:v09_volley") == 4 and _events(receipt, &"attacked").size() == 1 and _events(receipt, &"counterattacked").is_empty(), "fault retains one main/CD with no continuation or counters")
	session.close()

func _height_and_stale_selection() -> void:
	for changed_height: bool in [false, true]:
		var session := _series_fixture(ClassV09Kit.VOLLEY)
		var command := _series(session, ClassV09Kit.VOLLEY, _two_targets(session))
		if changed_height: session.board.set_height_steps(session.units[3].cell, 2)
		else: check(session.board.move_unit(session.units[3], Vector2i(6, 3)), "stale selection target moves after selection")
		var before := _snapshot(session)
		var receipt := _parity(session, command, ActionReceipt.REJECTED, "range-height and initial selected cells remain strict")
		check(_snapshot(session) == before and session.units[0].action_resources.get_main_left() == 1 and receipt.status == ActionReceipt.REJECTED, "height or stale selection refuses entire series without payment")
		session.close()

func _raised_budget_on_ordinary_series() -> void:
	var session := _series_fixture(ClassV09Kit.SWEEP)
	var actor := session.units[0]
	var target := session.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	var definition := ItemDef.new()
	definition.id = &"v09_test_series_weapon"
	definition.equipment_perks = [&"extra_attack"]
	var item := session.state.get_owner(actor.id).create_item(definition)
	actor.armor.in_battle = false
	check(item != null and session.state.get_equipment(actor.id).equip(EquipmentState.EquipSlot.WEAPON, item), "ordinary series fixture equips one extra attack")
	actor.armor.in_battle = true
	target.armor.protection_v09 = BalanceV09Protection.activate(BalanceV09Protection.make(), 1).after
	var receipt := _parity(session, _attack(session, actor, target), ActionReceipt.APPLIED, "Raise6 spans an ordinary two-hit application")
	check(_events(receipt, &"attacked").size() == 2 and target.armor.protection_v09.raised.remaining == 0 and target.vitals.get_hp() == 46.0, "Raise absorbs five from first hit and one from second, leaving four HP damage")
	session.close()

func run() -> void:
	_cascade_and_death()
	_counter_after_whole_series()
	_internal_and_fault_prefix()
	_height_and_stale_selection()
	_raised_budget_on_ordinary_series()
	print("BALANCE V09 SERIES EDGES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
