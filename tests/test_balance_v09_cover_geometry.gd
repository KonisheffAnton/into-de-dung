extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 COVER GEOMETRY: " + label)

func _definitions(session: BattleArmorSession) -> Dictionary:
	var definitions: Dictionary = {}
	for owner: ItemOwnerState in session.state.get_owners():
		for id: StringName in owner._definitions: definitions[id] = owner._definitions[id].duplicate(true)
	return definitions

func _armor(session: BattleArmorSession, unit: UnitState) -> int:
	return int(ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(unit.id))).get("current", -1))

func _armor_max(session: BattleArmorSession, unit: UnitState) -> int:
	return int(ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(unit.id))).get("maximum", -1))

func _equip_exact(session: BattleArmorSession, unit: UnitState, maximum: int) -> void:
	var equipment := session.state.get_equipment(unit.id)
	unit.armor.in_battle = false
	equipment.clear()
	var definition := ItemDef.new()
	definition.id = StringName("cover_geometry_armor_%d" % unit.id)
	definition.display_name = "Контрольная броня"
	definition.armor_max = maximum
	var item := session.state.get_owner(unit.id).create_item(definition)
	check(item != null and equipment.equip(EquipmentState.EquipSlot.ARMOR, item), "unique armor equipped for %d" % unit.id)
	if item != null: item.armor_remaining = maximum
	unit.armor.in_battle = true

func _fixture(cover_move: int) -> BattleArmorSession:
	var session := BattleArmorSession.new()
	for y: int in session.board.height:
		for x: int in session.board.width:
			session.board.set_height_steps(Vector2i(x, y), 0)
			session.board.set_terrain(Vector2i(x, y), TerrainType.Type.FLOOR)
	var mage := session.units[0]
	var shield := session.units[2]
	var fighter := session.units[4]
	var e1 := session.units[1]
	var e2 := session.units[3]
	var e3 := session.units[5]
	for index: int in session.units.size():
		var unit := session.units[index]
		unit.rules_version = 9
		unit.status_order.clear()
		unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 2.0)
		unit.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 0.0)
		unit.stats.set_base_value(StatTypes.StatType.STRENGTH, 0.0)
		unit.stats.set_base_value(StatTypes.StatType.WEAPON_DAMAGE, 0.0)
		unit.stats.set_base_value(StatTypes.StatType.ATTACK_RANGE, 1.0)
		unit.stats.set_base_value(StatTypes.StatType.MOVE_RANGE, 4.0)
		unit.stats.set_base_value(StatTypes.StatType.MAIN_ACTIONS_MAX, 1.0)
		unit.stats.set_base_value(StatTypes.StatType.BONUS_ACTIONS_MAX, 1.0)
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
		var hp := 10 if unit == mage or unit in [e1, e2, e3] else 18 if unit == shield else 15
		var balance := 4 if unit == mage or unit in [e1, e2, e3] else 6 if unit == shield else 5
		var armor := 4 if unit == mage or unit in [e1, e2, e3] else 14 if unit == shield else 10
		unit.stats.set_base_value(StatTypes.StatType.HP_MAX, float(hp))
		unit.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, float(balance))
		unit.vitals.set_hp(float(hp))
		unit.vitals.set_balance(0.0)
		_equip_exact(session, unit, armor)
		unit.try_refill_turn_resources()
		check(session.board.move_unit(unit, Vector2i(index, 0)), "unit parks before exact layout")
	for enemy: UnitState in [e1, e2, e3]:
		enemy.stats.set_base_value(StatTypes.StatType.STRENGTH, 5.0)
		enemy.stats.set_base_value(StatTypes.StatType.IMPACT_POWER, 2.0)
		enemy.try_refill_turn_resources()
	check(session.board.move_unit(mage, Vector2i(3, 3)), "mage at 3,3")
	check(session.board.move_unit(shield, Vector2i(3, 4)), "shield at 3,4")
	check(session.board.move_unit(fighter, Vector2i(1, 4)), "fighter at 1,4")
	check(session.board.move_unit(e1, Vector2i(2, 3)), "E1 at 2,3")
	check(session.board.move_unit(e2, Vector2i(5, 3)), "E2 at 5,3")
	check(session.board.move_unit(e3, Vector2i(0, 1)), "E3 at 0,1")
	shield.archetype_id = &"shieldbearer"
	shield.combat_perks.cover_v09 = BalanceV09Cover.activate(BalanceV09Cover.make(), mage.id, 1)["after"]
	shield.move_points_left = float(cover_move)
	var old_rules := session.context.get_attack_rules()
	var attacks := old_rules.get_definitions()
	for attack: AttackDefinition in attacks:
		attack.damage_components.clear()
		attack.critical_on_control = false
		attack.bleeding_policy = &""
		attack.entangle_on_physical_hp = false
		attack.stun_on_physical_hp = false
		attack.sneak_attack_enabled = false
		attack.backstab_bonus_percent = 0
	session.context._attack_rules = AttackRules.new(old_rules._actors, old_rules._pairs, attacks)
	var clock := BattleAbilityState.create(AbilityCatalog.build(session.context.get_attack_rules(), _definitions(session), true))
	clock.catalog.append(BalanceV09CoverRules.definition())
	clock.catalog.sort_custom(func(a: AbilityDefinition, b: AbilityDefinition) -> bool: return String(a.ability_id) < String(b.ability_id))
	clock.serials = [1, 2]
	clock.ended = [1, 1]
	clock.team = Faction.Type.ENEMY
	clock.stage = "active"
	clock.mage_allowed = false
	session.state.abilities = clock
	check(BattleAbilityState.valid(clock.to_dict()) and session.context.get_attack_rules().validate() == &"", "enemy phase clock and plain physical attack rules validate")
	check(_armor_max(session, mage) == 4 and _armor_max(session, shield) == 14 and _armor_max(session, fighter) == 10 and _armor(session, mage) == 4, "exact 4/14/10 armor maxima and full mage armor")
	return session

