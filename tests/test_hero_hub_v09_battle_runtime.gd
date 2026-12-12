extends SceneTree

const SICK_HOBGOBLIN: SickHobgoblinDefinition = preload("res://resources/enemies/sick_hobgoblin.tres")

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL HERO HUB V09 BATTLE RUNTIME: " + label)


func _hero(profile: HeroHubState, class_id: StringName) -> HeroProgression:
	for hero: HeroProgression in profile.heroes.values():
		if hero.class_id == class_id: return hero
	return null


func _factory() -> Dictionary:
	var source: HeroHubState = HeroHubState.create_v09(92741)
	if source == null: return {}
	var shield: HeroProgression = _hero(source, &"shieldbearer")
	var fighter: HeroProgression = _hero(source, &"fighter")
	var rogue: HeroProgression = _hero(source, &"rogue")
	if shield == null or fighter == null or rogue == null: return {}
	shield.random_active = ClassV09Kit.ability_id(ClassV09Kit.SHIELD_BASH)
	var party: Array[int] = [shield.id, fighter.id, rogue.id]
	source.party.assign(party)
	source.mage_deck.host_hero_id = shield.id
	if HeroHubState.from_dict(source.to_dict()) == null: return {}
	var source_before: Dictionary = source.to_dict()
	var started: ExpeditionTransitionResult = ExpeditionTransitions.apply(source, "start")
	if not started.is_ok() or started.profile == null: return {}
	var bundle: Dictionary = HeroHubBattleFactory.create(started.profile)
	if bundle.is_empty(): return {}
	var session: BattleCoreReactionsSession = bundle.session
	var clock: BattleAbilityState = session.state.abilities
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	session.state.deck.mulligan_done = true
	check(BattleAbilityState.valid(clock.to_dict()), "factory V9 deck clock permits an active player turn")
	check(source.to_dict() == source_before, "transition and factory preserve the hub source profile")
	var class_bleed_valid: bool = true
	for unit: UnitState in session.units:
		if not ClassV09Catalog.random_pool(unit.archetype_id).is_empty() and unit.bleeding.immune:
			class_bleed_valid = false
	check(class_bleed_valid, "factory V9 class units do not inherit old encounter-role bleed immunity")
	return {"session": session, "actor": session.board.get_unit_by_id(bundle.hero_units[shield.id]), "source": source, "source_before": source_before}


func _snapshot(session: BattleCoreReactionsSession) -> Dictionary:
	var capture := ItemSimulationSnapshot.capture(session.state, [])
	check(capture.code == ItemSnapshotResult.Code.OK, "full factory battle snapshot: " + capture.reason)
	return capture.snapshot.to_dict() if capture.snapshot != null else {}


func _parity(session: BattleCoreReactionsSession, command: Command, label: String) -> ActionReceipt:
	var before: Dictionary = _snapshot(session)
	var rng_before: Dictionary = session.context.get_rng().to_dict().duplicate(true)
	var counters_before: Dictionary = session.context.simulation_counters()
	var allocator_before: int = UnitId.get_counter()
	var preview := ForecastSimulation.run(session.context, session._queue, command)
	check(preview.status == ActionReceipt.APPLIED, label + " snapshot forecast applies: " + String(preview.reason))
	var prepared := ForecastSimulation.prepare(session.context, session._queue, command, true)
	check(prepared != null and prepared.reason == &"" and prepared.clone_requested and prepared.cloned_state != null, label + " prepares a checked clone")
	var cloned := ForecastSimulation.run_prepared(prepared)
	check(cloned.status == preview.status and cloned.reason == preview.reason and cloned.events == preview.events
		and cloned.steps == preview.steps and cloned.snapshot_after == preview.snapshot_after
		and cloned.rng_after == preview.rng_after and cloned.counters_after == preview.counters_after,
		label + " checked clone and snapshot forecasts agree")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before
		and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator_before,
		label + " previews leave the live graph, RNG, counters and allocator untouched")
	var live: ActionReceipt = session._queue.submit(command, session.context)
	check(live.status == ActionReceipt.APPLIED and live.status == preview.status and live.reason == preview.reason
		and live.get_events() == preview.events and live.get_steps() == preview.steps,
		label + " live receipt matches the forecast")
	check(_snapshot(session) == preview.snapshot_after and session.context.get_rng().to_dict() == preview.rng_after
		and session.context.simulation_counters() == preview.counters_after,
		label + " live snapshot, RNG and counters match the forecast")
	return live


