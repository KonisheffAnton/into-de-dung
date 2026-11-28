extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 REACTIONS: " + label)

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
		unit.stats.set_base_value(StatTypes.StatType.STRENGTH, 5.0)
		unit.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
		unit.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
		unit.stats.set_base_value(StatTypes.StatType.MOVE_RANGE, 4.0)
		unit.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 1.0)
		unit.vitals.set_hp(50.0)
		unit.vitals.set_balance(0.0)
		unit.control = ControlState.new()
		unit.elemental = ElementalState.new()
		unit.bleeding = BleedingState.new()
		unit.bleeding.stacked = true
		unit.combat_perks = CombatPerksState.new()
		unit.armor.natural = {"physical": 0, "fire": 0}
		unit.armor.perks.clear()
		unit.armor.shield.clear()
		unit.armor.raised_shield.clear()
		for item: ItemInstance in session.state.get_owner(unit.id)._items.values():
			if item.get_definition().id == &"demo_guard_amulet": session.state.get_inventory(unit.id).remove_item(item)
			item.armor_remaining = 0
		unit.try_refill_turn_resources()
		check(session.board.move_unit(unit, Vector2i(index, 0)), "fixture parks unit")
	var shield := session.units[0]
	shield.archetype_id = &"shieldbearer"
	shield.combat_perks.definition.passive_opportunist = true
	shield.combat_perks.uses_bonus_actions = true
	shield.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 3.0)
	shield.action_resources._set_for_refill(0, 0)
	check(session.board.move_unit(shield, Vector2i(3, 3)), "passive Shield at 3,3")
	check(session.board.move_unit(session.units[1], Vector2i(4, 3)), "first mover adjacent")
	check(session.board.move_unit(session.units[3], Vector2i(3, 4)), "second mover adjacent")
	check(session.board.move_unit(session.units[2], Vector2i(1, 3)), "friendly ally parked")
	check(session.board.move_unit(session.units[4], Vector2i(1, 4)), "second friendly parked")
	check(session.board.move_unit(session.units[5], Vector2i(5, 4)), "enemy cover candidate parked")
	var old_rules := session.context.get_attack_rules()
	var definitions := old_rules.get_definitions()
	var ordinary: AttackDefinition = definitions[0]
	ordinary.damage_components.clear()
	ordinary.critical_on_control = false
	ordinary.bleeding_policy = &""
	ordinary.entangle_on_physical_hp = false
	ordinary.stun_on_physical_hp = false
	ordinary.sneak_attack_enabled = false
	ordinary.backstab_bonus_percent = 0
	var opportunity := AttackRules._copy_definition(ordinary)
	opportunity.id = &"opportunity_strike"
	opportunity.reaction_strike = true
	var counter := AttackRules._copy_definition(opportunity)
	counter.id = &"counter_strike"
	definitions.append(opportunity)
	definitions.append(counter)
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true))
	clock.catalog.append(BalanceV09CoverRules.definition())
	clock.catalog.sort_custom(func(a: AbilityDefinition, b: AbilityDefinition) -> bool: return String(a.ability_id) < String(b.ability_id))
	clock.serials = [1, 2]
	clock.ended = [1, 1]
	clock.team = Faction.Type.ENEMY
	clock.stage = "active"
	clock.mage_allowed = false
	session.state.abilities = clock
	check(session.context.get_attack_rules().validate() == &"" and BattleAbilityState.valid(clock.to_dict()), "reaction rules and enemy phase clock valid")
	return session

func _snapshot(session: BattleArmorSession) -> Dictionary:
	var capture := ItemSimulationSnapshot.capture(session.state, [])
	check(capture.code == ItemSnapshotResult.Code.OK, "snapshot valid: " + capture.reason)
	return capture.snapshot.to_dict() if capture.snapshot != null else {}

func _parity(session: BattleArmorSession, command: Command, expected_status: StringName, label: String) -> ActionReceipt:
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var preview := ForecastSimulation.run(session.context, session._queue, command)
	check(preview.status == expected_status, label + " forecast status: " + String(preview.reason))
	var prepared_clone := ForecastSimulation.prepare(session.context, session._queue, command, true)
	check(prepared_clone != null and prepared_clone.reason == &"" and prepared_clone.clone_requested and prepared_clone.cloned_state != null, label + " prepares real checked board clone")
	var clone_preview := ForecastSimulation.run_prepared(prepared_clone)
	check(clone_preview.status == preview.status and clone_preview.reason == preview.reason and clone_preview.events == preview.events and clone_preview.steps == preview.steps and clone_preview.snapshot_after == preview.snapshot_after and clone_preview.rng_after == preview.rng_after and clone_preview.counters_after == preview.counters_after, label + " checked clone matches snapshot forecast")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and UnitId.get_counter() == allocator, label + " both forecasts leave live inputs untouched")
	var live := session._queue.submit(command, session.context)
	check(live.status == expected_status and live.status == preview.status and live.reason == preview.reason and live.get_events() == preview.events and live.get_steps() == preview.steps, label + " live receipt matches preview")
	check(_snapshot(session) == preview.snapshot_after and session.context.get_rng().to_dict() == preview.rng_after and session.context.simulation_counters() == preview.counters_after, label + " live snapshot RNG and counters match preview")
	return live

