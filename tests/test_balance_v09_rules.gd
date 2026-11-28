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
		printerr("FAIL BALANCE V09 RULES: " + label)

func _run() -> void:
	_test_class_data_and_improvements()
	_test_xp_and_economy()
	_test_rewards_and_offers()
	print("BALANCE V09 RULES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _test_class_data_and_improvements() -> void:
	var expected: Dictionary = {
		&"shieldbearer": [18, 6, 14, 6, 4, 2, 2, 1, &"physical"],
		&"fighter": [15, 6, 10, 5, 4, 2, 2, 1, &"physical"],
		&"rogue": [11, 5, 6, 4, 4, 2, 1, 1, &"physical"],
		&"archer": [11, 5, 4, 4, 4, 2, 1, 4, &"physical"],
		&"mage": [10, 5, 4, 4, 4, 2, 1, 3, &"fire"],
	}
	var keys: Array[String] = ["hp", "attack", "armor", "balance", "movement", "recovery", "impact", "attack_range", "damage_type"]
	for class_id: StringName in expected:
		var base: Dictionary = BalanceV09Rules.class_base(class_id)
		var values: Array = expected[class_id]
		for index: int in keys.size():
			_check(base[keys[index]] == values[index], "class base %s %s" % [String(class_id), keys[index]])
		var second: Dictionary = BalanceV09Rules.class_base(class_id)
		base["hp"] = -1
		_check(second["hp"] != -1, "class definition returns independent dictionary")
	_check(BalanceV09Rules.class_base(&"warrior").is_empty(), "legacy warrior remains unknown")
	_check(BalanceV09Rules.class_base(&"missing").is_empty(), "unknown class returns empty dictionary")
	_check(BalanceV09Rules.improvement(&"shieldbearer", &"hp") == 4, "shieldbearer hp increment")
	_check(BalanceV09Rules.improvement(&"fighter", &"hp") == 3, "fighter hp increment")
	_check(BalanceV09Rules.improvement(&"rogue", &"hp") == 2, "other hp increment")
	_check(BalanceV09Rules.improvement(&"fighter", &"attack") == 2, "fighter attack increment")
	for class_id: StringName in expected:
		for param: StringName in BalanceV09Rules.PARAMETERS:
			if param != &"hp" and param != &"attack":
				_check(BalanceV09Rules.improvement(class_id, param) == 1, "uniform increment %s %s" % [String(class_id), String(param)])
	_check(BalanceV09Rules.improvement(&"warrior", &"hp") == 0, "unknown class has no improvement")
	_check(BalanceV09Rules.improvement(&"mage", &"unknown") == 0, "unknown parameter has no improvement")

func _test_xp_and_economy() -> void:
	_check(BalanceV09Rules.xp_total(1) == 0, "level one total xp")
	_check(BalanceV09Rules.xp_total(10) == 2700, "level ten total xp")
	_check(BalanceV09Rules.xp_total(11) == 3250, "level eleven total xp")
	_check(BalanceV09Rules.xp_total(12) == 3900, "level twelve total xp")
	_check(BalanceV09Rules.xp_total(20) == 24700, "level twenty total xp")
	_check(BalanceV09Rules.level_for_xp_tenths(0) == 1, "zero xp is level one")
	_check(BalanceV09Rules.level_for_xp_tenths(999) == 1, "below first threshold")
	_check(BalanceV09Rules.level_for_xp_tenths(1000) == 2, "at first threshold")
	_check(BalanceV09Rules.level_for_xp_tenths(2499) == 2, "below second threshold")
	_check(BalanceV09Rules.level_for_xp_tenths(2500) == 3, "at second threshold")
	_check(BalanceV09Rules.level_for_xp_tenths(-1) == 0, "negative xp rejected")
	_check(BalanceV09Rules.xp_total(192) == 100575900 and BalanceV09Rules.hire_cost(192) == 50287950, "level 192 has no inherited XP cap")
	_check(BalanceV09Rules.level_for_xp_tenths(1005759000) == 192, "new progression continues beyond the legacy storage cap")
	var largest_level := BalanceV09Rules.level_for_xp_tenths(9223372036854775807)
	_check(BalanceV09Rules.xp_total(largest_level) <= 922337203685477580 and BalanceV09Rules.xp_total(largest_level + 1) > 922337203685477580, "binary level search at int64 XP boundary")
	_check(BalanceV09Rules.xp_total(0) == -1 and BalanceV09Rules.xp_next(0) == -1, "invalid levels rejected")
	_check(BalanceV09Rules.xp_total(9223372036854775807) == -1 and BalanceV09Rules.xp_next(2147483647) == -1, "large levels fail promptly without allocating a range")
	_check(BalanceV09Rules.hire_cost(10) == 1350, "hire cost is half total xp")
	_check(BalanceV09Rules.upkeep(10) == 23, "level ten upkeep")
	_check(BalanceV09Rules.upkeep(0) == -1, "invalid upkeep level")
	_check(BalanceV09Rules.reserve_slot_cost(1) == 50 and BalanceV09Rules.reserve_slot_cost(5) == 150, "reserve slot costs")
	_check(BalanceV09Rules.reserve_slots_total(0) == 0 and BalanceV09Rules.reserve_slots_total(5) == 500, "reserve total for five slots")
	_check(BalanceV09Rules.reserve_slots_total(858000001) == 9202050053625000050, "large representable reserve price")
	_check(BalanceV09Rules.reserve_slots_total(-1) == -1 and BalanceV09Rules.reserve_slots_total(9223372036854775807) == -1, "invalid or overflowing reserve count")
	_check(BalanceV09Rules.CANDIDATE_REFRESH_COST == 40 and BalanceV09Rules.INITIAL_RESERVE_CAPACITY == 5, "initial reserve and refresh constants")

func _test_rewards_and_offers() -> void:
	_check(BalanceV09Rules.reward_xp(&"normal") == 100 and BalanceV09Rules.reward_gold(&"normal") == 40, "normal reward")
	_check(BalanceV09Rules.reward_xp(&"elite") == 150 and BalanceV09Rules.reward_gold(&"elite") == 60, "elite reward")
	_check(BalanceV09Rules.reward_xp(&"boss") == 200 and BalanceV09Rules.reward_gold(&"boss") == 80, "boss reward")
	_check(BalanceV09Rules.reward_xp(&"unknown") == 0 and BalanceV09Rules.reward_gold(&"unknown") == 0, "unknown rewards are zero")
	_check(BalanceV09Rules.RETURN_GOLD == 100, "return gold constant")
	var all_offers: Dictionary = {}
	for seed: int in 200:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed
		var offer: Array[StringName] = BalanceV09Rules.roll_offer(rng)
		_check(offer.size() == 3 and BalanceV09Rules.PARAMETERS.find(offer[0]) < BalanceV09Rules.PARAMETERS.find(offer[1]) and BalanceV09Rules.PARAMETERS.find(offer[1]) < BalanceV09Rules.PARAMETERS.find(offer[2]), "offer is a canonical sorted triple")
		all_offers["%s|%s|%s" % [offer[0], offer[1], offer[2]]] = true
	_check(all_offers.size() == 20, "all twenty triples are reachable")
	var a := RandomNumberGenerator.new()
	var b := RandomNumberGenerator.new()
	a.seed = 9123
	b.seed = 9123
	_check(BalanceV09Rules.roll_offer(a) == BalanceV09Rules.roll_offer(b), "offers are deterministic for same seed")
	var null_rng: RandomNumberGenerator = null
	_check(BalanceV09Rules.roll_offer(null_rng).is_empty(), "null rng returns empty without drawing")
