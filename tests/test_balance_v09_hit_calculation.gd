extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 HIT: " + label)

func _c(damage: int, damage_type: String = "physical", policy: String = "standard", source: String = "test") -> Dictionary:
	return {"type": damage_type, "policy": policy, "numerator": damage, "denominator": 1, "source": source}

func _hit(raw: Array[Dictionary], armor: int = 5, maximum: int = 10, hp: int = 10, hp_max: int = 10, options: Dictionary = {}) -> Dictionary:
	return BalanceV09HitCalculation.calculate(raw, armor, maximum, hp, hp_max, options)

func _basics() -> void:
	var full := _hit([_c(5)], 5)
	check(full.reason == &"" and full.armor_after == 0 and full.hp_after == 10 and full.natural_piercing == 0 and full.total_damage == 0, "A5 of 10 absorbs D5")
	var low := _hit([_c(5)], 4)
	check(low.reason == &"" and low.armor_after == 0 and low.hp_after == 9 and low.natural_piercing == 1 and low.armor_spent == 4, "A4 of 10 pierces one")
	var one := _hit([_c(1)], 4)
	check(one.hp_after == 9 and one.armor_after == 4 and one.rows[0].H_direct == 1 and one.rows[0].B_damage == 0, "D1 below half bypasses armor")
	var zero := _hit([_c(0)], 4)
	check(zero.reason == &"" and zero.total_damage == 0 and zero.armor_after == 4 and zero.natural_piercing == 0, "D0 has no effect")
	var naked := _hit([_c(5)], 0, 0)
	check(naked.reason == &"" and naked.hp_after == 5 and naked.armor_spent == 0 and naked.natural_piercing == 0, "zero armor sends standard damage to HP")
	var granted := _hit([_c(5)], 8, 4)
	check(granted.reason == &"" and granted.armor_after == 3 and granted.hp_after == 10 and granted.natural_piercing == 0, "temporary armor may exceed equipment maximum")
	var overkill := _hit([_c(9)], 0, 0, 2)
	check(overkill.total_damage == 9 and overkill.hp_loss == 2 and overkill.hp_after == 0 and overkill.overkill == 7 and overkill.total_healing == 0, "nominal damage retains overkill")

func _routing() -> void:
	var mixed := _hit([_c(2, "fire", "standard", "flame"), _c(2, "physical", "standard", "steel")], 4)
	check(mixed.reason == &"" and mixed.rows[0].type == &"physical" and mixed.rows[1].type == &"fire" and mixed.natural_piercing == 1 and mixed.rows[0].H_direct == 1 and mixed.rows[1].H_direct == 0 and mixed.armor_after == 1 and mixed.hp_after == 9, "one natural budget shared physical then fire")
	var fixed := _hit([_c(5)], 5, 10, 10, 10, {"fixed_physical_piercing": 3})
	check(fixed.reason == &"" and fixed.fixed_piercing == 3 and fixed.rows[0].H_direct == 3 and fixed.rows[0].B_damage == 2 and fixed.armor_spent == 2 and fixed.total_damage == 3 and fixed.rows[0].H_direct + fixed.rows[0].B_damage == 5, "fixed piercing routes without creating damage")
	var only_fire := _hit([_c(2, "fire")], 4)
	check(only_fire.natural_piercing == 1 and only_fire.rows[0].H_direct == 1 and only_fire.armor_spent == 1, "fire receives unused natural budget")
	var direct := _hit([_c(4, "physical", "hp_only_unresisted")], 5, 10, 10, 10, {"type_reduction": {"physical": 5}, "common_reduction": 5, "shield_layers": [{"id": 2, "remaining": 2, "expires_turn": 3, "order": 0}]})
	check(direct.reason == &"" and direct.type_absorbed == 0 and direct.common_absorbed == 0 and direct.shield_changes.size() == 1 and direct.shield_changes[0].absorbed == 2 and direct.hp_after == 8 and direct.armor_after == 5, "unresisted bypasses flat reductions and armor but shield absorbs")

