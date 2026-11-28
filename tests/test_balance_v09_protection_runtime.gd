extends SceneTree

var passed: int = 0
var failed: int = 0

class PacketHit extends DamageCommand:
	func _init(hit: DamageRequest = null) -> void: super(hit)
	func get_kind() -> StringName: return &"v09_protection_test_hit"
	func copy_for_queue() -> Command: return PacketHit.new(request.copy())
	func validate(_context: ActionContext) -> StringName: return &""
	func execute(context: ActionContext) -> CommandStepResult:
		var target := context.get_state().get_board().get_unit_by_id(request.target_unit_id)
		var guard := SpatialRules.capture_guard(context, [target], [target.cell], {target.id: [StatTypes.StatType.HP_MAX]})
		return ArmorHitExecutor.execute(request, guard, context).result

class MultiHit extends Command:
	var target_id: int
	var amounts: Array[int]
	var source_kind: StringName
	func _init(id: int = 0, values: Array[int] = [], kind: StringName = &"attack") -> void:
		target_id = id; amounts = values.duplicate(); source_kind = kind
	func get_kind() -> StringName: return &"v09_protection_test_multi"
	func copy_for_queue() -> Command: return MultiHit.new(target_id, amounts, source_kind)
	func validate(_context: ActionContext) -> StringName: return &""
	func execute(context: ActionContext) -> CommandStepResult:
		var target := context.get_state().get_board().get_unit_by_id(target_id)
		var children: Array[Command] = []
		for amount: int in amounts:
			var raw: Array[Dictionary] = [{"type": "physical", "policy": "standard", "source": "attack", "numerator": amount, "denominator": 1}]
			var hit := ArmorAttack.request(target_id, raw, DamageSource.new(source_kind, 0, target.cell))
			hit.attack_group_id = context.damage_attack_group()
			children.append(PacketHit.new(hit))
		return CommandStepResult.applied([], children)

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 PROTECTION RUNTIME: " + label)

func _definitions(session: BattleArmorSession) -> Dictionary:
	var definitions: Dictionary = {}
	for owner: ItemOwnerState in session.state.get_owners():
		for id: StringName in owner._definitions: definitions[id] = owner._definitions[id].duplicate(true)
	return definitions

func _fixture() -> BattleArmorSession:
	var session := BattleArmorSession.new()
	for y: int in session.board.height:
		for x: int in session.board.width:
			session.board.set_height_steps(Vector2i(x, y), 0)
			session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
	for unit: UnitState in session.units:
		unit.rules_version = 9
		unit.status_order.clear()
		unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
		unit.stats.set_base_value(StatTypes.StatType.HP_MAX, 50.0)
		unit.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 5.0)
		unit.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
		unit.vitals.set_hp(50.0)
		unit.vitals.set_balance(0.0)
		unit.control = ControlState.new()
		unit.elemental = ElementalState.new()
		unit.bleeding = BleedingState.new()
		unit.bleeding.stacked = true
		unit.armor.natural = {"physical": 0, "fire": 0}
		unit.armor.perks.clear()
		unit.armor.shield.clear()
		unit.armor.raised_shield.clear()
		unit.combat_perks = CombatPerksState.new()
		unit.combat_perks.definition = CombatPerksDefinition.new()
		for item: ItemInstance in session.state.get_owner(unit.id)._items.values():
			var definition := item.get_definition()
			if definition.id == &"demo_guard_amulet": session.state.get_inventory(unit.id).remove_item(item)
			if definition.id == &"armor_coat": definition.armor_max = 6
			elif definition.id == &"armor_bracer": definition.armor_max = 4
			item.armor_remaining = 0
	var actor := session.units[0]
	actor.archetype_id = &"shieldbearer"
	actor.combat_perks.definition.passive_opportunist = true
	actor.combat_perks.uses_bonus_actions = true
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true))
	clock.catalog.append(RaiseShieldsCommand.definition())
	clock.catalog.sort_custom(func(a: AbilityDefinition, b: AbilityDefinition) -> bool: return String(a.ability_id) < String(b.ability_id))
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = 0
	clock.stage = "active"
	clock.mage_allowed = true
	session.state.abilities = clock
	return session

