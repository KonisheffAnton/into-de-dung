extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 CARD CATALOG: " + label)


func _versioned_catalog() -> void:
	var old_ids := MageCardCatalog.ids_for_version(1)
	var new_ids := MageCardCatalog.ids_for_version(9)
	check(MageCardCatalog.CATALOG_ID == "mage-neutral-v1" and MageCardCatalog.VERSION == 1 and MageCardCatalog.CATALOG_V09_ID == "mage-neutral-v09" and MageCardCatalog.VERSION_V09 == 9, "version and catalog identities remain explicit")
	check(old_ids == MageCardCatalog.IDS and old_ids.size() == 16 and new_ids.size() == 15 and not new_ids.has("card.return_to_life"), "v9 removes only Return to Life from canonical sixteen")
	var expected := old_ids.duplicate()
	expected.erase("card.return_to_life")
	check(new_ids == expected and MageCardCatalog.all().size() == 16 and MageCardCatalog.all(9).size() == 15, "v9 preserves stable order and all other card IDs")
	old_ids.clear(); new_ids.clear()
	check(MageCardCatalog.ids_for_version(1).size() == 16 and MageCardCatalog.ids_for_version(9).size() == 15, "versioned ID arrays are independent copies")
	check(MageCardCatalog.catalog_id_for_version(1) == MageCardCatalog.CATALOG_ID and MageCardCatalog.catalog_id_for_version(9) == MageCardCatalog.CATALOG_V09_ID and MageCardCatalog.catalog_id_for_version(2) == "", "catalog lookup is version specific")
	check(MageCardCatalog.valid_catalog("mage-neutral-v1", 1) and MageCardCatalog.valid_catalog("mage-neutral-v09", 9) and not MageCardCatalog.valid_catalog("mage-neutral-v1", 9) and not MageCardCatalog.valid_catalog("mage-neutral-v09", 1) and not MageCardCatalog.valid_catalog("", 2), "catalog ID/version pair must match exactly")
	check(MageCardCatalog.ids_for_version(2).is_empty() and MageCardCatalog.all(2).is_empty() and MageCardCatalog.get_card("card.fire", 2) == null, "unknown version has no catalogue fallback")


func _mechanics_and_codec() -> void:
	var expected: Dictionary = {
		"card.fire": ["mage.fire", {"damage": 4}, "enemy_unit", 2],
		"card.heal": ["mage.test_heal", {"amount": 5}, "wounded_ally", 2],
		"card.shield": ["mage.shield", {"amount": 5, "hits": 0}, "ally_unit", 2],
		"card.summon": ["mage.test_summon", {}, "valid_cell", 4],
		"card.raise": ["mage.test_raise", {}, "corpse_cell", 3],
		"card.burning": ["burning", {}, "living_unit", 1],
		"card.wet": ["wet", {}, "living_unit", 1],
		"card.freeze": ["freeze", {}, "living_unit", 3],
		"card.stun": ["stun", {}, "living_unit", 5],
		"card.roots": ["entangle", {}, "living_unit", 4],
		"card.bleeding": ["bleeding", {}, "living_unit", 3],
		"card.fire_imbue": ["fire_imbue", {"bonus": 2, "duration": 2}, "ally_unit", 3],
		"card.poison": ["poison", {"damage": 3}, "enemy_unit", 2],
		"card.light_step": ["light_step", {"movement": 2}, "ally_unit", 1],
		"card.binding_thread": ["binding_thread", {"damage": 3}, "host_link_ally", 2],
	}
	var cards := MageCardCatalog.all(9)
	for card: MageCardDefinition in cards:
		var mechanics: Array = expected[card.id]
		var legacy := MageCardCatalog.get_card(card.id)
		var copied := card.copy()
		var decoded := MageCardDefinition.from_dict(card.to_dict())
		check(card.version == 9 and card.validate() == &"" and card.effect == mechanics[0] and card.parameters == mechanics[1] and card.target_policy == mechanics[2] and card.mana_cost == mechanics[3], "exact v9 mechanic, target and price: " + card.id)
		check(card.source_id() == legacy.source_id() and card.source_id() > 0 and not card.name.is_empty() and not card.description.is_empty() and card.image_key == card.id, "stable source and complete presentation: " + card.id)
		check(copied != card and copied.to_dict() == card.to_dict() and decoded != null and decoded.to_dict() == card.to_dict(), "copy and DTO preserve v9 definition: " + card.id)
		if card.parameters.size() > 0:
			var key: String = card.parameters.keys()[0]
			copied.parameters[key] = -999
			check(card.parameters[key] == mechanics[1][key], "copy has independent nested parameters: " + card.id)
	var fire := MageCardCatalog.get_card("card.fire", 9)
	fire.mana_cost = 99
	check(MageCardCatalog.get_card("card.fire", 9).mana_cost == 2, "catalog returns independent definition resources")
	check(MageCardCatalog.PRESENTATION_V09["card.shield"][1].contains("5") and MageCardCatalog.PRESENTATION_V09["card.shield"][1].contains("второго") and MageCardCatalog.PRESENTATION_V09["card.bleeding"][1].contains("3 тика") and MageCardCatalog.PRESENTATION_V09["card.poison"][1].contains("2 стака"), "visible v9 text states shield duration, bleed and poison mechanics")
	check(MageCardCatalog.PRESENTATION_V09["card.summon"][1].contains("6 HP") and MageCardCatalog.PRESENTATION_V09["card.raise"][1].contains("5 HP") and MageCardCatalog.PRESENTATION_V09["card.fire_imbue"][1].contains("два следующих"), "visible v9 text distinguishes helper stats and imbue duration")