func _protection_order() -> void:
	var shield := {"id": 7, "remaining": 5, "expires_turn": 3, "order": 0}
	var cover_first := _hit([_c(4)], 0, 0, 10, 10, {"cover_ids": [8], "shield_layers": [shield]})
	check(cover_first.reason == &"" and cover_first.covers == [{"unit_id": 8, "absorbed": 3}] and cover_first.shield_changes[0].absorbed == 1 and cover_first.shields_after[0].remaining == 4 and cover_first.total_damage == 0, "cover spends before shield")
	var options := {"type_reduction": {"physical": 2, "fire": 1}, "common_reduction": 2, "raised_remaining": 4, "cover_ids": [5], "shield_layers": [shield]}
	var saved := options.duplicate(true)
	var raw: Array[Dictionary] = [_c(10, "physical", "standard", "steel"), _c(4, "fire", "standard", "flame")]
	var original := raw.duplicate(true)
	var layered := _hit(raw, 0, 0, 10, 10, options)
	check(layered.reason == &"" and layered.raw_before == 14 and layered.type_absorbed == 3 and layered.common_absorbed == 2 and layered.raised_absorbed == 4 and layered.raised_after == 0 and layered.covers[0].absorbed == 3 and layered.shield_changes[0].absorbed == 2 and layered.sum_after_protection == 0, "flat, raised, cover, shield order consumes exact budgets")
	check(raw == original and options == saved and shield.remaining == 5, "solver leaves source dictionaries unchanged")
	var many := _hit([_c(5)], 0, 0, 10, 10, {"cover_ids": [9, 2, 5]})
	check(many.covers == [{"unit_id": 2, "absorbed": 3}, {"unit_id": 5, "absorbed": 2}] and many.total_damage == 0, "covers sort by ID and stop once packet is zero")
	var raised := _hit([_c(4)], 0, 0, 10, 10, {"raised_remaining": 6})
	var next := _hit([_c(3)], 0, 0, 10, 10, {"raised_remaining": raised.raised_after})
	check(raised.raised_absorbed == 4 and raised.raised_after == 2 and next.raised_absorbed == 2 and next.total_damage == 1, "raised budget carries as caller supplied residual")
	var shields: Array = [{"id": 9, "remaining": 5, "expires_turn": 7, "order": 0}, {"id": 3, "remaining": 2, "expires_turn": 2, "order": 0}]
	var ordered := _hit([_c(7)], 0, 0, 10, 10, {"shield_layers": shields})
	check(ordered.shield_changes.size() == 2 and ordered.shield_changes[0].id == 3 and ordered.shield_changes[1].id == 9 and ordered.shields_after[0].id == 9 and ordered.shields_after[1].id == 3 and ordered.sum_after_protection == 0, "older shield absorbs first while returned layers retain input order")
	check(shields[0].remaining == 5 and shields[1].remaining == 2, "shield inputs remain unchanged")

func _canonical_and_invalid() -> void:
	var a: Array[Dictionary] = [_c(1, "fire", "standard", "z"), _c(2, "physical", "standard", "b"), _c(3, "physical", "standard", "a")]
	var b: Array[Dictionary] = [a[2], a[0], a[1]]
	var left := _hit(a, 4)
	var right := _hit(b, 4)
	check(left == right and left.rows[0].D == 5 and left.rows[0].sources == [&"a", &"b"], "raw permutation aggregates to canonical rows and sources")
	var bad_shape: Array[Dictionary] = [_c(1)]
	bad_shape[0]["extra"] = 1
	check(_hit(bad_shape).reason == &"balance/invalid_hit", "unknown raw key rejected")
	check(_hit([{"type": "physical", "policy": "standard", "numerator": 3, "denominator": 2, "source": "fraction"}]).reason == &"balance/invalid_hit", "fractional component rejected")
	check(_hit([_c(-1)]).reason == &"balance/invalid_hit", "negative component rejected")
	check(_hit([_c(1)], 5, 10, 10, 10, {"unknown": 1}).reason == &"balance/invalid_hit", "unknown option rejected")
	check(_hit([_c(1)], 5, 10, 10, 10, {"cover_ids": [2, 2]}).reason == &"balance/invalid_hit", "duplicate cover rejected")
	var duplicate_shields := [{"id": 1, "remaining": 1, "expires_turn": 0, "order": 0}, {"id": 1, "remaining": 2, "expires_turn": 0, "order": 1}]
	check(_hit([_c(1)], 5, 10, 10, 10, {"shield_layers": duplicate_shields}).reason == &"balance/invalid_hit", "duplicate shield rejected")
	check(_hit([_c(ArmorRuntime.MAX_EXACT_HP), _c(1)]).reason == &"balance/overflow", "component sum overflow rejected")
	check(_hit([_c(1)], 5, 10, 10, 10, {"raised_remaining": ArmorRuntime.MAX_EXACT_HP + 1}).reason == &"balance/overflow", "resource magnitude overflow rejected")

func run() -> void:
	_basics()
	_routing()
	_protection_order()
	_canonical_and_invalid()
	print("BALANCE V09 HIT RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