func _snapshot(session: BattleArmorSession) -> Dictionary:
	var capture := ItemSimulationSnapshot.capture(session.state, [])
	check(capture.code == ItemSnapshotResult.Code.OK, "snapshot capture is valid")
	return capture.snapshot.to_dict() if capture.snapshot != null else {}

func _submit(session: BattleArmorSession, command: Command, label: String) -> ActionReceipt:
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == ActionReceipt.APPLIED, label + " applies: " + String(receipt.reason))
	return receipt

func _parity(session: BattleArmorSession, command: Command, label: String) -> ActionReceipt:
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var preview := ForecastSimulation.run(session.context, session._queue, command)
	check(preview.status == ActionReceipt.APPLIED, label + " forecast applies: " + String(preview.reason))
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters, label + " forecast leaves live state RNG and counters")
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == preview.status and receipt.reason == preview.reason and receipt.get_events() == preview.events and receipt.get_steps() == preview.steps, label + " live events and steps match forecast")
	check(_snapshot(session) == preview.snapshot_after and session.context.get_rng().to_dict() == preview.rng_after and session.context.simulation_counters() == preview.counters_after, label + " live snapshot RNG and counters match forecast")
	return receipt

func _mage_shield(session: BattleArmorSession, target: UnitState) -> ActionReceipt:
	return _parity(session, MageCastCommand.new(&"mage.shield", target.id, session.context.get_revision(), target.cell), "mage shield")

func _hit(session: BattleArmorSession, target: UnitState, amounts: Array[int], kind: StringName = &"attack") -> ActionReceipt:
	return _submit(session, MultiHit.new(target.id, amounts, kind), "packet hit")

func _boundary(session: BattleArmorSession, operation: StringName) -> ActionReceipt:
	var clock := session.state.abilities
	return _submit(session, AbilityBoundaryCommand.new(operation, clock.team, clock.serials[clock.team], session.context.get_revision()), "clock " + String(operation))

func _next_team(session: BattleArmorSession) -> ActionReceipt:
	_boundary(session, &"close")
	_boundary(session, &"end")
	var incoming: int = 1 - session.state.abilities.team
	var tick := _submit(session, BleedingTurnCommand.new(incoming, session.context.get_revision()), "incoming status turn")
	_submit(session, BattleTurnRefill.new(session.living_ids(incoming), session.context.get_revision(), incoming), "incoming refill")
	_boundary(session, &"begin")
	_boundary(session, &"open")
	return tick

func _status(session: BattleArmorSession, target: UnitState, effect: StringName) -> CommandStepResult:
	var view := ArmorRuntime.capture(session.state.get_owner(target.id))
	var planned := ElementalRules.transition_for(target, effect, 1, {}, ElementalRules.freeze_gate(view, true), 10.0)
	if planned.get("reason", &"invalid") != &"": return CommandStepResult.faulted(planned["reason"])
	var guard := SpatialRules.capture_guard(session.context, [target], [target.cell], {})
	return ElementalRules.write(target, planned["after"], guard, session.context, effect)["result"]

func _burn(session: BattleArmorSession, target: UnitState) -> CommandStepResult:
	var source := DamageSource.new(&"mage", 3, Vector2i(-1, -1), 0, 0)
	var prepared := MageStatusEffect.prepare(target, &"burning", source, "protection-v09", ArmorRuntime.capture(session.state.get_owner(target.id)))
	if prepared.get("reason", &"invalid") != &"": return CommandStepResult.faulted(prepared["reason"])
	var guard := SpatialRules.capture_guard(session.context, [target], [target.cell], {})
	return MageStatusEffect.apply(target, &"burning", prepared["after"], guard, session.context, func() -> bool: return true)

func _poison(session: BattleArmorSession, target: UnitState) -> CommandStepResult:
	var source := DamageSource.new(&"mage", 26, Vector2i(-1, -1), 0, 0).to_dict()
	var view := ArmorRuntime.capture(session.state.get_owner(target.id))
	var planned := ElementalRules.transition_for(target, &"poison", 1, source, ElementalRules.freeze_gate(view, true), 10.0, 1, 2)
	if planned.get("reason", &"invalid") != &"": return CommandStepResult.faulted(planned["reason"])
	var guard := SpatialRules.capture_guard(session.context, [target], [target.cell], {})
	return ElementalRules.write(target, planned["after"], guard, session.context, &"poison")["result"]

