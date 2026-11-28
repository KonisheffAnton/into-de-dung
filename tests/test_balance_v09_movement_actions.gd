extends "res://tests/test_balance_v09_reactions.gd"


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 MOVEMENT ACTIONS: " + label)


func _fighter_fixture() -> BattleArmorSession:
	var session := _fixture()
	var actor := session.units[0]
	actor.archetype_id = &"fighter"
	actor.combat_perks = CombatPerksState.new()
	actor.combat_perks.kick_v09 = {"used_serial": 0}
	actor.combat_perks.uses_bonus_actions = true
	actor.combat_perks.warrior = {"ready_turn": 99}
	actor.action_resources._set_for_refill(0, 0)
	actor.move_points_left = 4.0
	var old_rules := session.context.get_attack_rules()
	var definitions: Array[AttackDefinition] = old_rules.get_definitions()
	definitions.append(WarriorKit.definition(WarriorKit.CLEAVE))
	definitions.append(WarriorKit.definition(WarriorKit.KICK))
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, definitions)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true))
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	session.state.abilities = clock
	check(session.context.get_attack_rules().validate() == &"" and BattleAbilityState.valid(clock.to_dict()) and not _snapshot(session).is_empty(), "fighter rules clock and snapshot valid")
	return session


func _kick(session: BattleArmorSession, actor: UnitState, target: UnitState) -> AttackCommand:
	return AttackCommand.new(actor.id, target.id, actor.cell, target.cell, WarriorKit.KICK, session.context.get_revision())


func _boundary(session: BattleArmorSession, operation: StringName) -> void:
	var clock := session.state.abilities
	var result := session._queue.submit(AbilityBoundaryCommand.new(operation, clock.team, clock.serials[clock.team], session.context.get_revision()), session.context)
	check(result.status == ActionReceipt.APPLIED, "round boundary " + String(operation) + ": " + String(result.reason))


func _rejected_unchanged(session: BattleArmorSession, command: Command, label: String) -> ActionReceipt:
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var revision := session.context.get_revision()
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == ActionReceipt.REJECTED and _snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and session.context.get_revision() == revision, label + " rejects before payment")
	return receipt


