extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL HERO HUB V09 PROFILE: " + label)


func _fresh_and_roundtrip() -> void:
	var first := HeroHubState.create_v09(77231)
	var second := HeroHubState.create_v09(77231)
	check(first != null and second != null, "fresh V9 profile created")
	if first == null or second == null: return
	var dto: Dictionary = first.to_dict()
	check(dto.schema == 9 and first.rules_version == 9 and first.hero_catalog_version == 4 and first.heroes.size() == 5 and first.party.size() == 3 and first.candidates.size() == 5, "fresh profile has five classes, three selected heroes and complete candidate rack")
	check(first.items.size() == 21 and first.next_item_id == 22 and HeroV09Gear.valid_rows(dto.items, first.heroes, first.next_item_id), "fresh permanent gear contains all twenty-one canonical slots")
	check(MageDeckProfile.valid(first.mage_deck) and first.mage_deck.catalog_version == 9 and first.mage_deck.base_types.size() == 10 and first.migration_v09.is_empty(), "fresh profile starts with explicit V9 ten-card deck")
	check(first.to_dict() == second.to_dict(), "same seed creates deterministic heroes, gear, deck and retry RNG")
	var classes: Dictionary = {}
	for hero: HeroProgression in first.heroes.values():
		classes[hero.class_id] = true
		check(hero.direct != null and HeroProgression.from_dict(hero.to_dict()) != null and hero.hp_current == hero.max_hp(), "fresh hero has valid direct progression and full HP")
	check(classes.size() == 5 and classes.keys().has(&"shieldbearer") and classes.keys().has(&"fighter"), "fresh roster contains both distinct melee classes")
	var restored := HeroHubState.from_dict(dto)
	check(restored != null and restored.to_dict() == dto, "strict schema nine DTO roundtrip")
	var saved: Variant = bytes_to_var(var_to_bytes(dto))
	check(HeroHubState.from_dict(saved) != null and HeroHubState.from_dict(saved).to_dict() == dto, "Store value codec keeps strict integer profile fields")
	if restored != null:
		restored.mage_deck.host_glow.color = "violet"
		restored.items[2].remaining = 0
		check(first.mage_deck.host_glow.color == "amber" and first.items[2].remaining == dto.items[1].remaining and first.items[2].remaining > 0, "restored profile owns independent nested deck and gear")


func _migration_catalogs() -> void:
	for catalog_version: int in [1, 2, 3, 4]:
		var source := HeroHubState.create(9000 + catalog_version, catalog_version)
		check(source != null and HeroHubState.from_dict(source.to_dict()) != null, "legacy source roundtrip before conversion: catalog %d" % catalog_version)
		if source == null: continue
		source.gold = 321 + catalog_version
		source.essence = 17 + catalog_version
		source.run_serial = 3
		source.achievements.record(true, true, false)
		var original: Dictionary = source.to_dict()
		var migrated := HeroHubV09Profile.migrate(source)
		var repeated := HeroHubV09Profile.migrate(source)
		check(migrated != null and repeated != null, "eligible legacy hub converts twice: catalog %d" % catalog_version)
		if migrated == null or repeated == null: continue
		var dto: Dictionary = migrated.to_dict()
		check(source.to_dict() == original and HeroHubState.from_dict(original) != null, "conversion keeps source graph and old codec intact: catalog %d" % catalog_version)
		check(dto == repeated.to_dict() and HeroHubState.from_dict(dto) != null, "conversion retries deterministically and schema nine restores: catalog %d" % catalog_version)
		check(migrated.rules_version == 9 and migrated.party == source.party and migrated.heroes.keys() == source.heroes.keys() and migrated.gold == source.gold and migrated.essence == source.essence and migrated.run_serial == source.run_serial, "hero IDs, party and currency survive conversion: catalog %d" % catalog_version)
		check(migrated.achievements.to_dict() == source.achievements.to_dict() and migrated.expedition_rng_state == source.expedition_rng_state and migrated.rng_state == repeated.rng_state, "achievements and expedition RNG retained; retry stream deterministic: catalog %d" % catalog_version)
		check(migrated.migration_v09.source_profile == original and migrated.mage_deck.catalog_version == 9 and HeroV09Gear.valid_rows(dto.items, migrated.heroes, migrated.next_item_id), "complete legacy archive, V9 deck and canonical replacement gear: catalog %d" % catalog_version)
		var candidate_classes: Dictionary = {}
		for candidate: HeroProgression in migrated.candidates: candidate_classes[candidate.class_id] = true
		check(candidate_classes.size() == 5 and candidate_classes.has(&"fighter") and candidate_classes.has(&"shieldbearer"), "missing candidate classes completed without changing existing hero IDs: catalog %d" % catalog_version)
		for hero_id: int in source.heroes:
			var old_hero: HeroProgression = source.heroes[hero_id]
			var new_hero: HeroProgression = migrated.heroes[hero_id]
			check(new_hero.name == old_hero.name and new_hero.class_id == (&"fighter" if old_hero.class_id == &"warrior" else old_hero.class_id) and new_hero.direct != null, "identity and class conversion: hero %d/catalog %d" % [hero_id, catalog_version])


