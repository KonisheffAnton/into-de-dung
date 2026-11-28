extends SceneTree

const AttackWorker = preload("res://scripts/demo/attack_forecast_worker.gd")

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 SPATIAL: " + label)

func _fixture() -> BattleArmorSession:
	var session := BattleArmorSession.new()
	for y: int in session.board.height:
		for x: int in session.board.width:
			session.board.set_height_steps(Vector2i(x, y), 0)
			session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
	session.board.move_unit(session.units[0], Vector2i(3, 3))
	session.board.move_unit(session.units[1], Vector2i(4, 3))
	for unit: UnitState in session.units:
		unit.rules_version = 9
		unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
		unit.stats.set_base_value(StatTypes.StatType.HP_MAX, 20.0)
		unit.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 5.0)
		unit.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
		unit.stats.set_base_value(StatTypes.StatType.STRENGTH, 1.0)
		unit.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
		unit.vitals.set_hp(20.0)
		unit.vitals.set_balance(0.0)
		unit.control = ControlState.new()
		unit.armor.natural = {"physical": 0, "fire": 0}
		unit.armor.perks.clear()
		for item: ItemInstance in session.state.get_owner(unit.id)._items.values():
			if item.get_definition().id == &"demo_guard_amulet": session.state.get_inventory(unit.id).remove_item(item)
			item.armor_remaining = 0
	session.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	session.context._attack_rules._definitions[0].damage_components.clear()
	session.context._attack_rules._definitions[0].critical_on_control = false
	session.context._attack_rules._definitions[0].chain_push = false
	return session

func _snapshot(session: BattleArmorSession) -> Dictionary:
	var capture := ItemSimulationSnapshot.capture(session.state, [])
	return capture.snapshot.to_dict() if capture.code == ItemSnapshotResult.Code.OK else {}

func _events(events: Array[Dictionary], kind: StringName) -> Array[Dictionary]:
	return events.filter(func(event: Dictionary) -> bool: return event.get("kind") == kind)

func _parity(session: BattleArmorSession, label: String) -> ActionReceipt:
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var actor := session.units[0]
	var main_before := actor.action_resources.get_main_left()
	var move_before := actor.move_points_left
	var forecast := session.preview_attack(session.units[1].id)
	check(forecast.status == ActionReceipt.APPLIED and not before.is_empty(), label + " preview applies")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before, label + " preview leaves live state untouched")
	var receipt := session.attack_unit(session.units[1].id)
	check(receipt.status == ActionReceipt.APPLIED and receipt.reason == forecast.reason and receipt.get_events() == forecast.events and receipt.get_steps() == forecast.steps, label + " live queue matches forecast events and steps")
	check(_snapshot(session) == forecast.snapshot_after and session.context.get_rng().to_dict() == forecast.rng_after and session.context.simulation_counters() == forecast.counters_after, label + " snapshot RNG and counters match")
	check(actor.action_resources.get_main_left() == main_before - 1 and actor.move_points_left == move_before, label + " one main and no movement spent")
	for event: Dictionary in receipt.get_events():
		if event.get("kind") in [&"balance_changed", &"balance_broken"]:
			var draft: Dictionary = event.duplicate(true)
			for key: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: draft.erase(key)
			check(ActionEventValidator.valid_draft(draft, session.context), label + " balance event validates")
	return receipt

func _break_and_repeat() -> void:
	var session := _fixture()
	var actor := session.units[0]
	var target := session.units[1]
	target.vitals.set_balance(3.0)
	var first := _parity(session, "normal break")
	check(target.vitals.get_balance() == 2.0 and target.cell == Vector2i(5, 3) and _events(first.get_events(), &"balance_broken").size() == 1, "D3 plus I2 breaks to D2 and pushes one cell")
	check(actor.try_refill_turn_resources() == &"" and session.board.move_unit(actor, Vector2i(4, 3)), "repeat attack setup refills main and closes distance")
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 3.0)
	var second := _parity(session, "repeated break")
	check(target.vitals.get_balance() == 2.0 and target.cell == Vector2i(6, 3) and _events(second.get_events(), &"balance_broken").size() == 1, "normal break repeats from its reset reserve")
	session.close()