func _events(receipt: ActionReceipt, kind: StringName) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event: Dictionary in receipt.get_events():
		if event.get("kind") == kind: result.append(event)
	return result

func _leave(session: BattleArmorSession, mover: UnitState, target: Vector2i, kind: StringName = &"voluntary") -> MoveCommand:
	var path: Array[Vector2i] = [mover.cell, target]
	return MoveCommand.new(mover.id, path, session.context.get_revision(), kind)

func _movement_gates() -> void:
	for points: int in [0, 1, 2, 4]:
		var session := _fixture()
		var shield := session.units[0]
		var mover := session.units[1]
		shield.move_points_left = float(points)
		check(MeleeThreat.reaction_points(shield) == int(floorf(float(points) / 2.0)) and shield.action_resources.get_main_left() == 0 and shield.action_resources.get_bonus_left() == 0, "floor(move/2) reaction budget with zero main and bonus")
		var reaction := points >= 2
		var receipt := _parity(session, _leave(session, mover, Vector2i(4, 4)), ActionReceipt.INTERRUPTED if reaction else ActionReceipt.APPLIED, "voluntary exit with %d Shield move" % points)
		check(_events(receipt, &"opportunity_attacked").size() == (1 if reaction else 0) and _events(receipt, &"reaction_v09_used").size() == (1 if reaction else 0), "only eligible exit produces one opportunity and payment")
		check(mover.cell == (Vector2i(4, 3) if reaction else Vector2i(4, 4)) and shield.move_points_left == float(points - (2 if reaction else 0)) and shield.action_resources.get_main_left() == 0 and shield.action_resources.get_bonus_left() == 0, "reaction stops before move edge and spends only two Shield movement")
		if reaction:
			var paid: Dictionary = _events(receipt, &"reaction_v09_used")[0]
			check(paid.actor_unit_id == shield.id and paid.target_unit_id == mover.id and paid.mode == CombatPerksState.Mode.OPPORTUNIST and paid.move_before == float(points) and paid.move_after == float(points - 2), "opportunity payment DTO has exact actor mode and movement")
			check(mover.combat_perks.movement_stopped and mover.vitals.get_hp() == 45.0 and mover.vitals.get_balance() == 0.0 and shield.vitals.get_balance() == 0.0, "reaction deals base five with no impact and commits stop prefix")
		else: check(mover.vitals.get_hp() == 50.0 and not mover.combat_perks.movement_stopped, "no budget leaves mover unharmed")
		session.close()

func _two_departures_and_retreat() -> void:
	var session := _fixture()
	var shield := session.units[0]
	var first := session.units[1]
	var second := session.units[3]
	shield.move_points_left = 4.0
	var one := _parity(session, _leave(session, first, Vector2i(4, 4)), ActionReceipt.INTERRUPTED, "first distinct mover exits")
	var two := _parity(session, _leave(session, second, Vector2i(2, 4)), ActionReceipt.INTERRUPTED, "second distinct mover exits")
	check(_events(one, &"reaction_v09_used").size() == 1 and _events(two, &"reaction_v09_used").size() == 1 and shield.move_points_left == 0.0 and first.cell == Vector2i(4, 3) and second.cell == Vector2i(3, 4), "four movement pays two reactions to two distinct movers without round cap")
	check(first.vitals.get_hp() == 45.0 and second.vitals.get_hp() == 45.0 and shield.action_resources.get_bonus_left() == 0, "both reaction hits apply without bonus action")
	session.close()

	session = _fixture()
	shield = session.units[0]
	first = session.units[1]
	shield.move_points_left = 4.0
	first.archetype_id = &"rogue"
	var retreat := _parity(session, _leave(session, first, Vector2i(4, 4), &"safe_retreat"), ActionReceipt.APPLIED, "safe retreat exit")
	check(_events(retreat, &"opportunity_attacked").is_empty() and _events(retreat, &"reaction_v09_used").is_empty() and shield.move_points_left == 4.0 and first.cell == Vector2i(4, 4), "safe retreat does not trigger opportunity")
	session.close()

