extends "res://tests/test_balance_v09_reactions.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 FIGHTER: " + label)


func _fighter_fixture(cleave_v09: bool = true) -> BattleArmorSession:
	var session := _fixture()
	var actor := session.units[0]
	actor.archetype_id = &"fighter"
	actor.combat_perks = CombatPerksState.new()
	actor.combat_perks.uses_bonus_actions = true
	actor.combat_perks.warrior = WarriorKit.make()
	actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 5.0)
	actor.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	actor.action_resources._set_for_refill(1, 0)
	var old_rules := session.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	definitions.append(WarriorKit.definition(WarriorKit.CLEAVE, 9) if cleave_v09 else WarriorKit.definition(WarriorKit.CLEAVE))
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true))
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	session.state.abilities = clock
	check(session.context.get_attack_rules().validate() == &"" and BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "fighter fixture has valid rules clock and snapshot")
	return session


func _cleave(session: BattleArmorSession, actor: UnitState, target: UnitState) -> AttackCommand:
	return AttackCommand.new(actor.id, target.id, actor.cell, target.cell, WarriorKit.CLEAVE, session.context.get_revision())


func _boundary(session: BattleArmorSession, operation: StringName) -> void:
	var clock := session.state.abilities
	var receipt := session._queue.submit(AbilityBoundaryCommand.new(operation, clock.team, clock.serials[clock.team], session.context.get_revision()), session.context)
	check(receipt.status == ActionReceipt.APPLIED, "fighter boundary " + String(operation) + ": " + String(receipt.reason))


func _next_player_serial(session: BattleArmorSession) -> void:
	for operation: StringName in [&"close", &"end", &"begin", &"open", &"close", &"end", &"begin"]: _boundary(session, operation)
	var refill := session._queue.submit(BattleTurnRefill.new(session.living_ids(Faction.Type.PLAYER), session.context.get_revision(), Faction.Type.PLAYER), session.context)
	check(refill.status == ActionReceipt.APPLIED, "fighter refill for next own serial")
	_boundary(session, &"open")


func _reject_unchanged(session: BattleArmorSession, command: Command, label: String) -> void:
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var revision := session.context.get_revision()
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == ActionReceipt.REJECTED and _snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and session.context.get_revision() == revision, label + " rejects before main payment")


func _cleave_damage_and_bleed() -> void:
	var armored := _fighter_fixture()
	var actor := armored.units[0]
	var target := armored.units[1]
	for item: ItemInstance in armored.state.get_owner(target.id)._items.values():
		if item.get_definition().armor_max > 0: item.armor_remaining = item.get_definition().armor_max
	var full := ArmorRuntime.totals(ArmorRuntime.capture(armored.state.get_owner(target.id)))
	var no_flesh := _parity(armored, _cleave(armored, actor, target), ActionReceipt.APPLIED, "Cleave into full armor")
	var after := ArmorRuntime.totals(ArmorRuntime.capture(armored.state.get_owner(target.id)))
	check(no_flesh.status == ActionReceipt.APPLIED and after.current == full.current - 5 and target.vitals.get_hp() == 50.0 and target.bleeding.stacks == 0 and target.status_order.is_empty(), "Cleave armor-only hit gives no bleeding")
	check(actor.action_resources.get_main_left() == 0 and actor.combat_perks.warrior.ready_turn == 3, "Cleave spends one main and sets next-own-turn cooldown")
	armored.close()

	var flesh := _fighter_fixture()
	actor = flesh.units[0]
	target = flesh.units[1]
	var raw := _parity(flesh, _cleave(flesh, actor, target), ActionReceipt.APPLIED, "Cleave directly to HP")
	check(raw.status == ActionReceipt.APPLIED and target.vitals.get_hp() == 45.0 and target.bleeding.stacks == 1 and target.bleeding.ticks_left == 3 and target.status_order == ["bleeding"], "Cleave A5 produces exactly one bleed only on physical HP")
	_reject_unchanged(flesh, _cleave(flesh, actor, target), "Cleave same serial")
	_next_player_serial(flesh)
	check(flesh.state.abilities.serials[Faction.Type.PLAYER] == 2, "first next own serial reached")
	_reject_unchanged(flesh, _cleave(flesh, actor, target), "Cleave still cooling at serial two")
	_next_player_serial(flesh)
	check(flesh.state.abilities.serials[Faction.Type.PLAYER] == 3, "second next own serial reached")
	var ready := _parity(flesh, _cleave(flesh, actor, target), ActionReceipt.APPLIED, "Cleave available at serial three")
	check(ready.status == ActionReceipt.APPLIED and actor.combat_perks.warrior.ready_turn == 5, "Cleave cooldown advances separately on reuse")
	flesh.close()

	var rooted := _fighter_fixture()
	actor = rooted.units[0]
	target = rooted.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	target.control.entangled_turns = 1
	var critical := _parity(rooted, _cleave(rooted, actor, target), ActionReceipt.APPLIED, "rooted target Cleave critical")
	check(critical.status == ActionReceipt.APPLIED and target.vitals.get_hp() == 40.0 and target.vitals.get_balance() == 8.0 and target.bleeding.stacks == 1, "Cleave critical doubles A5 to ten and I4 to eight; actual HP=%s balance=%s bleed=%s" % [target.vitals.get_hp(), target.vitals.get_balance(), target.bleeding.stacks])
	rooted.close()