func _migration_boundaries() -> void:
	var legacy_heal := MageCardCatalog.get_card("card.heal")
	var legacy_return := MageCardCatalog.get_card("card.return_to_life")
	check(legacy_heal.version == 1 and legacy_heal.parameters == {"amount": 4} and legacy_heal.mana_cost == 1 and legacy_return != null and legacy_return.version == 1 and legacy_return.source_id() == 29 and legacy_return.validate() == &"", "default v1 catalog preserves old heal and Return to Life")
	check(MageCardCatalog.get_card("card.return_to_life", 9) == null and not MageCardCatalog.ids_for_version(9).has("card.return_to_life"), "Return to Life cannot be selected in v9")
	var v9_return := legacy_return.to_dict()
	v9_return["version"] = 9
	check(MageCardDefinition.from_dict(v9_return) == null, "v1 Return to Life DTO cannot be relabeled as v9")
	var v9_fire := MageCardCatalog.get_card("card.fire", 9).to_dict()
	for invalid_version: Variant in [0, 2, 10, 9.0]:
		var malformed := v9_fire.duplicate(true)
		malformed["version"] = invalid_version
		check(MageCardDefinition.from_dict(malformed) == null, "malformed or future version rejects: " + str(invalid_version))
	var bad_price := MageCardCatalog.get_card("card.heal", 9).to_dict()
	bad_price["mana_cost"] = 1
	check(MageCardDefinition.from_dict(bad_price) == null, "v1 price cannot masquerade as v9 heal")
	var bad_parameters := MageCardCatalog.get_card("card.poison", 9).to_dict()
	bad_parameters["parameters"] = {"damage": 4}
	check(MageCardDefinition.from_dict(bad_parameters) == null, "v1 poison amount cannot masquerade as v9")
	var default_types := MageCardCatalog.default_base_types()
	check(default_types == MageCardCatalog.DEFAULT_TYPES and MageCardCatalog.valid_base(default_types) and MageCardCatalog.valid_base(default_types, 9), "unchanged ten-card base remains valid in both catalog versions")
	var third_fire := default_types.duplicate()
	third_fire[2] = "card.fire"
	check(not MageCardCatalog.valid_base(third_fire, 9) and not MageCardCatalog.valid_base(["card.fire"], 9), "v9 base keeps exact ten cards and maximum two copies per type")
	var removed_card := default_types.duplicate()
	removed_card[0] = "card.return_to_life"
	check(not MageCardCatalog.valid_base(removed_card, 9) and MageCardCatalog.valid_base(removed_card, 1), "Return to Life remains v1-only in base validation")
	check(not MageCardCatalog.valid_base(default_types, 2), "unknown version rejects otherwise valid base")


func run() -> void:
	_versioned_catalog()
	_mechanics_and_codec()
	_migration_boundaries()
	print("BALANCE V09 CARD CATALOG RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
