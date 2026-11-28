extends "res://tests/test_balance_v09_fire_arrow.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 CLASS ATTACKS: " + label)


func _skill_fixture(class_id: StringName, skill_id: StringName) -> BattleArmorSession:
	var session := _base(class_id)
	var actor := session.units[0]
	actor.combat_perks.class_v09 = ClassV09State.make(class_id, ClassV09Kit.ability_id(skill_id))
	if class_id == &"fighter":
		actor.combat_perks.uses_bonus_actions = true
		actor.combat_perks.warrior = WarriorKit.make()
	var old_rules := session.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	var skill := ClassV09Kit.definition(skill_id)
	check(skill != null and skill.id == skill_id and skill.profile == AttackRules.ARMOR_PROFILE and skill.cooldown_turns == 1, "registered class skill has armored CD1 definition: " + String(skill_id))
	if skill == null: return session
	definitions.append(skill)
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true))
	clock.serials = [1, 1]; clock.ended = [0, 1]; clock.team = Faction.Type.PLAYER; clock.stage = "active"; clock.mage_allowed = true
	session.state.abilities = clock
	check(ClassV09State.valid_for(class_id, actor.combat_perks.class_v09) and BattleAbilityState.valid(clock.to_dict()) and session.context.get_attack_rules().validate() == &"" and not _snapshot(session).is_empty(), "selected class skill has valid full snapshot: " + String(skill_id))
	return session


func _skill(session: BattleArmorSession, skill_id: StringName) -> AttackCommand:
	return _attack(session, session.units[0], session.units[1], skill_id)


func _assert_paid(session: BattleArmorSession, receipt: ActionReceipt, skill_id: StringName, label: String) -> void:
	var actor := session.units[0]
	var ability_id := String(ClassV09Kit.ability_id(skill_id))
	var event := _attacked(receipt)
	check(receipt.status == ActionReceipt.APPLIED and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get(ability_id, -1) == 3 and event.get("class_ready_turn") == 3, label + " pays one main and stores CD1 serial three")