func _cleave_admission() -> void:
	var wrong_definition := _fighter_fixture(false)
	var actor := wrong_definition.units[0]
	var target := wrong_definition.units[1]
	_reject_unchanged(wrong_definition, _cleave(wrong_definition, actor, target), "legacy Cleave definition in v09")
	wrong_definition.close()
	var wrong_class := _fighter_fixture()
	actor = wrong_class.units[0]
	target = wrong_class.units[1]
	actor.archetype_id = &"rogue"
	var main_before := actor.action_resources.get_main_left()
	var hp_before := target.vitals.get_hp()
	var rng_before := wrong_class.context.get_rng().to_dict().duplicate(true)
	var revision_before := wrong_class.context.get_revision()
	var rejected := wrong_class._queue.submit(_cleave(wrong_class, actor, target), wrong_class.context)
	check(rejected.status == ActionReceipt.REJECTED and actor.action_resources.get_main_left() == main_before and target.vitals.get_hp() == hp_before and wrong_class.context.get_rng().to_dict() == rng_before and wrong_class.context.get_revision() == revision_before, "nonfighter Cleave rejects before main payment")
	wrong_class.close()


func _healing_and_unrelated_effects() -> void:
	var session := _fighter_fixture()
	var fighter := session.units[0]
	var ally := session.units[2]
	fighter.combat_perks.warrior.clear()
	fighter.vitals.set_hp(40.0)
	ally.vitals.set_hp(40.0)
	check(ActionHpExecutor.recovery_amount(fighter, 0.0) == 0.0 and ActionHpExecutor.recovery_amount(fighter, 4.0) == 5.0, "fighter flat bonus applies only to positive ordinary recovery without Warrior DTO")
	var heal := _parity(session, MageCastCommand.new(&"mage.test_heal", fighter.id, session.context.get_revision()), ActionReceipt.APPLIED, "fighter real mage heal")
	check(heal.status == ActionReceipt.APPLIED and fighter.vitals.get_hp() == 45.0, "ordinary heal four becomes five before missing cap")
	var plain := _parity(session, MageCastCommand.new(&"mage.test_heal", ally.id, session.context.get_revision()), ActionReceipt.APPLIED, "nonfighter real mage heal")
	check(plain.status == ActionReceipt.APPLIED and ally.vitals.get_hp() == 44.0, "nonfighter ordinary heal remains four")
	fighter.vitals.set_hp(49.0)
	var capped := _parity(session, MageCastCommand.new(&"mage.test_heal", fighter.id, session.context.get_revision()), ActionReceipt.APPLIED, "fighter heal cap")
	check(capped.status == ActionReceipt.APPLIED and fighter.vitals.get_hp() == 50.0, "fighter bonus is capped by one missing HP")
	fighter.stats.set_base_value(StatTypes.StatType.RECOVERY, 6.0)
	fighter.vitals.set_hp(40.0)
	check(BalanceV09Recovery.hp_gain(fighter) == 1.0 and fighter.stats.get_value(StatTypes.StatType.HP_MAX) == 50.0, "natural recovery excess and HP maximum ignore fighter passive")
	fighter.armor.protection_v09 = BalanceV09Protection.make()
	var shield := _parity(session, MageCastCommand.new(&"mage.shield", fighter.id, session.context.get_revision()), ActionReceipt.APPLIED, "fighter mage shield")
	check(shield.status == ActionReceipt.APPLIED and fighter.armor.protection_v09.shield_layers.size() == 1 and fighter.armor.protection_v09.shield_layers[0].remaining == 5, "fighter passive does not enlarge shield layer")
	session.close()


func _armor_restore() -> void:
	for fighter_mode: bool in [true, false]:
		var session := _fighter_fixture()
		var unit := session.units[0]
		if not fighter_mode:
			unit.archetype_id = &""
			unit.combat_perks.warrior.clear()
		var restored := _parity(session, RestoreArmorCommand.new(unit.id, 5, session.context.get_revision()), ActionReceipt.APPLIED, "ordinary armor restore fighter=" + str(fighter_mode))
		var totals := ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(unit.id)))
		check(restored.status == ActionReceipt.APPLIED and totals.current == (6 if fighter_mode else 5) and unit.armor.grants.is_empty(), "restore five gains fighter plus one without overflow grant")
		session.close()
	var capped := _fighter_fixture()
	var actor := capped.units[0]
	var first: ItemInstance = null
	for item: ItemInstance in capped.state.get_owner(actor.id)._items.values():
		if item.get_definition().armor_max <= 0: continue
		item.armor_remaining = item.get_definition().armor_max
		if first == null: first = item
	check(first != null, "fighter has equipped armor item for cap fixture")
	if first != null:
		first.armor_remaining -= 1
		var one := _parity(capped, RestoreArmorCommand.new(actor.id, 5, capped.context.get_revision()), ActionReceipt.APPLIED, "fighter restores one missing armor")
		var totals := ArmorRuntime.totals(ArmorRuntime.capture(capped.state.get_owner(actor.id)))
		check(one.status == ActionReceipt.APPLIED and totals.current == totals.maximum and actor.armor.grants.is_empty(), "bonus and base volume cap at one missing point without grant")
		actor.action_resources._set_for_refill(1, 0)
		_reject_unchanged(capped, RestoreArmorCommand.new(actor.id, 5, capped.context.get_revision()), "full armor restore")
	capped.close()


