extends SceneTree

var passed: int = 0
var failed: int = 0

class PacketHit extends DamageCommand:
	func _init(hit: DamageRequest = null) -> void: super(hit)
	func get_kind() -> StringName: return &"v09_cover_test_hit"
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
	func get_kind() -> StringName: return &"v09_cover_test_multi"
	func copy_for_queue() -> Command: return MultiHit.new(target_id, amounts, source_kind)
	func validate(_context: ActionContext) -> StringName: return &""
	func execute(context: ActionContext) -> CommandStepResult:
		var target := context.get_state().get_board().get_unit_by_id(target_id)
		var children: Array[Command] = []
		for amount: int in amounts:
			var raw: Array[Dictionary] = [{"type": "physical", "policy": "standard", "source": "attack", "numerator": amount, "denominator": 1}]
			var source := DamageSource.new(&"mage", 3, Vector2i(-1, -1), 0, 0) if source_kind == &"mage" else DamageSource.new(source_kind, 0, target.cell)
			var hit := ArmorAttack.request(target_id, raw, source)
			hit.attack_group_id = context.damage_attack_group()
			children.append(PacketHit.new(hit))
		return CommandStepResult.applied([], children)

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 COVER RUNTIME: " + label)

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
	for index: int in session.units.size():
		var unit := session.units[index]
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
		for item: ItemInstance in session.state.get_owner(unit.id)._items.values():
			var definition := item.get_definition()
			if definition.id == &"demo_guard_amulet": session.state.get_inventory(unit.id).remove_item(item)
			if definition.id == &"armor_coat": definition.armor_max = 6
			elif definition.id == &"armor_bracer": definition.armor_max = 4
			item.armor_remaining = 0
		session.board.move_unit(unit, Vector2i(index, 0))
	var tank := session.units[0]
	var ally := session.units[2]
	var second := session.units[4]
	for protector: UnitState in [tank, second]:
		protector.archetype_id = &"shieldbearer"
		protector.combat_perks.cover_v09 = BalanceV09Cover.make()
	ally.combat_perks.definition.passive_opportunist = true
	ally.archetype_id = &"shieldbearer"
	ally.combat_perks.uses_bonus_actions = true
	session.board.move_unit(tank, Vector2i(3, 3))
	session.board.move_unit(ally, Vector2i(4, 3))
	session.board.move_unit(second, Vector2i(4, 4))
	session.board.move_unit(session.units[1], Vector2i(5, 3))
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true))
	clock.catalog.append(BalanceV09CoverRules.definition())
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
	check(capture.code == ItemSnapshotResult.Code.OK, "snapshot is valid: " + capture.reason)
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
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters, label + " preview leaves live state RNG and counters")
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == preview.status and receipt.reason == preview.reason and receipt.get_events() == preview.events and receipt.get_steps() == preview.steps, label + " live events and steps match forecast")
	check(_snapshot(session) == preview.snapshot_after and session.context.get_rng().to_dict() == preview.rng_after and session.context.simulation_counters() == preview.counters_after, label + " live snapshot RNG and counters match forecast")
	return receipt

func _cover(session: BattleArmorSession, tank: UnitState, ally: UnitState, parity: bool = false) -> ActionReceipt:
	var command := GuardCommand.new(tank.id, session.context.get_revision(), CombatPerksState.Mode.COVER, ally.id)
	return _parity(session, command, "cover activation") if parity else _submit(session, command, "cover activation")

func _hit(session: BattleArmorSession, ally: UnitState, amounts: Array[int], kind: StringName = &"attack") -> ActionReceipt:
	return _submit(session, MultiHit.new(ally.id, amounts, kind), "cover packet")

func _uses(receipt: ActionReceipt) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event: Dictionary in receipt.get_events():
		if event.get("kind") == &"cover_v09_used": result.append(event)
	return result

func _boundary(session: BattleArmorSession, operation: StringName) -> void:
	var clock := session.state.abilities
	_submit(session, AbilityBoundaryCommand.new(operation, clock.team, clock.serials[clock.team], session.context.get_revision()), "clock " + String(operation))