func _place_pair(session: BattleCoreReactionsSession, actor: UnitState, target: UnitState) -> bool:
	var board: BattleBoard = session.board
	for y: int in range(2, board.height - 2):
		for x: int in range(2, board.width - 3):
			var actor_cell := Vector2i(x, y)
			var target_cell := actor_cell + Vector2i.RIGHT
			if board.get_terrain(actor_cell) != TerrainType.Type.FLOOR or board.get_terrain(target_cell) != TerrainType.Type.FLOOR: continue
			if board.get_height_steps(actor_cell) != 0 or board.get_height_steps(target_cell) != 0: continue
			if board.occupant_at(actor_cell) != null or board.occupant_at(target_cell) != null: continue
			var clear: bool = true
			for other: UnitState in session.units:
				if other == actor or other == target: continue
				if absi(other.cell.x - target_cell.x) + absi(other.cell.y - target_cell.y) <= 2:
					clear = false
					break
			if not clear: continue
			return board.move_unit(actor, actor_cell) and board.move_unit(target, target_cell)
	return false


func _bash_from_factory() -> void:
	var fixture: Dictionary = _factory()
	check(not fixture.is_empty(), "factory builds a Shieldbearer, Fighter and Rogue V9 party")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = null
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.ENEMY and unit.archetype_id == &"mage": target = unit
	check(actor != null and target != null, "factory supplies the selected Shieldbearer and enemy Mage")
	if actor == null or target == null:
		session.close(); return
	var placed: bool = _place_pair(session, actor, target)
	check(placed, "factory units can be placed on adjacent open level floor")
	if not placed:
		session.close(); return
	var shield: ItemInstance = session.state.get_equipment(actor.id).get_equipped(EquipmentState.EquipSlot.SHIELD)
	check(shield != null and shield.armor_remaining == 6, "factory equips full intrinsic shield")
	if shield == null:
		session.close(); return
	shield.armor_remaining = 1
	var target_hp_before: float = target.vitals.get_hp()
	var target_armor_before: int = int(ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(target.id))).current)
	var command := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, ClassV09Kit.SHIELD_BASH, session.context.get_revision())
	var receipt: ActionReceipt = _parity(session, command, "factory Shield Bash")
	check(receipt.status == ActionReceipt.APPLIED and shield.armor_remaining == 1 and actor.action_resources.get_main_left() == 0
		and actor.combat_perks.class_v09.ready_turns.get("attack:v09_shield_bash", -1) == 3,
		"worn intrinsic shield still supplies Bash maximum six and pays main/CD once")
	check(target.vitals.get_hp() == target_hp_before - float(maxi(0, 6 - target_armor_before))
		and target.vitals.get_balance() == 3.0,
		"Bash routes six points through Mage armor and applies I3")
	check(fixture.source.to_dict() == fixture.source_before, "live battle action preserves the hub source profile")
	session.close()


func _raise_from_factory() -> void:
	var fixture: Dictionary = _factory()
	check(not fixture.is_empty(), "factory rebuilds a fresh Shieldbearer for Raise Shields")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var receipt: ActionReceipt = _parity(session, RaiseShieldsCommand.new(actor.id, session.context.get_revision()), "factory Raise Shields")
	var raised: Dictionary = actor.armor.protection_v09.get("raised", {})
	check(receipt.status == ActionReceipt.APPLIED and raised.get("active") == true and raised.get("remaining") == 6
		and actor.armor.raised_shield.is_empty() and actor.action_resources.get_main_left() == 0,
		"real V9 Raise Shields activates six protection without legacy raised state")
	check(fixture.source.to_dict() == fixture.source_before, "Raise Shields preserves the hub source profile")
	session.close()


func _legacy_entangle_rejected() -> void:
	var fixture: Dictionary = _factory()
	check(not fixture.is_empty(), "factory creates a fresh V9 graph for legacy ability admission")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = null
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.ENEMY and unit.archetype_id == &"mage": target = unit
	if target == null or not _place_pair(session, actor, target):
		check(false, "legacy admission fixture places an enemy Mage adjacent to the Shieldbearer")
		session.close(); return
	var before: Dictionary = _snapshot(session)
	var rng_before: Dictionary = session.context.get_rng().to_dict().duplicate(true)
	var counters_before: Dictionary = session.context.simulation_counters()
	var allocator_before: int = UnitId.get_counter()
	var command := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, &"entangling_strike", session.context.get_revision())
	var forecast := ForecastSimulation.run(session.context, session._queue, command)
	var receipt: ActionReceipt = session._queue.submit(command, session.context)
	check(forecast.status == ActionReceipt.REJECTED and receipt.status == ActionReceipt.REJECTED
		and receipt.get_events().is_empty() and receipt.get_steps().is_empty(),
		"legacy Entangling Strike is refused in the V9 factory graph before any event")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before
		and session.context.simulation_counters() == counters_before and UnitId.get_counter() == allocator_before
		and actor.action_resources.get_main_left() == 1,
		"rejected legacy ability leaves full state, main, RNG, counters and allocator unchanged")
	session.close()