func _activation_and_layers() -> void:
	var session := _fixture()
	var actor := session.units[0]
	# Владение активкой не выводится из отдельно изменяемого флага пассивки.
	actor.combat_perks.definition.passive_opportunist = false
	var activation := _parity(session, RaiseShieldsCommand.new(actor.id, session.context.get_revision()), "raise shields")
	check(actor.action_resources.get_main_left() == 0 and actor.action_resources.get_bonus_left() == 1 and actor.armor.protection_v09.raised.remaining == 6 and actor.armor.protection_v09.raised.ready_turn == 3, "activation costs one main and grants six with cooldown")
	check(activation.get_events().any(func(event: Dictionary) -> bool: return event.kind == &"protection_v09_changed" and event.operation == &"raise_activate"), "activation emits replayable protection event")
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var repeated := session._queue.submit(RaiseShieldsCommand.new(actor.id, session.context.get_revision()), session.context)
	check(repeated.status == ActionReceipt.REJECTED and repeated.reason == &"raise_shields/already_active" and _snapshot(session) == before and session.context.get_rng().to_dict() == rng, "repeat refuses without state or RNG change")
	session.close()

	session = _fixture()
	actor = session.units[0]
	actor.archetype_id = &"fighter"
	before = _snapshot(session)
	var wrong_class := session._queue.submit(RaiseShieldsCommand.new(actor.id, session.context.get_revision()), session.context)
	check(wrong_class.status == ActionReceipt.REJECTED and wrong_class.reason == &"raise_shields/not_owned" and _snapshot(session) == before, "opportunist flag does not grant another class Raise Shields or spend main")
	session.close()

	session = _fixture()
	actor = session.units[0]
	_mage_shield(session, actor)
	check(actor.armor.protection_v09.shield_layers == [{"id": 1, "remaining": 5, "expires_turn": 3, "order": 1}], "mage shield adds five point layer")
	_hit(session, actor, [3])
	check(actor.armor.protection_v09.shield_layers[0].remaining == 2 and actor.vitals.get_hp() == 50.0, "three point hit leaves two shield points and full HP")
	var guard := SpatialRules.capture_guard(session.context, [actor], [actor.cell], {})
	var added := BalanceV09ProtectionWriter.write(actor, &"shield_apply", {"serial": 1}, guard, session.context)
	check(added.result.status == &"APPLIED" and actor.armor.protection_v09.shield_layers.size() == 2 and BalanceV09ProtectionWriter.total(actor.armor.protection_v09) == 7, "second guarded application stacks to seven")
	session.close()

func _raised_packets() -> void:
	var session := _fixture()
	var actor := session.units[0]
	_submit(session, RaiseShieldsCommand.new(actor.id, session.context.get_revision()), "raise shields for series")
	var first := _hit(session, actor, [4, 4])
	check(actor.armor.protection_v09.raised.remaining == 0 and actor.vitals.get_hp() == 48.0, "same application spends four plus two then deals two HP")
	check(first.get_events().filter(func(event: Dictionary) -> bool: return event.kind == &"protection_v09_changed" and event.operation == &"raised_hit").size() == 2, "both positive subhits record raised budget transitions")
	_hit(session, actor, [1])
	check(actor.vitals.get_hp() == 47.0 and actor.armor.protection_v09.raised.remaining == 0, "new application does not refresh spent budget")
	session.close()

func _protection_order_and_sources() -> void:
	var session := _fixture()
	var actor := session.units[0]
	for item: ItemInstance in session.state.get_owner(actor.id)._items.values():
		if item.get_definition().id == &"armor_coat": item.armor_remaining = 3
	actor.guard_stance = true
	_mage_shield(session, actor)
	_submit(session, RaiseShieldsCommand.new(actor.id, session.context.get_revision()), "raise for combined protection")
	var receipt := _hit(session, actor, [19])
	var totals := ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(actor.id)))
	check(receipt.status == ActionReceipt.APPLIED and actor.armor.protection_v09.raised.remaining == 0 and actor.armor.protection_v09.shield_layers.is_empty() and totals.current == 0 and actor.vitals.get_hp() == 47.0, "Guard two then raised six then shield five then armor three leaves three HP damage")
	session.close()

	session = _fixture()
	actor = session.units[0]
	_mage_shield(session, actor)
	_submit(session, RaiseShieldsCommand.new(actor.id, session.context.get_revision()), "raise for status bypass")
	_hit(session, actor, [4], &"status")
	check(actor.armor.protection_v09.raised.active and actor.armor.protection_v09.raised.remaining == 6 and actor.armor.protection_v09.shield_layers[0].remaining == 1 and actor.vitals.get_hp() == 50.0, "status damage bypasses raised budget but spends magic shield")
	session.close()

