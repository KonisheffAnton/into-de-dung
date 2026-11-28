extends "res://tests/test_balance_v09_fire_arrow.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 MAGE SUPPORT: " + label)


func _support_fixture(selected: StringName) -> BattleArmorSession:
	var session := _arrow_fixture()
	var actor := session.units[0]
	actor.combat_perks.class_v09 = ClassV09State.make(&"mage", selected)
	var catalog := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true, true))
	catalog.serials = [1, 1]
	catalog.ended = [0, 1]
	catalog.team = Faction.Type.PLAYER
	catalog.stage = "active"
	catalog.mage_allowed = true
	session.state.abilities = catalog
	check(ClassV09State.valid_for(&"mage", actor.combat_perks.class_v09) and BattleAbilityState.valid(catalog.to_dict()) and not _snapshot(session).is_empty(), "selected Mage support and four-argument catalog form valid full snapshot")
	return session


func _support(session: BattleArmorSession, ability_id: StringName, target: UnitState) -> ClassV09SupportCommand:
	return ClassV09SupportCommand.new(session.units[0].id, target.id, ability_id, session.context.get_revision())


func _own_serial(session: BattleArmorSession, serial: int) -> void:
	var clock := session.state.abilities
	clock.serials = [serial, serial]
	clock.ended = [serial - 1, serial]
	check(BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "own serial %d has valid clock and snapshot" % serial)
	var refill := session._queue.submit(BattleTurnRefill.new(session.living_ids(Faction.Type.PLAYER), session.context.get_revision(), Faction.Type.PLAYER), session.context)
	check(refill.status == ActionReceipt.APPLIED, "own serial %d refills resources" % serial)


func _support_event(receipt: ActionReceipt) -> Dictionary:
	var events := _events(receipt, &"class_ability_used")
	check(events.size() == 1, "one class ability event")
	return events[0] if not events.is_empty() else {}


func _draft(event: Dictionary) -> Dictionary:
	var result := event.duplicate(true)
	for key: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: result.erase(key)
	return result


func _invalid_support_events(genuine: Dictionary, context: ActionContext, label: String) -> void:
	check(ActionEventValidator.valid_draft(genuine, context), label + " genuine class ability draft validates")
	var malformed := genuine.duplicate(true)
	malformed["serial"] = 1.0
	check(not ActionEventValidator.valid_draft(malformed, context), label + " float serial rejected")
	malformed = genuine.duplicate(true)
	malformed["main_before"] = 1.0
	check(not ActionEventValidator.valid_draft(malformed, context), label + " float main resource rejected")
	malformed = genuine.duplicate(true)
	malformed["ready_turn"] = 1.0
	check(not ActionEventValidator.valid_draft(malformed, context), label + " float ready serial rejected")
	malformed = genuine.duplicate(true)
	malformed["ready_turn"] = genuine["ready_turn"] + 1
	check(not ActionEventValidator.valid_draft(malformed, context), label + " wrong integer ready serial rejected")
	malformed = genuine.duplicate(true)
	malformed["ability_id"] = "unit.wet"
	check(not ActionEventValidator.valid_draft(malformed, context), label + " String instead of StringName ability rejected")
	malformed = genuine.duplicate(true)
	malformed["ability_id"] = 1
	check(not ActionEventValidator.valid_draft(malformed, context), label + " integer ability rejected")
	malformed = genuine.duplicate(true)
	malformed["unexpected"] = true
	check(not ActionEventValidator.valid_draft(malformed, context), label + " extra event field rejected")
	malformed = genuine.duplicate(true)
	malformed["main_after"] = genuine["main_before"]
	check(not ActionEventValidator.valid_draft(malformed, context), label + " unpaid main arithmetic rejected")
	malformed = genuine.duplicate(true)
	malformed["main_before"] = 0
	malformed["main_after"] = -1
	check(not ActionEventValidator.valid_draft(malformed, context), label + " main underflow rejected")
	malformed = genuine.duplicate(true)
	malformed["ability_id"] = &"attack:v09_fire_arrow"
	check(not ActionEventValidator.valid_draft(malformed, context), label + " non-support ability ID rejected")
	malformed = genuine.duplicate(true)
	malformed["serial"] = ActionContext.MAX_ID
	check(not ActionEventValidator.valid_draft(malformed, context), label + " serial overflow rejected")


