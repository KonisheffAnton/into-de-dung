extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 POISON: " + label)

func _source(id: int, cell: Vector2i = Vector2i(1, 1)) -> Dictionary:
	return DamageSource.new(&"attack", 0, cell, id, id).to_dict()

func _record(source: Dictionary, strength: int) -> Dictionary:
	return {"source": source.duplicate(true), "numerator": strength, "denominator": 1}

func _unit_stacks() -> void:
	var source := _source(11)
	var added := BalanceV09Poison.append([], source, 1, 3)
	check(added.get("reason", &"invalid") == &"" and BalanceV09Poison.valid(added.get("after")), "three unit stacks append and validate")
	var records: Array = added["after"]
	var total := 0
	for expected: int in [3, 2, 1]:
		var ticked := BalanceV09Poison.tick(records)
		check(ticked.get("reason", &"invalid") == &"" and ticked.get("damage") == expected and ticked.get("source") == source, "unit stack tick deals %d with credited source" % expected)
		total += int(ticked.get("damage", 0))
		records = ticked["after"]
	check(total == 6 and records.is_empty() and BalanceV09Poison.valid(records), "unit stack sequence totals six and clears FIFO")
	check(BalanceV09Poison.tick(records).get("reason") == &"balance/invalid_poison", "empty poison cannot tick")

func _unequal_and_refresh() -> void:
	var source := _source(12)
	var records: Array = [_record(source, 2), _record(source, 1), _record(source, 3)]
	var total := 0
	for expected: int in [6, 4, 3]:
		var ticked := BalanceV09Poison.tick(records)
		check(ticked.get("reason", &"invalid") == &"" and ticked.get("damage") == expected, "unequal stack tick deals %d" % expected)
		total += int(ticked.get("damage", 0))
		records = ticked["after"]
	check(total == 13 and records.is_empty(), "unequal FIFO strengths total thirteen")

	var initial: Array = [_record(source, 1), _record(source, 1), _record(source, 1)]
	var decayed := BalanceV09Poison.tick(initial)
	var refreshed := BalanceV09Poison.append(decayed["after"], source, 2, 2)
	var after: Array = refreshed["after"]
	check(initial.size() == 3 and decayed["after"].size() == 2 and after.map(func(row: Dictionary) -> int: return row["numerator"]) == [1, 1, 2, 2], "new stacks join after surviving old stacks")
	var next := BalanceV09Poison.tick(after)
	check(next.get("damage") == 6 and next.get("after", []).map(func(row: Dictionary) -> int: return row["numerator"]) == [1, 2, 2], "refresh preserves oldest-first decay")

func _author_credit() -> void:
	var first := _source(21, Vector2i(1, 1))
	var same_author := _source(21, Vector2i(8, 8))
	var second := _source(22, Vector2i(2, 2))
	var records: Array = [_record(first, 2), _record(second, 3), _record(same_author, 2)]
	var first_tick := BalanceV09Poison.tick(records)
	check(first_tick.get("damage") == 7 and first_tick.get("source") == first, "credit groups same author and returns earliest source")
	var second_tick := BalanceV09Poison.tick(first_tick["after"])
	check(second_tick.get("damage") == 5 and second_tick.get("source") == second, "credit changes after oldest author stack decays")
	var tie: Array = [_record(first, 1), _record(second, 1)]
	check(BalanceV09Poison.tick(tie).get("source") == first, "author tie credits earliest active record")

func _copies() -> void:
	var source := _source(31)
	var input: Array = [_record(source, 1)]
	var baseline: Array = input.duplicate(true)
	var appended := BalanceV09Poison.append(input, source, 2, 2)
	var after: Array = appended["after"]
	check(input == baseline and after.size() == 3 and after[0] == input[0], "append leaves original records unchanged")
	after[0]["source"]["origin_cell"] = Vector2i(9, 9)
	after[1]["source"]["origin_cell"] = Vector2i(8, 8)
	check(input == baseline and source["origin_cell"] == Vector2i(1, 1) and after[2]["source"]["origin_cell"] == Vector2i(1, 1), "append copies old and each new nested source independently")
	var ticked := BalanceV09Poison.tick(input)
	var credit: Dictionary = ticked["source"]
	credit["origin_cell"] = Vector2i(7, 7)
	check(input == baseline and ticked["after"].is_empty(), "tick returns detached credit and removes oldest without touching input")
	var copied: Array = appended["after"].duplicate(true)
	check(BalanceV09Poison.valid(copied) and copied == appended["after"], "typed records survive a deep-copy roundtrip without JSON coercion")

func _invalid_inputs() -> void:
	var source := _source(41)
	var row := _record(source, 1)
	check(BalanceV09Poison.valid([]) and not BalanceV09Poison.valid(null) and not BalanceV09Poison.valid({}), "only bounded arrays validate")
	check(not BalanceV09Poison.valid([123]) and BalanceV09Poison.append([123], source).get("reason") == &"balance/invalid_poison", "malformed row rejects before copy")
	var malformed: Array = []
	for key: String in ["numerator", "denominator"]:
		for value: Variant in [0, -1, 1.5, "1"]:
			var changed: Dictionary = row.duplicate(true)
			changed[key] = value
			malformed.append(changed)
	var fraction: Dictionary = row.duplicate(true)
	fraction["denominator"] = 2
	malformed.append(fraction)
	var extra: Dictionary = row.duplicate(true)
	extra["unexpected"] = true
	malformed.append(extra)
	var bad_source: Dictionary = row.duplicate(true)
	bad_source["source"]["credit_unit_id"] = 0
	malformed.append(bad_source)
	var unknown_source: Dictionary = row.duplicate(true)
	unknown_source["source"]["unknown"] = true
	malformed.append(unknown_source)
	for candidate: Dictionary in malformed:
		check(not BalanceV09Poison.valid([candidate]) and BalanceV09Poison.tick([candidate]).get("reason") == &"balance/invalid_poison", "invalid row shape strength fraction or source rejects")
	check(BalanceV09Poison.append([], {}, 1, 1).get("reason") == &"balance/invalid_poison", "invalid source rejects")
	check(BalanceV09Poison.append([], source, 0, 1).get("reason") == &"balance/invalid_poison" and BalanceV09Poison.append([], source, 1, 0).get("reason") == &"balance/invalid_poison", "nonpositive strength and count reject")
	var maximum := ArmorRuntime.MAX_EXACT_HP
	check(BalanceV09Poison.valid([_record(source, maximum)]) and not BalanceV09Poison.valid([_record(source, maximum), row]), "maximum single stack valid but sum overflow rejects")
	check(BalanceV09Poison.append([_record(source, maximum)], source).get("reason") == &"balance/overflow", "append detects total overflow before cloning")
	check(BalanceV09Poison.append([], source, maximum, 2).get("reason") == &"balance/overflow", "count times strength overflow rejects")
	var at_capacity: Array = []
	for index: int in StatusContributions.MAX_RECORDS: at_capacity.append(row)
	check(BalanceV09Poison.valid(at_capacity) and BalanceV09Poison.append(at_capacity, source).get("reason") == &"balance/overflow", "4096 records valid but next append exceeds capacity")
	at_capacity.append(row)
	check(not BalanceV09Poison.valid(at_capacity) and BalanceV09Poison.tick(at_capacity).get("reason") == &"balance/invalid_poison", "more than 4096 records reject")

func run() -> void:
	_unit_stacks()
	_unequal_and_refresh()
	_author_credit()
	_copies()
	_invalid_inputs()
	print("BALANCE V09 POISON RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
