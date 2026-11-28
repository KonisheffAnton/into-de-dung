extends SceneTree

const AttackWorker = preload("res://scripts/demo/attack_forecast_worker.gd")

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 HIT INTEGRATION: " + label)

func _fixture(attack: float = 5.0, target_armor: int = 5, critical: bool = false, guarded: bool = false) -> BattleArmorSession:
	var session := BattleArmorSession.new()
	for y: int in session.board.height:
		for x: int in session.board.width:
			session.board.set_height_steps(Vector2i(x, y), 0)
			session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
	session.board.move_unit(session.units[0], Vector2i(3, 3))
	session.board.move_unit(session.units[1], Vector2i(4, 3))
	# Одинаковые ID определений сохраняют одинаковую максимальную броню у всех владельцев.
	for unit: UnitState in session.units:
		unit.armor.natural = {"physical": 0, "fire": 0}
		unit.armor.perks.clear()
		for item: ItemInstance in session.state.get_owner(unit.id)._items.values():
			var definition := item.get_definition()
			if definition.id == &"demo_guard_amulet": session.state.get_inventory(unit.id).remove_item(item)
			if definition.id == &"armor_coat": definition.armor_max = 6
			elif definition.id == &"armor_bracer": definition.armor_max = 4
			item.armor_remaining = mini(int(item.armor_remaining), definition.armor_max)
	var actor := session.units[0]
	var target := session.units[1]
	for unit: UnitState in [actor, target]:
		unit.rules_version = 9
		unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
		unit.stats.set_base_value(StatTypes.StatType.HP_MAX, 20.0)
		unit.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 4.0)
		unit.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
		unit.vitals.set_hp(20.0)
	actor.stats.set_base_value(StatTypes.StatType.STRENGTH, attack)
	actor.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
	for item: ItemInstance in session.state.get_owner(target.id)._items.values():
		item.armor_remaining = target_armor if item.get_definition().id == &"armor_coat" else 0
	var definition := session.context._attack_rules._definitions[0]
	definition.damage_components.clear()
	definition.critical_on_control = critical
	if critical:
		definition.damage_components.append({"type": "fire", "policy": "standard", "numerator": 2, "denominator": 1, "source": "flame_rune", "factor_num": 1, "factor_den": 1})
		target.control = ControlState.new()
		target.control.stunned_turns = 1
	target.guard_stance = guarded
	return session

func _snapshot(session: BattleArmorSession) -> Dictionary:
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	return captured.snapshot.to_dict() if captured.code == ItemSnapshotResult.Code.OK else {}

func _armor(session: BattleArmorSession) -> int:
	return int(ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(session.units[1].id)))["current"])

func _parity(session: BattleArmorSession, label: String) -> AttackForecast:
	var actor := session.units[0]
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var main_before := actor.action_resources.get_main_left()
	var move_before := actor.move_points_left
	var stat: Stat = actor.stats._stats[StatTypes.StatType.STRENGTH]
	var dirty_before := stat._cache_dirty
	var forecast := session.preview_attack(session.units[1].id)
	check(forecast.status == ActionReceipt.APPLIED and not before.is_empty(), label + " preview applies")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before and stat._cache_dirty == dirty_before, label + " preview leaves live state and raw stat cache untouched")
	var receipt := session.attack_unit(session.units[1].id)
	check(receipt.status == ActionReceipt.APPLIED and receipt.reason == forecast.reason and receipt.get_events() == forecast.events and receipt.get_steps() == forecast.steps, label + " queue and forecast receipts match")
	check(_snapshot(session) == forecast.snapshot_after and session.context.get_rng().to_dict() == forecast.rng_after and session.context.simulation_counters() == forecast.counters_after, label + " live snapshot RNG counters match")
	check(actor.action_resources.get_main_left() == main_before - 1 and actor.move_points_left == move_before, label + " spends one main and no movement")
	return forecast

func _boundary_cases() -> void:
	for armor: int in [5, 4]:
		var session := _fixture(5.0, armor)
		var board_data := session.board.to_snapshot_dict()
		var restored := BattleBoard.from_snapshot_dict(board_data)
		check(restored != null and restored.get_unit_by_id(session.units[0].id).rules_version == 9 and restored.get_unit_by_id(session.units[1].id).rules_version == 9, "board snapshot roundtrips V09 markers")
		_parity(session, "A%d hit5" % armor)
		check(_armor(session) == 0 and session.units[1].vitals.get_hp() == (20.0 if armor == 5 else 19.0), "A%d of 10 routes exact damage" % armor)
		session.close()

func _critical_and_guard() -> void:
	for guarded: bool in [false, true]:
		var session := _fixture(6.0, 0, true, guarded)
		var forecast := _parity(session, "critical guarded=%s" % str(guarded))
		check(session.units[1].vitals.get_hp() == (8.0 if guarded else 6.0), "critical base12 plus fire2 with guard reduction2")
		if guarded: check(session.units[1].guard_stance, "zero-armor guard stance remains active after receiving hit")
		var attacked: Dictionary = {}
		for event: Dictionary in forecast.events:
			if event.get("kind") == &"attacked": attacked = event
		check(not attacked.is_empty() and attacked.get("modifiers", {}).get("rules_version") == 9 and attacked.get("modifiers", {}).get("critical") == true, "V09 event carries critical modifier")
		if not attacked.is_empty():
			for key: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: attacked.erase(key)
			check(ActionEventValidator.valid_draft(attacked, session.context), "V09 event modifier validates")
			var malformed: Dictionary = attacked.duplicate(true)
			malformed["modifiers"]["rules_version"] = 9.0
			check(not ActionEventValidator.valid_draft(malformed, session.context), "fractional event rules marker rejects")
			malformed = attacked.duplicate(true)
			malformed["modifiers"]["height_bonus"] = -1
			check(not ActionEventValidator.valid_draft(malformed, session.context), "negative event height rejects")
		session.close()