func _expiry_and_acid() -> void:
	var session := _fixture()
	var actor := session.units[0]
	_mage_shield(session, actor)
	for item: ItemInstance in session.state.get_owner(actor.id)._items.values():
		if item.get_definition().id == &"armor_coat": item.armor_remaining = 3
	check(_status(session, actor, &"acid_apply").status == ActionReceipt.APPLIED, "acid status applies")
	_next_team(session)
	var first_own := _next_team(session)
	var totals := ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(actor.id)))
	check(first_own.status == ActionReceipt.APPLIED and actor.armor.protection_v09.shield_layers[0].remaining == 5 and totals.current == 0 and actor.vitals.get_hp() == 50.0, "first next own start retains shield and acid consumes armor only")
	check(_burn(session, actor).status == ActionReceipt.APPLIED and actor.status_order == ["burning"], "burn applied before second own start")
	_next_team(session)
	var second_own := _next_team(session)
	var expired_index := -1
	var damage_index := -1
	var events := second_own.get_events()
	for index: int in events.size():
		var event: Dictionary = events[index]
		if event.get("kind") == &"protection_v09_changed" and event.get("operation") == &"expire": expired_index = index
		if event.get("kind") == &"damaged" and damage_index < 0: damage_index = index
	check(second_own.status == ActionReceipt.APPLIED and actor.armor.protection_v09.shield_layers.is_empty() and actor.vitals.get_hp() < 50.0, "second next own start expires shield before burning damage")
	check(expired_index >= 0 and damage_index >= 0 and expired_index < damage_index, "expiry event precedes status HP event")
	session.close()

func _fault_prefix() -> void:
	var session := _fixture()
	var actor := session.units[0]
	_mage_shield(session, actor)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var mutate := func(kind: StringName, _key: int, _old: int, _new: int) -> void:
		if kind == &"protection_v09": actor.rules_version = 0
	actor.armor.changed.connect(mutate)
	var fault := session._queue.submit(MultiHit.new(actor.id, [9]), session.context)
	actor.armor.changed.disconnect(mutate)
	check(fault.status == ActionReceipt.FAULTED and actor.armor.protection_v09.shield_layers.is_empty() and actor.vitals.get_hp() == 50.0 and session.context.get_rng().to_dict() == rng, "callback faults after shield consumption before HP or RNG write")
	check(fault.get_events().any(func(event: Dictionary) -> bool: return event.kind == &"protection_v09_changed" and event.operation == &"shield_hit"), "fault preserves actual protection event prefix")
	session.close()

func _ordinary_attack_parity() -> void:
	var session := _fixture()
	for index: int in session.units.size():
		var unit := session.units[index]
		if unit.is_alive(): session.board.move_unit(unit, Vector2i(index, 0))
	var actor := session.units[0]
	var target := session.units[1]
	session.board.move_unit(actor, Vector2i(3, 3))
	session.board.move_unit(target, Vector2i(4, 3))
	var guard := SpatialRules.capture_guard(session.context, [target], [target.cell], {})
	var applied := BalanceV09ProtectionWriter.write(target, &"shield_apply", {"serial": 1}, guard, session.context)
	check(applied.result.status == &"APPLIED" and target.armor.protection_v09.shield_layers.size() == 1, "enemy shield setup uses guarded writer")
	var attack := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, &"demo_strike", session.context.get_revision())
	var receipt := _parity(session, attack, "ordinary attack on shield")
	check(receipt.status == ActionReceipt.APPLIED and target.armor.protection_v09.shield_layers.is_empty() and target.vitals.get_hp() < 50.0, "ordinary attack consumes shield then damages HP")
	session.close()