func _next_team(session: BattleArmorSession) -> ActionReceipt:
	_boundary(session, &"close")
	_boundary(session, &"end")
	var incoming: int = 1 - session.state.abilities.team
	var tick := _submit(session, BleedingTurnCommand.new(incoming, session.context.get_revision()), "incoming status turn")
	_submit(session, BattleTurnRefill.new(session.living_ids(incoming), session.context.get_revision(), incoming), "incoming refill")
	_boundary(session, &"begin")
	_boundary(session, &"open")
	return tick

func _burn(session: BattleArmorSession, target: UnitState) -> CommandStepResult:
	var source := DamageSource.new(&"mage", 3, Vector2i(-1, -1), 0, 0)
	var prepared := MageStatusEffect.prepare(target, &"burning", source, "cover-v09", ArmorRuntime.capture(session.state.get_owner(target.id)))
	if prepared.get("reason", &"invalid") != &"": return CommandStepResult.faulted(prepared["reason"])
	var guard := SpatialRules.capture_guard(session.context, [target], [target.cell], {})
	return MageStatusEffect.apply(target, &"burning", prepared["after"], guard, session.context, func() -> bool: return true)

func _activation_and_clock() -> void:
	var session := _fixture()
	var tank := session.units[0]
	var ally := session.units[2]
	var activation := _cover(session, tank, ally, true)
	check(activation.status == ActionReceipt.APPLIED and tank.action_resources.get_main_left() == 0 and not tank.guard_stance and tank.combat_perks.cover_v09 == {"schema_version": 1, "target_id": ally.id, "expires_turn": 2, "ready_turn": 3}, "public cover pays one main without Guard stance")
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var repeat := session._queue.submit(GuardCommand.new(tank.id, session.context.get_revision(), CombatPerksState.Mode.COVER, ally.id), session.context)
	check(repeat.status == ActionReceipt.REJECTED and repeat.reason == &"cover/already_active" and _snapshot(session) == before and session.context.get_rng().to_dict() == rng, "active cover cannot be repaid or refreshed")
	check(_burn(session, tank).status == ActionReceipt.APPLIED, "burn applied for expiry ordering")
	_next_team(session)
	var own_start := _next_team(session)
	var expire_index := -1
	var damage_index := -1
	for index: int in own_start.get_events().size():
		var event: Dictionary = own_start.get_events()[index]
		if event.get("kind") == &"cover_v09_changed" and event.get("operation") == &"expire": expire_index = index
		if event.get("kind") == &"damaged" and damage_index < 0: damage_index = index
	check(tank.combat_perks.cover_v09.target_id == 0 and tank.combat_perks.cover_v09.ready_turn == 3 and expire_index >= 0 and damage_index > expire_index, "next own start expires cover before burning HP damage")
	var cooldown := GuardCommand.new(tank.id, session.context.get_revision(), CombatPerksState.Mode.COVER, ally.id)
	check(cooldown.validate(session.context) == &"cover/cooldown", "one-turn cooldown blocks next own turn")
	_next_team(session); _next_team(session)
	check(GuardCommand.new(tank.id, session.context.get_revision(), CombatPerksState.Mode.COVER, ally.id).validate(session.context) == &"", "following own turn admits cover again")
	session.close()

func _move_budgets() -> void:
	for points: int in [0, 2, 4]:
		var session := _fixture()
		var tank := session.units[0]
		var ally := session.units[2]
		_cover(session, tank, ally)
		tank.move_points_left = float(points)
		var receipt := _hit(session, ally, [4, 4])
		var expected_uses := points / 2
		check(_uses(receipt).size() == expected_uses and ally.vitals.get_hp() == float(42 + expected_uses * 3) and tank.move_points_left == float(points - expected_uses * 2), "movement %d pays exactly %d useful cover reactions" % [points, expected_uses])
		session.close()

