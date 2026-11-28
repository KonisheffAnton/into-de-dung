extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 ATTACK: " + label)

func _extra(damage_type: String, numerator: int, denominator: int = 1, factor_num: int = 1, factor_den: int = 1, policy: String = "standard", source: String = "extra") -> Dictionary:
	return {"type": damage_type, "policy": policy, "numerator": numerator, "denominator": denominator, "source": source, "factor_num": factor_num, "factor_den": factor_den}

func _basic() -> void:
	var fire: Array[Dictionary] = [_extra("fire", 2)]
	var first := BalanceV09Attack.components(6.0, 0, true, "physical", 0, 0, fire)
	check(first.size() == 2 and first[0]["numerator"] == 12 and first[0]["source"] == "attack" and first[1]["numerator"] == 2 and first[1]["type"] == "fire", "A6 critical plus fire2 totals 14")
	var weaker := BalanceV09Attack.components(6.0, -2, true, "physical", 0, 0, [])
	check(weaker.size() == 1 and weaker[0]["numerator"] == 8, "modifier applies before critical")
	var position := BalanceV09Attack.components(6.0, 0, true, "physical", 2, 1, [])
	check(position.size() == 1 and position[0]["numerator"] == 15, "two height halfsteps and one flat bonus apply after critical")
	var below := BalanceV09Attack.components(6.0, 0, false, "fire", -3, 0, [])
	check(below.size() == 1 and below[0]["numerator"] == 6 and below[0]["type"] == "fire", "lower elevation gives no penalty")
	var kick := BalanceV09Attack.components(1.0, 0, false, "physical", 0, 0, [])
	check(kick.size() == 1 and kick[0]["numerator"] == 1 and kick[0]["source"] == "attack", "kick caller can request plain one point")

func _extras() -> void:
	var extras: Array[Dictionary] = [_extra("physical", 4, 2, 3, 2, "hp_only_natural", "rune"), _extra("fire", 2, 1, 1, 1, "hp_only_unresisted", "poison")]
	var before := extras.duplicate(true)
	var result := BalanceV09Attack.components(6.0, 0, true, "physical", 2, 1, extras)
	check(result.size() == 3 and result[0]["numerator"] == 15 and result[1]["numerator"] == 3 and result[2]["numerator"] == 2, "mixed extras keep their own whole values")
	check(result[1]["policy"] == "hp_only_natural" and result[1]["source"] == "rune" and result[2]["policy"] == "hp_only_unresisted" and result[2]["source"] == "poison" and extras == before, "extra policies, sources and input remain intact")
	var many: Array[Dictionary] = []
	for index: int in 127: many.append(_extra("fire", 0, 1, 1, 1, "standard", "extra_%d" % index))
	check(BalanceV09Attack.components(1.0, 0, false, "physical", 0, 0, many).size() == 128, "128 output rows allowed")
	many.append(_extra("fire", 0))
	check(BalanceV09Attack.components(1.0, 0, false, "physical", 0, 0, many).is_empty(), "more than 128 output rows reject")

func _invalid() -> void:
	check(BalanceV09Attack.components(0.5, 0, false, "physical", 0, 0, []).is_empty(), "fractional attack rejects")
	check(BalanceV09Attack.components(-1.0, 0, false, "physical", 0, 0, []).is_empty(), "negative attack rejects")
	check(BalanceV09Attack.components(6.0, 0, false, "ice", 0, 0, []).is_empty(), "unknown damage type rejects")
	check(BalanceV09Attack.components(6.0, 0, false, "physical", 0, -1, []).is_empty(), "negative flat bonus rejects")
	check(BalanceV09Attack.components(6.0, 0, false, "physical", 0, 0, [_extra("fire", 3, 2)]).is_empty(), "fractional extra rejects")
	check(BalanceV09Attack.components(6.0, 0, false, "physical", 0, 0, [_extra("fire", -1)]).is_empty(), "negative extra rejects")
	check(BalanceV09Attack.components(float(ArmorRuntime.MAX_EXACT_HP), 1, false, "physical", 0, 0, []).is_empty(), "base overflow rejects")
	check(BalanceV09Attack.components(1.0, 0, false, "physical", 0, 0, [_extra("fire", ArmorRuntime.MAX_EXACT_HP)]).is_empty(), "combined packet overflow rejects")
	check(BalanceV09Attack.components(float(ArmorRuntime.MAX_EXACT_HP), 0, true, "physical", 0, 0, []).is_empty(), "critical overflow rejects")
	check(BalanceV09Attack.components(6.0, 0, false, "physical", 0, 0, [_extra("fire", ArmorRuntime.MAX_EXACT_HP, 1, 2)]).is_empty(), "extra multiplication overflow rejects")

func run() -> void:
	_basic()
	_extras()
	_invalid()
	print("BALANCE V09 ATTACK RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
