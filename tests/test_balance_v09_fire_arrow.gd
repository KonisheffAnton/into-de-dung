extends "res://tests/test_balance_v09_class_passives.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 FIRE ARROW: " + label)


func _arrow_fixture() -> BattleArmorSession:
	var session := _base(&"mage")
	var actor := session.units[0]
	actor.combat_perks.class_v09 = ClassV09State.make(&"mage", &"unit.wet")
	var old_rules := session.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	var arrow := ClassV09Kit.definition(ClassV09Kit.FIRE_ARROW)
	check(arrow != null and arrow.id == ClassV09Kit.FIRE_ARROW and arrow.profile == AttackRules.ARMOR_PROFILE and arrow.cooldown_turns == 1, "Fire Arrow definition has armored CD1 profile")
	if arrow == null: return session
	definitions.append(arrow)
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true))
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	session.state.abilities = clock
	check(session.context.get_attack_rules().validate() == &"" and BattleAbilityState.valid(clock.to_dict()) and ClassV09State.valid_for(&"mage", actor.combat_perks.class_v09) and not _snapshot(session).is_empty(), "Fire Arrow fixture snapshot and ability clock valid")
	return session


func _arrow(session: BattleArmorSession) -> AttackCommand:
	return _attack(session, session.units[0], session.units[1], ClassV09Kit.FIRE_ARROW)


func _armor(session: BattleArmorSession) -> int:
	return int(ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(session.units[1].id)))["current"])


func _attacked(receipt: ActionReceipt) -> Dictionary:
	var events := _events(receipt, &"attacked")
	check(events.size() == 1, "one attacked event for Fire Arrow")
	return events[0] if not events.is_empty() else {}


func _damage_and_status() -> void:
	for case_name: String in ["dry", "wet", "frozen", "armored_full", "damaged_armor", "shielded", "already_burning", "lethal", "zero_attack", "rooted_critical"]:
		var session := _arrow_fixture()
		var actor := session.units[0]
		var target := session.units[1]
		actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
		if case_name == "wet": target.elemental.wet_turns = 1
		if case_name == "frozen": target.elemental.frozen_turns = 1
		if case_name == "already_burning": _burn(session, target)
		if case_name == "armored_full":
			for item: ItemInstance in session.state.get_owner(target.id)._items.values():
				item.armor_remaining = item.get_definition().armor_max
		if case_name == "damaged_armor":
			for item: ItemInstance in session.state.get_owner(target.id)._items.values():
				item.armor_remaining = 5 if item.get_definition().id == &"armor_coat" else 0
		if case_name == "shielded":
			var shield := BalanceV09Protection.add_shield(BalanceV09Protection.make(), session.state.abilities.serials[target.faction])
			check(shield.get("reason", &"invalid") == &"", "valid protection model grants a five-point fixture layer")
			if shield.get("reason", &"invalid") == &"": target.armor.protection_v09 = shield["after"]
		if case_name == "lethal": target.vitals.set_hp(3.0)
		if case_name == "zero_attack": actor.stats.set_base_value(StatTypes.StatType.STRENGTH, 0.0)
		if case_name == "rooted_critical": target.control.entangled_turns = 1
		var hp_before := target.vitals.get_hp()
		var armor_before := _armor(session)
		var receipt := _parity(session, _arrow(session), ActionReceipt.APPLIED, "Fire Arrow " + case_name)
		var event := _attacked(receipt)
		var expected_hp := 42.0 if case_name in ["frozen", "rooted_critical"] else 44.0 if case_name == "already_burning" else 46.0 if case_name in ["dry", "wet"] else 49.0 if case_name == "damaged_armor" else 50.0 if case_name in ["armored_full", "shielded", "zero_attack"] else 0.0
		var expected_stacks := 2 if case_name == "already_burning" else 1 if case_name in ["dry", "rooted_critical", "damaged_armor"] else 0
		check(target.vitals.get_hp() == expected_hp and target.elemental.burning_stacks == expected_stacks, "Fire Arrow %s: HP %s/%s, burn stacks %d/%d (before %s)" % [case_name, str(target.vitals.get_hp()), str(expected_hp), target.elemental.burning_stacks, expected_stacks, str(hp_before)])
		if expected_stacks > 0: check(target.elemental.burning_ticks == 2 and target.status_order.has("burning"), "positive fire HP applies one burn for two ticks: " + case_name)
		if case_name == "wet": check(target.elemental.wet_turns == 0 and target.elemental.frozen_turns == 0, "wet target becomes dry")
		if case_name == "frozen": check(target.elemental.frozen_turns == 0 and target.elemental.wet_turns > 0, "frozen critical target becomes wet")
		if case_name == "armored_full": check(_armor(session) == armor_before - 4 and target.elemental.burning_stacks == 0, "full ordinary armor absorbs Fire Arrow and blocks burn")
		if case_name == "damaged_armor": check(_armor(session) == 2 and target.elemental.burning_stacks == 1, "below-half natural piercing reaches one HP and allows burn")
		if case_name == "shielded":
			var layers: Array = target.armor.protection_v09.shield_layers
			check(layers.size() == 1 and layers[0].remaining == 1 and _armor(session) == armor_before and target.elemental.burning_stacks == 0, "magic shield absorbs four before armor and prevents burn")
		if case_name == "lethal": check(not target.is_alive() and target.elemental.burning_stacks == 0, "lethal hit does not apply burn to corpse")
		check(target.vitals.get_balance() == 0.0 and event.get("class_ready_turn") == 3, "Fire Arrow has zero impact and records next ready own serial: " + case_name)
		check(event.get("modifiers", {}).get("critical") == (case_name in ["frozen", "rooted_critical"]), "Fire Arrow critical witness: " + case_name)
		if case_name == "already_burning": check(event.get("modifiers", {}).get("class_bonus") == 2, "burning Mage adds one flat fire resonance")
		session.close()