func _weapon_range_does_not_extend_threat() -> void:
	var session := _fixture()
	var shield := session.units[0]
	var mover := session.units[1]
	shield.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 3.0)
	shield.move_points_left = 4.0
	var adjacent := _parity(session, _leave(session, mover, Vector2i(4, 4)), ActionReceipt.INTERRUPTED, "range three adjacent departure")
	check(_events(adjacent, &"opportunity_attacked").size() == 1 and mover.cell == Vector2i(4, 3) and shield.move_points_left == 2.0, "adjacent target leaving to distance two triggers despite long weapon range")
	session.close()

	session = _fixture()
	shield = session.units[0]
	mover = session.units[1]
	shield.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 3.0)
	shield.move_points_left = 4.0
	session.board.move_unit(mover, Vector2i(5, 3))
	var distant := _parity(session, _leave(session, mover, Vector2i(6, 3)), ActionReceipt.APPLIED, "range three distant departure")
	check(_events(distant, &"opportunity_attacked").is_empty() and mover.cell == Vector2i(6, 3) and shield.move_points_left == 4.0, "departure from distance two never enters orthogonal reaction zone")
	session.close()

func _weak_and_external_reaction() -> void:
	var session := _fixture()
	var shield := session.units[0]
	var mover := session.units[1]
	shield.stats.set_base_value(StatTypes.StatType.STRENGTH, 1.0)
	shield.move_points_left = 2.0
	var direct := session._queue.submit(AttackCommand.opportunity(shield, mover, session.context.get_revision()), session.context)
	check(direct.status == ActionReceipt.REJECTED and direct.reason == &"reaction/internal_attack" and shield.move_points_left == 2.0, "external free opportunity command refuses before payment")
	var weak := _parity(session, _leave(session, mover, Vector2i(4, 4)), ActionReceipt.INTERRUPTED, "one-point opportunity")
	check(_events(weak, &"reaction_v09_used").size() == 1 and mover.vitals.get_hp() == 49.0 and mover.cell == Vector2i(4, 3) and shield.move_points_left == 0.0 and mover.vitals.get_balance() == 0.0, "one-point reaction spends two movement, stops and has no impact")
	session.close()

func _reaction_ignores_authored_extras() -> void:
	for policy: StringName in [&"physical_hp", &"bypass_hp_gate"]:
		var session := _fixture()
		var shield := session.units[0]
		var mover := session.units[1]
		shield.move_points_left = 2.0
		var rules := session.context.get_attack_rules()
		var definitions := rules.get_definitions()
		for definition: AttackDefinition in definitions:
			if definition.id != &"opportunity_strike": continue
			definition.bleeding_policy = policy
			definition.damage_components = [{"type": "fire", "policy": "standard", "numerator": 3, "denominator": 1, "source": "test", "factor_num": 1, "factor_den": 1}]
		session.context._attack_rules = AttackRules.new(rules._actors, rules._pairs, definitions)
		check(session.context.get_attack_rules().validate() == &"", "reaction definition permits legacy bleeding and extra fire")
		if policy == &"physical_hp":
			mover.elemental.acid_ticks = 1
			mover.status_order.assign(["acid"])
			var clone := CheckedBoardClone.copy_unit_unchecked(mover)
			check(clone.rules_version == 9 and clone.status_order == ["acid"], "checked clone preserves nonempty v9 status order")
			clone.status_order.clear()
			check(mover.status_order == ["acid"], "checked clone status order is independent")
		else:
			mover.bleeding = null
			mover.elemental = null
		var receipt := _parity(session, _leave(session, mover, Vector2i(4, 4)), ActionReceipt.INTERRUPTED, "reaction ignores authored " + String(policy))
		check(mover.vitals.get_hp() == 45.0 and _events(receipt, &"bleeding_changed").is_empty(), "only physical A; no fire or bleeding side effect")
		if mover.bleeding != null: check(mover.bleeding.stacks == 0 and mover.status_order == ["acid"], "existing status survives without new wound")
		session.close()

func _forced_push_does_not_react() -> void:
	var session := _fixture()
	var shield := session.units[0]
	var attacker := session.units[2]
	var mover := session.units[1]
	session.board.move_unit(attacker, Vector2i(4, 4))
	attacker.stats.set_base_value(StatTypes.StatType.STRENGTH, 1.0)
	attacker.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
	mover.vitals.set_balance(3.0)
	shield.move_points_left = 2.0
	var clock := session.state.abilities
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.mage_allowed = true
	check(BattleAbilityState.valid(clock.to_dict()), "forced movement fixture uses valid player clock")
	var receipt := _parity(session, AttackCommand.new(attacker.id, mover.id, attacker.cell, mover.cell, &"demo_strike", session.context.get_revision()), ActionReceipt.APPLIED, "ordinary attack forces push out of threat")
	check(mover.cell == Vector2i(4, 2) and _events(receipt, &"balance_broken").size() == 1 and _events(receipt, &"opportunity_attacked").is_empty() and _events(receipt, &"reaction_v09_used").is_empty() and shield.move_points_left == 2.0, "forced push leaves Shield reaction budget untouched")
	session.close()