func _two_tanks_and_shield() -> void:
	var session := _fixture()
	var first := session.units[0]
	var ally := session.units[2]
	var second := session.units[4]
	_cover(session, first, ally)
	_cover(session, second, ally)
	var guard := SpatialRules.capture_guard(session.context, [ally], [ally.cell], {})
	var shield := BalanceV09ProtectionWriter.write(ally, &"shield_apply", {"serial": 1}, guard, session.context)
	check(shield.result.status == &"APPLIED", "ally receives separate five point shield")
	var stopped := _hit(session, ally, [3])
	check(_uses(stopped).size() == 1 and _uses(stopped)[0].actor_unit_id == first.id and _uses(stopped)[0].absorbed == 3 and first.move_points_left == 3.0 and second.move_points_left == 5.0 and ally.armor.protection_v09.shield_layers[0].remaining == 5, "lowest ID covers first; zero packet stops later tank and saves shield")
	if not _uses(stopped).is_empty():
		var used_draft: Dictionary = _uses(stopped)[0].duplicate(true)
		for key: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: used_draft.erase(key)
		check(ActionEventValidator.valid_draft(used_draft, session.context), "genuine cover use event validates")
		used_draft["absorbed"] = 4
		check(not ActionEventValidator.valid_draft(used_draft, session.context), "forged over-cap cover use event rejects")
	var both := _hit(session, ally, [5])
	var uses := _uses(both)
	check(uses.size() == 2 and uses[0].actor_unit_id == first.id and uses[0].absorbed == 3 and uses[1].actor_unit_id == second.id and uses[1].absorbed == 2 and ally.armor.protection_v09.shield_layers[0].remaining == 5 and ally.vitals.get_hp() == 50.0, "two tanks spend in ID order and stop before magic shield")
	session.close()

func _external_sources_do_not_pay_cover() -> void:
	for kind: StringName in [&"mage", &"status"]:
		var session := _fixture()
		var tank := session.units[0]
		var ally := session.units[2]
		_cover(session, tank, ally)
		var before_move := tank.move_points_left
		var hit := _hit(session, ally, [4], kind)
		check(hit.status == ActionReceipt.APPLIED and _uses(hit).is_empty() and tank.move_points_left == before_move and ally.vitals.get_hp() == 46.0, "external %s damage never pays Cover" % String(kind))
		session.close()

func _live_eligibility_and_refusals() -> void:
	var session := _fixture()
	var tank := session.units[0]
	var ally := session.units[2]
	var enemy := session.units[1]
	var baseline := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var main := tank.action_resources.get_main_left()
	for invalid_target: UnitState in [enemy, session.units[3]]:
		var rejected := session._queue.submit(GuardCommand.new(tank.id, session.context.get_revision(), CombatPerksState.Mode.COVER, invalid_target.id), session.context)
		check(rejected.status == ActionReceipt.REJECTED and rejected.reason == &"cover/invalid_target" and tank.action_resources.get_main_left() == main and _snapshot(session) == baseline and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters, "hostile or distant target refuses without payment")
	session.board.move_unit(tank, Vector2i(2, 3))
	var separated := _snapshot(session)
	var blocked := session._queue.submit(GuardCommand.new(tank.id, session.context.get_revision(), CombatPerksState.Mode.COVER, ally.id), session.context)
	check(blocked.status == ActionReceipt.REJECTED and blocked.reason == &"cover/invalid_target" and tank.action_resources.get_main_left() == main and _snapshot(session) == separated, "nonadjacent ally refuses before main payment")
	session.board.move_unit(tank, Vector2i(3, 3))
	tank.control.stunned_turns = 1
	var stunned := session._queue.submit(GuardCommand.new(tank.id, session.context.get_revision(), CombatPerksState.Mode.COVER, ally.id), session.context)
	check(stunned.status == ActionReceipt.REJECTED and stunned.reason == &"control/stunned" and tank.action_resources.get_main_left() == main, "stunned actor cannot pay for cover")
	tank.control.stunned_turns = 0
	_cover(session, tank, ally)
	check(BalanceV09CoverRules.candidates(session.context, ally) == [tank.id], "active adjacent tank is eligible")
	tank.control.entangled_turns = 1
	check(BalanceV09CoverRules.candidates(session.context, ally) == [tank.id], "roots do not block stationary cover reaction")
	tank.control.entangled_turns = 0
	tank.control.stunned_turns = 1
	check(BalanceV09CoverRules.candidates(session.context, ally).is_empty(), "stun blocks reaction")
	tank.control.stunned_turns = 0
	tank.elemental.frozen_turns = 1
	check(BalanceV09CoverRules.candidates(session.context, ally).is_empty(), "freeze blocks reaction")
	tank.elemental.frozen_turns = 0
	var away: Array[Vector2i] = [tank.cell, Vector2i(2, 3)]
	_submit(session, MoveCommand.new(tank.id, away, session.context.get_revision()), "own cover movement away")
	check(tank.combat_perks.cover_v09.target_id == ally.id and BalanceV09CoverRules.candidates(session.context, ally).is_empty(), "movement retains selection but distance disables reaction")
	var back: Array[Vector2i] = [tank.cell, Vector2i(3, 3)]
	_submit(session, MoveCommand.new(tank.id, back, session.context.get_revision()), "own cover movement back")
	check(tank.combat_perks.cover_v09.target_id == ally.id and BalanceV09CoverRules.candidates(session.context, ally) == [tank.id], "returning adjacent re-enables reaction")
	# Повторная выдача main в тесте изолирует сохранность выбора при атаке.
	tank.action_resources._set_for_refill(1, 1)
	session.board.move_unit(enemy, Vector2i(3, 4))
	_submit(session, AttackCommand.new(tank.id, enemy.id, tank.cell, enemy.cell, &"demo_strike", session.context.get_revision()), "own attack during cover")
	check(tank.combat_perks.cover_v09.target_id == ally.id, "own attack does not cancel cover selection")
	session.close()

