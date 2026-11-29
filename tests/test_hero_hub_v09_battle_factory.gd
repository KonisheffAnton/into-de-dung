extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL HERO HUB V09 BATTLE FACTORY: " + label)


func _hero(profile: HeroHubState, class_id: StringName) -> HeroProgression:
	for value: HeroProgression in profile.heroes.values():
		if value.class_id == class_id: return value
	return null


func _source(class_id: StringName, selected: StringName, seed_value: int) -> HeroHubState:
	var profile := HeroHubState.create_v09(seed_value)
	if profile == null: return null
	var chosen: HeroProgression = _hero(profile, class_id)
	var mage: HeroProgression = _hero(profile, &"mage")
	if chosen == null or mage == null: return null
	chosen.random_active = selected
	var party: Array[int] = [chosen.id]
	if not party.has(mage.id): party.append(mage.id)
	var ids: Array = profile.heroes.keys(); ids.sort()
	for id: int in ids:
		if party.size() == HeroHubState.MAX_PARTY: break
		if not party.has(id): party.append(id)
	profile.party.assign(party)
	profile.mage_deck.host_hero_id = mage.id
	return profile if HeroHubState.from_dict(profile.to_dict()) != null else null


func _build(source: HeroHubState) -> Dictionary:
	var started: ExpeditionTransitionResult = ExpeditionTransitions.apply(source, "start")
	check(started.is_ok() and started.profile.expedition != null and started.profile.expedition.is_v09()
		and started.profile.expedition.phase == "battle", "V9 transition enters first checkpoint")
	return {"bundle": HeroHubBattleFactory.create(started.profile), "run": started.profile} if started.is_ok() else {}


func _enemy_choices(session: BattleCoreReactionsSession) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for unit: UnitState in session.units:
		if unit.faction != Faction.Type.ENEMY or not ClassV09Catalog.random_pool(unit.archetype_id).has(StringName(unit.combat_perks.class_v09.get("random_active", ""))): continue
		result.append({"class_id":String(unit.archetype_id),"selected":String(unit.combat_perks.class_v09.random_active),"name":unit.debug_name})
	return result