func _impact_and_position() -> void:
	var crush := _skill_fixture(&"fighter", ClassV09Kit.CRUSH)
	var actor := crush.units[0]
	var target := crush.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	var hit := _parity(crush, _skill(crush, ClassV09Kit.CRUSH), ActionReceipt.APPLIED, "Crush A5−2 I2×2")
	_assert_paid(crush, hit, ClassV09Kit.CRUSH, "Crush")
	check(target.vitals.get_hp() == 47.0 and target.vitals.get_balance() == 4.0 and target.cell == Vector2i(4, 3), "Crush deals physical three and impact four without break")
	crush.close()

	var guarded := _skill_fixture(&"fighter", ClassV09Kit.CRUSH)
	actor = guarded.units[0]; target = guarded.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	target.guard_stance = true
	_parity(guarded, _skill(guarded, ClassV09Kit.CRUSH), ActionReceipt.APPLIED, "Crush through Guard")
	check(target.vitals.get_hp() == 49.0 and target.vitals.get_balance() == 2.0, "Guard reduces Crush damage and doubled impact by two")
	guarded.close()

	var critical := _skill_fixture(&"fighter", ClassV09Kit.CRUSH)
	actor = critical.units[0]; target = critical.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	target.control.entangled_turns = 1
	var crit := _parity(critical, _skill(critical, ClassV09Kit.CRUSH), ActionReceipt.APPLIED, "rooted critical Crush")
	check(target.vitals.get_hp() == 44.0 and target.vitals.get_balance() == 8.0 and _attacked(crit).get("modifiers", {}).get("critical") == true, "critical doubles base three and impact four, roots keep max ten")
	critical.close()
	var crush_range := _skill_fixture(&"fighter", ClassV09Kit.CRUSH)
	check(crush_range.board.move_unit(crush_range.units[1], Vector2i(5, 3)), "Crush range fixture moves target two cells away")
	var before_range := _snapshot(crush_range)
	var refused := _parity(crush_range, _skill(crush_range, ClassV09Kit.CRUSH), ActionReceipt.REJECTED, "Crush requires adjacent target")
	check(refused.status == ActionReceipt.REJECTED and _snapshot(crush_range) == before_range and crush_range.units[0].action_resources.get_main_left() == 1, "nonadjacent Crush refuses before main")
	crush_range.close()

	var thrown := _skill_fixture(&"rogue", ClassV09Kit.THROW)
	actor = thrown.units[0]; target = thrown.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 1.0)
	check(thrown.board.move_unit(target, Vector2i(6, 3)), "Throw target three cells away")
	hit = _parity(thrown, _skill(thrown, ClassV09Kit.THROW), ActionReceipt.APPLIED, "Throw fixed range three")
	_assert_paid(thrown, hit, ClassV09Kit.THROW, "Throw")
	check(target.vitals.get_hp() == 47.0 and target.vitals.get_balance() == 0.0, "Throw A5−2 deals three and no impact despite actor I4")
	thrown.close()

	var rogue_flat := _skill_fixture(&"rogue", ClassV09Kit.THROW)
	check(rogue_flat.board.move_unit(rogue_flat.units[1], Vector2i(6, 3)) and rogue_flat.board.move_unit(rogue_flat.units[2], Vector2i(6, 2)), "Throw ally threatens distant target orthogonally")
	var flat := _parity(rogue_flat, _skill(rogue_flat, ClassV09Kit.THROW), ActionReceipt.APPLIED, "Rogue Throw with allied threat")
	check(rogue_flat.units[1].vitals.get_hp() == 45.0 and _attacked(flat).get("modifiers", {}).get("class_bonus") == 2, "Rogue flat two adds after Throw base three")
	rogue_flat.close()
	var rogue_critical := _skill_fixture(&"rogue", ClassV09Kit.THROW)
	check(rogue_critical.board.move_unit(rogue_critical.units[1], Vector2i(6, 3)) and rogue_critical.board.move_unit(rogue_critical.units[2], Vector2i(6, 2)), "critical Throw fixture has another friendly threat")
	rogue_critical.units[1].control.entangled_turns = 1
	var critical_flat := _parity(rogue_critical, _skill(rogue_critical, ClassV09Kit.THROW), ActionReceipt.APPLIED, "critical Throw with Rogue flat bonus")
	check(rogue_critical.units[1].vitals.get_hp() == 42.0 and _attacked(critical_flat).get("modifiers", {}).get("critical") == true and _attacked(critical_flat).get("modifiers", {}).get("class_bonus") == 2, "critical doubles Throw base three then adds Rogue flat two once")
	rogue_critical.close()

	var long := _skill_fixture(&"archer", ClassV09Kit.LONG_SHOT)
	actor = long.units[0]; target = long.units[1]
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 1.0)
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	check(long.board.move_unit(target, Vector2i(7, 3)), "Long Shot target four cells away")
	hit = _parity(long, _skill(long, ClassV09Kit.LONG_SHOT), ActionReceipt.APPLIED, "Long Shot ordinary range plus three")
	_assert_paid(long, hit, ClassV09Kit.LONG_SHOT, "Long Shot")
	check(target.vitals.get_hp() == 47.0 and target.vitals.get_balance() == 2.0 and _attacked(hit).get("modifiers", {}).get("class_bonus") == 0, "Long Shot A5−2 has normal impact and no ordinary Archer flat one")
	long.close()

	var ordinary := _skill_fixture(&"archer", ClassV09Kit.LONG_SHOT)
	hit = _parity(ordinary, _attack(ordinary, ordinary.units[0], ordinary.units[1]), ActionReceipt.APPLIED, "Archer ordinary attack alongside Long Shot")
	check(ordinary.units[1].vitals.get_hp() == 44.0 and _attacked(hit).get("modifiers", {}).get("class_bonus") == 1, "only ordinary Archer ID gains stationary flat one")
	ordinary.close()

	var pushed := _skill_fixture(&"archer", ClassV09Kit.PUSH_SHOT)
	actor = pushed.units[0]; target = pushed.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 1.0)
	hit = _parity(pushed, _skill(pushed, ClassV09Kit.PUSH_SHOT), ActionReceipt.APPLIED, "Push Shot minimum impact three")
	_assert_paid(pushed, hit, ClassV09Kit.PUSH_SHOT, "Push Shot")
	check(target.vitals.get_hp() == 47.0 and target.vitals.get_balance() == 3.0 and target.cell == Vector2i(4, 3), "Push Shot A5−2 deals three, I minimum three without break")
	pushed.close()

	var push_crit := _skill_fixture(&"archer", ClassV09Kit.PUSH_SHOT)
	target = push_crit.units[1]
	target.control.entangled_turns = 1
	target.guard_stance = true
	hit = _parity(push_crit, _skill(push_crit, ClassV09Kit.PUSH_SHOT), ActionReceipt.APPLIED, "rooted critical guarded Push Shot")
	check(target.vitals.get_hp() == 46.0 and target.vitals.get_balance() == 4.0 and _attacked(hit).get("modifiers", {}).get("critical") == true, "critical base six and I six lose Guard two after doubling")
	push_crit.close()