func _height() -> void:
	var session := _fixture()
	var actor := session.units[0]
	var target := session.units[1]
	session.board.set_height_steps(actor.cell, 2)
	check(session.board.move_unit(actor, Vector2i(2, 3)) and session.board.move_unit(actor, Vector2i(3, 3)), "height tile refreshes actor elevation")
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 2.0)
	_parity(session, "height advantage")
	check(target.vitals.get_hp() == 17.0 and target.vitals.get_balance() == 2.0, "two height steps add two direct damage but leave impact at I2")
	session.close()

func _wall_and_guard() -> void:
	for guarded: bool in [false, true]:
		var session := _fixture()
		var actor := session.units[0]
		var target := session.units[1]
		session.board.set_terrain(Vector2i(5, 3), TerrainType.Type.WALL)
		actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
		target.vitals.set_balance(3.0 if guarded else 1.0)
		target.guard_stance = guarded
		var receipt := _parity(session, "wall guarded=%s" % str(guarded))
		check(target.cell == Vector2i(4, 3) and target.vitals.get_balance() == 2.0 and target.vitals.get_hp() == (18.0 if guarded else 15.0), "wall hit keeps target, resets D2, and Guard reduces impact/direct only")
		check(_events(receipt.get_events(), &"push_blocked").size() == 1, "wall block emits push outcome")
		session.close()

func _rooted_break() -> void:
	for wall: bool in [false, true]:
		var session := _fixture()
		var actor := session.units[0]
		var target := session.units[1]
		actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
		target.control.entangled_turns = 1
		target.vitals.set_balance(6.0)
		if wall: session.board.set_terrain(Vector2i(5, 3), TerrainType.Type.WALL)
		_parity(session, "rooted break wall=%s" % str(wall))
		if wall:
			check(target.cell == Vector2i(4, 3) and target.control.entangled_turns == 1 and target.control.broken_while_entangled and target.vitals.get_balance() == 7.0, "wall preserves root, break history and D7")
			var expired := session._queue.submit(ControlTurnEndCommand.new(target.faction, session.context.get_revision()), session.context)
			check(expired.status == ActionReceipt.APPLIED and target.control.entangled_turns == 0 and not target.control.broken_while_entangled and target.vitals.get_balance() == 2.0, "turn expiry clears rooted history and converts to D2")
		else:
			check(target.cell == Vector2i(5, 3) and target.control.entangled_turns == 0 and not target.control.broken_while_entangled and target.vitals.get_balance() == 2.0, "successful push removes roots without a second reserve halving")
		session.close()

func _root_apply_and_expire() -> void:
	var session := _fixture()
	var target := session.units[1]
	target.bleeding = BleedingState.new()
	target.bleeding.stacked = true
	target.elemental = ElementalState.new()
	target.vitals.set_balance(2.0)
	var source := DamageSource.new(&"mage", 1, Vector2i(-1, -1), 0, 0)
	var prepared := MageStatusEffect.prepare(target, &"entangle", source, "root-v09", ArmorRuntime.capture(session.state.get_owner(target.id)))
	var guard := SpatialRules.capture_guard(session.context, [target], [target.cell], {})
	check(prepared.get("reason", &"invalid") == &"" and guard != null, "mage root prepare and guard admit V09 target")
	if guard != null and prepared.get("reason", &"invalid") == &"":
		var applied := MageStatusEffect.apply(target, &"entangle", prepared["after"], guard, session.context, func() -> bool: return true)
		check(applied.status == ActionReceipt.APPLIED and target.control.entangled_turns == 1 and target.vitals.get_balance() == 4.0 and not target.control.broken_while_entangled, "D2 roots to D4 without break history")
		for event: Dictionary in applied.events: check(ActionEventValidator.valid_draft(event, session.context), "mage root event validates")
		prepared = MageStatusEffect.prepare(target, &"entangle", source, "root-refresh", ArmorRuntime.capture(session.state.get_owner(target.id)))
		guard = SpatialRules.capture_guard(session.context, [target], [target.cell], {})
		var refreshed := MageStatusEffect.apply(target, &"entangle", prepared["after"], guard, session.context, func() -> bool: return true)
		check(refreshed.status == ActionReceipt.APPLIED and target.vitals.get_balance() == 4.0 and target.control.entangled_turns == 1, "root refresh does not double again")
		var expired := session._queue.submit(ControlTurnEndCommand.new(target.faction, session.context.get_revision()), session.context)
		check(expired.status == ActionReceipt.APPLIED and target.vitals.get_balance() == 2.0 and target.control.entangled_turns == 0, "prebreak root expires back to D2")
		prepared = MageStatusEffect.prepare(target, &"entangle", source, "root-again", ArmorRuntime.capture(session.state.get_owner(target.id)))
		guard = SpatialRules.capture_guard(session.context, [target], [target.cell], {})
		applied = MageStatusEffect.apply(target, &"entangle", prepared["after"], guard, session.context, func() -> bool: return true)
		check(applied.status == ActionReceipt.APPLIED and target.vitals.get_balance() == 4.0, "second root applies after expiry")
		target.vitals.set_balance(7.0)
		expired = session._queue.submit(ControlTurnEndCommand.new(target.faction, session.context.get_revision()), session.context)
		check(expired.status == ActionReceipt.APPLIED and target.vitals.get_balance() == 3.0 and target.control.entangled_turns == 0, "unbroken reserve3 of10 halves up to2 of5, D3")
	session.close()

