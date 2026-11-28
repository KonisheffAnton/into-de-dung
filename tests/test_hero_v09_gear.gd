extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL HERO V09 GEAR: " + label)


func _hero(id: int, class_id: StringName) -> HeroProgression:
	var hero := HeroProgression.create_direct(id, class_id, "Hero %d" % id, 31200 + id)
	check(hero != null and HeroProgression.from_dict(hero.to_dict()) != null, "valid saved direct hero: " + String(class_id))
	return hero


func _roster() -> Dictionary:
	var heroes: Dictionary = {}
	var classes: Array[StringName] = [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]
	for index: int in classes.size():
		var hero := _hero(index + 1, classes[index])
		heroes[hero.id] = hero
	return heroes


func _all_rows(heroes: Dictionary) -> Dictionary:
	var rows: Array[Dictionary] = []
	var next_id: int = 1
	for hero_id: int in heroes:
		var created: Dictionary = HeroV09Gear.create_for(heroes[hero_id], next_id)
		check(not created.is_empty(), "full class set created for hero %d" % hero_id)
		rows.append_array(created.get("items", []))
		next_id = created.get("next_item_id", next_id)
	return {"items": rows, "next_item_id": next_id}


func _catalog_sets() -> void:
	var heroes: Dictionary = _roster()
	var made: Dictionary = _all_rows(heroes)
	var rows: Array[Dictionary] = made.items
	var next_id: int = made.next_item_id
	check(rows.size() == 21 and next_id == 22 and HeroV09Gear.valid_rows(rows, heroes, next_id), "five full class sets use consecutive owned IDs")
	var totals: Dictionary = {&"shieldbearer": 14, &"fighter": 10, &"rogue": 6, &"archer": 4, &"mage": 4}
	for hero_id: int in heroes:
		var hero: HeroProgression = heroes[hero_id]
		var definitions: Array[Dictionary] = ClassV09Equipment.definitions(hero.class_id)
		var owned: Array[Dictionary] = []
		for row: Dictionary in rows:
			if row.hero_id == hero_id: owned.append(row)
		var total: int = 0
		for index: int in owned.size():
			var item: Dictionary = owned[index]
			var definition: ItemDef = definitions[index].definition
			var parsed: Dictionary = ClassV09Equipment.parse(StringName(item.definition))
			check(item.definition == String(definition.id) and parsed.class_id == hero.class_id and parsed.slot == definitions[index].slot and item.remaining == definition.armor_max, "canonical slot order and full amount: %s/%d" % [hero.class_id, index])
			total += item.remaining
		check(total == totals[hero.class_id], "canonical full armor total for " + String(hero.class_id))
	var shield_rows: Array[Dictionary] = []
	for row: Dictionary in rows:
		if row.hero_id == 1: shield_rows.append(row)
	check(shield_rows.size() == 5 and shield_rows[1].remaining == 8 and shield_rows[2].remaining == 6, "shieldbearer keeps body eight and shield six as separate slots")
	var again: Dictionary = HeroV09Gear.create_for(heroes[1], 100)
	var independent: Dictionary = HeroV09Gear.create_for(heroes[1], 100)
	again.items[0].remaining = -1
	check(independent.items[0].remaining == 0 and independent == HeroV09Gear.create_for(heroes[1], 100), "created rows are independent deterministic dictionaries")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5522
	var rng_before: int = rng.state
	HeroV09Gear.create_for(heroes[2], 100)
	check(rng.state == rng_before, "pure gear generation has no RNG use")