func _snapshot_and_admission() -> void:
	var session := _fixture()
	var actor := session.units[0]
	_mage_shield(session, actor)
	var snapshot := _snapshot(session)
	var missing_clock := snapshot.duplicate(true)
	missing_clock.erase("abilities")
	var missing_result := ItemSimulationSnapshot.from_dict(missing_clock)
	check(missing_result.code == ItemSnapshotResult.Code.SNAPSHOT_INVALID and missing_result.reason == "ability/protection_capability", "active protection requires ability clock in snapshot envelope")
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	var restored := captured.snapshot.instantiate(_definitions(session))
	check(restored.code == ItemSnapshotResult.Code.OK and restored.state.get_board().get_unit_by_id(actor.id).armor.protection_v09 == actor.armor.protection_v09, "protection survives full snapshot roundtrip")
	if restored.state != null:
		var copy_unit := restored.state.get_board().get_unit_by_id(actor.id)
		copy_unit.armor.protection_v09.shield_layers[0].remaining = 1
		check(actor.armor.protection_v09.shield_layers[0].remaining == 5 and _snapshot(session) == snapshot, "snapshot clone has independent nested layers")
		ForecastSimulation.close(restored.state)
	var bad := actor.armor.to_dict()
	bad["shield"] = SpellShield.make(&"mage.shield", 6, 1)
	check(not ArmorState.valid(bad), "legacy shield and new protection cannot coexist")
	var old := actor.rules_version
	actor.rules_version = 0
	check(actor.to_snapshot_dict().is_empty(), "legacy mode rejects new protection snapshot")
	actor.rules_version = old
	session.close()

func _status_source_snapshot_boundaries() -> void:
	var session := _fixture()
	var target := session.units[1]
	check(_poison(session, target).status == ActionReceipt.APPLIED and target.elemental.poison_queue.size() == 2, "source codec fixture has two poison records")
	var ordinary := _snapshot(session)
	check(ItemSimulationSnapshot.from_dict(ordinary).code == ItemSnapshotResult.Code.OK, "noncard poison queue snapshot validates without deck")
	var units: Array = ordinary["board_snapshot"]["board"]["units"]
	var unit_index := -1
	for index: int in units.size():
		if units[index]["id"] == target.id: unit_index = index
	check(unit_index >= 0, "poison target present in board snapshot")
	if unit_index >= 0:
		var hidden_card := ordinary.duplicate(true)
		var elemental: Dictionary = hidden_card["board_snapshot"]["board"]["units"][unit_index]["elemental"]
		var card_source := DamageSource.new(&"mage", 25, Vector2i(-1, -1), 0, 0).to_dict()
		var latest_source := DamageSource.new(&"mage", 26, Vector2i(-1, -1), 0, 0).to_dict()
		elemental["poison_queue"][0]["source"] = card_source
		check(elemental["poison_queue"][1]["source"] == latest_source and elemental["poison_source"] == latest_source and not hidden_card.has("deck"), "card source exists only in first queued record")
		var card_result := ItemSimulationSnapshot.from_dict(hidden_card)
		check(card_result.code == ItemSnapshotResult.Code.SNAPSHOT_INVALID and card_result.reason == "deck/source_capability", "hidden card source requires deck capability")
		var historical := ordinary.duplicate(true)
		var historical_elemental: Dictionary = historical["board_snapshot"]["board"]["units"][unit_index]["elemental"]
		var departed_id := 999999
		var departed_source := DamageSource.new(&"attack", 0, Vector2i(1, 1), departed_id, departed_id).to_dict()
		historical_elemental["poison_queue"][0]["source"] = departed_source.duplicate(true)
		historical_elemental["poison_queue"][1]["source"] = departed_source.duplicate(true)
		historical_elemental["poison_source"] = departed_source.duplicate(true)
		var historical_result := ItemSimulationSnapshot.from_dict(historical)
		check(session.board.get_unit_by_id(departed_id) == null and historical_result.code == ItemSnapshotResult.Code.OK, "historical attack author may be absent from board when poison queue owns contribution")
	session.close()

func _event_validation() -> void:
	var session := _fixture()
	var actor := session.units[0]
	var receipt := _mage_shield(session, actor)
	var found := false
	for published: Dictionary in receipt.get_events():
		if published.get("kind") != &"protection_v09_changed": continue
		found = true
		var draft := published.duplicate(true)
		for field: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: draft.erase(field)
		check(BalanceV09ProtectionWriter.valid_event(draft) and ActionEventValidator.valid_draft(draft, session.context), "genuine transition event replays")
		var forged := draft.duplicate(true)
		forged["after"]["shield_layers"][0]["remaining"] = 4
		check(not BalanceV09ProtectionWriter.valid_event(forged) and not ActionEventValidator.valid_draft(forged, session.context), "forged protection after state rejects")
	check(found, "mage shield emits protection event")
	session.close()

