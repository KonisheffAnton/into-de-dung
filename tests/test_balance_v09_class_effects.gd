extends "res://tests/test_balance_v09_class_passives.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 CLASS EFFECTS: " + label)


func _catalog(session: BattleArmorSession, serials: Array[int], ended: Array[int], team: Faction.Type) -> void:
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true, true))
	if clock.definition(&"unit.cover") == null:
		clock.catalog.append(BalanceV09CoverRules.definition())
		clock.catalog.sort_custom(func(a: AbilityDefinition, b: AbilityDefinition) -> bool: return String(a.ability_id) < String(b.ability_id))
	clock.serials.assign(serials)
	clock.ended.assign(ended)
	clock.team = team
	clock.stage = "active"
	clock.mage_allowed = team == Faction.Type.PLAYER
	session.state.abilities = clock
	check(BattleAbilityState.valid(clock.to_dict()), "effect fixture ability catalog and clock valid")


func _effect_fixture(class_id: StringName, chosen: StringName) -> BattleArmorSession:
	var session := _base(class_id)
	var actor := session.units[0]
	actor.combat_perks.class_v09 = ClassV09State.make(class_id, chosen)
	_catalog(session, [1, 1], [0, 1], Faction.Type.PLAYER)
	check(ClassV09State.valid_for(class_id, actor.combat_perks.class_v09) and not _snapshot(session).is_empty(), "selected effect class has valid full snapshot")
	return session


func _command(session: BattleArmorSession, actor: UnitState, target: UnitState, ability_id: StringName) -> ClassV09EffectCommand:
	return ClassV09EffectCommand.new(actor.id, target.id, ability_id, session.context.get_revision())


func _assert_paid(session: BattleArmorSession, receipt: ActionReceipt, actor: UnitState, ability_id: StringName, target_count: int) -> void:
	var used := _events(receipt, &"class_ability_used")
	var changed := _events(receipt, &"class_effects_changed")
	check(receipt.status == ActionReceipt.APPLIED and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns.get(String(ability_id), -1) == 4, "effect pays one actor main and CD2 until own serial four: " + String(ability_id))
	check(used.size() == 1 and used[0].get("ready_turn") == 4 and changed.size() == target_count, "effect publishes one paid event and one change per target: " + String(ability_id))


func _blind_command_and_admission() -> void:
	var session := _effect_fixture(&"rogue", &"unit.blind")
	var actor := session.units[0]
	var enemy := session.units[1]
	enemy.control = null
	enemy.combat_perks = null
	check(not _snapshot(session).is_empty(), "Blind recipient needs neither ControlState nor CombatPerksState")
	var hp_before := enemy.vitals.get_hp()
	var receipt := _parity(session, _command(session, actor, enemy, &"unit.blind"), ActionReceipt.APPLIED, "Rogue Blind adjacent enemy")
	_assert_paid(session, receipt, actor, &"unit.blind", 1)
	check(ClassV09Effects.blinded(enemy.class_effects_v09) and enemy.class_effects_v09 == [{"kind": "blind", "caster_id": actor.id, "team": Faction.Type.PLAYER, "expires_turn": 2}] and enemy.vitals.get_hp() == hp_before and enemy.vitals.get_balance() == 0.0, "Blind records caster/team/expiry without HP or impact")
	actor.action_resources._set_for_refill(1, 0)
	var before := _snapshot(session)
	var repeated := _parity(session, _command(session, actor, enemy, &"unit.blind"), ActionReceipt.REJECTED, "Blind same own serial cooldown")
	check(repeated.status == ActionReceipt.REJECTED and _snapshot(session) == before and actor.action_resources.get_main_left() == 1, "Blind CD2 rejects before second main payment")
	session.close()

	for case_name: String in ["ally", "range", "unselected"]:
		var chosen: StringName = &"attack:v09_throw" if case_name == "unselected" else &"unit.blind"
		var refused_session := _effect_fixture(&"rogue", chosen)
		var rogue := refused_session.units[0]
		var target: UnitState = refused_session.units[2] if case_name == "ally" else refused_session.units[1]
		if case_name == "range": check(refused_session.board.move_unit(target, Vector2i(5, 3)), "Blind range fixture places enemy two cells away")
		before = _snapshot(refused_session)
		var rejected := _parity(refused_session, _command(refused_session, rogue, target, &"unit.blind"), ActionReceipt.REJECTED, "Blind admission " + case_name)
		check(rejected.status == ActionReceipt.REJECTED and _snapshot(refused_session) == before and rogue.action_resources.get_main_left() == 1, "Blind refuses ally/range/unselected without payment: " + case_name)
		refused_session.close()