func _actual_factory_matrix() -> void:
	var classes: Array[StringName] = [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]
	var total_selections: int = 0
	for class_id: StringName in classes:
		for selected: StringName in ClassV09Catalog.random_pool(class_id):
			total_selections += 1
			var source: HeroHubState = _source(class_id, selected, 61000 + total_selections)
			check(source != null, "valid V9 profile selects %s/%s" % [class_id, selected])
			if source == null: continue
			var before: Dictionary = source.to_dict()
			var hero: HeroProgression = _hero(source, class_id)
			var built: Dictionary = _build(source)
			check(source.to_dict() == before, "transition and factory leave source profile untouched")
			if built.is_empty(): continue
			var bundle: Dictionary = built.bundle
			check(not bundle.is_empty(), "actual V9 battle factory constructs %s/%s" % [class_id, selected])
			if bundle.is_empty(): continue
			var session: BattleCoreReactionsSession = bundle.session
			var run: HeroHubState = built.run
			var expected_gear_count: int = 0
			for party_id: int in run.party:
				expected_gear_count += ClassV09Equipment.definitions(run.heroes[party_id].class_id).size()
			check(bundle.gear_items.size() == expected_gear_count, "all selected heroes' permanent gear has a live item mapping")
			var actor: UnitState = session.board.get_unit_by_id(bundle.hero_units[hero.id])
			var actor_perks: Dictionary = actor.combat_perks.to_dict() if actor != null else {}
			check(actor != null and actor.rules_version == 9 and actor.archetype_id == class_id
				and actor_perks.get("class_v09", {}).get("random_active") == String(selected)
				and ClassV09Kit.perks_valid(class_id, actor_perks), "saved random ability survives profile, checkpoint and unit factory")
			if actor == null:
				session.close(); continue
			var expected_stats: StatsBag = HeroV09BattleSetup.stats_for(run.heroes[hero.id])
			check(actor.stats.to_dict() == expected_stats.to_dict() and actor.stats.get_base_value(StatTypes.StatType.RECOVERY) == float(run.heroes[hero.id].combat_values().recovery)
				and not actor.stats.has_stat(StatTypes.StatType.POWER), "real hero uses direct V9 stats without legacy attribute bonus")
			var owner: ItemOwnerState = session.state.get_owner(actor.id)
			var equipment: EquipmentState = session.state.get_equipment(actor.id)
			var totals: Dictionary = ArmorRuntime.totals(ArmorRuntime.capture(owner))
			var expected_armor: int = int(BalanceV09Rules.class_base(class_id).armor)
			check(totals.get("maximum") == expected_armor and totals.get("current") == expected_armor
				and equipment.get_occupied_slots().size() == (5 if class_id == &"shieldbearer" else 4),
				"real hero owns complete full canonical intrinsic class gear")
			if class_id == &"shieldbearer":
				check(equipment.get_equipped(EquipmentState.EquipSlot.ARMOR).armor_remaining == 8
					and equipment.get_equipped(EquipmentState.EquipSlot.SHIELD).armor_remaining == 6,
					"Shieldbearer body eight and shield six are separate live items")
			for item_id: int in run.items:
				var row: Dictionary = run.items[item_id]
				if row.hero_id != hero.id: continue
				var mapping: Dictionary = bundle.gear_items.get(item_id, {})
				var instance: ItemInstance = owner._items.get(mapping.get("item_id", 0))
				check(mapping.get("owner_id") == actor.id and instance != null and instance.armor_remaining == row.remaining
					and String(instance.get_definition_id()) == row.definition, "saved permanent item maps to exact live intrinsic instance")
			check(session.state.deck != null and session.state.deck.catalog_version == 9 and session.state.card_effects != null
				and session.state.card_effects.rules_version == 9 and bundle.ruleset_id == ExpeditionRulesRegistry.DECK_V09,
				"factory binds V9 deck, effects and run ruleset")
			if class_id == &"mage":
				var ordinary_id: StringName = session.actor_loadouts[actor.id].attack_id
				var ordinary: AttackDefinition = session.context.get_attack_rules().get_definition(ordinary_id)
				check(ordinary != null and ordinary.damage_components.is_empty(), "Mage ordinary attack receives no legacy flat fire component")
			var flask_found: bool = false
			for instance: ItemInstance in owner._items.values():
				if String(instance.get_definition_id()).begins_with("hero_flask_"):
					flask_found = instance.get_definition().use_heal_amount == 4.0
			check(flask_found, "V9 flask has four base healing without old Power bonus")
			var all_v09: bool = true
			for unit: UnitState in session.units:
				if (unit.rules_version != 9 or unit.stats.get_base_value(StatTypes.StatType.RECOVERY) != 2.0
					or unit.action_resources.get_main_left() != 1 or unit.action_resources.get_bonus_left() != 0):
					all_v09 = false
			check(all_v09, "every produced ally and enemy has V9 marker, recovery two, main one and bonus zero")
			var enemies: Array[Dictionary] = _enemy_choices(session)
			check(enemies.size() == 2, "showcase fills missing classes with two selected V9 enemies")
			for unit: UnitState in session.units:
				if unit.faction != Faction.Type.ENEMY or ClassV09Catalog.random_pool(unit.archetype_id).is_empty(): continue
				var enemy_stats: StatsBag = HeroV09BattleSetup.stats_for_class(unit.archetype_id)
				var enemy_armor: Dictionary = ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(unit.id)))
				check(unit.stats.to_dict() == enemy_stats.to_dict() and enemy_armor.get("current") == int(BalanceV09Rules.class_base(unit.archetype_id).armor)
					and ClassV09Kit.perks_valid(unit.archetype_id, unit.combat_perks.to_dict()), "named class enemy uses V9 base stats, full intrinsic gear and one valid active")
				check(not unit.bleeding.immune, "V9 class enemy does not inherit an opening slot's legacy bleeding immunity")
			var capture := ItemSimulationSnapshot.capture(session.state, [])
			check(capture.code == ItemSnapshotResult.Code.OK and capture.snapshot != null, "full factory graph captures a valid snapshot")
			if capture.snapshot != null and total_selections == 1:
				var board_copy := CheckedBoardClone.copy_board_unchecked(session.board)
				check(board_copy.to_snapshot_dict() == session.board.to_snapshot_dict(), "checked board copy retains V9 units and intrinsic positions")
				board_copy.resize(0, 0)
			session.close()
	check(total_selections == 15, "all fifteen class-random choices crossed the real factory boundary")