func _wet_and_freeze() -> void:
	var wet := _support_fixture(&"unit.wet")
	var actor := wet.units[0]
	var enemy := wet.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	var mana_before := wet.state.abilities.mana
	var target_main := enemy.action_resources.get_main_left()
	var first := _parity(wet, _support(wet, &"unit.wet", enemy), ActionReceipt.APPLIED, "Mage wet on dry enemy")
	check(enemy.elemental.wet_turns == 3 and actor.action_resources.get_main_left() == 0 and enemy.action_resources.get_main_left() == target_main, "wet lasts three turns and only actor pays main")
	check(wet.state.abilities.mana == mana_before and enemy.vitals.get_balance() == 0.0 and actor.combat_perks.class_v09.ready_turns == {"attack:v09_fire_arrow": 0}, "wet spends no mana or impact and has CD0")
	check(_support_event(first).get("ready_turn") == 0, "wet event records zero cooldown")
	_invalid_support_events(_draft(_support_event(first)), wet.context, "Wet")
	_own_serial(wet, 2)
	var refreshed := _parity(wet, _support(wet, &"unit.wet", enemy), ActionReceipt.APPLIED, "Mage wet reapply at next own serial")
	check(refreshed.status == ActionReceipt.APPLIED and enemy.elemental.wet_turns == 3 and wet.state.abilities.mana == mana_before, "wet CD0 reuses at next own serial")
	wet.close()
	var self_wet := _support_fixture(&"unit.wet")
	var self_actor := self_wet.units[0]
	var self_main_before := self_actor.action_resources.get_main_left()
	var own := _parity(self_wet, _support(self_wet, &"unit.wet", self_actor), ActionReceipt.APPLIED, "Mage wets self within zero range")
	check(own.status == ActionReceipt.APPLIED and self_actor.elemental.wet_turns == 3 and self_actor.action_resources.get_main_left() == self_main_before - 1 and _support_event(own).get("target_unit_id") == self_actor.id, "self Wet succeeds and spends only its own actor main")
	self_wet.close()

	var frozen := _support_fixture(&"unit.freeze")
	actor = frozen.units[0]
	enemy = frozen.units[1]
	enemy.elemental.wet_turns = 1
	var applied := _parity(frozen, _support(frozen, &"unit.freeze", enemy), ActionReceipt.APPLIED, "Mage freeze wet enemy")
	check(enemy.elemental.frozen_turns == 1 and enemy.elemental.wet_turns == 0 and actor.combat_perks.class_v09.ready_turns["unit.freeze"] == 4, "wet target freezes one turn and CD2 skips serials two and three")
	check(_support_event(applied).get("ready_turn") == 4 and frozen.state.abilities.mana == 6 and enemy.vitals.get_balance() == 0.0, "freeze event records ready serial four without mana or impact")
	_invalid_support_events(_draft(_support_event(applied)), frozen.context, "Freeze")
	var near_overflow := _draft(_support_event(applied))
	near_overflow["serial"] = ActionContext.MAX_ID - 3
	near_overflow["ready_turn"] = ActionContext.MAX_ID
	check(not ActionEventValidator.valid_draft(near_overflow, frozen.context), "Freeze CD2 rejects serial whose ready turn would overflow")
	for serial: int in [2, 3]:
		_own_serial(frozen, serial)
		var before := _snapshot(frozen)
		var refused := _parity(frozen, _support(frozen, &"unit.freeze", enemy), ActionReceipt.REJECTED, "freeze CD2 serial %d" % serial)
		check(refused.status == ActionReceipt.REJECTED and _snapshot(frozen) == before and actor.action_resources.get_main_left() == 1, "freeze cooldown refuses before payment at serial %d" % serial)
	_own_serial(frozen, 4)
	var extended := _parity(frozen, _support(frozen, &"unit.freeze", enemy), ActionReceipt.APPLIED, "freeze extends existing frozen target at serial four")
	check(extended.status == ActionReceipt.APPLIED and enemy.elemental.frozen_turns == 2 and actor.combat_perks.class_v09.ready_turns["unit.freeze"] == 7, "freeze extension adds one and restarts CD2")
	frozen.close()

	var dry := _support_fixture(&"unit.freeze")
	enemy = dry.units[1]
	var fallback := _parity(dry, _support(dry, &"unit.freeze", enemy), ActionReceipt.APPLIED, "freeze on dry target becomes wet")
	check(fallback.status == ActionReceipt.APPLIED and enemy.elemental.wet_turns == 3 and enemy.elemental.frozen_turns == 0 and dry.units[0].combat_perks.class_v09.ready_turns["unit.freeze"] == 4, "dry freeze fallback still pays main and CD2")
	dry.close()

	var armor_gate := _support_fixture(&"unit.freeze")
	enemy = armor_gate.units[1]
	enemy.elemental.wet_turns = 1
	for item: ItemInstance in armor_gate.state.get_owner(enemy.id)._items.values(): item.armor_remaining = item.get_definition().armor_max
	var before_gate := _snapshot(armor_gate)
	var gated := _parity(armor_gate, _support(armor_gate, &"unit.freeze", enemy), ActionReceipt.REJECTED, "freeze high armor gate")
	check(gated.status == ActionReceipt.REJECTED and gated.reason == &"status/armor_gate" and _snapshot(armor_gate) == before_gate and armor_gate.units[0].action_resources.get_main_left() == 1, "strict armor gate refuses freeze before main/CD")
	armor_gate.close()