func _bounds_and_roundtrip() -> void:
	var heroes: Dictionary = _roster()
	var made: Dictionary = _all_rows(heroes)
	var rows: Array[Dictionary] = made.items
	var next_id: int = made.next_item_id
	var encoded: PackedByteArray = var_to_bytes(rows)
	var decoded: Variant = bytes_to_var(encoded)
	check(HeroV09Gear.valid_rows(decoded, heroes, next_id), "permanent integer item rows roundtrip through the Store value codec")
	var json_rows: Variant = JSON.parse_string(JSON.stringify(rows))
	check(not HeroV09Gear.valid_rows(json_rows, heroes, next_id), "JSON float numbers cannot bypass strict saved integer item fields")
	var worn: Array = rows.duplicate(true)
	worn[1].remaining = 0
	worn[2].remaining = 3
	check(HeroV09Gear.valid_rows(worn, heroes, next_id), "zero and partly worn canonical items remain valid")
	worn[2].remaining = 7
	check(not HeroV09Gear.valid_rows(worn, heroes, next_id), "remaining above shield maximum rejected")
	var empty_heroes: Dictionary = {}
	check(HeroV09Gear.valid_rows([], empty_heroes, 1) and not HeroV09Gear.valid_rows(rows, empty_heroes, next_id), "empty roster accepts only empty gear")
	var same_class: Dictionary = {1:_hero(1, &"fighter"), 2:_hero(2, &"fighter")}
	var duplicate_class_sets: Dictionary = _all_rows(same_class)
	check(HeroV09Gear.valid_rows(duplicate_class_sets.items, same_class, duplicate_class_sets.next_item_id), "two fighters may each own their own identical canonical class set")
	check(HeroV09Gear.create_for(heroes[1], HeroV09Gear.MAX_ITEM_ID - 5).next_item_id == HeroV09Gear.MAX_ITEM_ID, "last shieldbearer allocation leaves bounded next ID")
	check(HeroV09Gear.create_for(heroes[1], HeroV09Gear.MAX_ITEM_ID - 4).is_empty() and HeroV09Gear.create_for(heroes[1], 0).is_empty(), "capacity or invalid starting ID refuses before rows")
	check(HeroV09Gear.create_for(HeroProgression.new(), 1).is_empty() and HeroV09Gear.create_for(null, 1).is_empty(), "invalid and missing direct heroes cannot receive a set")
	var legacy := HeroProgression.new()
	legacy.id = 77
	legacy.class_id = &"fighter"
	check(HeroV09Gear.create_for(legacy, 1).is_empty(), "legacy-shaped hero cannot receive permanent V9 gear")


func _malformed_rows() -> void:
	var heroes: Dictionary = _roster()
	var made: Dictionary = _all_rows(heroes)
	var rows: Array[Dictionary] = made.items
	var next_id: int = made.next_item_id
	var bad: Array = rows.duplicate(true)
	bad.pop_back()
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "missing canonical slot rejected")
	bad = rows.duplicate(true); bad.append({"id":next_id,"definition":rows[0].definition,"hero_id":1,"remaining":0})
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id + 1), "extra duplicate intrinsic item rejected")
	bad = rows.duplicate(true); bad[1].definition = bad[0].definition
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "duplicate definition for same hero rejected")
	bad = rows.duplicate(true); bad[0].definition = "intrinsic_v09:fighter:weapon"
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "foreign class intrinsic item rejected")
	bad = rows.duplicate(true); bad[0].definition = "intrinsic_v09:shieldbearer:unknown"
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "unknown intrinsic ID rejected")
	bad = rows.duplicate(true); bad[0].hero_id = 0
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "inventory placement is not a permanent class set")
	bad = rows.duplicate(true); bad[0].hero_id = 999
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "non-owned hero ID rejected")
	bad = rows.duplicate(true); bad[1].id = bad[0].id
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "duplicate item ID rejected")
	bad = rows.duplicate(true); bad[0].id = next_id
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "item ID at next allocation rejected")
	bad = rows.duplicate(true); bad[0].remaining = 1.0
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "fractional representation rejected even when whole-valued")
	bad = rows.duplicate(true); bad[0].remaining = true
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "boolean remaining rejected")
	bad = rows.duplicate(true); bad[0].extra = 1
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "unknown row field rejected")
	bad = []
	for row: Dictionary in rows: bad.append(row.duplicate(true))
	bad[0] = 123
	check(not HeroV09Gear.valid_rows(bad, heroes, next_id), "malformed element rejected without typed assignment")
	var malformed_heroes: Dictionary = heroes.duplicate()
	malformed_heroes[1] = {"id":1}
	check(not HeroV09Gear.valid_rows(rows, malformed_heroes, next_id), "dictionary in place of saved direct hero rejected")
	malformed_heroes = {"1":heroes[1]}
	check(not HeroV09Gear.valid_rows([], malformed_heroes, 1), "string hero key rejected")
	check(not HeroV09Gear.valid_rows(rows, heroes, HeroV09Gear.MAX_ITEM_ID + 1), "next ID overflow rejected")


func run() -> void:
	_catalog_sets()
	_bounds_and_roundtrip()
	_malformed_rows()
	print("HERO V09 GEAR RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