func _poison_blade() -> void:
	for case_name: String in ["flesh", "full_armor", "natural_pierce", "shield", "lethal", "collision"]:
		var session := _skill_fixture(&"rogue", ClassV09Kit.POISON_BLADE)
		var target := session.units[1]
		if case_name == "flesh": session.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
		if case_name == "full_armor":
			for item: ItemInstance in session.state.get_owner(target.id)._items.values(): item.armor_remaining = item.get_definition().armor_max
		if case_name == "natural_pierce":
			for item: ItemInstance in session.state.get_owner(target.id)._items.values(): item.armor_remaining = 5 if item.get_definition().id == &"armor_coat" else 0
		if case_name in ["shield", "collision"]:
			var added := BalanceV09Protection.add_shield(BalanceV09Protection.make(), session.state.abilities.serials[target.faction])
			check(added.get("reason", &"invalid") == &"", "Poison Blade shield fixture has valid layer")
			if added.get("reason", &"invalid") == &"": target.armor.protection_v09 = added["after"]
		if case_name == "lethal": target.vitals.set_hp(3.0)
		if case_name == "collision":
			target.vitals.set_balance(3.0)
			session.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
			session.board.set_terrain(Vector2i(5, 3), TerrainType.Type.WALL)
		var receipt := _parity(session, _skill(session, ClassV09Kit.POISON_BLADE), ActionReceipt.APPLIED, "Poison Blade " + case_name)
		_assert_paid(session, receipt, ClassV09Kit.POISON_BLADE, "Poison Blade " + case_name)
		var expected_hp := 45.0 if case_name == "flesh" else 49.0 if case_name == "natural_pierce" else 0.0 if case_name == "lethal" else 50.0 if case_name in ["full_armor", "shield"] else 48.0
		var expected_poison := 2 if case_name in ["flesh", "natural_pierce"] else 0
		check(target.vitals.get_hp() == expected_hp and target.elemental.poison_queue.size() == expected_poison and target.elemental.poison_stacks == expected_poison, "Poison Blade %s: HP %s/%s, poison %d/%d" % [case_name, str(target.vitals.get_hp()), str(expected_hp), target.elemental.poison_queue.size(), expected_poison])
		if case_name == "flesh": check(target.vitals.get_balance() == 2.0, "Poison Blade keeps ordinary impact alongside one direct hit")
		if expected_poison == 2:
			check(target.status_order == ["poison"] and target.elemental.poison_queue[0].numerator == 1 and target.elemental.poison_queue[1].numerator == 1, "Poison Blade adds two separate strength-one stacks after direct HP")
		if case_name == "natural_pierce": check(_armor(session) == 1, "natural piercing consumes four of five armor with one direct HP")
		if case_name == "shield": check(target.armor.protection_v09.shield_layers.is_empty(), "five-point shield absorbs full Poison Blade hit")
		if case_name == "collision": check(_events(receipt, &"push_blocked").size() == 1 and target.armor.protection_v09.shield_layers.is_empty() and target.elemental.poison_queue.is_empty(), "shield absorbs direct hit, then wall collision reaches HP without qualifying for poison")
		session.close()