func _thread_forecast_and_freshness() -> void:
	var session := _fixture()
	var actor := session.units[0]
	var guard := SpatialRules.capture_guard(session.context, [actor], [actor.cell], {})
	var added := BalanceV09ProtectionWriter.write(actor, &"shield_apply", {"serial": 1}, guard, session.context)
	check(added.result.status == &"APPLIED" and actor.armor.protection_v09.shield_layers[0].remaining == 5, "thread fixture starts with a real guarded shield layer")
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var command := RaiseShieldsCommand.new(actor.id, session.context.get_revision())
	var expected := ForecastSimulation.run(session.context, session._queue, command)
	check(expected.status == ActionReceipt.APPLIED, "synchronous raise forecast applies over existing layer")
	var prepared := ForecastSimulation.prepare(session.context, session._queue, command)
	var owned := ForecastSimulation.take_prepared(prepared)
	check(owned != null and owned.reason == &"", "raise forecast transfers detached prepared request")
	if owned != null:
		var thread := Thread.new()
		var started := thread.start(ForecastSimulation.run_prepared.bind(owned), Thread.PRIORITY_LOW)
		check(started == OK, "raise forecast starts real worker thread")
		if started == OK:
			var deadline := Time.get_ticks_msec() + 5000
			while thread.is_alive() and Time.get_ticks_msec() < deadline: await create_timer(0.005).timeout
			check(not thread.is_alive(), "raise forecast worker completes within deadline")
			var result := thread.wait_to_finish() as ForecastSimulation
			check(result != null and result.status == expected.status and result.events == expected.events and result.steps == expected.steps and result.snapshot_after == expected.snapshot_after and result.rng_after == expected.rng_after and result.counters_after == expected.counters_after, "thread raise forecast matches synchronous result")
			check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator, "thread preparation and run leave live state RNG counters and allocator untouched")
			var live := session._queue.submit(command, session.context)
			check(result != null and live.status == result.status and live.get_events() == result.events and live.get_steps() == result.steps and _snapshot(session) == result.snapshot_after and session.context.get_rng().to_dict() == result.rng_after and session.context.simulation_counters() == result.counters_after, "thread raise forecast matches live queue")
		else:
			ForecastSimulation.discard_prepared(owned)
	session.close()

	# Freshness поддерживает только точный BattleCoreReactionsSession, поэтому
	# свидетель проверяется на его собственном игровом графе.
	var live_session := BattleCoreReactionsSession.new()
	var unit := live_session.units[0]
	unit.rules_version = 9
	unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
	unit.armor.shield.clear()
	unit.armor.raised_shield.clear()
	var layered := BalanceV09Protection.add_shield(BalanceV09Protection.make(), 0)
	var raised := BalanceV09Protection.activate(layered["after"], 1)
	check(layered.reason == &"" and raised.reason == &"", "freshness fixture combines layer and active raised budget")
	unit.armor.protection_v09 = raised["after"]
	var revision := live_session.context.get_revision()
	var witness := BattleForecastFreshness.capture(live_session)
	check(witness != null and witness.matches(live_session), "freshness captures unchanged protection graph")
	if witness != null:
		unit.armor.protection_v09.shield_layers[0].remaining = 4
		check(live_session.context.get_revision() == revision and not witness.matches(live_session), "same-revision nested shield consumption invalidates freshness")
		unit.armor.protection_v09.shield_layers[0].remaining = 5
		check(witness.matches(live_session), "restored exact protection values match witness")
	live_session.close()

func run() -> void:
	_activation_and_layers()
	_raised_packets()
	_protection_order_and_sources()
	_expiry_and_acid()
	_fault_prefix()
	_ordinary_attack_parity()
	_snapshot_and_admission()
	_status_source_snapshot_boundaries()
	_event_validation()
	await _thread_forecast_and_freshness()
	print("BALANCE V09 PROTECTION RUNTIME: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