func _snapshot_and_events() -> void:
	var session := _fixture()
	var tank := session.units[0]
	var ally := session.units[2]
	var activation := _cover(session, tank, ally)
	var full := _snapshot(session)
	var capture := ItemSimulationSnapshot.capture(session.state, [])
	var restored := capture.snapshot.instantiate(_definitions(session))
	check(restored.code == ItemSnapshotResult.Code.OK and restored.state.get_board().get_unit_by_id(tank.id).combat_perks.cover_v09 == tank.combat_perks.cover_v09, "active cover survives full snapshot roundtrip")
	if restored.state != null:
		var clone := restored.state.get_board().get_unit_by_id(tank.id)
		clone.combat_perks.cover_v09.target_id = 0
		check(tank.combat_perks.cover_v09.target_id == ally.id and _snapshot(session) == full, "snapshot clone is independent")
		ForecastSimulation.close(restored.state)
	var old: int = tank.rules_version
	tank.rules_version = 0
	check(tank.to_snapshot_dict().is_empty(), "legacy unit cannot serialize new cover")
	tank.rules_version = old
	var found := false
	for published: Dictionary in activation.get_events():
		if published.get("kind") != &"cover_v09_changed": continue
		found = true
		var draft := published.duplicate(true)
		for key: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: draft.erase(key)
		check(BalanceV09CoverRules.valid_event(draft) and ActionEventValidator.valid_draft(draft, session.context), "genuine cover activation event validates")
		var forged := draft.duplicate(true)
		forged["after"]["ready_turn"] += 1
		check(not ActionEventValidator.valid_draft(forged, session.context), "forged cover timing event rejects")
	check(found, "activation emits cover transition event")
	session.close()

