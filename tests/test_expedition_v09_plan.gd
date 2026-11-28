extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL EXPEDITION V09 PLAN: " + label)


func _content_versions() -> void:
	var old: Dictionary = ExpeditionRulesRegistry.content_values()
	var old_open: Dictionary = ExpeditionRulesRegistry.content_values(true)
	var next: Dictionary = ExpeditionRulesRegistry.content_values(false, 9)
	var next_open: Dictionary = ExpeditionRulesRegistry.content_values(true, 9)
	check(old == ExpeditionRulesRegistry.content_values(false, 1) and old.catalog_id == "u14-deck-content-v1" and old.version == 1 and old.cards.size() == 16, "default content stays exact V1")
	check(old_open == ExpeditionRulesRegistry.content_values(true, 1) and old_open.catalog_id == "u14-deck-content-v2" and old_open.version == 2 and old_open.has("opening"), "legacy opening content keeps V2 manifest")
	check(next.catalog_id == "u14-deck-content-v09" and next.version == 9 and next.cards.size() == 15 and not next.has("opening"), "V9 content has explicit catalog and fifteen cards")
	check(next_open.catalog_id == "u14-deck-content-v09" and next_open.version == 9 and next_open.opening == old_open.opening, "V9 opening reuses exact authored opening manifest")
	check(next.rooms == old.rooms and next.encounters == old.encounters, "V9 retains room and encounter mechanics")
	var expected_cards: Array[Dictionary] = []
	for card: MageCardDefinition in MageCardCatalog.all(9):
		var mechanical: Dictionary = card.to_dict()
		for key: String in ["name", "description", "image_key"]: mechanical.erase(key)
		expected_cards.append(mechanical)
	check(next.cards == expected_cards and next.cards.all(func(card: Dictionary) -> bool: return card.version == 9 and not card.has("name") and not card.has("description") and not card.has("image_key") and card.id != "card.return_to_life"), "content records only canonical V9 card mechanics")
	check(ExpeditionRulesRegistry.matches_content(next, true, false, 9) and ExpeditionRulesRegistry.matches_content(next_open, true, true, 9) and ExpeditionRulesRegistry.matches_content(old, true), "matching uses explicit version and opening")
	check(ExpeditionRulesRegistry.content_values(false, 2).is_empty() and not ExpeditionRulesRegistry.matches_content(next, true, false, 2) and not ExpeditionRulesRegistry.matches_content(next, true, false, 1), "unknown or cross-version content cannot pass")
	var tampered: Dictionary = next.duplicate(true)
	tampered.cards[0].mana_cost = 99
	check(not ExpeditionRulesRegistry.matches_content(tampered, true, false, 9) and ExpeditionRulesRegistry.content_values(false, 9) == next, "returned content is independent and mechanical edits reject")