func _kick_damage_and_cooldown() -> void:
	for strength: int in [1, 100]:
		var session := _fighter_fixture()
		var actor := session.units[0]
		var target := session.units[1]
		actor.stats.set_base_value(StatTypes.StatType.STRENGTH, float(strength))
		actor.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 20.0)
		actor.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 99.0)
		if strength == 100:
			actor.temporary_move_left = 2.0
			actor.combat_perks.warrior.clear()
		var legacy_cleave := actor.combat_perks.warrior.duplicate(true)
		target.control.entangled_turns = 1
		var main_before := actor.action_resources.get_main_left()
		var bonus_before := actor.action_resources.get_bonus_left()
		var receipt := _parity(session, _kick(session, actor, target), ActionReceipt.APPLIED, "fighter Kick with strength %d" % strength)
		check(actor.move_points_left == 2.0 and actor.temporary_move_left == 0.0 and actor.action_resources.get_main_left() == main_before and actor.action_resources.get_bonus_left() == bonus_before, "Kick pays two movement only")
		check(target.vitals.get_hp() == 49.0 and target.vitals.get_balance() == 3.0 and target.cell == Vector2i(4, 3), "Kick deals one physical and fixed impact three without rooted critical or push")
		check(actor.combat_perks.kick_v09 == {"used_serial": 1} and actor.combat_perks.warrior == legacy_cleave, "Kick works without legacy Warrior DTO and does not change Cleave cooldown")
		var attacks := _events(receipt, &"attacked")
		check(attacks.size() == 1 and attacks[0].get("move_cost") == 2.0 and attacks[0].get("move_before") == 4.0 and attacks[0].get("move_after") == 2.0 and attacks[0].get("kick_used_serial") == 1, "Kick event records actual movement price and serial")
		if not attacks.is_empty():
			var draft := attacks[0].duplicate(true)
			for key: String in ["event_seq", "root_id", "command_seq", "parent_event_seq"]: draft.erase(key)
			check(ActionEventValidator.valid_draft(draft, session.context), "genuine Kick event validates")
			var wrong_cost := draft.duplicate(true)
			wrong_cost["move_cost"] = 1.0
			check(not ActionEventValidator.valid_draft(wrong_cost, session.context), "Kick event with false movement cost rejects")
			var wrong_serial := draft.duplicate(true)
			wrong_serial["kick_used_serial"] = "1"
			check(not ActionEventValidator.valid_draft(wrong_serial, session.context), "Kick event with string serial rejects")
			var wrong_critical := draft.duplicate(true)
			wrong_critical.modifiers.critical = true
			check(not ActionEventValidator.valid_draft(wrong_critical, session.context), "Kick event cannot claim a critical")
		var hits := _events(receipt, &"hit_resolved")
		if not hits.is_empty():
			var raw: Array = hits[0].get("hit", {}).get("raw", [])
			check(raw.size() == 1 and raw[0].get("type") == "physical" and raw[0].get("numerator") == 1 and raw[0].get("denominator") == 1, "Kick raw packet is exactly one physical point")
		_rejected_unchanged(session, _kick(session, actor, target), "second Kick in same serial")
		var capture := ItemSimulationSnapshot.capture(session.state, [])
		check(capture.code == ItemSnapshotResult.Code.OK, "used Kick full snapshot captures")
		if capture.snapshot != null:
			var restored := capture.snapshot.instantiate(_definitions(session))
			check(restored.code == ItemSnapshotResult.Code.OK and restored.state != null, "used Kick full snapshot restores")
			if restored.state != null:
				var copy := restored.state.get_board().get_unit_by_id(actor.id)
				check(copy.combat_perks.kick_v09 == actor.combat_perks.kick_v09, "used serial survives restore")
				ForecastSimulation.close(restored.state)
		if strength == 1:
			for operation: StringName in [&"close", &"end", &"begin", &"open", &"close", &"end", &"begin"]: _boundary(session, operation)
			var refill := session._queue.submit(BattleTurnRefill.new(session.living_ids(Faction.Type.PLAYER), session.context.get_revision(), Faction.Type.PLAYER), session.context)
			check(refill.status == ActionReceipt.APPLIED, "next own turn refills after enemy phase")
			_boundary(session, &"open")
			actor.action_resources._set_for_refill(0, 0)
			var next_kick := _parity(session, _kick(session, actor, target), ActionReceipt.APPLIED, "Kick reusable on next own serial")
			check(next_kick.status == ActionReceipt.APPLIED and actor.combat_perks.kick_v09.used_serial == 2 and actor.move_points_left == 2.0 and actor.combat_perks.warrior.ready_turn == 99, "new serial permits Kick independently of Cleave cooldown")
		session.close()


func _kick_push_and_wall() -> void:
	for wall: bool in [false, true]:
		var session := _fighter_fixture()
		var actor := session.units[0]
		var target := session.units[1]
		target.vitals.set_balance(2.0)
		if wall: session.board.set_terrain(Vector2i(5, 3), TerrainType.Type.WALL)
		var receipt := _parity(session, _kick(session, actor, target), ActionReceipt.APPLIED, "Kick break and wall=" + str(wall))
		check(_events(receipt, &"balance_broken").size() == 1 and actor.move_points_left == 2.0 and actor.combat_perks.kick_v09.used_serial == 1, "Kick commits cost and one equilibrium break")
		check(target.cell == (Vector2i(4, 3) if wall else Vector2i(5, 3)) and target.vitals.get_hp() == (46.0 if wall else 49.0), "Kick push uses fixed force three for wall collision")
		session.close()