func _fortify_geometry_and_impact() -> void:
	var session := _effect_fixture(&"shieldbearer", &"unit.fortify")
	var shield := session.units[0]
	var orthogonal := session.units[2]
	var diagonal := session.units[4]
	check(session.board.move_unit(orthogonal, Vector2i(3, 2)) and session.board.move_unit(diagonal, Vector2i(2, 4)), "Fortify fixture separates orthogonal and diagonal allies")
	var receipt := _parity(session, _command(session, shield, shield, &"unit.fortify"), ActionReceipt.APPLIED, "Shieldbearer Fortify self and adjacent ally")
	_assert_paid(session, receipt, shield, &"unit.fortify", 2)
	check(shield.class_effects_v09.size() == 1 and orthogonal.class_effects_v09.size() == 1 and diagonal.class_effects_v09.is_empty() and session.units[1].class_effects_v09.is_empty() and session.units[3].class_effects_v09.is_empty(), "Fortify reaches living self and orthogonal allies only")
	check(ClassV09Effects.impact_reduction(shield.class_effects_v09) == 2 and ClassV09Effects.impact_reduction(orthogonal.class_effects_v09) == 2, "each Fortify layer subtracts two incoming impact")
	orthogonal.archetype_id = &"shieldbearer"
	orthogonal.combat_perks = CombatPerksState.new()
	orthogonal.combat_perks.class_v09 = ClassV09State.make(&"shieldbearer", &"unit.fortify")
	orthogonal.action_resources._set_for_refill(1, 0)
	var second := _parity(session, _command(session, orthogonal, orthogonal, &"unit.fortify"), ActionReceipt.APPLIED, "second Shieldbearer Fortify overlaps first")
	_assert_paid(session, second, orthogonal, &"unit.fortify", 2)
	check(shield.class_effects_v09.size() == 2 and orthogonal.class_effects_v09.size() == 2 and ClassV09Effects.impact_reduction(shield.class_effects_v09) == 4, "two distinct caster layers stack additively")
	var clock := session.state.abilities
	clock.serials = [1, 2]; clock.ended = [1, 1]; clock.team = Faction.Type.ENEMY; clock.mage_allowed = false
	var attacker := session.units[1]
	check(session.board.move_unit(session.units[3], Vector2i(7, 0)), "Fortify impact fixture removes unrelated surround bonus")
	attacker.stats.set_base_value(StatTypes.StatType.STRENGTH, 1.0)
	attacker.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 5.0)
	var hit := _parity(session, _attack(session, attacker, shield), ActionReceipt.APPLIED, "two Fortify layers absorb four of five impact")
	check(hit.status == ActionReceipt.APPLIED and shield.vitals.get_balance() == 1.0 and shield.vitals.get_hp() == 49.0, "Fortify subtracts four impact while ordinary physical HP remains one")
	session.close()

	var refused_session := _effect_fixture(&"shieldbearer", &"unit.fortify")
	var actor := refused_session.units[0]
	var before := _snapshot(refused_session)
	var rejected := _parity(refused_session, _command(refused_session, actor, refused_session.units[2], &"unit.fortify"), ActionReceipt.REJECTED, "Fortify target must be caster")
	check(rejected.status == ActionReceipt.REJECTED and _snapshot(refused_session) == before and actor.action_resources.get_main_left() == 1, "Fortify ally target refuses before main payment")
	refused_session.close()


