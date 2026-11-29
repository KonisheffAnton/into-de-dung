extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL HERO V09 BATTLE SETUP: " + label)


func _expected(stats: StatsBag, values: Dictionary) -> bool:
	var fields: Dictionary = {
		StatTypes.StatType.HP_MAX: "hp", StatTypes.StatType.STRENGTH: "attack",
		StatTypes.StatType.IMPACT_POWER: "impact", StatTypes.StatType.BALANCE_MAX: "balance",
		StatTypes.StatType.MOVE_RANGE: "movement", StatTypes.StatType.RECOVERY: "recovery",
		StatTypes.StatType.ATTACK_RANGE: "attack_range",
	}
	for type: int in fields:
		if stats.get_base_value(type as StatTypes.StatType) != float(values[fields[type]]): return false
	for type: int in [StatTypes.StatType.ARMOR, StatTypes.StatType.WEAPON_DAMAGE,
		StatTypes.StatType.BONUS_ACTIONS_MAX, StatTypes.StatType.PHYSICAL_PIERCING_PERCENT]:
		if stats.get_base_value(type as StatTypes.StatType) != 0.0: return false
	return stats.get_base_value(StatTypes.StatType.MAIN_ACTIONS_MAX) == 1.0


func _class_bases() -> void:
	var classes: Array[StringName] = [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]
	for class_id: StringName in classes:
		var values: Dictionary = BalanceV09Rules.class_base(class_id)
		var stats: StatsBag = HeroV09BattleSetup.stats_for_class(class_id)
		check(stats != null and _expected(stats, values) and stats.get_declared_types().size() == 12, "canonical V9 base stats for " + String(class_id))
		if stats == null: continue
		check(not stats.has_stat(StatTypes.StatType.POWER) and not stats.has_stat(StatTypes.StatType.DEXTERITY)
			and not stats.has_stat(StatTypes.StatType.ENDURANCE) and not stats.has_stat(StatTypes.StatType.INTELLECT)
			and not stats.has_stat(StatTypes.StatType.MASTERY), "legacy attributes do not add hidden V9 stats for " + String(class_id))
		var second: StatsBag = HeroV09BattleSetup.stats_for_class(class_id)
		stats.set_base_value(StatTypes.StatType.STRENGTH, 999.0)
		check(second != stats and second.get_base_value(StatTypes.StatType.STRENGTH) == float(values.attack), "class stat bags own independent base values for " + String(class_id))
	check(HeroV09BattleSetup.stats_for_class(&"warrior") == null and HeroV09BattleSetup.stats_for_class(&"unknown") == null, "legacy or unknown class has no V9 setup")


func _direct_hero_upgrade() -> void:
	var hero := HeroProgression.create_direct(31, &"fighter", "Ученик", 98712)
	var amount: int = BalanceV09Rules.xp_total(2) * 10
	check(hero != null and hero.award_experience_tenths(amount) and hero.current_offer().size() == 3, "valid level-two direct hero has improvement offer")
	if hero == null or hero.current_offer().is_empty(): return
	var selected: StringName = hero.current_offer()[0]
	check(hero.choose_improvement(selected, 0) and hero.available_points() == 0, "offered direct improvement selected")
	var before: Dictionary = hero.to_dict()
	var values: Dictionary = hero.combat_values()
	var rng := RandomNumberGenerator.new(); rng.seed = 19023
	var rng_before: int = rng.state
	var stats: StatsBag = HeroV09BattleSetup.stats_for(hero)
	var selected_stat: Dictionary = {&"hp": StatTypes.StatType.HP_MAX, &"attack": StatTypes.StatType.STRENGTH,
		&"movement": StatTypes.StatType.MOVE_RANGE, &"impact": StatTypes.StatType.IMPACT_POWER,
		&"balance": StatTypes.StatType.BALANCE_MAX, &"recovery": StatTypes.StatType.RECOVERY}
	var stat_type: StatTypes.StatType = selected_stat[selected]
	check(stats != null and _expected(stats, values) and values[selected] == int(BalanceV09Rules.class_base(hero.class_id)[selected]) + BalanceV09Rules.improvement(hero.class_id, selected), "selected direct improvement appears in matching combat stat")
	if stats == null: return
	check(stats.get_base_value(stat_type) == float(values[selected]) and hero.to_dict() == before and rng.state == rng_before, "stats_for reads without changing saved hero or RNG")
	var copied: StatsBag = HeroV09BattleSetup.stats_for(hero)
	stats.set_base_value(stat_type, 777.0)
	check(copied != stats and copied.get_base_value(stat_type) == float(values[selected]) and hero.to_dict() == before, "separate calls return independent stats without mutating progression")
	var legacy := HeroHubState.create(91).heroes.values()[0] as HeroProgression
	check(HeroV09BattleSetup.stats_for(legacy) == null and HeroV09BattleSetup.stats_for(null) == null, "legacy or absent hero cannot enter V9 stat setup")
	var invalid: HeroProgression = HeroProgression.from_dict(before)
	invalid.hp_current = -1.0
	check(HeroV09BattleSetup.stats_for(invalid) == null, "malformed direct hero cannot enter stat setup")