func _chain() -> void:
	for receiver_max: int in [3, 5]:
		var session := _fixture()
		var actor := session.units[0]
		var target := session.units[1]
		var receiver := session.units[3]
		check(session.board.move_unit(receiver, Vector2i(5, 3)), "chain receiver placed behind primary")
		receiver.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, float(receiver_max))
		actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
		target.vitals.set_balance(1.0)
		var receipt := _parity(session, "chain receiver B%d" % receiver_max)
		check(target.vitals.get_balance() == 2.0 and receiver.vitals.get_balance() == (1.0 if receiver_max == 3 else 3.0), "incoming chain I3 updates both D values")
		check(target.vitals.get_hp() == 16.0 and receiver.vitals.get_hp() == 17.0, "primary direct1 plus collision3; receiver collision3")
		check(target.cell == Vector2i(4, 3) and receiver.cell == (Vector2i(6, 3) if receiver_max == 3 else Vector2i(5, 3)), "only broken receiver moves")
		check(_events(receipt.get_events(), &"chain_link").size() == 1, "one chain link recorded")
		session.close()

	var triple := _fixture()
	var primary := triple.units[1]
	var middle := triple.units[3]
	var last := triple.units[5]
	check(triple.board.move_unit(middle, Vector2i(5, 3)) and triple.board.move_unit(last, Vector2i(6, 3)), "three-body line placed")
	triple.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	primary.vitals.set_balance(1.0)
	middle.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 3.0)
	last.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 2.0)
	var triple_receipt := _parity(triple, "three-body chain")
	check(_events(triple_receipt.get_events(), &"chain_link").size() == 2 and middle.vitals.get_balance() == 1.0 and last.vitals.get_balance() == 1.0 and last.cell == Vector2i(7, 3), "I4 transmits I3 then I2 and pushes third receiver")
	triple.close()

	var rooted_receiver := _fixture()
	var rooted_primary := rooted_receiver.units[1]
	var rooted_last := rooted_receiver.units[3]
	check(rooted_receiver.board.move_unit(rooted_last, Vector2i(5, 3)), "rooted chain receiver placed")
	rooted_receiver.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	rooted_primary.vitals.set_balance(1.0)
	rooted_last.control.entangled_turns = 1
	rooted_last.vitals.set_balance(7.0)
	var rooted_receipt := _parity(rooted_receiver, "rooted chain receiver")
	var rooted_break := false
	for event: Dictionary in _events(rooted_receipt.get_events(), &"balance_broken"):
		if event.get("target_unit_id") == rooted_last.id:
			rooted_break = event.get("balance_after") == 7.0 and event.get("control_after", {}).get("broken_while_entangled", false) == true
	check(rooted_break, "incoming I3 breaks rooted receiver at D7 with history before push")
	check(rooted_last.cell == Vector2i(6, 3) and rooted_last.control.entangled_turns == 0 and not rooted_last.control.broken_while_entangled and rooted_last.vitals.get_balance() == 2.0, "final receiver push removes root and converts D7 to D2")
	rooted_receiver.close()

	var dead_middle := _fixture()
	var dead_primary := dead_middle.units[1]
	var dying_receiver := dead_middle.units[3]
	var final_receiver := dead_middle.units[5]
	check(dead_middle.board.move_unit(dying_receiver, Vector2i(5, 3)) and dead_middle.board.move_unit(final_receiver, Vector2i(6, 3)), "dying middle chain line placed")
	dead_middle.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	dead_primary.vitals.set_balance(1.0)
	dying_receiver.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 3.0)
	dying_receiver.vitals.set_hp(2.0)
	final_receiver.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 2.0)
	var dead_receipt := _parity(dead_middle, "dying middle chain")
	check(not dying_receiver.is_alive() and _events(dead_receipt.get_events(), &"chain_link").size() == 2, "middle dies in pair after both links commit")
	check(final_receiver.vitals.get_hp() == 18.0 and final_receiver.vitals.get_balance() == 1.0 and final_receiver.cell == Vector2i(7, 3), "committed next pair damages and pushes last receiver")
	dead_middle.close()

	var dead_last := _fixture()
	var stationary_primary := dead_last.units[1]
	var dying_last := dead_last.units[3]
	check(dead_last.board.move_unit(dying_last, Vector2i(5, 3)), "dying final receiver placed")
	dead_last.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	stationary_primary.vitals.set_balance(1.0)
	dying_last.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 3.0)
	dying_last.vitals.set_hp(2.0)
	var dead_last_receipt := _parity(dead_last, "dying final receiver")
	check(not dying_last.is_alive() and dying_last.cell == Vector2i(5, 3) and stationary_primary.cell == Vector2i(4, 3), "final receiver dies from pair and primary does not follow corpse")
	check(_events(dead_last_receipt.get_events(), &"moved").is_empty(), "dead final receiver suppresses final push movement")
	dead_last.close()

	var guarded_receiver := _fixture()
	var guarded_primary := guarded_receiver.units[1]
	var blocker := guarded_receiver.units[3]
	check(guarded_receiver.board.move_unit(blocker, Vector2i(5, 3)), "guarded chain receiver placed")
	guarded_receiver.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	guarded_primary.vitals.set_balance(1.0)
	blocker.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 3.0)
	blocker.guard_stance = true
	var guarded_receipt := _parity(guarded_receiver, "guarded chain receiver")
	check(blocker.vitals.get_balance() == 1.0 and guarded_primary.cell == Vector2i(4, 3) and blocker.cell == Vector2i(5, 3), "Guard reduces incoming I3 to I1 and stops chain at B3")
	check(guarded_primary.vitals.get_hp() == 16.0 and blocker.vitals.get_hp() == 17.0 and _events(guarded_receipt.get_events(), &"chain_link").size() == 1, "Guard does not reduce pair collision damage three")
	guarded_receiver.close()

	var mixed := _fixture()
	var mixed_receiver := mixed.units[3]
	check(mixed.board.move_unit(mixed_receiver, Vector2i(5, 3)), "mixed receiver placed")
	mixed_receiver.rules_version = 0
	mixed_receiver.has_moved = false
	mixed.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	mixed.units[1].vitals.set_balance(1.0)
	var before := _snapshot(mixed)
	var rng_before := mixed.context.get_rng().to_dict().duplicate(true)
	var main_before := mixed.units[0].action_resources.get_main_left()
	var forecast := mixed.preview_attack(mixed.units[1].id)
	var rejection := mixed.attack_unit(mixed.units[1].id)
	check(forecast.status == ActionReceipt.REJECTED and rejection.status == ActionReceipt.REJECTED and rejection.reason == &"balance/mixed_rules", "mixed receiver rules reject before attack")
	check(_snapshot(mixed) == before and mixed.context.get_rng().to_dict() == rng_before and mixed.units[0].action_resources.get_main_left() == main_before, "mixed chain rejection preserves state RNG and main")
	mixed.close()