func _kick_admission_and_dto() -> void:
	for condition: String in ["unowned", "wrong_class", "low_move", "wrong_turn", "stunned", "far_target"]:
		var session := _fighter_fixture()
		var actor := session.units[0]
		var target := session.units[1]
		match condition:
			"unowned": actor.combat_perks.kick_v09.clear()
			"wrong_class": actor.archetype_id = &"rogue"
			"low_move": actor.move_points_left = 1.0
			"wrong_turn":
				session.state.abilities.serials = [1, 2]
				session.state.abilities.ended = [1, 1]
				session.state.abilities.team = Faction.Type.ENEMY
				session.state.abilities.mage_allowed = false
			"stunned": actor.control.stunned_turns = 1
			"far_target":
				check(session.board.move_unit(target, Vector2i(5, 3)), "distant target relocated")
		if condition == "wrong_class":
			# Невалидный owner/class DTO намеренно не проходит snapshot capture.
			var move_before := actor.move_points_left
			var main_before := actor.action_resources.get_main_left()
			var hp_before := target.vitals.get_hp()
			var rng_before := session.context.get_rng().to_dict().duplicate(true)
			var revision_before := session.context.get_revision()
			var rejected := session._queue.submit(_kick(session, actor, target), session.context)
			check(rejected.status == ActionReceipt.REJECTED and actor.move_points_left == move_before and actor.action_resources.get_main_left() == main_before and target.vitals.get_hp() == hp_before and session.context.get_rng().to_dict() == rng_before and session.context.get_revision() == revision_before, "Kick wrong class rejects without payment on malformed owner/class pair")
		else:
			_rejected_unchanged(session, _kick(session, actor, target), "Kick " + condition)
		session.close()
	var guarded := _fighter_fixture()
	var kicker := guarded.units[0]
	var protected := guarded.units[1]
	kicker.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
	protected.guard_stance = true
	var guarded_hit := _parity(guarded, _kick(guarded, kicker, protected), ActionReceipt.APPLIED, "Kick against Guard")
	check(guarded_hit.status == ActionReceipt.APPLIED and protected.vitals.get_hp() == 50.0 and protected.vitals.get_balance() == 1.0 and kicker.move_points_left == 2.0, "Guard removes raw one HP and reduces fixed impact three to one")
	guarded.close()
	var session := _fighter_fixture()
	var actor := session.units[0]
	var dto := actor.combat_perks.to_dict()
	for invalid: Variant in [3, {"used_serial": -1}, {"used_serial": 1.0}, {"used_serial": ActionContext.MAX_ID}, {"used_serial": 0, "extra": true}]:
		var malformed := dto.duplicate(true)
		malformed["kick_v09"] = invalid
		check(not CombatPerksState.valid(malformed), "malformed Kick DTO rejected: " + str(invalid))
	var legacy := actor.to_snapshot_dict()
	legacy.erase("rules_version")
	check(not UnitState.validate_snapshot_dict(legacy), "legacy unit cannot own new Kick capability")
	var wrong_class := actor.to_snapshot_dict()
	wrong_class["archetype_id"] = "rogue"
	check(not UnitState.validate_snapshot_dict(wrong_class), "wrong class cannot own Kick capability")
	var full := _snapshot(session)
	var future := full.duplicate(true)
	for unit: Dictionary in future.board_snapshot.board.units:
		if unit.id == actor.id: unit.combat_perks.kick_v09.used_serial = 2
	var rejected := ItemSimulationSnapshot.from_dict(future)
	check(rejected.code == ItemSnapshotResult.Code.SNAPSHOT_INVALID, "future used serial rejected by full clock snapshot")
	session.close()


func _retreat_fixture() -> BattleArmorSession:
	var session := _fixture()
	var rogue := session.units[1]
	rogue.archetype_id = &"rogue"
	rogue.action_resources._set_for_refill(0, 0)
	rogue.move_points_left = 4.0
	check(not _snapshot(session).is_empty(), "rogue snapshot valid")
	return session


