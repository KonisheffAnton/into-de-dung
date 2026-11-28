extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		printerr("FAIL HERO DIRECT PROGRESSION: " + label)

func _run() -> void:
	_test_offer_persistence_and_rng()
	_test_choices_and_values()
	_test_codec_validation()
	_test_hero_integration()
	print("HERO DIRECT PROGRESSION RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _test_offer_persistence_and_rng() -> void:
	var first := HeroDirectProgression.create(891)
	var second := HeroDirectProgression.create(891)
	_check(first.to_dict() == second.to_dict(), "same seed creates same persisted state")
	_check(first.ensure_offer(2), "one level-up creates an offer")
	var saved: Dictionary = first.to_dict()
	var restored := HeroDirectProgression.from_dict(saved, &"fighter", 2)
	_check(restored != null and restored.to_dict() == saved, "pending offer survives roundtrip")
	var before_rng: int = restored.rng_state
	_check(restored.ensure_offer(2) and restored.rng_state == before_rng, "existing offer does not consume rng")
	_check(first.pending_offer == restored.pending_offer, "same seed produces identical offer")

func _test_choices_and_values() -> void:
	var progression := HeroDirectProgression.create(502)
	_check(progression.ensure_offer(4), "level four offer can be created")
	for expected_choice_count: int in 3:
		var chosen: StringName = progression.pending_offer[0]
		var amount: int = progression.choose(&"fighter", chosen, 4)
		_check(amount == BalanceV09Rules.improvement(&"fighter", chosen), "valid choice returns class improvement")
		_check(progression.choices.size() == expected_choice_count + 1, "multiple granted levels add one choice each")
		if expected_choice_count < 2:
			_check(progression.ensure_offer(4), "next outstanding choice receives offer")
	_check(progression.pending_offer.is_empty() and progression.valid_for(&"fighter", 4), "level budget is fully allocated")
	var attack_progression := HeroDirectProgression.create(77)
	attack_progression.choices = [&"attack"]
	var fighter_values: Dictionary = attack_progression.values(&"fighter")
	var rogue_values: Dictionary = attack_progression.values(&"rogue")
	_check(fighter_values["attack"] == 8 and rogue_values["attack"] == 6, "fighter attack increment is class specific")
	attack_progression.choices = [&"hp"]
	_check(attack_progression.values(&"fighter")["hp"] == 18 and attack_progression.values(&"rogue")["hp"] == 13, "class hp increment is class specific")
	var independent: Dictionary = attack_progression.values(&"fighter")
	independent["hp"] = -10
	_check(attack_progression.values(&"fighter")["hp"] == 18, "derived values return a fresh dictionary")

func _test_codec_validation() -> void:
	var source := HeroDirectProgression.create(201)
	source.ensure_offer(2)
	var data: Dictionary = source.to_dict()
	_check(HeroDirectProgression.from_dict(data, &"fighter", 2) != null, "valid direct progression decodes")
	var changed: HeroDirectProgression = HeroDirectProgression.from_dict(data, &"fighter", 2)
	var before: Dictionary = changed.to_dict()
	_check(changed.choose(&"fighter", &"not_a_choice", 2) == 0 and changed.to_dict() == before, "replayed choice leaves record unchanged")
	_check(changed.choose(&"warrior", changed.pending_offer[0], 2) == 0 and changed.to_dict() == before, "unknown class leaves record unchanged")
	var bad: Dictionary = data.duplicate(true)
	bad["schema_version"] = 10
	_check(HeroDirectProgression.from_dict(bad, &"fighter", 2) == null, "future schema rejected")
	bad = data.duplicate(true)
	bad["rng_state"] = 1.5
	_check(HeroDirectProgression.from_dict(bad, &"fighter", 2) == null, "float rng state rejected")
	bad = data.duplicate(true)
	bad["pending_offer"] = [String(data["pending_offer"][0]), String(data["pending_offer"][0]), String(data["pending_offer"][2])]
	_check(HeroDirectProgression.from_dict(bad, &"fighter", 2) == null, "duplicate offer parameter rejected")
	bad = data.duplicate(true)
	bad["choices"] = ["hp", "attack"]
	_check(HeroDirectProgression.from_dict(bad, &"fighter", 2) == null, "choice count above level rejected")
	bad = data.duplicate(true)
	bad["extra"] = true
	_check(HeroDirectProgression.from_dict(bad, &"fighter", 2) == null, "unknown key rejected")
	var twin_a := HeroDirectProgression.create(124)
	var twin_b := HeroDirectProgression.create(124)
	for _iteration: int in 5:
		twin_a.ensure_offer(6)
		twin_b.ensure_offer(6)
		_check(twin_a.pending_offer == twin_b.pending_offer and twin_a.rng_state == twin_b.rng_state, "same seed preserves the same offer sequence")
		var selected: StringName = twin_a.pending_offer[0]
		twin_a.choose(&"fighter", selected, 6)
		twin_b.choose(&"fighter", selected, 6)

func _test_hero_integration() -> void:
	var hero := HeroProgression.create_direct(41, &"fighter", "Воин", 552)
	_check(hero != null and hero.level() == 1 and hero.max_hp() == 15.0, "new hero uses direct class baseline")
	_check(hero.award_experience_tenths(2500) and hero.level() == 3 and hero.available_points() == 2, "XP grants exactly two pending improvements")
	var saved := hero.to_dict()
	var loaded := HeroProgression.from_dict(saved)
	_check(loaded != null and loaded.to_dict() == saved and loaded.current_offer() == hero.current_offer(), "hero reload retains exact offer and RNG")
	if loaded == null: return
	loaded.hp_current = 5.0
	loaded.direct.pending_offer = [&"hp", &"attack", &"recovery"]
	_check(loaded.choose_improvement(&"hp", 0) and loaded.max_hp() == 18.0 and loaded.hp_current == 8.0, "fighter HP growth adds exactly three without healing bonus")
	var before := loaded.to_dict()
	_check(not loaded.choose_improvement(loaded.current_offer()[0], 0) and loaded.to_dict() == before, "stale choice token cannot spend the next level")
	_check(not loaded.apply_allocation([1, 0, 0, 0, 0]) and not loaded.reset_allocations(), "old attributes and gold respec cannot mutate direct progression")
	loaded.base_attributes = [38, 3, 3, 3, 3]
	loaded.allocated = [10, 10, 10, 10, 10]
	loaded.perk = &"hardy"
	_check(loaded.max_hp() == 18.0 and loaded.physical_resistance() == 0.0 and loaded.attributes().is_empty(), "legacy fields cannot add a second set of bonuses")
	_check(not loaded.to_dict().has("allocated"), "new save does not publish old bonus fields")
	loaded.hp_current = 0.0
	before = loaded.to_dict()
	_check(not loaded.choose_improvement(loaded.current_offer()[0], 1) and loaded.to_dict() == before, "level choice cannot resurrect a dead hero")
	_check(HeroProgression.from_dict(loaded.to_dict()) == null, "persistent roster rejects dead hero")
	var malformed := saved.duplicate(true)
	malformed["allocated"] = [0, 0, 0, 0, 0]
	_check(HeroProgression.from_dict(malformed) == null, "mixed old and new bonus codec rejected")
	var high := HeroProgression.create_direct(42, &"mage", "Маг", 55)
	_check(high.award_experience_tenths(9223372036854775807), "direct XP accepts representable growth beyond old technical cap")
	before = high.to_dict()
	_check(not high.award_experience_tenths(1) and high.to_dict() == before, "XP overflow rejected without rerolling offers")
	_check(HeroProgression.from_dict(before) != null, "high-level outstanding choice survives strict codec")
	var legacy_hub := HeroHubState.create(51, 4)
	var mixed := legacy_hub.to_dict()
	var legacy_row: Dictionary = mixed.heroes[0]
	mixed.heroes[0] = HeroProgression.create_direct(legacy_row.id, StringName(legacy_row.class_id), legacy_row.name, 5).to_dict()
	_check(HeroHubState.from_dict(mixed) == null, "old profile cannot admit a direct hero into the old battle factory")
	mixed = legacy_hub.to_dict()
	legacy_row = mixed.candidates[0]
	mixed.candidates[0] = HeroProgression.create_direct(legacy_row.id, StringName(legacy_row.class_id), legacy_row.name, 5).to_dict()
	_check(HeroHubState.from_dict(mixed) == null, "old profile cannot admit a direct candidate before migration")