func _level_fraction_and_deck_archive() -> void:
	var source := HeroHubState.create(71337, 4)
	source.enable_mage_deck()
	source.mage_deck.base_types[0] = "card.return_to_life"
	source.mage_deck.base_types.sort()
	source.mage_deck.crafted_types = ["card.return_to_life"]
	source.mage_deck.forge_discovered_types = ["card.return_to_life"]
	source.mage_deck.host_hero_id = source.party[0]
	source.mage_deck.host_glow = {"color":"blue","form":"glow","flicker":"still"}
	var ids: Array = source.heroes.keys(); ids.sort()
	var level_two: HeroProgression = source.heroes[ids[0]]
	var level_three: HeroProgression = source.heroes[ids[1]]
	level_two.xp_tenths = 1250
	level_three.xp_tenths = 3750
	level_two.hp_current = maxf(1.0, level_two.max_hp() - 1.0)
	var original: Dictionary = source.to_dict()
	check(HeroHubState.from_dict(original) != null and level_two.level() == 2 and level_three.level() == 3, "leveled legacy deck profile is a valid conversion source")
	var migrated := HeroHubV09Profile.migrate(source)
	check(migrated != null, "leveled heroes and Return to Life migrate together")
	if migrated == null: return
	var changed: Dictionary = migrated.to_dict()
	check(migrated.mage_deck.base_types == MageCardCatalog.default_base_types() and migrated.mage_deck.host_hero_id == source.mage_deck.host_hero_id and migrated.mage_deck.host_glow == source.mage_deck.host_glow, "deck base replacement preserves host and glow")
	check(migrated.mage_deck.crafted_types.is_empty() and migrated.mage_deck.forge_discovered_types.is_empty() and migrated.migration_v09.removed_types == ["card.return_to_life"] and migrated.migration_v09.base_replacements == ["card.fire"], "archived migration records removed card and one deterministic replacement")
	check(migrated.migration_v09.source_profile == original and source.to_dict() == original and HeroHubState.from_dict(changed) != null, "source profile is exact inactive archive and active schema nine stays valid")
	for row: Array in [[ids[0], 2, 8], [ids[1], 3, 4]]:
		var converted: HeroProgression = migrated.heroes[row[0]]
		var level: int = row[1]
		var denominator: int = row[2]
		var lower: int = BalanceV09Rules.xp_total(level) * 10
		var span: int = BalanceV09Rules.xp_next(level) * 10
		check(converted.level() == level and converted.available_points() == level - 1 and converted.current_offer().size() == 3 and converted.hp_current == converted.max_hp(), "level, L-1 choices and pending offer preserved: level %d" % level)
		check(absi((converted.xp_tenths - lower) * denominator - span) <= denominator, "within-level XP fraction retained to one tenth: level %d" % level)