func _retreat(session: BattleArmorSession, rogue: UnitState, destination: Vector2i, two_edges: bool = false) -> MoveCommand:
	var path: Array[Vector2i] = [rogue.cell, Vector2i(4, 4)]
	if two_edges: path.append(destination)
	else: path[1] = destination
	return MoveCommand.new(rogue.id, path, session.context.get_revision(), &"safe_retreat")


func _safe_retreat_payment() -> void:
	var session := _retreat_fixture()
	var rogue := session.units[1]
	var shield := session.units[0]
	var receipt := _parity(session, _retreat(session, rogue, Vector2i(4, 4)), ActionReceipt.APPLIED, "one-edge safe retreat")
	var moved := _events(receipt, &"moved")
	check(moved.size() == 1 and moved[0].move_cost == 3.0 and moved[0].get("retreat_surcharge") == 2.0 and moved[0].get("rules_version") == 9 and rogue.move_points_left == 1.0 and rogue.cell == Vector2i(4, 4), "safe retreat charges one step plus fixed two on first edge")
	check(rogue.action_resources.get_main_left() == 0 and rogue.action_resources.get_bonus_left() == 0 and shield.move_points_left == 4.0 and _events(receipt, &"opportunity_attacked").is_empty(), "safe retreat costs no action and suppresses opportunity")
	session.close()

	session = _retreat_fixture()
	rogue = session.units[1]
	rogue.temporary_move_left = 2.0
	var source := DamageSource.new(&"mage", 8, Vector2i(-1, -1), 0, 0)
	var prepared := MageStatusEffect.prepare(rogue, &"bleeding", source, "status-v09", ArmorRuntime.capture(session.state.get_owner(rogue.id)))
	check(prepared.get("reason", &"invalid") == &"", "bleeding prepared for retreat")
	if prepared.get("reason", &"invalid") == &"":
		var guard := SpatialRules.capture_guard(session.context, [rogue], [rogue.cell], {})
		var applied := MageStatusEffect.apply(rogue, &"bleeding", prepared["after"], guard, session.context, func() -> bool: return true) if guard != null else CommandStepResult.faulted(&"test/no_guard")
		check(applied.status == CommandStepResult.APPLIED and rogue.bleeding.stacks == 1, "bleeding stack applies before retreat")
	var two := _parity(session, _retreat(session, rogue, Vector2i(4, 5), true), ActionReceipt.APPLIED, "two-edge safe retreat with bleed and temporary move")
	var steps := _events(two, &"moved")
	check(steps.size() == 2 and steps[0].move_cost == 3.0 and steps[0].get("retreat_surcharge") == 2.0 and steps[1].move_cost == 1.0 and steps[1].get("retreat_surcharge") == 0.0 and rogue.move_points_left == 0.0 and rogue.temporary_move_left == 0.0 and rogue.cell == Vector2i(4, 5), "safe retreat pays fixed surcharge once and spends temporary movement first")
	check(rogue.vitals.get_hp() == 46.0 and rogue.bleeding.ticks_left == 3 and rogue.bleeding.stacks == 1 and _events(two, &"opportunity_attacked").is_empty(), "bleeding still deals two per moved cell without ticking duration")
	session.close()


func _safe_retreat_gates() -> void:
	for condition: String in ["wrong_class", "low_budget", "stunned", "blocked_path"]:
		var session := _retreat_fixture()
		var rogue := session.units[1]
		match condition:
			"wrong_class": rogue.archetype_id = &"fighter"
			"low_budget": rogue.move_points_left = 3.0
			"stunned": rogue.control.stunned_turns = 1
			"blocked_path": session.board.set_terrain(Vector2i(4, 5), TerrainType.Type.WALL)
		_rejected_unchanged(session, _retreat(session, rogue, Vector2i(4, 5), true), "safe retreat " + condition)
		session.close()


func run() -> void:
	_kick_damage_and_cooldown()
	_kick_push_and_wall()
	_kick_admission_and_dto()
	_safe_retreat_payment()
	_safe_retreat_gates()
	print("BALANCE V09 MOVEMENT ACTIONS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