func _range_and_cooldown() -> void:
	var session := _arrow_fixture()
	var actor := session.units[0]
	var target := session.units[1]
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 1.0)
	check(session.board.move_unit(target, Vector2i(6, 3)), "range fixture places target three cells away")
	var receipt := _parity(session, _arrow(session), ActionReceipt.APPLIED, "Fire Arrow fixed range three")
	check(target.vitals.get_hp() == 46.0 and actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09["ready_turns"]["attack:v09_fire_arrow"] == 3, "fixed range three pays one main and CD1")
	var clock := session.state.abilities
	clock.serials = [2, 2]
	clock.ended = [1, 2]
	check(BattleAbilityState.valid(clock.to_dict()), "next own serial clock valid")
	var refill := session._queue.submit(BattleTurnRefill.new([actor.id], session.context.get_revision(), Faction.Type.PLAYER), session.context)
	check(refill.status == ActionReceipt.APPLIED and actor.action_resources.get_main_left() == 1, "next own turn restores main")
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	receipt = _parity(session, _arrow(session), ActionReceipt.REJECTED, "Fire Arrow cooldown on next own serial")
	check(receipt.status == ActionReceipt.REJECTED and _snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and actor.action_resources.get_main_left() == 1, "cooldown refusal leaves main, snapshot and RNG unchanged")
	clock.serials = [3, 3]
	clock.ended = [2, 3]
	check(BattleAbilityState.valid(clock.to_dict()), "third own serial clock valid")
	receipt = _parity(session, _arrow(session), ActionReceipt.APPLIED, "Fire Arrow ready at third own serial")
	check(receipt.status == ActionReceipt.APPLIED and actor.combat_perks.class_v09["ready_turns"]["attack:v09_fire_arrow"] == 5 and target.vitals.get_hp() == 40.0, "Fire Arrow cooldown resumes at serial three with burning resonance")
	session.close()


func _ownership_and_event() -> void:
	for case_name: String in ["missing", "wrong_class"]:
		var session := _arrow_fixture()
		var actor := session.units[0]
		if case_name == "missing": actor.combat_perks.class_v09 = {}
		else:
			actor.archetype_id = &"rogue"
			actor.combat_perks.class_v09 = ClassV09State.make(&"rogue", &"attack:v09_throw")
		var before := _snapshot(session)
		var receipt := _parity(session, _arrow(session), ActionReceipt.REJECTED, "Fire Arrow owner gate " + case_name)
		check(receipt.status == ActionReceipt.REJECTED and _snapshot(session) == before and actor.action_resources.get_main_left() == 1, "invalid owner refuses before payment: " + case_name)
		session.close()
	var valid_session := _arrow_fixture()
	var applied := _parity(valid_session, _arrow(valid_session), ActionReceipt.APPLIED, "Fire Arrow event witness")
	var event := _attacked(applied)
	for key: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: event.erase(key)
	check(ActionEventValidator.valid_draft(event, valid_session.context), "Fire Arrow attacked event validates with class cooldown witness")
	for bad: Variant in [3.0, "3", true, 0, ActionContext.MAX_ID]:
		var forged := event.duplicate(true)
		forged["class_ready_turn"] = bad
		check(not ActionEventValidator.valid_draft(forged, valid_session.context), "malformed class ready witness rejected: " + str(bad))
	var absent := event.duplicate(true)
	absent.erase("modifiers")
	check(not ActionEventValidator.valid_draft(absent, valid_session.context), "Fire Arrow v9 event requires modifiers")
	var wrong_id := event.duplicate(true)
	wrong_id["attack_definition_id"] = &"demo_strike"
	check(not ActionEventValidator.valid_draft(wrong_id, valid_session.context), "Fire Arrow cooldown witness cannot attach to ordinary attack")
	var extra := event.duplicate(true)
	extra["extra_attack"] = true
	check(not ActionEventValidator.valid_draft(extra, valid_session.context), "Fire Arrow cannot use extra-attack event route")
	var full := _snapshot(valid_session)
	var missing_clock := full.duplicate(true)
	missing_clock.erase("abilities")
	check(ItemSimulationSnapshot.from_dict(missing_clock).code == ItemSnapshotResult.Code.SNAPSHOT_INVALID, "owned class cooldown requires ability clock in full snapshot")
	var future := full.duplicate(true)
	for unit: Dictionary in future.board_snapshot.board.units:
		if unit.id == valid_session.units[0].id: unit.combat_perks.class_v09.ready_turns["attack:v09_fire_arrow"] = 10
	check(ItemSimulationSnapshot.from_dict(future).code == ItemSnapshotResult.Code.SNAPSHOT_INVALID, "future class ready serial rejected in full snapshot")
	valid_session.close()
	var internal := _arrow_fixture()
	var before_internal := _snapshot(internal)
	var rng_internal := internal.context.get_rng().to_dict().duplicate(true)
	var root_submit := internal._queue.submit(ClassV09HitEffectCommand.new(), internal.context)
	check(root_submit.status == ActionReceipt.REJECTED and _snapshot(internal) == before_internal and internal.context.get_rng().to_dict() == rng_internal, "internal Fire Arrow status child cannot be submitted as a root command")
	internal.close()


func run() -> void:
	_damage_and_status()
	_range_and_cooldown()
	_ownership_and_event()
	print("BALANCE V09 FIRE ARROW RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