func _armor_repair() -> void:
	for case_name: String in ["fighter", "other", "cap"]:
		var session := _support_fixture(&"unit.armor_restore")
		var actor := session.units[0]
		var ally := session.units[2]
		if case_name == "fighter": ally.archetype_id = &"fighter"
		if case_name == "cap":
			for item: ItemInstance in session.state.get_owner(ally.id)._items.values():
				item.armor_remaining = item.get_definition().armor_max - (2 if item.get_definition().id == &"armor_coat" else 0)
		var shield := BalanceV09Protection.add_shield(BalanceV09Protection.make(), session.state.abilities.serials[ally.faction])
		check(shield.get("reason", &"invalid") == &"", "repair fixture has valid independent shield layer")
		if shield.get("reason", &"invalid") == &"": ally.armor.protection_v09 = shield["after"]
		var protection_before := ally.armor.protection_v09.duplicate(true)
		var armor_before := int(ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(ally.id)))["current"])
		var target_main := ally.action_resources.get_main_left()
		var mana_before := session.state.abilities.mana
		var applied := _parity(session, _support(session, &"unit.armor_restore", ally), ActionReceipt.APPLIED, "Mage armor restore " + case_name)
		var armor_after := int(ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(ally.id)))["current"])
		var gain := 6 if case_name == "fighter" else 2 if case_name == "cap" else 5
		check(applied.status == ActionReceipt.APPLIED and armor_after == armor_before + gain, "repair %s restores %d ordinary armor points" % [case_name, gain])
		check(ally.armor.protection_v09 == protection_before and ally.armor.grants.is_empty() and ally.action_resources.get_main_left() == target_main, "repair leaves shield/grants and target actions unchanged: " + case_name)
		check(actor.action_resources.get_main_left() == 0 and actor.combat_perks.class_v09.ready_turns["unit.armor_restore"] == 4 and session.state.abilities.mana == mana_before and ally.vitals.get_balance() == 0.0, "repair charges only actor main and CD2, no mana or impact: " + case_name)
		session.close()