func _blind_reaction_gates() -> void:
	for mode: String in ["opportunity", "counter", "cover"]:
		var session := _fixture()
		var shield := session.units[0]
		var rogue := session.units[1]
		rogue.archetype_id = &"rogue"
		rogue.combat_perks = CombatPerksState.new()
		rogue.combat_perks.class_v09 = ClassV09State.make(&"rogue", &"unit.blind")
		rogue.action_resources._set_for_refill(1, 0)
		_catalog(session, [1, 2], [1, 1], Faction.Type.ENEMY)
		if mode == "counter":
			shield.combat_perks.definition.counterattack = true
			shield.combat_perks.mode = CombatPerksState.Mode.COUNTERATTACK
			shield.guard_stance = true
		if mode == "cover":
			var attacker := session.units[3]
			var ally := session.units[2]
			check(session.board.move_unit(attacker, Vector2i(4, 4)) and session.board.move_unit(ally, Vector2i(3, 4)), "Blind Cover fixture places attacker and protected ally")
			shield.combat_perks.cover_v09 = BalanceV09Cover.activate(BalanceV09Cover.make(), ally.id, 1)["after"]
		shield.move_points_left = 2.0
		var cast := _parity(session, _command(session, rogue, shield, &"unit.blind"), ActionReceipt.APPLIED, "enemy Rogue blinds Shield before " + mode)
		check(cast.status == ActionReceipt.APPLIED and ClassV09Effects.blinded(shield.class_effects_v09), "Blind active before " + mode)
		var trigger: Command
		if mode == "opportunity": trigger = _leave(session, rogue, Vector2i(4, 4))
		elif mode == "counter": trigger = _attack(session, session.units[3], shield)
		else: trigger = _attack(session, session.units[3], session.units[2])
		var receipt := _parity(session, trigger, ActionReceipt.APPLIED, "blinded Shield suppresses " + mode)
		check(_events(receipt, &"opportunity_attacked").is_empty() and _events(receipt, &"counterattacked").is_empty() and _events(receipt, &"cover_v09_used").is_empty() and shield.move_points_left == 2.0, "Blind blocks all defensive reaction paths without spending movement: " + mode)
		if mode == "opportunity": check(rogue.cell == Vector2i(4, 4) and rogue.vitals.get_hp() == 50.0, "blinded Shield cannot stop voluntary exit")
		session.close()


func _expiry_before_status_and_dead_units() -> void:
	var session := _effect_fixture(&"shieldbearer", &"unit.fortify")
	var actor := session.units[0]
	var ally := session.units[2]
	check(session.board.move_unit(ally, Vector2i(3, 2)), "expiry fixture places friendly Fortify receiver")
	_parity(session, _command(session, actor, actor, &"unit.fortify"), ActionReceipt.APPLIED, "Fortify before turn expiry")
	_burn(session, actor)
	check(actor.elemental.burning_stacks > 0, "expiry fixture has a burning status after Fortify")
	check(ally.vitals.apply_damage(50.0) == 50.0, "expiry fixture kills receiver through Vitals death path")
	check(not ally.is_alive() and ally.class_effects_v09.size() == 1 and not _snapshot(session).is_empty(), "dead receiver retains Fortify layer in valid snapshot")
	var before_root := _snapshot(session)
	var direct := session._queue.submit(ClassV09EffectExpiryCommand.new(), session.context)
	check(direct.status == ActionReceipt.REJECTED and direct.reason == &"class/internal_expiry" and _snapshot(session) == before_root, "internal expiry child cannot be submitted as root")
	var clock := session.state.abilities
	clock.ended = [1, 1]; clock.stage = "ended"; clock.mage_allowed = false
	check(BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "player-ended clock valid before enemy incoming turn")
	var enemy_turn := _parity(session, BleedingTurnCommand.new(Faction.Type.ENEMY, session.context.get_revision()), ActionReceipt.APPLIED, "opponent incoming turn leaves player Fortify")
	check(enemy_turn.status == ActionReceipt.APPLIED and actor.class_effects_v09.size() == 1 and ally.class_effects_v09.size() == 1, "Fortify survives opposite team's own start, including dead receiver")
	clock.serials = [1, 2]; clock.ended = [1, 2]; clock.team = Faction.Type.ENEMY; clock.stage = "ended"; clock.mage_allowed = false
	check(BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "enemy-ended clock valid before caster team's incoming turn")
	var own_turn := _parity(session, BleedingTurnCommand.new(Faction.Type.PLAYER, session.context.get_revision()), ActionReceipt.APPLIED, "caster next own start expires Fortify")
	var expired_events := _events(own_turn, &"class_effects_changed")
	check(own_turn.status == ActionReceipt.APPLIED and actor.class_effects_v09.is_empty() and ally.class_effects_v09.is_empty() and expired_events.size() == 2, "next caster-team start expires layers on living and dead receivers")
	var expiry_step := -1
	var burn_step := -1
	var steps := own_turn.get_steps()
	for index: int in steps.size():
		if steps[index].get("kind") == &"class_v09_effect_expiry" and expiry_step < 0: expiry_step = index
		if steps[index].get("kind") == &"burning_tick" and burn_step < 0: burn_step = index
	check(expiry_step >= 0 and burn_step > expiry_step, "effect expiry children execute before burning status tick")
	session.close()