func _callback_prefixes() -> void:
	var session := _fixture()
	var first := session.units[0]
	var ally := session.units[2]
	var second := session.units[4]
	_cover(session, first, ally)
	_cover(session, second, ally)
	_submit(session, RaiseShieldsCommand.new(ally.id, session.context.get_revision()), "ally raises defense before cover")
	var mutate_raised := func(kind: StringName, _key: int, _old: int, _new: int) -> void:
		if kind == &"protection_v09": second.move_points_left = 1.0
	ally.armor.changed.connect(mutate_raised)
	var raised_fault := session._queue.submit(MultiHit.new(ally.id, [10]), session.context)
	ally.armor.changed.disconnect(mutate_raised)
	check(raised_fault.status == ActionReceipt.FAULTED and ally.armor.protection_v09.raised.remaining == 0 and first.move_points_left == 5.0 and ally.vitals.get_hp() == 50.0, "raised callback mutation faults after raised prefix before cover or HP")
	check(raised_fault.get_events().any(func(event: Dictionary) -> bool: return event.kind == &"protection_v09_changed" and event.operation == &"raised_hit") and _uses(raised_fault).is_empty(), "raised fault retains only committed raised event")
	session.close()

	session = _fixture()
	first = session.units[0]
	ally = session.units[2]
	second = session.units[4]
	_cover(session, first, ally)
	_cover(session, second, ally)
	var guard := SpatialRules.capture_guard(session.context, [ally], [ally.cell], {})
	var shield := BalanceV09ProtectionWriter.write(ally, &"shield_apply", {"serial": 1}, guard, session.context)
	check(shield.result.status == &"APPLIED", "layer callback fixture has shield")
	var mutate_layer := func(kind: StringName, _key: int, _old: int, _new: int) -> void:
		if kind == &"protection_v09": first.move_points_left = 0.0
	ally.armor.changed.connect(mutate_layer)
	var layer_fault := session._queue.submit(MultiHit.new(ally.id, [10]), session.context)
	ally.armor.changed.disconnect(mutate_layer)
	check(layer_fault.status == ActionReceipt.FAULTED and ally.armor.protection_v09.shield_layers[0].remaining == 1 and ally.vitals.get_hp() == 50.0, "layer callback mutation faults after cover and shield prefix before HP")
	check(_uses(layer_fault).size() == 2 and layer_fault.get_events().any(func(event: Dictionary) -> bool: return event.kind == &"protection_v09_changed" and event.operation == &"shield_hit"), "layer fault preserves two cover events and consumed shield event")
	session.close()

func _unarmored_cover_and_push() -> void:
	for chain: bool in [false, true]:
		var session := _fixture()
		var tank := session.units[0]
		var ally := session.units[2]
		var enemy := session.units[1]
		var blocker := session.units[4]
		# Чистый валидный граф без armor capability у наблюдателя. Общие item IDs
		# сохраняют одинаковые определения у всех владельцев.
		for owner: ItemOwnerState in session.state.get_owners():
			for definition: ItemDef in owner._definitions.values(): definition.armor_max = 0
			for item: ItemInstance in owner._items.values(): item.armor_remaining = 0
		tank.armor = null; tank.bleeding = null; tank.elemental = null
		session.board.move_unit(blocker, Vector2i(6, 0))
		session.board.move_unit(tank, Vector2i(4, 4))
		if chain:
			session.board.move_unit(blocker, Vector2i(3, 3))
			blocker.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, 1.0)
		enemy.stats.set_base_value(StatTypes.StatType.STRENGTH, 4.0)
		enemy.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
		enemy.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 6.0)
		var attack := session.context.get_attack_rules().get_definition(&"demo_strike")
		attack.damage_components.clear()
		# Каталог атаки не меняется от пустого списка дополнительных компонентов.
		_cover(session, tank, ally)
		check(not _snapshot(session).is_empty(), "unarmored cover owner has a valid full snapshot")
		# Смена команды проходит реальные границы, не истекая Прикрытием игрока.
		_next_team(session)
		var hit := _parity(session, AttackCommand.new(enemy.id, ally.id, enemy.cell, ally.cell, &"demo_strike", session.context.get_revision()), "unarmored cover observer with " + ("chain" if chain else "push"))
		check(hit.status == ActionReceipt.APPLIED and _uses(hit).size() == 1 and tank.move_points_left == 3.0, "observer pays cover without becoming a required armor participant")
		check((blocker.cell == Vector2i(2, 3) and ally.cell == Vector2i(4, 3)) if chain else ally.cell == Vector2i(3, 3), "only actual spatial participants are displaced")
		session.close()

func run() -> void:
	_activation_and_clock()
	_move_budgets()
	_two_tanks_and_shield()
	_external_sources_do_not_pay_cover()
	_live_eligibility_and_refusals()
	_snapshot_and_events()
	_callback_prefixes()
	_unarmored_cover_and_push()
	print("BALANCE V09 COVER RUNTIME RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
