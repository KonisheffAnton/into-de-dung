extends "res://tests/test_balance_v09_reactions.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 CLASS PASSIVES: " + label)


func _base(archetype: StringName) -> BattleArmorSession:
	var session := _fixture()
	var actor := session.units[0]
	actor.archetype_id = archetype
	actor.combat_perks = CombatPerksState.new()
	actor.action_resources._set_for_refill(1, 0)
	actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 5.0)
	actor.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	var clock := session.state.abilities
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	# _fixture расставляет бойцов через Board; это ещё не действие в проверяемом ходе.
	for unit: UnitState in session.units: unit.has_moved = false
	check(BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "class fixture clock and cleared movement history valid")
	return session


func _attack(session: BattleArmorSession, actor: UnitState, target: UnitState, id: StringName = &"demo_strike") -> AttackCommand:
	return AttackCommand.new(actor.id, target.id, actor.cell, target.cell, id, session.context.get_revision())


func _bonus(receipt: ActionReceipt, kind: StringName = &"attacked") -> int:
	var attacks := _events(receipt, kind)
	check(attacks.size() == 1 and attacks[0].has("modifiers"), "attack event has one modifier DTO")
	return int(attacks[0].get("modifiers", {}).get("class_bonus", -1)) if not attacks.is_empty() else -1


func _burn(session: BattleArmorSession, target: UnitState) -> void:
	var source := DamageSource.new(&"mage", 3, Vector2i(-1, -1), 0, 0)
	var planned := MageStatusEffect.prepare(target, &"burning", source, "class-passive", ArmorRuntime.capture(session.state.get_owner(target.id)))
	check(planned.get("reason", &"invalid") == &"", "burning fixture prepares")
	if planned.get("reason", &"invalid") != &"": return
	var guard := SpatialRules.capture_guard(session.context, [target], [target.cell], {})
	check(guard != null, "burning fixture guard captures")
	if guard == null: return
	var applied := MageStatusEffect.apply(target, &"burning", planned["after"], guard, session.context, func() -> bool: return true)
	check(applied.status == CommandStepResult.APPLIED and target.status_order == ["burning"], "burning preexists before mage attack")


