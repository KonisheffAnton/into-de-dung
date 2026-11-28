extends "res://tests/test_balance_v09_fire_arrow.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 CLASS SERIES: " + label)


func _series_fixture(id: StringName) -> BattleArmorSession:
	var class_id: StringName = &"fighter" if id == ClassV09Kit.SWEEP else &"archer"
	var session := _base(class_id)
	var actor := session.units[0]
	actor.combat_perks.class_v09 = ClassV09State.make(class_id, ClassV09Kit.ability_id(id))
	if class_id == &"fighter":
		actor.combat_perks.uses_bonus_actions = true
		actor.combat_perks.warrior = WarriorKit.make()
	actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 5.0)
	actor.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 2.0)
	var old_rules := session.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	definitions.append(ClassV09Kit.definition(id))
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true, true))
	clock.serials = [1, 1]; clock.ended = [0, 1]; clock.team = Faction.Type.PLAYER; clock.stage = "active"; clock.mage_allowed = true
	session.state.abilities = clock
	check(session.board.move_unit(session.units[5], Vector2i(7, 0)), "series fixture parks unrelated enemy outside surround geometry")
	if id == ClassV09Kit.VOLLEY:
		check(session.board.move_unit(session.units[3], Vector2i(5, 3)), "Volley fixture places two side-adjacent enemies along range-two line")
	check(ClassV09State.valid_for(class_id, actor.combat_perks.class_v09) and session.context.get_attack_rules().validate() == &"" and BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "series fixture has valid selected class, rules, clock and snapshot")
	return session


func _series(session: BattleArmorSession, id: StringName, targets: Array[UnitState]) -> AttackCommand:
	return AttackCommand.series(session.units[0], targets, id, session.context.get_revision())


func _two_targets(session: BattleArmorSession) -> Array[UnitState]:
	return [session.units[1], session.units[3]]


func _two_hit_event(receipt: ActionReceipt, actor: UnitState, targets: Array[UnitState], id: StringName) -> void:
	var attacks := _events(receipt, &"attacked")
	var ids: Array[int] = [targets[0].id, targets[1].id]
	check(attacks.size() == 2, "series emits exactly two attacked events: " + String(id))
	if attacks.size() != 2: return
	check(attacks[0].get("target_unit_id") == ids[0] and attacks[1].get("target_unit_id") == ids[1] and attacks[0].get("series_targets") == ids and attacks[1].get("series_targets") == ids and attacks[0].get("series_index") == 0 and attacks[1].get("series_index") == 1, "series events preserve selected order and indices: " + String(id))
	check(attacks[0].get("main_cost") == 1 and attacks[1].get("main_cost") == 0 and attacks[0].get("class_ready_turn") == 4 and not attacks[1].has("class_ready_turn"), "series pays main/CD only on first hit: " + String(id))
	check(actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get(String(ClassV09Kit.ability_id(id)), -1) == 4, "series actor stores one CD2 payment: " + String(id))


func _two_hits_and_single() -> void:
	for id: StringName in [ClassV09Kit.SWEEP, ClassV09Kit.VOLLEY]:
		var session := _series_fixture(id)
		var actor := session.units[0]
		var targets := _two_targets(session)
		var command := _series(session, id, targets)
		check(command.get_series_target_ids() == [targets[0].id, targets[1].id], "series constructor retains ordered target IDs: " + String(id))
		var receipt := _parity(session, command, ActionReceipt.APPLIED, "two-target " + String(id))
		_two_hit_event(receipt, actor, targets, id)
		check(targets[0].vitals.get_hp() == 47.0 and targets[1].vitals.get_hp() == 47.0, "both series hits use A5 minus two with no duplicate damage: " + String(id))
		var expected_impact := 1.0 if id == ClassV09Kit.SWEEP else 0.0
		check(targets[0].vitals.get_balance() == expected_impact and targets[1].vitals.get_balance() == expected_impact, "both series hits use fixed impact: " + String(id))
		session.close()

		var single := _series_fixture(id)
		var target := single.units[1]
		var one := _parity(single, _attack(single, single.units[0], target, id), ActionReceipt.APPLIED, "normal single-target constructor for " + String(id))
		check(_events(one, &"attacked").size() == 1 and target.vitals.get_hp() == 47.0 and single.units[0].action_resources.get_main_left() == 0 and single.units[0].combat_perks.class_v09.ready_turns.get(String(ClassV09Kit.ability_id(id)), -1) == 4, "normal constructor remains a one-hit paid class skill: " + String(id))
		single.close()