func _snapshot(session: BattleArmorSession) -> Dictionary:
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	check(captured.code == ItemSnapshotResult.Code.OK, "full snapshot valid: " + captured.reason)
	return captured.snapshot.to_dict() if captured.snapshot != null else {}

func _submit(session: BattleArmorSession, command: Command, label: String) -> ActionReceipt:
	var result := session._queue.submit(command, session.context)
	check(result.status == ActionReceipt.APPLIED, label + " applies: " + String(result.reason))
	return result

func _attack(session: BattleArmorSession, actor: UnitState, mage: UnitState, label: String) -> ActionReceipt:
	var command := AttackCommand.new(actor.id, mage.id, actor.cell, mage.cell, &"demo_strike", session.context.get_revision())
	var before := _snapshot(session)
	var rng := session.context.get_rng().to_dict().duplicate(true)
	var counters := session.context.simulation_counters()
	var allocator := UnitId.get_counter()
	var forecast := ForecastSimulation.run(session.context, session._queue, command)
	check(forecast.status == ActionReceipt.APPLIED, label + " forecast applies: " + String(forecast.reason))
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng and session.context.simulation_counters() == counters and UnitId.get_counter() == allocator, label + " preview leaves live snapshot RNG counters and allocator")
	var result := session._queue.submit(command, session.context)
	check(result.status == forecast.status and result.reason == forecast.reason and result.get_events() == forecast.events and result.get_steps() == forecast.steps, label + " live events and steps match forecast")
	check(_snapshot(session) == forecast.snapshot_after and session.context.get_rng().to_dict() == forecast.rng_after and session.context.simulation_counters() == forecast.counters_after, label + " live snapshot RNG and counters match forecast")
	var attacked: Dictionary = {}
	for event: Dictionary in result.get_events():
		if event.get("kind") == &"attacked": attacked = event
	check(not attacked.is_empty() and attacked.get("modifiers", {}).get("rules_version") == 9 and attacked.get("modifiers", {}).get("critical") == false and attacked.get("modifiers", {}).get("height_bonus") == 0 and attacked.get("modifiers", {}).get("surround_bonus") == 0 and attacked.get("modifiers", {}).get("class_bonus") == 0, label + " has no critical height class or surrounding bonus")
	return result

func _move(session: BattleArmorSession, actor: UnitState, cells: Array[Vector2i], label: String) -> void:
	var path: Array[Vector2i] = [actor.cell]
	path.append_array(cells)
	_submit(session, MoveCommand.new(actor.id, path, session.context.get_revision()), label)

func _events(receipt: ActionReceipt, kind: StringName) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event: Dictionary in receipt.get_events():
		if event.get("kind") == kind: result.append(event)
	return result

