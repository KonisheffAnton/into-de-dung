extends SceneTree

const TrogFixture = preload("res://tests/helpers/trog_fixture.gd")

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("_run")
func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; printerr("FAIL TROG: " + label)

func _fixture() -> BattleCoreReactionsSession:
	var profile := HeroHubState.create_v09(90512)
	profile.mage_deck.host_hero_id = profile.party[0]
	var started := ExpeditionTransitions.apply(profile, "start")
	if not started.is_ok(): return null
	profile = started.profile
	var bundle := HeroHubBattleFactory.create(profile)
	if bundle.is_empty(): return null
	var session: BattleCoreReactionsSession = bundle.session
	if not session.confirm_mage_deployment() or session.confirm_mage_mulligan([]).status != ActionReceipt.APPLIED or not session.start_battle(): session.close(); return null
	return session

func _unit(session: BattleCoreReactionsSession, value: int) -> UnitState:
	for unit: UnitState in session.units:
		if TrogKit.tier(unit) == value: return unit
	return null

func _remains(session: BattleCoreReactionsSession, cell: Vector2i, count: int, bones: bool = true) -> void:
	for index: int in count:
		check(not TrogFixture.remains(session, cell, bones).is_empty(), "registered remains fixture")

func _snapshot(session: BattleCoreReactionsSession) -> Dictionary:
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	return captured.snapshot.to_dict() if captured.code == ItemSnapshotResult.Code.OK else {}

func _apply(session: BattleCoreReactionsSession, unit: UnitState, ability: StringName) -> ActionReceipt:
	unit.action_resources._set_for_refill(1, 0)
	var command := TrogScavengeCommand.new(unit.id, ability, session.context.get_revision())
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var admission := SummonAdmission.values(session.context)
	var ids := UnitId.get_counter()
	var preview := ForecastSimulation.run(session.context, session._queue, command)
	check(preview.status == ActionReceipt.APPLIED, "preview admitted: " + String(preview.reason))
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and SummonAdmission.values(session.context) == admission and UnitId.get_counter() == ids, "preview preserves live graph, IDs, counters and RNG")
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == ActionReceipt.APPLIED, "live applied: " + String(receipt.reason))
	check(receipt.get_events() == preview.events and receipt.get_steps() == preview.steps and _snapshot(session) == preview.snapshot_after and session.context.simulation_counters() == preview.counters_after and session.context.get_rng().to_dict() == preview.rng_after and SummonAdmission.values(session.context) == preview.admission_after, "full live/preview parity")
	return receipt