func _fortify_chain_receiver() -> void:
	var session := _effect_fixture(&"shieldbearer", &"unit.fortify")
	var primary := session.units[0]
	var caster := session.units[2]
	var receiver := session.units[4]
	check(session.board.move_unit(caster, Vector2i(2, 2)) and session.board.move_unit(receiver, Vector2i(2, 3)), "chain receiver fixture has diagonal caster and orthogonal Fortify recipient")
	caster.archetype_id = &"shieldbearer"
	caster.combat_perks = CombatPerksState.new()
	caster.combat_perks.class_v09 = ClassV09State.make(&"shieldbearer", &"unit.fortify")
	caster.action_resources._set_for_refill(1, 0)
	var applied := _parity(session, _command(session, caster, caster, &"unit.fortify"), ActionReceipt.APPLIED, "Fortify chain receiver without protecting primary")
	check(applied.status == ActionReceipt.APPLIED and primary.class_effects_v09.is_empty() and receiver.class_effects_v09.size() == 1, "only receiver gets Fortify in chain geometry")
	var clock := session.state.abilities
	clock.serials = [1, 2]; clock.ended = [1, 1]; clock.team = Faction.Type.ENEMY; clock.mage_allowed = false
	primary.vitals.set_balance(3.0)
	var attacker := session.units[1]
	check(session.board.move_unit(session.units[3], Vector2i(7, 0)), "Fortify chain fixture removes unrelated surround bonus")
	attacker.stats.set_base_value(StatTypes.StatType.STRENGTH, 1.0)
	attacker.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	var hit := _parity(session, _attack(session, attacker, primary), ActionReceipt.APPLIED, "Fortify reduces incoming chain force on receiver")
	check(hit.status == ActionReceipt.APPLIED and primary.cell == Vector2i(3, 3) and receiver.cell == Vector2i(2, 3) and receiver.vitals.get_balance() == 0.0, "Fortify subtracts two transmitted impact and stops chain displacement")
	check(primary.vitals.get_hp() == 48.0 and receiver.vitals.get_hp() == 49.0 and _events(hit, &"chain_link").size() == 1, "pair collision still damages both for transmitted force one despite zero remaining impact")
	session.close()


func _callback_prefix() -> void:
	var session := _effect_fixture(&"rogue", &"unit.blind")
	var actor := session.units[0]
	var target := session.units[1]
	var flip := func() -> void: actor.rules_version = 0
	target.class_effects_changed.connect(flip)
	var receipt := session._queue.submit(_command(session, actor, target, &"unit.blind"), session.context)
	target.class_effects_changed.disconnect(flip)
	check(receipt.status == ActionReceipt.FAULTED and ClassV09Effects.blinded(target.class_effects_v09) and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns["unit.blind"] == 4, "effect callback fault retains paid main/CD and actual Blind write")
	check(_events(receipt, &"class_ability_used").size() == 1 and _events(receipt, &"class_effects_changed").size() == 1, "effect callback fault retains both actual prefix events")
	session.close()


func run() -> void:
	_blind_command_and_admission()
	_fortify_geometry_and_impact()
	_blind_reaction_gates()
	_fortify_chain_receiver()
	_expiry_before_status_and_dead_units()
	_callback_prefix()
	print("BALANCE V09 CLASS EFFECTS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