func _trace(cover_move: int, expected_hp: Array[int], expected_armor: Array[int], expected_cell: Array[Vector2i], expected_covers: Array[int], expected_breaks: Array[int]) -> void:
	var session := _fixture(cover_move)
	var mage := session.units[0]
	var shield := session.units[2]
	var fighter := session.units[4]
	var e1 := session.units[1]
	var e2 := session.units[3]
	var e3 := session.units[5]
	var hits: Array[ActionReceipt] = []
	hits.append(_attack(session, e1, mage, "E1 hit with cover movement %d" % cover_move))
	check(mage.vitals.get_hp() == float(expected_hp[0]) and _armor(session, mage) == expected_armor[0] and mage.vitals.get_balance() == 2.0 and mage.cell == expected_cell[0], "E1 exact HP armor disruption and cell for cover %d" % cover_move)
	check(_events(hits[0], &"cover_v09_used").size() == expected_covers[0] and _events(hits[0], &"balance_broken").size() == expected_breaks[0], "E1 cover and break count for movement %d" % cover_move)
	_move(session, e1, [Vector2i(1, 3), Vector2i(0, 3)], "E1 retreats two cells")
	_move(session, e2, [Vector2i(4, 3)], "E2 approaches one cell")
	hits.append(_attack(session, e2, mage, "E2 hit with cover movement %d" % cover_move))
	check(mage.vitals.get_hp() == float(expected_hp[1]) and _armor(session, mage) == expected_armor[1] and mage.vitals.get_balance() == 2.0 and mage.cell == expected_cell[1], "E2 exact HP armor disruption and push for cover %d" % cover_move)
	check(_events(hits[1], &"cover_v09_used").size() == expected_covers[1] and _events(hits[1], &"balance_broken").size() == expected_breaks[1], "E2 cover and break count for movement %d" % cover_move)
	_move(session, e3, [Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2)], "E3 approaches three cells")
	hits.append(_attack(session, e3, mage, "E3 hit with cover movement %d" % cover_move))
	check(mage.vitals.get_hp() == float(expected_hp[2]) and _armor(session, mage) == expected_armor[2] and mage.cell == expected_cell[2], "E3 exact HP armor and final cell for cover %d" % cover_move)
	if mage.is_alive(): check(mage.vitals.get_balance() == 2.0, "living mage retains D2 after final break")
	else: check(_events(hits[2], &"balance_changed").is_empty() and _events(hits[2], &"balance_broken").is_empty(), "lethal E3 hit has no balance or push")
	check(_events(hits[2], &"cover_v09_used").size() == expected_covers[2] and _events(hits[2], &"balance_broken").size() == expected_breaks[2], "E3 cover and break count for movement %d" % cover_move)
	var covers := 0
	var breaks := 0
	for receipt: ActionReceipt in hits:
		covers += _events(receipt, &"cover_v09_used").size()
		breaks += _events(receipt, &"balance_broken").size()
	check(covers == cover_move / 2 and breaks == expected_breaks[0] + expected_breaks[1] + expected_breaks[2] and shield.move_points_left == 0.0, "total cover uses breaks and defender movement for variant %d" % cover_move)
	check(e1.move_points_left == 2.0 and e2.move_points_left == 3.0 and e3.move_points_left == 1.0 and e1.cell == Vector2i(0, 3) and e2.cell == Vector2i(4, 3) and e3.cell == Vector2i(2, 2), "enemy paths and remaining movement match control script")
	check(shield.is_alive() and fighter.is_alive() and shield.vitals.get_hp() == 18.0 and fighter.vitals.get_hp() == 15.0, "other party members survive untouched")
	session.close()

func run() -> void:
	_trace(0, [9, 4, 0], [0, 0, 0], [Vector2i(3, 3), Vector2i(2, 3), Vector2i(2, 3)], [0, 0, 0], [0, 1, 0])
	_trace(2, [10, 7, 2], [2, 0, 0], [Vector2i(3, 3), Vector2i(2, 3), Vector2i(2, 4)], [1, 0, 0], [0, 1, 1])
	_trace(4, [10, 10, 5], [2, 0, 0], [Vector2i(3, 3), Vector2i(2, 3), Vector2i(2, 4)], [1, 1, 0], [0, 1, 1])
	print("BALANCE V09 COVER GEOMETRY RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