func _direct_kill() -> void:
	var session := _fixture()
	var target := session.units[1]
	target.vitals.set_hp(1.0)
	target.vitals.set_balance(3.0)
	var receipt := _parity(session, "direct kill")
	check(not target.is_alive() and target.vitals.get_balance() == 3.0 and target.cell == Vector2i(4, 3), "lethal direct damage skips balance and push")
	check(_events(receipt.get_events(), &"balance_changed").is_empty() and _events(receipt.get_events(), &"balance_broken").is_empty(), "dead primary has no balance event")
	session.close()

func _callback_fault() -> void:
	var session := _fixture()
	var target := session.units[1]
	target.vitals.set_balance(3.0)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var mutate := func(_old: float, _new: float) -> void: target.rules_version = 0
	target.vitals.balance_changed.connect(mutate)
	var receipt := session.attack_unit(target.id)
	target.vitals.balance_changed.disconnect(mutate)
	check(receipt.status == ActionReceipt.FAULTED and target.rules_version == 0, "balance callback changing rules marker faults")
	check(target.vitals.get_hp() == 19.0 and target.vitals.get_balance() == 2.0 and target.cell == Vector2i(4, 3) and session.context.get_rng().to_dict() == rng_before, "actual direct and balance prefix remain without push or RNG draw")
	check(_events(receipt.get_events(), &"moved").is_empty(), "callback fault suppresses pending push")
	session.close()