func _protected_armor_restore() -> void:
	var session := _fighter_fixture()
	var fighter := session.units[0]
	fighter.armor.protection_v09 = BalanceV09Protection.make()
	var shield := _parity(session, MageCastCommand.new(&"mage.shield", fighter.id, session.context.get_revision()), ActionReceipt.APPLIED, "Fighter receives real shield before repair")
	check(shield.status == ActionReceipt.APPLIED and fighter.armor.protection_v09.shield_layers.size() == 1, "shield layer exists before ordinary armor repair")
	var protection_before := fighter.armor.protection_v09.duplicate(true)
	var in_battle_before := fighter.armor.in_battle
	var armor_before := ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(fighter.id)))
	var restored := _parity(session, RestoreArmorCommand.new(fighter.id, 5, session.context.get_revision()), ActionReceipt.APPLIED, "Fighter restores items beside active shield")
	var armor_after := ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(fighter.id)))
	check(restored.status == ActionReceipt.APPLIED and armor_after.current == armor_before.current + 6 and armor_after.maximum == armor_before.maximum, "Fighter still gains exactly six item armor from ordinary volume five")
	check(fighter.armor.protection_v09 == protection_before and fighter.armor.in_battle == in_battle_before and fighter.armor.grants.is_empty(), "repair leaves shield DTO and battle flag unchanged without temporary armor grant")
	check(not restored.get_events().any(func(event: Dictionary) -> bool: return event.get("kind") == &"protection_v09_changed"), "item repair publishes no protection mutation")
	session.close()


func _fractional_flag_still_repairs_whole_items() -> void:
	var session := _fighter_fixture()
	var fighter := session.units[0]
	fighter.armor.fractional = true
	var equipped: Array[ItemInstance] = []
	var before_by_id: Dictionary = {}
	for item: ItemInstance in session.state.get_owner(fighter.id)._items.values():
		if item.get_definition().armor_max <= 0: continue
		item.armor_remaining = item.get_definition().armor_max - 2
		equipped.append(item)
		before_by_id[item.get_item_instance_id()] = item.armor_remaining
	check(equipped.size() == 2 and not _snapshot(session).is_empty(), "fractional-flag fixture has two valid equipped items with gap two each")
	var before := ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(fighter.id)))
	var restored := _parity(session, RestoreArmorCommand.new(fighter.id, 2, session.context.get_revision()), ActionReceipt.APPLIED, "fractional-flag Fighter repair uses integer distribution")
	var deltas: Array[int] = []
	var whole := true
	for item: ItemInstance in equipped:
		whole = whole and typeof(item.armor_remaining) == TYPE_INT
		deltas.append(int(item.armor_remaining) - int(before_by_id[item.get_item_instance_id()]))
	deltas.sort()
	var after := ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(fighter.id)))
	check(restored.status == ActionReceipt.APPLIED and deltas == [1, 2] and after.current == before.current + 3 and whole, "Fighter volume two repairs three whole points split two plus one")
	check(fighter.armor.fractional and fighter.armor.grants.is_empty() and fighter.armor.in_battle, "repair preserves fractional flag and battle state without grant")
	var view := ArmorRuntime.capture(session.state.get_owner(fighter.id))
	var view_before := view.duplicate(true)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var raw: Array[Dictionary] = [{"type": "physical", "policy": "standard", "source": "attack", "numerator": 1, "denominator": 1}]
	var next_hit := BalanceV09ArmorRuntime.plan(view, raw, fighter.vitals.get_hp(), fighter.get_stat(StatTypes.StatType.HP_MAX), session.context.get_rng())
	check(next_hit.get("reason", &"armor/invalid_hit") == &"" and view == view_before and session.context.get_rng().to_dict() == rng_before, "subsequent v09 hit planner accepts whole repaired armor without mutating view or RNG")
	session.close()


func run() -> void:
	_cleave_damage_and_bleed()
	_cleave_admission()
	_healing_and_unrelated_effects()
	_armor_restore()
	_protected_armor_restore()
	_fractional_flag_still_repairs_whole_items()
	print("BALANCE V09 FIGHTER RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