func _ordinary_vs_sick_hobgoblin() -> void:
	var fixture: Dictionary = _factory()
	check(not fixture.is_empty(), "factory creates a fresh V9 graph for SickHobgoblin combat")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var target: UnitState = null
	# Набор обычной атаки общий для четырёх форм. У последней уже 27 брони.
	for unit: UnitState in session.units:
		if unit.faction == Faction.Type.ENEMY and unit.archetype_id == SICK_HOBGOBLIN.id:
			target = unit
	check(target != null and session.actor_loadouts.get(target.id, {}).get("class_id") == SICK_HOBGOBLIN.id,
		"factory gives the unarmored base Trog its ordinary loadout")
	if target == null:
		session.close(); return
	check(target.armor.natural.get("physical") == 0 and target.armor.natural.get("fire") == 0,
		"V9 SickHobgoblin has no legacy percentage resistance")
	var placed: bool = _place_pair(session, actor, target)
	check(placed, "ordinary hit fixture places SickHobgoblin on adjacent open level floor")
	if not placed:
		session.close(); return
	var hp_before: float = target.vitals.get_hp()
	var ordinary_id: StringName = session.actor_loadouts[actor.id].attack_id
	var command := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, ordinary_id, session.context.get_revision())
	var receipt: ActionReceipt = _parity(session, command, "factory ordinary attack versus SickHobgoblin")
	check(receipt.status == ActionReceipt.APPLIED and target.vitals.get_hp() < hp_before
		and actor.action_resources.get_main_left() == 0,
		"ordinary V9 hit damages SickHobgoblin and spends one main")
	check(fixture.source.to_dict() == fixture.source_before, "ordinary hit leaves source hub profile untouched")
	session.close()


func _fighter_cleave_from_factory() -> void:
	for case_name: String in ["physical_hp", "protected", "lethal"]:
		var fixture: Dictionary = _factory()
		check(not fixture.is_empty(), "factory creates a fresh V9 Fighter graph for Cleave " + case_name)
		if fixture.is_empty(): continue
		var session: BattleCoreReactionsSession = fixture.session
		var actor: UnitState = null
		var target: UnitState = null
		for unit: UnitState in session.units:
			if unit.faction == Faction.Type.PLAYER and unit.archetype_id == &"fighter": actor = unit
			if unit.faction == Faction.Type.ENEMY:
				# Базовый Трог погибает от шести единиц. На одном и том же Маге
				# сравниваем попадания с дополнительным щитом и без него.
				if case_name == "lethal" and unit.archetype_id == SICK_HOBGOBLIN.id: target = unit
				if case_name != "lethal" and unit.archetype_id == &"mage": target = unit
		check(actor != null and target != null, "factory locates the Fighter and a suitable Cleave target: " + case_name)
		if actor == null or target == null:
			session.close(); continue
		var placed: bool = _place_pair(session, actor, target)
		check(placed, "Cleave target is adjacent on open level floor: " + case_name)
		if not placed:
			session.close(); continue
		if case_name == "protected":
			var layer: Dictionary = BalanceV09Protection.add_shield(target.armor.protection_v09, 1)
			check(layer.get("reason") == &"", "protected Cleave target receives a valid V9 five-point layer")
			if layer.get("reason") != &"":
				session.close(); continue
			target.armor.protection_v09 = layer.after
		var definition: AttackDefinition = session.context.get_attack_rules().get_definition(WarriorKit.CLEAVE)
		check(definition != null and definition.bleeding_policy == &"physical_hp",
			"factory registers the V9 physical-HP Cleave definition")
		var hp_before: float = target.vitals.get_hp()
		var command := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, WarriorKit.CLEAVE, session.context.get_revision())
		var receipt: ActionReceipt = _parity(session, command, "factory Fighter Cleave " + case_name)
		var expected_bleed: int = 1 if case_name == "physical_hp" else 0
		check(receipt.status == ActionReceipt.APPLIED and actor.action_resources.get_main_left() == 0
			and actor.combat_perks.warrior.ready_turn == 3,
			"factory Cleave pays one main and stores the V9 cooldown: " + case_name)
		check(target.is_alive() == (case_name != "lethal") and (target.vitals.get_hp() < hp_before) == (case_name != "protected"),
			"factory Cleave distinguishes a wound, absorption and a lethal hit: " + case_name)
		check(target.bleeding.stacks == expected_bleed
			and target.status_order == (["bleeding"] if expected_bleed == 1 else []),
			"factory Cleave creates one bleed only on a surviving target with physical HP loss: " + case_name)
		check(fixture.source.to_dict() == fixture.source_before, "factory Cleave keeps source hub profile unchanged: " + case_name)
		session.close()


func run() -> void:
	_bash_from_factory()
	_raise_from_factory()
	_legacy_entangle_rejected()
	_ordinary_vs_sick_hobgoblin()
	_fighter_cleave_from_factory()
	print("HERO HUB V09 BATTLE RUNTIME RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