func _shared_cover_and_opportunity() -> void:
	var session := _fixture()
	var shield := session.units[0]
	var ally := session.units[2]
	var attacker := session.units[3]
	var mover := session.units[1]
	session.board.move_unit(attacker, Vector2i(4, 4))
	session.board.move_unit(ally, Vector2i(3, 4))
	shield.combat_perks.cover_v09 = BalanceV09Cover.activate(BalanceV09Cover.make(), ally.id, 1)["after"]
	shield.move_points_left = 4.0
	var attack := _parity(session, AttackCommand.new(attacker.id, ally.id, attacker.cell, ally.cell, &"demo_strike", session.context.get_revision()), ActionReceipt.APPLIED, "enemy hit covered ally")
	check(_events(attack, &"cover_v09_used").size() == 1 and shield.move_points_left == 2.0 and ally.vitals.get_hp() == 48.0, "Cover spends first two of shared movement")
	var exit := _parity(session, _leave(session, mover, Vector2i(5, 3)), ActionReceipt.INTERRUPTED, "opportunity after Cover")
	check(_events(exit, &"reaction_v09_used").size() == 1 and shield.move_points_left == 0.0 and mover.vitals.get_hp() == 45.0, "remaining two movement fund one passive opportunity")
	session.close()

func _enemy_defensive_cover() -> void:
	var session := _fixture()
	var shield := session.units[0]
	var mover := session.units[1]
	var defender := session.units[5]
	session.board.move_unit(defender, Vector2i(5, 3))
	defender.archetype_id = &"shieldbearer"
	defender.combat_perks.cover_v09 = BalanceV09Cover.activate(BalanceV09Cover.make(), mover.id, 2)["after"]
	defender.move_points_left = 2.0
	shield.move_points_left = 2.0
	var receipt := _parity(session, _leave(session, mover, Vector2i(4, 4)), ActionReceipt.INTERRUPTED, "enemy Cover protects reaction target")
	check(_events(receipt, &"reaction_v09_used").size() == 1 and _events(receipt, &"cover_v09_used").size() == 1 and shield.move_points_left == 0.0 and defender.move_points_left == 0.0 and mover.vitals.get_hp() == 48.0, "both factions pay their own two movement; Cover removes three from five")
	session.close()

func _counter_root_height_and_no_chain() -> void:
	var session := _fixture()
	var defender := session.units[0]
	var attacker := session.units[1]
	defender.combat_perks.definition.counterattack = true
	defender.combat_perks.mode = CombatPerksState.Mode.COUNTERATTACK
	defender.guard_stance = true
	defender.move_points_left = 2.0
	defender.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 2.0)
	attacker.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 2.0)
	attacker.control.entangled_turns = 1
	session.board.set_height_steps(defender.cell, 2)
	session.board.move_unit(defender, Vector2i(2, 3))
	session.board.move_unit(defender, Vector2i(3, 3))
	var attack := _parity(session, AttackCommand.new(attacker.id, defender.id, attacker.cell, defender.cell, &"demo_strike", session.context.get_revision()), ActionReceipt.APPLIED, "rooted attacker receives high-ground counter")
	var counters := _events(attack, &"counterattacked")
	check(counters.size() == 1 and _events(attack, &"reaction_v09_used").size() == 1 and defender.move_points_left == 0.0 and defender.action_resources.get_main_left() == 0 and defender.action_resources.get_bonus_left() == 0, "one counter reply spends movement only and cannot cascade")
	if not counters.is_empty():
		var modifiers: Dictionary = counters[0].get("modifiers", {})
		check(modifiers.get("rules_version") == 9 and modifiers.get("critical") == false and modifiers.get("height_bonus") == 0 and modifiers.get("surround_bonus") == 0 and modifiers.get("class_bonus") == 0, "counter ignores rooted critical, high ground and surrounding bonuses")
	check(attacker.vitals.get_hp() == 45.0 and attacker.vitals.get_balance() == 0.0 and attacker.cell == Vector2i(4, 3), "counter deals base five and no impact despite defender I3")
	session.close()

func run() -> void:
	_movement_gates()
	_two_departures_and_retreat()
	_weapon_range_does_not_extend_threat()
	_weak_and_external_reaction()
	_reaction_ignores_authored_extras()
	_forced_push_does_not_react()
	_shared_cover_and_opportunity()
	_enemy_defensive_cover()
	_counter_root_height_and_no_chain()
	print("BALANCE V09 REACTIONS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