func _class_capabilities() -> void:
	var classes: Array[StringName] = [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]
	var count: int = 0
	for class_id: StringName in classes:
		for selected: StringName in ClassV09Catalog.random_pool(class_id):
			count += 1
			var perks: CombatPerksState = HeroV09BattleSetup.perks_for(class_id, selected)
			var dto: Dictionary = perks.to_dict() if perks != null else {}
			check(perks != null and CombatPerksState.valid(dto) and ClassV09Kit.perks_valid(class_id, dto)
				and perks.uses_bonus_actions and ClassV09State.valid_for(class_id, perks.class_v09)
				and perks.class_v09.random_active == String(selected), "one valid chosen capability for %s/%s" % [class_id, selected])
			if perks == null: continue
			check((not perks.warrior.is_empty()) == (class_id == &"fighter")
				and (not perks.kick_v09.is_empty()) == (selected == &"attack:warrior_kick")
				and (not perks.cover_v09.is_empty()) == (selected == &"unit.cover")
				and perks.definition.passive_opportunist == (class_id == &"shieldbearer"),
				"only selected Kick/Cover and fixed Fighter/Shieldbearer capabilities are present")
			check(not perks.definition.sneak_attack and not perks.definition.tank_reactions
				and not perks.definition.stunning_strike and not perks.definition.stun_immune
				and not perks.definition.entangle_immune and not perks.definition.counterattack
				and not perks.definition.burning_bypass_hp_gate and perks.mode == CombatPerksState.Mode.NONE
				and perks.reaction_left == 0, "legacy reaction and perk flags stay disabled")
			if selected == &"attack:warrior_kick": check(perks.kick_v09 == {"used_serial":0} and perks.warrior == WarriorKit.make(), "Fighter Kick and Cleave counters remain separate")
			if selected == &"unit.cover": check(perks.cover_v09 == BalanceV09Cover.make(), "selected Cover owns fresh canonical state")
			var copied: CombatPerksState = HeroV09BattleSetup.perks_for(class_id, selected)
			perks.class_v09.ready_turns.clear()
			check(copied != perks and ClassV09State.valid_for(class_id, copied.class_v09), "capability dictionaries are independent across builds")
	check(count == 15, "all five classes each admit exactly three random abilities")
	check(HeroV09BattleSetup.perks_for(&"mage", &"unit.cover") == null and HeroV09BattleSetup.perks_for(&"fighter", &"unit.wet") == null
		and HeroV09BattleSetup.perks_for(&"unknown", &"unit.wet") == null and HeroV09BattleSetup.perks_for(&"warrior", &"attack:warrior_kick") == null,
		"wrong class, unknown class and legacy class cannot borrow random ability")


func run() -> void:
	_class_bases()
	_direct_hero_upgrade()
	_class_capabilities()
	print("HERO V09 BATTLE SETUP RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