func _unroot_callback_fault() -> void:
	var session := _fixture()
	var actor := session.units[0]
	var target := session.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	actor.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 2.0)
	check(session.board.set_height_steps(target.cell, 2) and session.board.move_unit(target, Vector2i(4, 2)) and session.board.move_unit(target, Vector2i(4, 3)), "unroot fault setup gives target a two-step fall")
	target.control.entangled_turns = 1
	target.vitals.set_balance(6.0)
	var mutate := func(old: float, value: float) -> void:
		if old == 7.0 and value == 2.0: target.rules_version = 0
	target.vitals.balance_changed.connect(mutate)
	var receipt := session.attack_unit(target.id)
	target.vitals.balance_changed.disconnect(mutate)
	check(receipt.status == ActionReceipt.FAULTED and target.rules_version == 0, "unroot balance callback changing rules marker faults")
	check(target.cell == Vector2i(5, 3) and target.height == 0 and target.control.entangled_turns == 0 and not target.control.broken_while_entangled and target.vitals.get_balance() == 2.0, "fault preserves committed board move, control and D2 prefix")
	check(target.vitals.get_hp() == 19.0 and _events(receipt.get_events(), &"moved").size() == 1 and _events(receipt.get_events(), &"fell").is_empty(), "fault stops before pending fall damage")
	session.close()

func _control_event_validation() -> void:
	var session := _fixture()
	var target := session.units[1]
	target.control.entangled_turns = 1
	target.control.broken_while_entangled = true
	target.vitals.set_balance(7.0)
	var guard := SpatialRules.capture_guard(session.context, [target], [target.cell], {})
	check(guard != null, "rooted history refresh guard captures")
	if guard != null:
		var written := BalanceV09Control.write(target, target.control.to_dict(), &"refreshed", guard, session.context, func() -> bool: return true)
		var receipt: CommandStepResult = written["result"]
		check(receipt.status == ActionReceipt.APPLIED and receipt.events.size() == 1, "rooted history refresh creates control event")
		if receipt.events.size() == 1:
			var genuine: Dictionary = receipt.events[0]
			check(ActionEventValidator.valid_draft(genuine, session.context), "history-bearing control event with balance delta validates")
			var missing: Dictionary = genuine.duplicate(true)
			missing.erase("balance_v09")
			check(not ActionEventValidator.valid_draft(missing, session.context), "history-bearing control event without balance delta rejects")
			var wrong: Dictionary = genuine.duplicate(true)
			wrong["balance_v09"]["after"] = 6.0
			check(not ActionEventValidator.valid_draft(wrong, session.context), "history-bearing control event with false D rejects")
	session.close()

func _fall_overflow_admission() -> void:
	var session := _fixture()
	var actor := session.units[0]
	var target := session.units[1]
	actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	target.stats.set_base_value(StatTypes.StatType.HP_MAX, 1000000000000000.0)
	target.vitals.set_balance(3.0)
	var high := 2000000
	check(session.board.set_height_steps(actor.cell, high) and session.board.set_height_steps(target.cell, high), "overflow fall origin tiles raised")
	check(session.board.move_unit(actor, Vector2i(2, 3)) and session.board.move_unit(actor, Vector2i(3, 3)) and session.board.move_unit(target, Vector2i(4, 2)) and session.board.move_unit(target, Vector2i(4, 3)), "overflow fall units refresh board heights")
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var main_before := actor.action_resources.get_main_left()
	var forecast := session.preview_attack(target.id)
	var receipt := session.attack_unit(target.id)
	check(forecast.status == ActionReceipt.REJECTED and forecast.reason == &"armor/overflow" and receipt.status == ActionReceipt.REJECTED and receipt.reason == &"armor/overflow", "fall fraction overflow rejects during admission")
	check(not before.is_empty() and _snapshot(session) == before and target.vitals.get_hp() == 20.0 and target.cell == Vector2i(4, 3) and actor.action_resources.get_main_left() == main_before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before, "overflow admission preserves HP board main RNG and counters")
	session.close()