func _admission_and_cooldown() -> void:
	var session := _skill_fixture(&"rogue", ClassV09Kit.THROW)
	var actor := session.units[0]
	var target := session.units[1]
	var first := _parity(session, _skill(session, ClassV09Kit.THROW), ActionReceipt.APPLIED, "Throw serial one")
	_assert_paid(session, first, ClassV09Kit.THROW, "Throw serial one")
	var clock := session.state.abilities
	clock.serials = [2, 2]; clock.ended = [1, 2]
	var refill := session._queue.submit(BattleTurnRefill.new([actor.id], session.context.get_revision(), Faction.Type.PLAYER), session.context)
	check(refill.status == ActionReceipt.APPLIED and BattleAbilityState.valid(clock.to_dict()), "Throw next own turn refills main")
	var before := _snapshot(session)
	var rejected := _parity(session, _skill(session, ClassV09Kit.THROW), ActionReceipt.REJECTED, "Throw CD1 serial two")
	check(rejected.status == ActionReceipt.REJECTED and _snapshot(session) == before and actor.action_resources.get_main_left() == 1, "Throw cooldown refusal preserves payment and state")
	clock.serials = [3, 3]; clock.ended = [2, 3]
	var ready := _parity(session, _skill(session, ClassV09Kit.THROW), ActionReceipt.APPLIED, "Throw ready at serial three")
	check(ready.status == ActionReceipt.APPLIED and actor.combat_perks.class_v09.ready_turns["attack:v09_throw"] == 5 and target.vitals.get_hp() == 44.0, "Throw resumes at serial three with fresh CD1")
	session.close()

	var unselected := _skill_fixture(&"fighter", ClassV09Kit.CRUSH)
	var fighter := unselected.units[0]
	fighter.combat_perks.class_v09 = ClassV09State.make(&"fighter", &"attack:v09_sweep")
	before = _snapshot(unselected)
	rejected = _parity(unselected, _skill(unselected, ClassV09Kit.CRUSH), ActionReceipt.REJECTED, "unselected Fighter Crush")
	check(rejected.status == ActionReceipt.REJECTED and _snapshot(unselected) == before and fighter.action_resources.get_main_left() == 1, "unselected class skill refuses before main")
	unselected.close()

	var clamped := _skill_fixture(&"rogue", ClassV09Kit.THROW)
	clamped.units[0].stats.set_base_value(StatTypes.StatType.STRENGTH, 0.0)
	var zero := _parity(clamped, _skill(clamped, ClassV09Kit.THROW), ActionReceipt.APPLIED, "Throw negative base clamps to zero")
	check(zero.status == ActionReceipt.APPLIED and clamped.units[1].vitals.get_hp() == 50.0 and clamped.units[1].vitals.get_balance() == 0.0, "A0−2 creates no damage or impact")
	clamped.close()