func _mixed_rules() -> void:
	var session := _fixture()
	session.units[1].rules_version = 0
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var main_before := session.units[0].action_resources.get_main_left()
	var forecast := session.preview_attack(session.units[1].id)
	var receipt := session.attack_unit(session.units[1].id)
	check(forecast.status == ActionReceipt.REJECTED and forecast.reason == &"balance/mixed_rules" and receipt.status == ActionReceipt.REJECTED and receipt.reason == &"balance/mixed_rules", "mixed actor and target rules reject")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before and session.units[0].action_resources.get_main_left() == main_before, "mixed rule rejection leaves live state untouched")
	session.close()

func _mage_direct_guard() -> void:
	var session := _fixture(6.0, 0)
	var target := session.units[1]
	target.guard_stance = true
	target.bleeding = BleedingState.new()
	target.bleeding.stacked = true
	target.elemental = ElementalState.new()
	target.elemental.frozen_turns = 1
	var source := DamageSource.new(&"mage", 1, Vector2i(-1, -1), 0, 0)
	var prepared := MageEffectExecutor.prepare(session.context, target.id, target.cell, &"mage.fire", 4, 1, source, {}, &"mage.fire")
	check(prepared.get("reason", &"mage/unprepared") == &"" and prepared.has("request"), "direct mage fire prepares against frozen guarded V09 target")
	if prepared.has("request"):
		var request: DamageRequest = prepared["request"]
		var raw: Array[Dictionary] = request.armor_components
		check(raw.size() == 1 and raw[0]["type"] == "fire" and raw[0]["numerator"] == 4 and raw[0]["denominator"] == 1, "external mage raw fire stays four without legacy critical or guard scaling")
		var hit := ArmorHitExecutor.prepare(request, ArmorRuntime.capture(session.state.get_owner(target.id)), target.vitals.get_hp(), 20.0, session.context.get_rng(), true, session.context)
		check(hit.get("reason", &"invalid") == &"" and hit.get("hp_after", -1) == 18 and not hit.get("shattered", false), "Guard2 yields HP18 without frozen shatter")
	session.close()

func _pending_spatial() -> void:
	var session := _fixture()
	session.units[0].stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var receipt := session.attack_unit(session.units[1].id)
	check(receipt.status == ActionReceipt.REJECTED and receipt.reason == &"balance/spatial_pending", "old break and collision path cannot run under V09 marker")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before, "pending spatial branch rejects without resource or RNG writes")
	session.close()

func _worker_parity() -> void:
	var session := _fixture()
	for item: ItemInstance in session.state.get_owner(session.units[1].id)._items.values():
		if item.get_definition().id == &"armor_coat": item.armor_remaining = 3
		elif item.get_definition().id == &"armor_bracer": item.armor_remaining = 2
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var expected := session.preview_attack(session.units[1].id)
	var worker := AttackWorker.new()
	var prepared := session.prepare_attack_forecast(session.units[1].id)
	worker.start(prepared)
	var result: AttackForecast
	var deadline := Time.get_ticks_msec() + 5000
	while result == null and Time.get_ticks_msec() < deadline:
		result = worker.take_finished()
		if result == null: await create_timer(0.005).timeout
	worker.close()
	check(result != null, "V09 attack worker completes")
	if result != null:
		check(result.status == ActionReceipt.APPLIED and result.events == expected.events and result.steps == expected.steps and result.snapshot_after == expected.snapshot_after and result.rng_after == expected.rng_after and result.counters_after == expected.counters_after, "V09 worker matches synchronous forecast with armor RNG")
		check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator, "V09 worker leaves live graph RNG and allocator untouched")
		var receipt := session.attack_unit(session.units[1].id)
		check(receipt.status == result.status and receipt.get_events() == result.events and receipt.get_steps() == result.steps and _snapshot(session) == result.snapshot_after and session.context.get_rng().to_dict() == result.rng_after and session.context.simulation_counters() == result.counters_after, "V09 worker result matches live random armor selection")
		check(result.rng_after != rng_before, "multiple armor pieces consume planned RNG")
		check(AttackForecast.build_prepared(prepared).reason == &"preview/request_consumed", "V09 worker request is one shot")
	session.close()

func _callback_fault() -> void:
	var session := _fixture()
	var target := session.units[1]
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var callback := func(kind: StringName, _key: int, _before: Variant, _after: Variant) -> void:
		if kind == &"item": target.rules_version = 0
	target.armor.changed.connect(callback)
	var receipt := session.attack_unit(target.id)
	target.armor.changed.disconnect(callback)
	check(receipt.status == ActionReceipt.FAULTED and target.rules_version == 0, "armor callback changing rules marker faults")
	check(_armor(session) == 0 and target.vitals.get_hp() == 20.0 and session.context.get_rng().to_dict() == rng_before, "actual armor prefix remains, no HP or RNG write")
	check(not receipt.get_events().any(func(event: Dictionary) -> bool: return event.get("kind") == &"hit_resolved"), "fault has no completed hit event")
	session.close()

func run() -> void:
	_boundary_cases()
	_critical_and_guard()
	_mixed_rules()
	_callback_fault()
	_mage_direct_guard()
	_pending_spatial()
	await _worker_parity()
	print("BALANCE V09 HIT INTEGRATION RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
