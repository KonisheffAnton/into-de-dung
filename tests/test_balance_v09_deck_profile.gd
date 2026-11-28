extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 DECK PROFILE: " + label)


func _versions() -> void:
	var old: Dictionary = MageDeckProfile.initial()
	var next: Dictionary = MageDeckProfile.initial(9)
	check(old.schema == 2 and old.catalog_id == MageCardCatalog.CATALOG_ID and old.catalog_version == 1 and MageDeckProfile.valid(old), "default remains exact V1 profile")
	check(next.schema == 3 and next.catalog_id == MageCardCatalog.CATALOG_V09_ID and next.catalog_version == 9 and MageDeckProfile.valid(next) and next.base_types == old.base_types, "V9 initial keeps ten base cards and host defaults")
	check(MageDeckProfile.initial(2).is_empty() and not MageDeckProfile.valid({}), "unknown version has no profile")
	var malformed: Dictionary = next.duplicate(true)
	malformed.schema = 2
	check(not MageDeckProfile.valid(malformed), "V9 catalog cannot wear V1 schema")
	malformed = old.duplicate(true); malformed.catalog_id = MageCardCatalog.CATALOG_V09_ID
	check(not MageDeckProfile.valid(malformed), "V1 schema cannot wear V9 catalog")
	malformed = next.duplicate(true); malformed.catalog_version = 9.0
	check(not MageDeckProfile.valid(malformed), "float version rejected")
	malformed = next.duplicate(true); malformed.extra = true
	check(not MageDeckProfile.valid(malformed), "unknown field rejected")
	malformed = next.duplicate(true); malformed.base_types[0] = "card.return_to_life"
	check(not MageDeckProfile.valid(malformed), "V9 base rejects removed card")
	malformed = next.duplicate(true); malformed.crafted_types = ["card.return_to_life"]
	check(not MageDeckProfile.valid(malformed), "V9 crafted list rejects removed card")
	malformed = next.duplicate(true); malformed.forge_discovered_types = ["card.return_to_life"]
	check(not MageDeckProfile.valid(malformed), "V9 discovered list rejects removed card")
	malformed = next.duplicate(true); malformed.host_glow.color = "green"
	check(not MageDeckProfile.valid(malformed), "existing glow validation is preserved")


func _migration_replacements() -> void:
	var one: Dictionary = MageDeckProfile.initial()
	one.base_types[0] = "card.return_to_life"
	one.base_types.sort()
	one.host_hero_id = 42
	one.host_glow = {"color":"blue","form":"glow","flicker":"still"}
	check(MageDeckProfile.valid(one), "one removed base card is valid legacy input")
	var original: Dictionary = one.duplicate(true)
	var migrated: Dictionary = MageDeckProfile.migrate_v09(one)
	var result: Dictionary = migrated.get("profile", {})
	check(MageDeckProfile.valid(result) and result.catalog_version == 9 and result.base_types == MageCardCatalog.default_base_types() and migrated.get("base_replacements") == ["card.fire"] and migrated.get("removed_types") == ["card.return_to_life"], "one removed copy deterministically restores first available default")
	check(result.host_hero_id == 42 and result.host_glow == original.host_glow and one == original, "migration preserves host fields and does not mutate input")

	var two: Dictionary = MageDeckProfile.initial()
	two.base_types[0] = "card.return_to_life"
	two.base_types[2] = "card.return_to_life"
	two.base_types.sort()
	check(MageDeckProfile.valid(two), "two removed base copies are valid legacy input")
	migrated = MageDeckProfile.migrate_v09(two)
	result = migrated.get("profile", {})
	check(MageDeckProfile.valid(result) and result.base_types == MageCardCatalog.default_base_types() and migrated.get("base_replacements") == ["card.fire", "card.heal"] and migrated.get("removed_types") == ["card.return_to_life"], "two copies each receive a recorded deterministic replacement")
	check(result.base_types.size() == 10 and result.base_types.count("card.fire") == 2 and result.base_types.count("card.heal") == 2, "replacement keeps exact size, sort and maximum two")

	var only_lists: Dictionary = MageDeckProfile.initial()
	only_lists.crafted_types = ["card.fire", "card.return_to_life", "card.wet"]
	only_lists.forge_discovered_types = ["card.return_to_life"]
	check(MageDeckProfile.valid(only_lists), "Return to Life can exist only in legacy crafted and discovered lists")
	migrated = MageDeckProfile.migrate_v09(only_lists)
	result = migrated.get("profile", {})
	check(MageDeckProfile.valid(result) and result.base_types == only_lists.base_types and result.crafted_types == ["card.fire", "card.wet"] and result.forge_discovered_types.is_empty(), "list-only removal retains all other stable IDs")
	check(migrated.get("removed_types") == ["card.return_to_life"] and migrated.get("base_replacements") == [], "unique removal record has no unused base replacement")


func _complete_catalog_and_copy() -> void:
	var old: Dictionary = MageDeckProfile.initial()
	old.crafted_types = MageCardCatalog.ids_for_version(1)
	old.forge_discovered_types = MageCardCatalog.ids_for_version(1)
	check(MageDeckProfile.valid(old), "V1 accepts all sixteen stable catalog IDs")
	var migrated: Dictionary = MageDeckProfile.migrate_v09(old)
	var next: Dictionary = migrated.get("profile", {})
	check(MageDeckProfile.valid(next) and next.crafted_types == MageCardCatalog.ids_for_version(9) and next.forge_discovered_types == MageCardCatalog.ids_for_version(9), "migration preserves every remaining V9 catalog ID")
	check(migrated.get("removed_types") == ["card.return_to_life"] and migrated.get("base_replacements") == [], "full lists remove Return to Life once and leave base unchanged")
	var again: Dictionary = MageDeckProfile.migrate_v09(next)
	check(again.get("profile") == next and again.get("removed_types") == [] and again.get("base_replacements") == [], "V9 migration is idempotent")
	var copied: Dictionary = again.get("profile", {})
	copied.host_glow.color = "violet"
	copied.base_types[0] = "card.stun"
	copied.crafted_types.clear()
	check(next.host_glow.color == "amber" and next.base_types == MageCardCatalog.default_base_types() and next.crafted_types == MageCardCatalog.ids_for_version(9), "idempotent result has independent nested values")
	var bad: Dictionary = old.duplicate(true)
	bad.catalog_version = 9
	check(MageDeckProfile.migrate_v09(bad).is_empty(), "invalid hybrid has no migration result")
	check(MageDeckProfile.migrate_v09(null).is_empty(), "non-profile input has no migration result")


func run() -> void:
	_versions()
	_migration_replacements()
	_complete_catalog_and_copy()
	print("BALANCE V09 DECK PROFILE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