func _archer_history_and_identity() -> void:
	var fresh := _base(&"archer")
	var archer := fresh.units[0]
	var target := fresh.units[1]
	check(not archer.has_moved and MageDeckRules.default_attack_id(archer.id, fresh.state.abilities.to_dict()) == "demo_strike", "fresh Archer has ordinary attack identity")
	var shot := _parity(fresh, _attack(fresh, archer, target), ActionReceipt.APPLIED, "fresh Archer ordinary attack")
	check(_bonus(shot) == 1 and target.vitals.get_hp() == 44.0 and not archer.has_moved, "stationary ordinary Archer gains exactly one")
	fresh.close()

	var paid := _base(&"archer")
	archer = paid.units[0]
	target = paid.units[1]
	archer.spend_move_points(2.0)
	check(not archer.has_moved, "spending movement without displacement does not mark Archer")
	shot = _parity(paid, _attack(paid, archer, target), ActionReceipt.APPLIED, "Archer after movement-only cost")
	check(_bonus(shot) == 1 and target.vitals.get_hp() == 44.0, "movement payment alone preserves Archer bonus")
	paid.close()

	var moved := _base(&"archer")
	archer = moved.units[0]
	target = moved.units[1]
	var path: Array[Vector2i] = [archer.cell, Vector2i(3, 2), Vector2i(4, 2)]
	var step := _parity(moved, MoveCommand.new(archer.id, path, moved.context.get_revision()), ActionReceipt.APPLIED, "Archer actually moves two cells")
	check(step.status == ActionReceipt.APPLIED and archer.cell == Vector2i(4, 2) and archer.has_moved, "real MoveCommand records Archer displacement")
	shot = _parity(moved, _attack(moved, archer, target), ActionReceipt.APPLIED, "Archer ordinary attack after displacement")
	check(_bonus(shot) == 0 and target.vitals.get_hp() == 45.0, "moved Archer loses flat one")
	var refill := moved._queue.submit(BattleTurnRefill.new(moved.living_ids(Faction.Type.PLAYER), moved.context.get_revision(), Faction.Type.PLAYER), moved.context)
	check(refill.status == ActionReceipt.APPLIED and not archer.has_moved, "own refill clears movement history")
	shot = _parity(moved, _attack(moved, archer, target), ActionReceipt.APPLIED, "Archer ordinary attack after refill")
	check(_bonus(shot) == 1 and target.vitals.get_hp() == 39.0, "fresh own turn restores Archer flat one")
	moved.close()

	var alternate := _base(&"archer")
	archer = alternate.units[0]
	target = alternate.units[1]
	var old_rules := alternate.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	var other := AttackRules._copy_definition(definitions[0])
	other.id = &"alternate_strike"
	definitions.append(other)
	alternate.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var catalog := BattleAbilityState.create(AbilityCatalog.build(alternate.context.get_attack_rules(), _definitions(alternate), true))
	catalog.serials = [1, 1]; catalog.ended = [0, 1]; catalog.team = Faction.Type.PLAYER; catalog.stage = "active"; catalog.mage_allowed = true
	alternate.state.abilities = catalog
	check(BattleAbilityState.valid(catalog.to_dict()) and not _snapshot(alternate).is_empty(), "alternate attack registered without replacing ordinary identity")
	shot = _parity(alternate, _attack(alternate, archer, target, &"alternate_strike"), ActionReceipt.APPLIED, "Archer nonordinary attack")
	check(_bonus(shot) == 0 and target.vitals.get_hp() == 45.0, "Archer bonus applies only to ordinary attack ID")
	alternate.close()

	var personal := _base(&"archer")
	archer = personal.units[0]
	target = personal.units[1]
	old_rules = personal.context.get_attack_rules()
	definitions = old_rules.get_definitions()
	var own := AttackRules._copy_definition(definitions[0])
	own.id = MageDeckRules.hero_attack_id(archer.id)
	definitions.append(own)
	personal.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	catalog = BattleAbilityState.create(AbilityCatalog.build(personal.context.get_attack_rules(), _definitions(personal), true))
	catalog.serials = [1, 1]; catalog.ended = [0, 1]; catalog.team = Faction.Type.PLAYER; catalog.stage = "active"; catalog.mage_allowed = true
	personal.state.abilities = catalog
	check(BattleAbilityState.valid(catalog.to_dict()) and MageDeckRules.default_attack_id(archer.id, catalog.to_dict()) == String(own.id), "personal ordinary ID replaces demo identity")
	shot = _parity(personal, _attack(personal, archer, target, own.id), ActionReceipt.APPLIED, "Archer personal ordinary attack")
	check(_bonus(shot) == 1 and target.vitals.get_hp() == 44.0, "personal ordinary Archer attack gains one")
	archer.action_resources._set_for_refill(1, 0)
	shot = _parity(personal, _attack(personal, archer, target), ActionReceipt.APPLIED, "Archer demo ID with personal ordinary registered")
	check(_bonus(shot) == 0 and target.vitals.get_hp() == 39.0, "demo ID stops being ordinary after personal ID registration")
	personal.close()


func _board_history_codec_and_guard() -> void:
	var session := _base(&"archer")
	var unit := session.units[0]
	var occupant := session.units[1]
	check(session.board.move_unit(unit, unit.cell) and not unit.has_moved, "same-cell Board call does not set history")
	check(not session.board.move_unit(unit, occupant.cell) and not unit.has_moved, "failed occupied Board move does not set history")
	check(session.board.move_unit(unit, Vector2i(2, 3)) and unit.has_moved, "successful Board displacement sets history")
	var dto := unit.to_snapshot_dict()
	var restored := UnitState.from_snapshot_dict(dto)
	check(dto.get("has_moved") == true and restored != null and restored.has_moved, "true movement history roundtrips in unit DTO")
	var clone := CheckedBoardClone.copy_unit_unchecked(unit)
	check(clone.has_moved, "checked clone copies movement history")
	clone.has_moved = false
	check(unit.has_moved, "checked clone history is independent")
	for bad: Variant in [false, 1, "true"]:
		var malformed := dto.duplicate(true)
		malformed["has_moved"] = bad
		check(not UnitState.validate_snapshot_dict(malformed), "noncanonical movement marker rejects: " + str(bad))
	var old_mode := dto.duplicate(true)
	old_mode.erase("rules_version")
	check(not UnitState.validate_snapshot_dict(old_mode), "legacy unit cannot carry movement history")
	var absent := dto.duplicate(true)
	absent.erase("has_moved")
	var no_history := UnitState.from_snapshot_dict(absent)
	check(no_history != null and not no_history.has_moved, "omitted marker restores false")
	var guard := SpatialRules.capture_guard(session.context, [unit], [unit.cell], {})
	check(guard != null and guard.check(session.context), "movement history guard captures")
	if guard != null:
		var hp_after := unit.vitals.get_hp() - 1.0
		var expected := guard.hit_hp_phase(unit.id, hp_after, false)
		var mutate := func(_old: float, _new: float) -> void: unit.has_moved = false
		unit.vitals.hp_changed.connect(mutate)
		unit.vitals.set_hp(hp_after)
		unit.vitals.hp_changed.disconnect(mutate)
		check(unit.vitals.get_hp() == hp_after and not expected.check(session.context), "HP callback changes only has_moved and invalidates guard")
	session.close()

	var pushed := _fixture()
	var attacker := pushed.units[1]
	var archer := pushed.units[0]
	archer.archetype_id = &"archer"
	archer.combat_perks = CombatPerksState.new()
	for body: UnitState in pushed.units: body.has_moved = false
	archer.vitals.set_balance(3.0)
	attacker.stats.set_base_value(StatTypes.StatType.STRENGTH, 1.0)
	attacker.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	var forced := _parity(pushed, _attack(pushed, attacker, archer), ActionReceipt.APPLIED, "enemy hit forces Archer displacement")
	check(forced.status == ActionReceipt.APPLIED and archer.cell == Vector2i(2, 3) and archer.has_moved, "actual forced push records movement history")
	pushed.close()


