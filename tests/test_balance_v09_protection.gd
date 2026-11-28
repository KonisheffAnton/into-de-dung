extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 PROTECTION: " + label)

func _layer(layer_id: int, remaining: int, expiry: int) -> Dictionary:
	return {"id": layer_id, "remaining": remaining, "expires_turn": expiry, "order": layer_id}

func _shield(before: Dictionary, serial: int) -> Dictionary:
	var result := BalanceV09Protection.add_shield(before, serial)
	check(result.get("reason", &"invalid") == &"", "add shield at serial %d" % serial)
	return result.get("after", {})

func _layers_and_expiry() -> void:
	var fresh := BalanceV09Protection.make()
	check(BalanceV09Protection.valid(fresh) and fresh["shield_layers"].is_empty(), "make creates exact valid empty state")
	var first := _shield(fresh, 1)
	check(first["shield_layers"] == [_layer(1, 5, 3)] and first["next_layer_id"] == 2, "new layer has strength five and expires in second following turn")
	var partially := BalanceV09Protection.apply_layers(first, [_layer(1, 2, 3)])
	check(partially.get("reason", &"invalid") == &"" and partially["after"]["shield_layers"] == [_layer(1, 2, 3)], "partial consumption retains two points")
	var second := _shield(partially["after"], 2)
	check(second["shield_layers"] == [_layer(1, 2, 3), _layer(2, 5, 4)], "partial old layer plus new layer totals seven")
	check(BalanceV09Protection.expire(second, 2)["after"]["shield_layers"].size() == 2, "expiry does not remove either layer early")
	var next := BalanceV09Protection.expire(second, 3)
	check(next.get("reason", &"invalid") == &"" and next["after"]["shield_layers"] == [_layer(2, 5, 4)] and next["after"]["next_layer_id"] == 3, "expiry removes only due layer and preserves monotonic id")
	check(BalanceV09Protection.expire(next["after"], 4)["after"]["shield_layers"].is_empty(), "second layer expires on its own turn")
	var spent := BalanceV09Protection.apply_layers(second, [_layer(1, 0, 3), _layer(2, 3, 4)])
	check(spent.get("reason", &"invalid") == &"" and spent["after"]["shield_layers"] == [_layer(2, 3, 4)], "consumed layer removed while partial layer remains")

	var raw: Array[Dictionary] = [{"type": "physical", "policy": "standard", "numerator": 4, "denominator": 1, "source": "attack"}]
	var early := _shield(BalanceV09Protection.make(), 2)
	var later := _shield(early, 3)
	var reordered := later.duplicate(true)
	reordered["shield_layers"][0]["expires_turn"] = 5
	reordered["shield_layers"][1]["expires_turn"] = 4
	var calculation := BalanceV09HitCalculation.calculate(raw, 0, 0, 20, 20, {"shield_layers": reordered["shield_layers"]})
	check(calculation.get("reason", &"invalid") == &"" and calculation["shield_changes"][0]["id"] == 2 and calculation["shields_after"] == [_layer(1, 5, 5), _layer(2, 1, 4)], "calculator spends nearest expiry first without changing layer order")
	var committed := BalanceV09Protection.apply_layers(reordered, calculation["shields_after"])
	check(committed.get("reason", &"invalid") == &"" and committed["after"]["shield_layers"] == calculation["shields_after"], "calculator result applies as consume-only layer update")