func _run() -> void:
	var session := _fixture()
	check(session != null, "current v09 factory builds")
	if session == null: quit(1); return
	check(session.units.filter(func(u: UnitState) -> bool: return TrogKit.owns(u)).size() == 4, "all four enemy forms placed")
	for value: int in 4:
		var unit := _unit(session, value)
		check(unit != null and unit.faction == Faction.Type.ENEMY and unit.vitals.get_hp() == 6.0 and unit.debug_name == TrogKit.name_for_tier(value), "form identity, HP6 and enemy placement " + str(value))
		if unit == null: continue
		var owner := session.state.get_owner(unit.id)
		check(TrogKit.armor_ready(owner) and ArmorRuntime.totals(ArmorRuntime.capture(owner)).maximum == TrogKit.armor_max(value), "normal armor capacity " + str(value))
		check(unit.get_stat(StatTypes.StatType.STRENGTH) == TrogKit.damage(value) and unit.get_stat(StatTypes.StatType.ATTACK_RANGE) == (2.0 if value == 0 else 1.0), "damage and range " + str(value))
	var trog := _unit(session, 0)
	var initial := _snapshot(session)
	check(not initial.is_empty(), "factory snapshot valid")
	check(TrogScavengeCommand.new(trog.id, TrogKit.DIG_BONES, session.context.get_revision()).validate(session.context) == &"trog/no_bones" and _snapshot(session) == initial, "no loot rejects without changes")
	_remains(session, trog.cell + Vector2i(0, 1), 1)
	check(TrogScavengeCommand.new(trog.id, TrogKit.DIG_BONES, session.context.get_revision()).validate(session.context) == &"trog/no_bones", "adjacent bones are out of reach")
	_remains(session, trog.cell, 1)
	var intent := BattleDemoBT.new().decide(session, trog)
	check(intent.kind == BattleAIIntent.Kind.TROG_SCAVENGE and intent.ability_id == TrogKit.DIG_BONES, "BT chooses own-tile upgrade")
	var hp := trog.vitals.get_hp()
	var move := trog.move_points_left
	_apply(session, trog, TrogKit.DIG_BONES)
	check(TrogKit.tier(trog) == 1 and trog.vitals.get_hp() == hp and trog.move_points_left == move and trog.action_resources.get_main_left() == 0, "one bone buys one tier without healing or resource refill")
	_remains(session, trog.cell, 1)
	_apply(session, trog, TrogKit.DIG_BONES)
	check(TrogKit.tier(trog) == 2 and TrogKit.current_armor(session.state.get_owner(trog.id)) == 15.0, "club plus one bone becomes warrior with armor15")
	TrogKit.armor_item(session.state.get_owner(trog.id), 2).armor_remaining = 5.0
	_remains(session, trog.cell, 2)
	_apply(session, trog, TrogKit.DIG_BONES)
	check(TrogKit.tier(trog) == 3 and TrogKit.current_armor(session.state.get_owner(trog.id)) == 27.0 and TrogKit.remains(session.state, trog.cell, "bones").is_empty(), "one tier plus extra bone repairs damaged armor")
	TrogKit.armor_item(session.state.get_owner(trog.id), 3).armor_remaining = 1.0
	_remains(session, trog.cell, 3)
	_apply(session, trog, TrogKit.DIG_BONES)
	check(TrogKit.current_armor(session.state.get_owner(trog.id)) == 14.0 and TrogKit.remains(session.state, trog.cell, "bones").size() == 2, "warhound spends only one bone and repairs half maximum rounded down")
	_apply(session, trog, TrogKit.DIG_BONES)
	check(TrogKit.current_armor(session.state.get_owner(trog.id)) == 27.0, "warhound repair caps at27")
	trog.action_resources._set_for_refill(1, 0)
	var full := _snapshot(session)
	check(TrogScavengeCommand.new(trog.id, TrogKit.DIG_BONES, session.context.get_revision()).validate(session.context) == &"trog/full_armor" and _snapshot(session) == full, "full armor preserves bones and action")
	trog.vitals.set_hp(1.0)
	_remains(session, trog.cell, 1, false)
	_apply(session, trog, TrogKit.DIG_CORPSES)
	check(trog.vitals.get_hp() == 6.0 and TrogKit.remains(session.state, trog.cell, "fresh").is_empty(), "fresh corpse heals5 and becomes bones")
	_remains(session, trog.cell, 1, false)
	_apply(session, trog, TrogKit.DIG_CORPSES)
	check(trog.vitals.get_hp() == 6.0 and TrogKit.remains(session.state, trog.cell, "fresh").is_empty(), "fullHP preparation converts fresh corpse without healing overflow")
	var catalogue := ForecastDefinitionCopy.copy_catalog(session.state)
	var imported := ItemSimulationSnapshot.from_dict(_snapshot(session))
	if imported.code != ItemSnapshotResult.Code.OK: check(false, "roundtrip snapshot admitted"); session.close(); quit(1); return
	var restored := imported.snapshot.instantiate(catalogue.definitions)
	check(restored.code == ItemSnapshotResult.Code.OK and ItemSimulationSnapshot.capture(restored.state, []).snapshot.to_dict() == _snapshot(session), "snapshot roundtrip retains tier, active/detached armor and remains")
	if restored.state != null: ForecastSimulation.close(restored.state)
	_test_shell(session, trog)
	session.close()
	_test_bulk()
	_test_admission_and_combat()
	_test_callback()
	_test_heal_callback()
	print("TROG RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _test_shell(session: BattleCoreReactionsSession, trog: UnitState) -> void:
	var raw: Array[Dictionary] = [{"type": "physical", "policy": "standard", "source": "first", "numerator": 3, "denominator": 1}, {"type": "physical", "policy": "standard", "source": "second", "numerator": 2, "denominator": 1}]
	var view := ArmorRuntime.capture(session.state.get_owner(trog.id))
	for source: StringName in [&"attack", &"mage", &"status", &"cell", &"collision", &"fall"]:
		var request := DamageRequest.new()
		request.target_unit_id = trog.id; request.source = DamageSource.new(source, trog.id, trog.cell, trog.id, trog.id)
		request.armor_mode = &"armor"; request.armor_components = raw
		var plan := ArmorHitExecutor.prepare(request, view, 6.0, 6.0, session.context.get_rng(), false, session.context)
		check(plan.get("reason", &"missing") == &"" and int(plan.get("calculation", {}).get("total_damage", -1)) >= 0, "hit plan valid " + String(source))
		if plan.get("reason", &"missing") == &"":
			check(int(plan.calculation.armor_spent) == (3 if source in [&"attack", &"mage"] else 5), "shell subtracts2 once only from direct hit " + String(source))

func _test_bulk() -> void:
	var session := _fixture()
	if session == null: check(false, "second fixture"); return
	var trog := _unit(session, 0)
	_remains(session, trog.cell, 3)
	_apply(session, trog, TrogKit.DIG_BONES)
	check(TrogKit.tier(trog) == 3 and TrogKit.current_armor(session.state.get_owner(trog.id)) == 27.0, "three bones buy three steps in one action")
	var warrior := _unit(session, 2)
	TrogKit.armor_item(session.state.get_owner(warrior.id), 2).armor_remaining = 5.0
	_remains(session, warrior.cell, 1)
	_apply(session, warrior, TrogKit.DIG_BONES)
	check(TrogKit.tier(warrior) == 3 and TrogKit.current_armor(session.state.get_owner(warrior.id)) == 17.0, "warrior needs one bone for warhound; ten lost armor remain lost without extra repair bone")
	session.close()

func _test_admission_and_combat() -> void:
	var session := _fixture()
	if session == null: check(false, "combat fixture"); return
	var trog := _unit(session, 0)
	var owner := session.state.get_owner(trog.id)
	var stock := TrogKit.armor_item(owner, 3)
	check(session.state.get_inventory(trog.id).add_item(stock), "malformed stock fixture uses valid inventory ledger")
	_remains(session, trog.cell, 3)
	var before := _snapshot(session)
	check(not before.is_empty(), "stock in inventory is a serializable state")
	var command := TrogScavengeCommand.new(trog.id, TrogKit.DIG_BONES, session.context.get_revision())
	var receipt := session._queue.submit(command, session.context)
	check(receipt.status == ActionReceipt.REJECTED and receipt.reason == &"trog/invalid_state" and _snapshot(session) == before, "misplaced future armor rejects before bones and action are spent")
	session.close()
	session = _fixture()
	trog = _unit(session, 0)
	var fighter: UnitState = null
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.PLAYER and unit.archetype_id == &"fighter": fighter = unit
	if fighter == null: check(false, "base Warrior exists"); session.close(); return
	# Свободный ровный участок вне ловушек: изменение их опор разрушало codec среды.
	check(session.board.move_unit(trog, Vector2i(10, 12)) and session.board.move_unit(fighter, Vector2i(10, 11)), "adjacent combat fixture on authored floor")
	var combat_snapshot := ItemSimulationSnapshot.capture(session.state, [])
	check(combat_snapshot.code == ItemSnapshotResult.Code.OK, "combat fixture snapshot valid: " + combat_snapshot.reason)
	var intent := BattleDemoBT.new().decide(session, trog)
	check(intent.kind == BattleAIIntent.Kind.MOVE and not intent.path.is_empty() and absi(intent.path[-1].x - fighter.cell.x) + absi(intent.path[-1].y - fighter.cell.y) >= 2, "base Trog retreats toward distance2")
	check(TrogScavengeCommand.new(fighter.id, TrogKit.DIG_BONES, session.context.get_revision()).validate(session.context) == &"trog/not_owned", "human cannot scavenge")
	_remains(session, trog.cell, 1)
	check(TrogScavengeCommand.new(trog.id, TrogKit.DIG_BONES, session.context.get_revision() + 1).validate(session.context) == &"trog/stale_revision", "stale scavenge rejected")
	session.state.abilities.team = Faction.Type.PLAYER
	check(TrogScavengeCommand.new(trog.id, TrogKit.DIG_BONES, session.context.get_revision()).validate(session.context) == &"trog/wrong_turn", "wrong team rejected")
	session.state.abilities.ended[Faction.Type.ENEMY] = session.state.abilities.serials[Faction.Type.ENEMY]
	session.state.abilities.serials[Faction.Type.PLAYER] = session.state.abilities.serials[Faction.Type.ENEMY]
	session.state.abilities.mage_allowed = true
	var attack := AttackCommand.new(fighter.id, trog.id, fighter.cell, trog.cell, session.actor_loadouts[fighter.id].attack_id, session.context.get_revision())
	var preview := ForecastSimulation.run(session.context, session._queue, attack)
	receipt = session._queue.submit(attack, session.context)
	check(receipt.status == ActionReceipt.APPLIED and preview.status == ActionReceipt.APPLIED, "Warrior attack admitted live/preview: " + String(receipt.reason) + "/" + String(preview.reason))
	check(receipt.status == ActionReceipt.APPLIED and not trog.is_alive() and receipt.get_events() == preview.events and _snapshot(session) == preview.snapshot_after, "one base Warrior hit kills Trog, identical in preview and live")
	session.close()

func _test_callback() -> void:
	var session := _fixture()
	if session == null: check(false, "callback fixture"); return
	var trog := _unit(session, 0)
	_remains(session, trog.cell, 1)
	var cell := trog.cell
	trog.stats.stat_changed.connect(func(_type: int, _before: float, _after: float) -> void:
		session.board.set_height_steps(cell, 1), CONNECT_ONE_SHOT)
	var receipt := session._queue.submit(TrogScavengeCommand.new(trog.id, TrogKit.DIG_BONES, session.context.get_revision()), session.context)
	check(receipt.status == ActionReceipt.FAULTED and trog.action_resources.get_main_left() == 0 and TrogKit.tier(trog) == 1, "callback mutation faults after paid prefix without refund or further writes")
	session.close()

func _test_heal_callback() -> void:
	var session := _fixture()
	if session == null: check(false, "heal callback fixture"); return
	var trog := _unit(session, 0)
	trog.vitals.set_hp(1.0)
	_remains(session, trog.cell, 1, false)
	var cell := trog.cell
	trog.vitals.hp_changed.connect(func(_before: float, _after: float) -> void:
		session.board.set_height_steps(cell, 1), CONNECT_ONE_SHOT)
	var receipt := session._queue.submit(TrogScavengeCommand.new(trog.id, TrogKit.DIG_CORPSES, session.context.get_revision()), session.context)
	var healed := receipt.get_events().any(func(event: Dictionary) -> bool: return event.kind == &"healed" and event.hp_before == 1.0 and event.hp_after == 6.0 and event.amount == 5.0)
	check(receipt.status == ActionReceipt.FAULTED and trog.action_resources.get_main_left() == 0 and trog.vitals.get_hp() == 6.0 and TrogKit.remains(session.state, cell, "bones").size() == 1 and healed, "heal callback faults with accurate HP event and paid corpse/action prefix")
	session.close()