func _invalid_admission_and_dto() -> void:
	var legacy := HeroHubState.create(78231, 4)
	check(HeroHubV09Profile.eligible(legacy), "inactive valid legacy hub eligible")
	var battle := HeroHubState.from_dict(legacy.to_dict())
	check(battle.start_battle() and not HeroHubV09Profile.eligible(battle) and HeroHubV09Profile.migrate(battle) == null, "active old battle refuses migration")
	var reported := HeroHubState.from_dict(legacy.to_dict())
	reported.battle_report = {"open":true}
	check(not HeroHubV09Profile.eligible(reported) and HeroHubV09Profile.migrate(reported) == null, "open report refuses migration")
	var expedition := HeroHubState.from_dict(legacy.to_dict())
	expedition.expedition = ExpeditionRunState.new()
	check(not HeroHubV09Profile.eligible(expedition) and HeroHubV09Profile.migrate(expedition) == null, "active expedition refuses migration")
	var fresh := HeroHubState.create_v09(21317)
	check(fresh != null and not HeroHubV09Profile.eligible(fresh), "new profile is not a legacy migration source")
	if fresh == null: return
	var dto: Dictionary = fresh.to_dict()
	var bad: Dictionary = dto.duplicate(true)
	bad.schema = 7
	check(HeroHubState.from_dict(bad) == null, "hybrid schema seven plus V9 fields rejected")
	bad = dto.duplicate(true); bad.schema = 9.0
	check(HeroHubState.from_dict(bad) == null, "float schema rejected")
	bad = dto.duplicate(true); bad.erase("reserve_capacity")
	check(HeroHubState.from_dict(bad) == null, "missing V9 field rejected")
	bad = dto.duplicate(true); bad.unknown = 1
	check(HeroHubState.from_dict(bad) == null, "unknown V9 field rejected")
	bad = dto.duplicate(true); bad.mage_deck = MageDeckProfile.initial()
	check(HeroHubState.from_dict(bad) == null, "legacy mage deck cannot masquerade as schema nine")
	bad = dto.duplicate(true); bad.heroes.append(bad.heroes[0].duplicate(true))
	check(HeroHubState.from_dict(bad) == null, "duplicate hero row rejected")
	bad = dto.duplicate(true); bad.items.pop_back()
	check(HeroHubState.from_dict(bad) == null, "missing intrinsic item rejected")
	bad = dto.duplicate(true); bad.items[1].definition = "intrinsic_v09:fighter:armor"
	check(HeroHubState.from_dict(bad) == null, "foreign intrinsic item rejected")
	bad = dto.duplicate(true); bad.items[0].remaining = 0.5
	check(HeroHubState.from_dict(bad) == null, "fractional permanent armor rejected")
	bad = dto.duplicate(true); bad.items.append(bad.items[0].duplicate(true))
	check(HeroHubState.from_dict(bad) == null, "duplicate item row rejected")
	bad = dto.duplicate(true); bad.party.append(bad.party[0])
	check(HeroHubState.from_dict(bad) == null, "duplicate party member rejected")
	bad = dto.duplicate(true); bad.candidates.pop_back()
	check(HeroHubState.from_dict(bad) == null, "missing class candidate rejected")
	bad = dto.duplicate(true); bad.phase = "battle"
	check(HeroHubState.from_dict(bad) == null, "schema nine remains hub-only")
	bad = dto.duplicate(true); bad.battle_report = {"open":false}
	check(HeroHubState.from_dict(bad) == null, "schema nine rejects any battle report")
	bad = dto.duplicate(true); bad.expedition = {"unexpected":true}
	check(HeroHubState.from_dict(bad) == null, "schema nine rejects expedition data")


func run() -> void:
	_fresh_and_roundtrip()
	_migration_catalogs()
	_level_fraction_and_deck_archive()
	_invalid_admission_and_dto()
	print("HERO HUB V09 PROFILE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