func _raised_budget() -> void:
	var base := BalanceV09Protection.make()
	var activated := BalanceV09Protection.activate(base, 1)
	check(activated.get("reason", &"invalid") == &"" and activated["after"]["raised"] == {"active": true, "remaining": 6, "ready_turn": 3, "blocked_root": 0, "blocked_group": 0}, "activation provides six and serial plus two cooldown")
	var waiting: Dictionary = activated["after"]
	var empty_hit := BalanceV09Protection.hit_budget(waiting, 11, 21, false)
	check(empty_hit.get("budget", -1) == 0 and empty_hit["after"] == waiting, "zero raw leaves raised defense waiting")
	var bound := BalanceV09Protection.hit_budget(waiting, 11, 21, true)
	check(bound.get("budget", -1) == 6 and bound["after"]["raised"]["blocked_root"] == 11 and not bound["after"]["raised"]["active"], "first positive hit binds command group")
	var first_spend := BalanceV09Protection.spend_raised(bound["after"], 11, 21, 4)
	check(first_spend.get("reason", &"invalid") == &"" and first_spend["after"]["raised"]["remaining"] == 2, "first hit spends four")
	var zero_bound := BalanceV09Protection.hit_budget(first_spend["after"], 11, 21, false)
	check(zero_bound.get("budget", -1) == 0 and zero_bound["after"] == first_spend["after"] and zero_bound["after"]["raised"]["remaining"] == 2, "zero raw in bound group does not expose or spend remaining budget")
	var other := BalanceV09Protection.hit_budget(first_spend["after"], 11, 22, true)
	check(other.get("budget", -1) == 0 and other["after"] == first_spend["after"], "different group cannot spend bound budget")
	var continuation := BalanceV09Protection.hit_budget(first_spend["after"], 11, 21, true)
	check(continuation.get("budget", -1) == 2, "same group receives remaining two")
	var exhausted := BalanceV09Protection.spend_raised(continuation["after"], 11, 21, 2)
	check(exhausted.get("reason", &"invalid") == &"" and exhausted["after"]["raised"]["remaining"] == 0 and exhausted["after"]["raised"]["blocked_root"] == 11, "zero budget keeps binding until expiry")
	check(BalanceV09Protection.hit_budget(exhausted["after"], 11, 21, true).get("budget", -1) == 0, "repeated same-group hit cannot refresh spent budget")
	check(BalanceV09Protection.activate(exhausted["after"], 2).get("reason") == &"balance/invalid_protection", "cooldown rejects serial before ready turn")
	var expired := BalanceV09Protection.expire(exhausted["after"], 2)
	check(expired.get("reason", &"invalid") == &"" and expired["after"]["raised"] == {"active": false, "remaining": 0, "ready_turn": 3, "blocked_root": 0, "blocked_group": 0}, "expiry clears binding and budget but preserves cooldown")
	check(BalanceV09Protection.activate(expired["after"], 3).get("reason") == &"", "ready serial permits reactivation")
	check(BalanceV09Protection.expire(waiting, 2)["after"]["raised"]["remaining"] == 0, "next turn expiry also clears unused waiting budget")

