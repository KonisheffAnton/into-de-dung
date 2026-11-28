extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")
func check(value: bool, label: String) -> void:
	if value: passed += 1
	else: failed += 1; printerr("FAIL V09 HERO MIGRATION: " + label)

func _legacy(class_id: StringName, xp: int) -> HeroProgression:
	var rng := RandomNumberGenerator.new(); rng.seed = 92
	var hero := HeroCatalog.make_hero(41, class_id, rng)
	hero.xp_tenths = xp
	if hero.level() > 1: hero.allocated = [1, 0, 0, 0, 0]
	hero.hp_current = hero.max_hp() - 1.0
	return hero

func _migrate_levels() -> void:
	for class_id: StringName in [&"warrior", &"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]:
		for level: int in [1, 2, 10, 11, 20, 100, 1000]:
			var old_start: int = 500 * level * (level - 1)
			var old_span: int = level * 1000
			var source := _legacy(class_id, old_start + old_span * 3 / 7)
			var before := source.to_dict()
			var result := HeroV09Migration.convert(before, 558)
			check(not result.is_empty(), "legacy conversion " + String(class_id) + " L" + str(level))
			if result.is_empty(): continue
			var hero: HeroProgression = result.hero
			var new_start := BalanceV09Rules.xp_total(level) * 10
			var new_span := BalanceV09Rules.xp_next(level) * 10
			var difference: int = (source.xp_tenths - old_start) * new_span - (hero.xp_tenths - new_start) * old_span
			check(hero.level() == level and difference >= 0 and difference < old_span, "level and fractional XP preserved to tenth rounded down")
			check(hero.id == source.id and hero.name == source.name and hero.class_id == (&"fighter" if class_id == &"warrior" else class_id), "identity and explicit legacy warrior mapping")
			check(hero.available_points() == level - 1 and hero.direct.choices.is_empty() and hero.current_offer().size() == (3 if level > 1 else 0), "all L-1 improvements await new offers")
			check(hero.combat_values() == BalanceV09Rules.class_base(hero.class_id) and hero.attributes().is_empty() and hero.perk == &"" and hero.hp_current == hero.max_hp(), "old attributes/perk inactive; new full baseline")
			check(result.legacy == before and source.to_dict() == before, "exact old record preserved without input mutation")
			var repeated := HeroV09Migration.convert(before, 558)
			check(repeated.hero.to_dict() == hero.to_dict(), "migration deterministic for retry")
			var restored := HeroProgression.from_dict(hero.to_dict())
			check(restored != null and restored.to_dict() == hero.to_dict(), "offer RNG and active choice survive codec")
	var maximum := _legacy(&"fighter", HeroProgression.MAX_XP_TENTHS)
	var extreme := HeroV09Migration.convert(maximum.to_dict(), 4)
	check(not extreme.is_empty() and extreme.hero.level() == maximum.level(), "maximum legal legacy XP converts without overflow")
	check(HeroV09Migration.convert({"id":41}, 1).is_empty(), "malformed legacy record rejected")

func _active_and_respec() -> void:
	for class_id: StringName in [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]:
		var hero := HeroProgression.create_direct(7, class_id, "Имя", 120)
		check(ClassV09Catalog.random_pool(class_id).has(hero.random_active), "active belongs to class")
		check(hero.direct.to_dict() == HeroDirectProgression.create(120).to_dict(), "active draw does not advance stat offer RNG")
		check(not hero.reset_direct_improvements(), "L1 cannot reset zero improvements")
		check(hero.award_experience_tenths(27000), "raise to level ten")
		var active := hero.random_active
		for index: int in range(9):
			check(hero.choose_improvement(hero.current_offer()[0], index), "choose one of saved offer")
		var prior_rng := hero.direct.rng_state
		var xp := hero.xp_tenths
		check(hero.reset_direct_improvements(), "full direct reset creates next offer")
		check(hero.level() == 10 and hero.xp_tenths == xp and hero.random_active == active and hero.available_points() == 9 and hero.direct.choices.is_empty(), "respec preserves identity XP active and all earned choices")
		check(hero.direct.rng_state != prior_rng and hero.current_offer().size() == 3 and hero.hp_current <= hero.max_hp(), "respec advances saved RNG and clips HP to new maximum")
		var restored := HeroProgression.from_dict(hero.to_dict())
		check(restored != null and restored.to_dict() == hero.to_dict(), "pending respec survives save/reload")
		var repeat := HeroV09Migration.convert(hero.to_dict(), 999)
		check(repeat.hero.to_dict() == hero.to_dict() and repeat.legacy.is_empty(), "already direct conversion does not reroll")
		var bad := hero.to_dict(); bad.random_active = "attack:foreign"
		check(HeroProgression.from_dict(bad) == null, "unknown active rejected")
		bad = hero.to_dict(); bad.random_active = 17
		check(HeroProgression.from_dict(bad) == null, "wrong active type rejected")
		bad = hero.to_dict(); bad.erase("random_active")
		check(HeroProgression.from_dict(bad) == null, "direct profile requires saved active")

func run() -> void:
	_migrate_levels()
	_active_and_respec()
	var legacy_profile := HeroHubState.create(57, 4)
	legacy_profile.enable_mage_deck()
	var hybrid := legacy_profile.to_dict(); hybrid.mage_deck = MageDeckProfile.initial(9)
	check(HeroHubState.from_dict(hybrid) == null, "profile7 cannot silently admit new deck mechanics")
	print("V09 HERO MIGRATION RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