func _plans_and_geometry() -> void:
	var observed: Dictionary = {}
	for seed_value: int in [0, 1, 17, 9123, 2147483647]:
		for opening: bool in [false, true]:
			var old: Dictionary = ExpeditionRulesRegistry.generate_plan(seed_value, opening)
			var next: Dictionary = ExpeditionRulesRegistry.generate_plan(seed_value, opening, 9)
			var label: String = "%d/%s" % [seed_value, str(opening)]
			check(ExpeditionGenerator.valid(old) and old.schema == 4 and old.ruleset_id == ExpeditionRulesRegistry.DECK and ExpeditionRulesRegistry.generate_plan(seed_value, opening, 1) == old, "legacy plan remains valid and default-equivalent: " + label)
			check(ExpeditionGenerator.valid(next) and next.schema == 9 and next.ruleset_id == ExpeditionRulesRegistry.DECK_V09 and next.opening == opening and next.seed == seed_value, "V9 plan has explicit schema, ruleset and seed: " + label)
			check(next == ExpeditionRulesRegistry.generate_plan(seed_value, opening, 9) and next == ExpeditionRulesRegistry.generate(seed_value, opening, 9), "V9 plan is deterministic through both APIs: " + label)
			var binary: Variant = bytes_to_var(var_to_bytes(next))
			check(binary == next and ExpeditionGenerator.valid(binary), "V9 integer plan survives Store value codec: " + label)
			check(next.start == old.start and next.nodes.size() == old.nodes.size(), "V9 opening and node count share legacy graph: " + label)
			for index: int in next.nodes.size():
				var old_node: Dictionary = old.nodes[index].duplicate(true)
				var new_node: Dictionary = next.nodes[index].duplicate(true)
				var reward: Array = new_node.reward
				old_node.erase("reward"); new_node.erase("reward")
				check(new_node == old_node, "node geometry, modifier and battle seed unchanged: %s/%d" % [label, index])
				if old.nodes[index].kind in ["battle", "elite", "final"]:
					var unique: Dictionary = {}
					for type_id: String in reward: unique[type_id] = true
					check(reward.size() == 3 and unique.size() == 3 and not reward.has("card.return_to_life"), "combat node has three distinct V9 rewards: %s/%d" % [label, index])
					for type_id: String in reward:
						check(MageCardCatalog.get_card(type_id, 9) != null, "reward belongs to V9 catalog: %s/%s" % [label, type_id])
						observed[type_id] = true
				else: check(reward.is_empty(), "noncombat node has no card reward: %s/%d" % [label, index])
	check(observed.size() > 3, "varied seed plans sample more than one fixed reward triple")


func _strict_rejections() -> void:
	var source: Dictionary = ExpeditionRulesRegistry.generate_plan(173, true, 9)
	check(ExpeditionGenerator.valid(source), "strict rejection baseline is valid V9 opening plan")
	var bad: Dictionary = source.duplicate(true)
	bad.schema = 4
	check(not ExpeditionGenerator.valid(bad), "V9 ruleset cannot use old plan schema")
	bad = source.duplicate(true); bad.ruleset_id = ExpeditionRulesRegistry.DECK
	check(not ExpeditionGenerator.valid(bad), "V9 content cannot masquerade as old deck ruleset")
	bad = source.duplicate(true); bad.content.catalog_id = "u14-deck-content-v1"
	check(not ExpeditionGenerator.valid(bad), "wrong V9 content catalog rejected")
	bad = source.duplicate(true); bad.content.version = 1
	check(not ExpeditionGenerator.valid(bad), "wrong V9 content version rejected")
	bad = source.duplicate(true); bad.content.cards[0].mana_cost += 1
	check(not ExpeditionGenerator.valid(bad), "changed card mechanical price rejected")
	bad = source.duplicate(true); bad.content.cards.append(MageCardCatalog.get_card("card.return_to_life").to_dict())
	check(not ExpeditionGenerator.valid(bad), "Return to Life cannot enter V9 content manifest")
	bad = source.duplicate(true); bad.nodes[0].reward[0] = "card.return_to_life"
	check(not ExpeditionGenerator.valid(bad), "Return to Life cannot be a V9 node reward")
	bad = source.duplicate(true); bad.nodes[0].reward[1] = bad.nodes[0].reward[0]
	check(not ExpeditionGenerator.valid(bad), "duplicate V9 reward rejected")
	bad = source.duplicate(true); bad.content.encounters[0].enemy_hp += 1
	check(not ExpeditionGenerator.valid(bad), "old encounter contract remains exact in V9")
	bad = source.duplicate(true); bad.schema = 9.0
	check(not ExpeditionGenerator.valid(bad), "float schema rejected")
	check(ExpeditionRulesRegistry.generate_plan(173, true, 2).is_empty() and ExpeditionRulesRegistry.generate(173, true, 2).is_empty(), "unknown catalog version has no generated plan")
	var legacy: Dictionary = ExpeditionRulesRegistry.generate_plan(173, true)
	check(ExpeditionGenerator.valid(legacy) and ExpeditionGenerator.valid(ExpeditionGenerator.generate(173)), "old deck and legacy plan validators remain active")


func run() -> void:
	_content_versions()
	_plans_and_geometry()
	_strict_rejections()
	print("EXPEDITION V09 PLAN RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