func _invalid() -> void:
	var base := BalanceV09Protection.make()
	check(not BalanceV09Protection.valid(null) and not BalanceV09Protection.valid([]) and not BalanceV09Protection.valid({}), "non-state variants reject")
	for field: String in ["schema_version", "next_layer_id", "shield_layers", "raised"]:
		var missing := base.duplicate(true)
		missing.erase(field)
		check(not BalanceV09Protection.valid(missing), "missing %s rejects" % field)
	var extra := base.duplicate(true)
	extra["unexpected"] = true
	check(not BalanceV09Protection.valid(extra), "extra state key rejects")
	for wrong: Variant in [0, -1, 1.5, "1", true, ArmorRuntime.MAX_EXACT_HP + 1]:
		var wrong_id := base.duplicate(true)
		wrong_id["next_layer_id"] = wrong
		check(not BalanceV09Protection.valid(wrong_id), "next id rejects malformed or out-of-range variant")
	var one := _shield(base, 0)
	for wrong_layer: Variant in [123, {"id": 1}, _layer(1, 0, 2), _layer(1, 6, 2), _layer(1, 5, 1), _layer(2, 5, 2), {"id": 1, "remaining": 5, "expires_turn": 2, "order": 2}]:
		var bad := one.duplicate(true)
		bad["shield_layers"] = [wrong_layer]
		check(not BalanceV09Protection.valid(bad), "malformed layer rejects before typed access")
	var repeated := one.duplicate(true)
	repeated["shield_layers"].append(_layer(1, 5, 2))
	check(not BalanceV09Protection.valid(repeated), "duplicate or nonascending layer id rejects")
	var raised_bad := base.duplicate(true)
	raised_bad["raised"]["active"] = true
	check(not BalanceV09Protection.valid(raised_bad), "active raised requires full six")
	raised_bad = base.duplicate(true)
	raised_bad["raised"]["blocked_root"] = 1
	check(not BalanceV09Protection.valid(raised_bad), "half bound raised rejects")
	raised_bad = base.duplicate(true)
	raised_bad["raised"]["remaining"] = 1
	check(not BalanceV09Protection.valid(raised_bad), "inactive unbound cannot keep budget")
	for invalid_ready: int in [1, 2]:
		raised_bad = base.duplicate(true)
		raised_bad["raised"]["ready_turn"] = invalid_ready
		check(not BalanceV09Protection.valid(raised_bad), "ready turn one or two rejects even when idle")
	raised_bad = base.duplicate(true)
	raised_bad["raised"]["active"] = true
	raised_bad["raised"]["remaining"] = 6
	check(not BalanceV09Protection.valid(raised_bad), "active raised cannot have ready turn zero")
	raised_bad = base.duplicate(true)
	raised_bad["raised"]["blocked_root"] = 1
	raised_bad["raised"]["blocked_group"] = 2
	check(not BalanceV09Protection.valid(raised_bad), "bound raised cannot have ready turn zero")
	var bound := base.duplicate(true)
	bound["raised"] = {"active": false, "remaining": 0, "ready_turn": 3, "blocked_root": 1, "blocked_group": 2}
	check(BalanceV09Protection.valid(bound), "spent bound budget remains valid")
	check(BalanceV09Protection.add_shield(base, -1).get("reason") == &"balance/invalid_protection", "negative shield serial rejects")
	check(BalanceV09Protection.add_shield(base, ArmorRuntime.MAX_EXACT_HP - 1).get("reason") == &"balance/overflow", "shield expiry overflow rejects")
	check(BalanceV09Protection.activate(base, ArmorRuntime.MAX_EXACT_HP - 1).get("reason") == &"balance/overflow", "raised cooldown overflow rejects")
	check(BalanceV09Protection.expire(base, 0).get("reason") == &"balance/invalid_protection", "zero incoming serial rejects")
	check(BalanceV09Protection.hit_budget(base, 0, 1, true).get("reason") == &"balance/invalid_protection", "nonpositive root rejects")
	check(BalanceV09Protection.spend_raised(base, 1, 1, 1).get("reason") == &"balance/invalid_protection", "unbound positive spend rejects")
	var active: Dictionary = BalanceV09Protection.activate(base, 1)["after"]
	var used: Dictionary = BalanceV09Protection.hit_budget(active, 1, 1, true)["after"]
	check(BalanceV09Protection.spend_raised(used, 1, 1, 7).get("reason") == &"balance/invalid_protection", "overspending raised budget rejects")
	for malformed: Array in [[_layer(1, 5, 2), _layer(1, 5, 2)], [], [123], [_layer(2, 5, 2)], [_layer(1, 6, 2)], [_layer(1, 5, 3)], [_layer(1, 5, 2), _layer(2, 5, 3)]]:
		check(BalanceV09Protection.apply_layers(one, malformed).get("reason") == &"balance/invalid_protection", "missing duplicate unknown refilled or changed layer rejects")
	var full := BalanceV09Protection.make()
	var many: Array[Dictionary] = []
	for index: int in 4096: many.append(_layer(index + 1, 5, 2))
	full["shield_layers"] = many
	full["next_layer_id"] = 4097
	check(BalanceV09Protection.valid(full) and BalanceV09Protection.add_shield(full, 0).get("reason") == &"balance/overflow", "layer capacity is exactly 4096")
	var too_many := full.duplicate(true)
	too_many["shield_layers"].append(_layer(4097, 5, 2))
	too_many["next_layer_id"] = 4098
	check(not BalanceV09Protection.valid(too_many), "over-capacity snapshot rejects")

func _copies() -> void:
	var a := BalanceV09Protection.make()
	var b := BalanceV09Protection.make()
	b["raised"]["ready_turn"] = 4
	check(a["raised"]["ready_turn"] == 0, "make returns independent nested raised dictionaries")
	var first := _shield(a, 0)
	var baseline := first.duplicate(true)
	var added := BalanceV09Protection.add_shield(first, 1)
	var after: Dictionary = added["after"]
	after["shield_layers"][0]["remaining"] = 1
	check(first == baseline and a["shield_layers"].is_empty(), "add shield result does not alias input layer")
	var layers: Array = [_layer(1, 2, 2)]
	var applied := BalanceV09Protection.apply_layers(first, layers)
	layers[0]["remaining"] = 1
	check(applied.get("reason", &"invalid") == &"" and applied["after"]["shield_layers"][0]["remaining"] == 2 and first == baseline, "applied layer result does not alias caller or prior state")
	var invalid_layers: Array = [_layer(1, 9, 2)]
	var invalid_baseline := invalid_layers.duplicate(true)
	check(BalanceV09Protection.apply_layers(first, invalid_layers).get("reason") != &"" and invalid_layers == invalid_baseline and first == baseline, "failure has no partial mutation")

func run() -> void:
	_layers_and_expiry()
	_raised_budget()
	_invalid()
	_copies()
	print("BALANCE V09 PROTECTION: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