func _upgrade_and_rebuild_stability() -> void:
	var source: HeroHubState = _source(&"fighter", &"attack:v09_crush", 84210)
	var fighter: HeroProgression = _hero(source, &"fighter")
	check(fighter.award_experience_tenths(BalanceV09Rules.xp_total(2) * 10), "Fighter reaches level two before expedition")
	var selected: StringName = fighter.current_offer()[0]
	check(fighter.choose_improvement(selected, 0), "pending improvement selected before departure")
	var original: Dictionary = source.to_dict()
	var built: Dictionary = _build(source)
	check(source.to_dict() == original and not built.is_empty(), "started upgraded source is immutable")
	if built.is_empty() or built.bundle.is_empty(): return
	var run: HeroHubState = built.run
	var first: BattleCoreReactionsSession = built.bundle.session
	var actor: UnitState = first.board.get_unit_by_id(built.bundle.hero_units[fighter.id])
	var expected: StatsBag = HeroV09BattleSetup.stats_for(run.heroes[fighter.id])
	check(actor.stats.to_dict() == expected.to_dict() and actor.stats.get_base_value(StatTypes.StatType.HP_MAX) == float(run.heroes[fighter.id].combat_values().hp), "chosen level-two upgrade reaches live factory stats")
	var enemy_choices: Array[Dictionary] = _enemy_choices(first)
	var rng: Dictionary = first.context.get_rng().to_dict().duplicate(true)
	var snapshot := ItemSimulationSnapshot.capture(first.state, [])
	var snapshot_dict: Dictionary = snapshot.snapshot.to_dict() if snapshot.snapshot != null else {}
	var first_allocator: int = UnitId.get_counter()
	first.close()
	var second_bundle: Dictionary = HeroHubBattleFactory.create(run)
	check(not second_bundle.is_empty(), "same checkpoint rebuilds with later UnitIds")
	if second_bundle.is_empty(): return
	var second: BattleCoreReactionsSession = second_bundle.session
	check(_enemy_choices(second) == enemy_choices and second.context.get_rng().to_dict() == rng
		and UnitId.get_counter() > first_allocator, "enemy class choices use local seed independent of unit IDs and combat RNG")
	second.close()
	var restored: HeroHubState = HeroHubState.from_dict(run.to_dict())
	var same_id_bundle: Dictionary = HeroHubBattleFactory.create(restored)
	check(not same_id_bundle.is_empty(), "restored checkpoint reconstructs again")
	if same_id_bundle.is_empty(): return
	var third: BattleCoreReactionsSession = same_id_bundle.session
	check(_enemy_choices(third) == enemy_choices and third.context.get_rng().to_dict() == rng
		and ItemSimulationSnapshot.capture(third.state, []).code == ItemSnapshotResult.Code.OK,
		"restored checkpoint keeps enemy ability selections and full snapshot validity")
	third.close()
	check(not snapshot_dict.is_empty(), "first upgraded factory graph had valid full snapshot")


func run() -> void:
	_actual_factory_matrix()
	_upgrade_and_rebuild_stability()
	print("HERO HUB V09 BATTLE FACTORY RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