func _optional_target_control() -> void:
	for ability_id: StringName in [&"unit.wet", &"unit.freeze"]:
		var session := _support_fixture(ability_id)
		var actor := session.units[0]
		var target := session.units[1]
		target.control = null
		if ability_id == &"unit.freeze": target.elemental.wet_turns = 1
		check(not _snapshot(session).is_empty(), "target without ControlState remains a valid rules9 support snapshot: " + String(ability_id))
		var receipt := _parity(session, _support(session, ability_id, target), ActionReceipt.APPLIED, "Mage support without target ControlState " + String(ability_id))
		var status_events := _events(receipt, &"elemental_changed")
		var ready_turns: Dictionary = actor.combat_perks.class_v09.ready_turns
		var ready_ok: bool = not ready_turns.has("unit.wet") if ability_id == &"unit.wet" else ready_turns.get("unit.freeze", -1) == 4
		check(receipt.status == ActionReceipt.APPLIED and actor.action_resources.get_main_left() == 0 and ready_ok, "support without target control pays actor main and correct CD: " + String(ability_id))
		check((target.elemental.wet_turns == 3 and target.elemental.frozen_turns == 0) if ability_id == &"unit.wet" else (target.elemental.wet_turns == 0 and target.elemental.frozen_turns == 1), "Wet/Freeze status applies without target control: " + String(ability_id))
		check(status_events.size() == 1 and status_events[0].get("actor_unit_id") == actor.id, "elemental changed event credits acting Mage: " + String(ability_id))
		session.close()


func _admission_and_prefix() -> void:
	for case_name: String in ["enemy", "range", "unselected"]:
		var selected: StringName = &"unit.wet" if case_name == "unselected" else &"unit.armor_restore"
		var session := _support_fixture(selected)
		var ally := session.units[2]
		var target := session.units[1] if case_name == "enemy" else ally
		if case_name == "range": check(session.board.move_unit(ally, Vector2i(7, 3)), "support range fixture places ally beyond three cells")
		var before := _snapshot(session)
		var rng_before := session.context.get_rng().to_dict().duplicate(true)
		var rejected := _parity(session, _support(session, &"unit.armor_restore", target), ActionReceipt.REJECTED, "repair admission " + case_name)
		check(rejected.status == ActionReceipt.REJECTED and _snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.units[0].action_resources.get_main_left() == 1, "repair rejects enemy/range/unselected before payment: " + case_name)
		session.close()

	var callback := _support_fixture(&"unit.armor_restore")
	var actor := callback.units[0]
	var ally := callback.units[2]
	var written: Array[bool] = []
	var flip := func(_part: StringName, _id: int, _before: Variant, _after: Variant) -> void:
		written.append(true)
		actor.rules_version = 0
	ally.armor.changed.connect(flip)
	var receipt := callback._queue.submit(_support(callback, &"unit.armor_restore", ally), callback.context)
	ally.armor.changed.disconnect(flip)
	var used := _events(receipt, &"class_ability_used")
	var armor_events := _events(receipt, &"armor_changed")
	check(not written.is_empty() and receipt.status == ActionReceipt.FAULTED and used.size() == 1 and armor_events.size() == 1, "armor callback mutation faults after preserving support payment and first armor event")
	check(actor.action_resources.get_main_left() == 0 and int(ArmorRuntime.totals(ArmorRuntime.capture(callback.state.get_owner(ally.id)))["current"]) > 0, "callback fault preserves actual paid main and repair prefix")
	callback.close()


func run() -> void:
	_wet_and_freeze()
	_armor_repair()
	_optional_target_control()
	_admission_and_prefix()
	print("BALANCE V09 MAGE SUPPORT RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