func _critical_first_only() -> void:
	for id: StringName in [ClassV09Kit.SWEEP, ClassV09Kit.VOLLEY]:
		var session := _series_fixture(id)
		var first := session.units[1]
		var second := session.units[3]
		first.control.entangled_turns = 1
		var receipt := _parity(session, _series(session, id, _two_targets(session)), ActionReceipt.APPLIED, "series rooted first target critical " + String(id))
		var attacks := _events(receipt, &"attacked")
		check(first.vitals.get_hp() == 44.0 and second.vitals.get_hp() == 47.0 and attacks.size() == 2 and attacks[0].get("modifiers", {}).get("critical") == true and attacks[1].get("modifiers", {}).get("critical") == false, "first hit crit doubles base three; second hit remains normal: " + String(id))
		check(first.vitals.get_balance() == (2.0 if id == ClassV09Kit.SWEEP else 0.0) and second.vitals.get_balance() == (1.0 if id == ClassV09Kit.SWEEP else 0.0), "critical doubles Sweep I1 only on rooted first target; Volley stays I0")
		session.close()


func _admission_and_cooldown() -> void:
	for id: StringName in [ClassV09Kit.SWEEP, ClassV09Kit.VOLLEY]:
		for case_name: String in ["duplicate", "three", "friendly", "range", "wrong_class"]:
			var session := _series_fixture(id)
			var actor := session.units[0]
			var targets := _two_targets(session)
			match case_name:
				"duplicate": targets = [session.units[1], session.units[1]]
				"three": targets = [session.units[1], session.units[3], session.units[5]]
				"friendly": targets = [session.units[1], session.units[2]]
				"range": check(session.board.move_unit(session.units[3], Vector2i(7, 3)), "series range fixture places second target beyond reach")
				"wrong_class":
					actor.archetype_id = &"rogue"
					actor.combat_perks.warrior.clear()
					actor.combat_perks.uses_bonus_actions = false
					actor.combat_perks.class_v09 = ClassV09State.make(&"rogue", &"attack:v09_throw")
			var before := _snapshot(session)
			var refused := _parity(session, _series(session, id, targets), ActionReceipt.REJECTED, "series admission " + case_name + " " + String(id))
			check(refused.status == ActionReceipt.REJECTED and _snapshot(session) == before and actor.action_resources.get_main_left() == 1, "series refuses " + case_name + " before main or cooldown payment: " + String(id))
			session.close()

		var paid := _series_fixture(id)
		_parity(paid, _series(paid, id, _two_targets(paid)), ActionReceipt.APPLIED, "series first use for cooldown " + String(id))
		for serial: int in [2, 3]:
			var clock := paid.state.abilities
			clock.serials = [serial, serial]; clock.ended = [serial - 1, serial]
			var refill := paid._queue.submit(BattleTurnRefill.new([paid.units[0].id], paid.context.get_revision(), Faction.Type.PLAYER), paid.context)
			check(refill.status == ActionReceipt.APPLIED and paid.units[0].action_resources.get_main_left() == 1, "series cooldown fixture refills own serial %d" % serial)
			var before := _snapshot(paid)
			var refused := _parity(paid, _series(paid, id, _two_targets(paid)), ActionReceipt.REJECTED, "series CD2 own serial %d %s" % [serial, String(id)])
			check(refused.status == ActionReceipt.REJECTED and _snapshot(paid) == before and paid.units[0].action_resources.get_main_left() == 1, "series CD2 refuses at serial %d without payment" % serial)
		paid.close()


func _volley_line_of_sight() -> void:
	for case_name: String in ["rear_first", "clear_gap", "wall", "third_blocker"]:
		var session := _series_fixture(ClassV09Kit.VOLLEY)
		var targets := _two_targets(session)
		if case_name == "rear_first": targets.reverse()
		else:
			check(session.board.move_unit(session.units[3], Vector2i(6, 3)) and session.board.move_unit(session.units[1], Vector2i(5, 3)), "Volley blocker fixture places aligned adjacent targets beyond first step")
			session.units[0].stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 3.0)
			if case_name == "wall": session.board.set_terrain(Vector2i(4, 3), TerrainType.Type.WALL)
			elif case_name == "third_blocker": check(session.board.move_unit(session.units[5], Vector2i(4, 3)), "Volley nonselected third unit blocks line of sight")
		var before := _snapshot(session)
		var expected := ActionReceipt.APPLIED if case_name in ["rear_first", "clear_gap"] else ActionReceipt.REJECTED
		var receipt := _parity(session, _series(session, ClassV09Kit.VOLLEY, targets), expected, "Volley line of sight " + case_name)
		if expected == ActionReceipt.APPLIED:
			_two_hit_event(receipt, session.units[0], targets, ClassV09Kit.VOLLEY)
			check(targets[0].vitals.get_hp() == 47.0 and targets[1].vitals.get_hp() == 47.0, "Volley rear-first target order ignores selected other target as line-of-sight blocker")
		else: check(receipt.status == ActionReceipt.REJECTED and receipt.reason == &"attack/line_blocked" and _snapshot(session) == before and session.units[0].action_resources.get_main_left() == 1, "Volley wall or unselected blocker refuses specifically for blocked LOS before payment")
		session.close()


func run() -> void:
	_two_hits_and_single()
	_critical_first_only()
	_admission_and_cooldown()
	_volley_line_of_sight()
	print("BALANCE V09 CLASS SERIES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