func _rogue_bonus() -> void:
	for case_name: String in ["rogue", "wrong_class_flag", "far_ally", "stunned_ally"]:
		var session := _base(&"rogue")
		var actor := session.units[0]
		var target := session.units[1]
		var ally := session.units[2]
		if case_name != "far_ally": check(session.board.move_unit(ally, Vector2i(4, 2)), "place orthogonal friendly threat")
		if case_name == "wrong_class_flag":
			actor.archetype_id = &"shieldbearer"
			actor.combat_perks.definition.sneak_attack = true
		if case_name == "stunned_ally": ally.control.stunned_turns = 1
		var receipt := _parity(session, _attack(session, actor, target), ActionReceipt.APPLIED, "Rogue threat case " + case_name)
		var expected_bonus := 2 if case_name == "rogue" else 0
		var expected_surround := 1 if case_name in ["rogue", "wrong_class_flag"] else 0
		var expected_hp := float(50 - 5 - expected_bonus - expected_surround)
		check(_bonus(receipt) == expected_bonus and target.vitals.get_hp() == expected_hp, "Rogue class bonus requires another living orthogonal threat; case " + case_name)
		session.close()


func _mage_burning_bonus() -> void:
	for case_name: String in ["burning", "wet", "frozen", "zero_base", "zero_base_fire_extra", "multiple_fire_extras", "burning_critical", "physical"]:
		var session := _base(&"mage" if case_name != "physical" else &"fighter")
		var actor := session.units[0]
		var target := session.units[1]
		if case_name in ["burning", "zero_base", "zero_base_fire_extra", "multiple_fire_extras", "burning_critical", "physical"]: _burn(session, target)
		if case_name == "wet": target.elemental.wet_turns = 1
		if case_name == "frozen": target.elemental.frozen_turns = 1
		if case_name in ["zero_base", "zero_base_fire_extra"]: actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 0.0)
		if case_name in ["zero_base_fire_extra", "multiple_fire_extras"]:
			var definition := session.context._attack_rules._definitions[0]
			definition.damage_components.append({"type": "fire", "policy": "standard", "numerator": 2, "denominator": 1, "source": "fire_extra_1", "factor_num": 1, "factor_den": 1})
			if case_name == "multiple_fire_extras":
				definition.damage_components.append({"type": "fire", "policy": "standard", "numerator": 3, "denominator": 1, "source": "fire_extra_2", "factor_num": 1, "factor_den": 1})
		if case_name == "burning_critical":
			target.control.entangled_turns = 1
			session.context._attack_rules._definitions[0].critical_on_control = true
		var receipt := _parity(session, _attack(session, actor, target), ActionReceipt.APPLIED, "Mage element case " + case_name)
		var expected_bonus := 2 if case_name in ["burning", "zero_base_fire_extra", "multiple_fire_extras", "burning_critical"] else 0
		var expected_hp := 38.0 if case_name == "burning_critical" else 38.0 if case_name == "multiple_fire_extras" else 46.0 if case_name == "zero_base_fire_extra" else 43.0 if case_name == "burning" else 50.0 if case_name == "zero_base" else 40.0 if case_name == "frozen" else 45.0
		var actual_bonus := _bonus(receipt)
		check(actual_bonus == expected_bonus and target.vitals.get_hp() == expected_hp, "Mage fire bonus case %s: bonus %d/%d, HP %s/%s" % [case_name, actual_bonus, expected_bonus, str(target.vitals.get_hp()), str(expected_hp)])
		session.close()


func run() -> void:
	_archer_history_and_identity()
	_board_history_codec_and_guard()
	_rogue_bonus()
	_mage_burning_bonus()
	print("BALANCE V09 CLASS PASSIVES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