func _large_chain_impulse() -> void:
	var session := _fixture()
	var actor := session.units[0]
	var target := session.units[1]
	var receiver := session.units[3]
	check(session.board.move_unit(receiver, Vector2i(5, 3)), "large impulse chain receiver placed")
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var plan := PushChainRules.gather(session.board, actor, target, 1000000000000000.0)
	var links: Array = plan.get("plan", {}).get("links", [])
	check(plan.get("reason", &"invalid") == &"" and links.size() == 1, "large whole impulse admits one chain link")
	if links.size() == 1:
		var link: Dictionary = links[0]
		check(link.get("force", {}) == {"numerator": 999999999999999, "denominator": 1}, "large whole impulse retains exact I minus one force")
	check(not before.is_empty() and _snapshot(session) == before and session.context.get_rng().to_dict() == rng_before, "large impulse gather leaves inputs and RNG unchanged")
	session.close()

func _history_snapshot() -> void:
	var session := _fixture()
	var target := session.units[1]
	target.control.entangled_turns = 1
	target.control.broken_while_entangled = true
	target.vitals.set_balance(7.0)
	var before := _snapshot(session)
	var board_data := session.board.to_snapshot_dict()
	var restored := BattleBoard.from_snapshot_dict(board_data)
	check(not before.is_empty() and restored != null and restored.get_unit_by_id(target.id).control.broken_while_entangled and restored.get_unit_by_id(target.id).vitals.get_balance() == 7.0, "snapshot roundtrips rooted break history and D7")
	session.close()

func _worker_root_history() -> void:
	var session := _fixture()
	var target := session.units[1]
	session.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 4.0)
	target.control.entangled_turns = 1
	target.vitals.set_balance(6.0)
	session.board.set_terrain(Vector2i(5, 3), TerrainType.Type.WALL)
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var expected := session.preview_attack(target.id)
	var prepared := session.prepare_attack_forecast(target.id)
	var worker := AttackWorker.new()
	worker.start(prepared)
	var result: AttackForecast
	var deadline := Time.get_ticks_msec() + 5000
	while result == null and Time.get_ticks_msec() < deadline:
		result = worker.take_finished()
		if result == null: await create_timer(0.005).timeout
	worker.close()
	check(result != null, "rooted wall attack worker completes")
	if result != null:
		check(result.status == ActionReceipt.APPLIED and result.events == expected.events and result.steps == expected.steps and result.snapshot_after == expected.snapshot_after and result.rng_after == expected.rng_after and result.counters_after == expected.counters_after, "worker matches rooted wall forecast including control history")
		var history_found := false
		var board_units: Array = result.snapshot_after.get("board_snapshot", {}).get("board", {}).get("units", [])
		for data: Dictionary in board_units:
			if data.get("id") == target.id:
				history_found = data.get("control", {}).get("broken_while_entangled", false) == true and data.get("vitals", {}).get("balance", -1.0) == 7.0
		check(history_found, "worker snapshot carries rooted break history and D7")
		check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator, "worker leaves live graph RNG counters and allocator untouched")
		var receipt := session.attack_unit(target.id)
		check(receipt.status == result.status and receipt.get_events() == result.events and receipt.get_steps() == result.steps and _snapshot(session) == result.snapshot_after and session.context.get_rng().to_dict() == result.rng_after and session.context.simulation_counters() == result.counters_after, "rooted wall worker matches live queue")
		check(target.control.broken_while_entangled and target.control.entangled_turns == 1 and target.vitals.get_balance() == 7.0, "live rooted wall state retains break history")
	session.close()

func run() -> void:
	_break_and_repeat()
	_height()
	_wall_and_guard()
	_rooted_break()
	_root_apply_and_expire()
	_chain()
	_direct_kill()
	_callback_fault()
	_unroot_callback_fault()
	_control_event_validation()
	_fall_overflow_admission()
	_large_chain_impulse()
	_history_snapshot()
	await _worker_root_history()
	print("BALANCE V09 SPATIAL RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