func _callback_and_input_boundaries() -> void:
	var poisoned := _skill_fixture(&"rogue", ClassV09Kit.POISON_BLADE)
	var poison_actor := poisoned.units[0]
	var poison_target := poisoned.units[1]
	var flip := func() -> void: poison_actor.rules_version = 0
	poison_target.elemental.changed.connect(flip)
	var fault := poisoned._queue.submit(_skill(poisoned, ClassV09Kit.POISON_BLADE), poisoned.context)
	poison_target.elemental.changed.disconnect(flip)
	check(fault.status == ActionReceipt.FAULTED and poison_target.vitals.get_hp() == 45.0 and poison_target.elemental.poison_queue.size() == 2 and poison_target.status_order == ["poison"], "poison callback fault retains direct HP hit and both FIFO stacks")
	check(poison_actor.action_resources.get_main_left() == 0 and poison_actor.combat_perks.class_v09.ready_turns["attack:v09_poison_blade"] == 3 and _events(fault, &"attacked").size() == 1 and _events(fault, &"elemental_changed").size() == 1, "poison callback fault retains paid main/CD and actual hit/status event prefix")
	poisoned.close()

	for impact: float in [1.5, float(ArmorRuntime.MAX_EXACT_HP)]:
		var crush := _skill_fixture(&"fighter", ClassV09Kit.CRUSH)
		var actor := crush.units[0]
		actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, impact)
		var before := _snapshot(crush)
		check(not before.is_empty(), "fractional or large Crush impact retains a valid baseline snapshot: " + str(impact))
		var rng_before := crush.context.get_rng().to_dict().duplicate(true)
		var counters_before := crush.context.simulation_counters()
		var revision_before := crush.context.get_revision()
		var rejected := _parity(crush, _skill(crush, ClassV09Kit.CRUSH), ActionReceipt.REJECTED, "Crush invalid doubled impact " + str(impact))
		check(rejected.status == ActionReceipt.REJECTED and _snapshot(crush) == before and crush.context.get_rng().to_dict() == rng_before and crush.context.simulation_counters() == counters_before and crush.context.get_revision() == revision_before and actor.action_resources.get_main_left() == 1, "Crush invalid impact refuses before cost and mutation: " + str(impact))
		crush.close()

	var no_control := _skill_fixture(&"rogue", ClassV09Kit.THROW)
	no_control.units[1].control = null
	check(not _snapshot(no_control).is_empty(), "Throw target without optional ControlState has valid snapshot")
	var thrown := _parity(no_control, _skill(no_control, ClassV09Kit.THROW), ActionReceipt.APPLIED, "Throw at target without ControlState")
	check(thrown.status == ActionReceipt.APPLIED and no_control.units[1].vitals.get_hp() == 47.0 and no_control.units[1].vitals.get_balance() == 0.0, "Throw reaches control-less target and keeps zero impact")
	no_control.close()


func _poison_capacity_prefix() -> void:
	var session := _skill_fixture(&"rogue", ClassV09Kit.POISON_BLADE)
	var actor := session.units[0]
	var target := session.units[1]
	var source := DamageSource.new(&"attack", 0, actor.cell, actor.id, actor.id)
	var filled := ElementalRules.transition_for(target, &"poison", 1, source.to_dict(), true, 10.0, 1, StatusContributions.MAX_RECORDS - 1)
	check(filled.reason == &"", "poison capacity fixture fits one below record limit")
	if filled.reason != &"": session.close(); return
	target.elemental = ElementalState.from_dict(filled.after)
	target.status_order.assign(["poison"])
	check(not _snapshot(session).is_empty(), "near-capacity poison is a valid full snapshot")
	var before := target.elemental.to_dict()
	var receipt := session._queue.submit(_skill(session, ClassV09Kit.POISON_BLADE), session.context)
	check(receipt.status == ActionReceipt.FAULTED and receipt.reason == &"balance/overflow", "mandatory poison child reports exhausted capacity")
	check(target.vitals.get_hp() == 45.0 and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns["attack:v09_poison_blade"] == 3, "capacity fault preserves completed direct hit and main/CD payment")
	check(target.elemental.to_dict() == before and _events(receipt, &"elemental_changed").is_empty(), "two-stack append is atomic at capacity, no partial new stack or status event")
	check(not _snapshot(session).is_empty() and _events(receipt, &"attacked").size() == 1, "capacity fault retains valid actual prefix")
	session.close()


func run() -> void:
	_impact_and_position()
	_poison_blade()
	_admission_and_cooldown()
	_callback_and_input_boundaries()
	_poison_capacity_prefix()
	print("BALANCE V09 CLASS ATTACKS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
