extends SceneTree

var passed: int = 0
var failed: int = 0

class NoCloneRng extends ActionRngPort:
	func to_dict() -> Dictionary: return {"seed": 7}

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 RUNTIME: " + label)

func _raw(damage: int) -> Array[Dictionary]:
	return [{"type": "physical", "policy": "standard", "numerator": damage, "denominator": 1, "source": "runtime_test"}]

func _view(session: BattleArmorSession) -> Dictionary:
	return ArmorRuntime.capture(session.state.get_owner(session.units[1].id))

func _spent(changes: Array) -> int:
	var total := 0
	for change: Dictionary in changes: total += int(change["before"]) - int(change["after"])
	return total

func _captured_plan() -> void:
	var session := BattleArmorSession.new()
	var target := session.units[1]
	target.armor.grants = [{"grant_id": 1, "source": "test", "remaining": 5, "expires": "battle", "battle_id": target.armor.battle_id}]
	target.armor.next_grant_id = 2
	var view := _view(session)
	var original := view.duplicate(true)
	var raw := _raw(40)
	var raw_before := raw.duplicate(true)
	var rng := session.context.get_rng()
	var rng_before := rng.to_dict().duplicate(true)
	var first := BalanceV09ArmorRuntime.plan(view, raw, 20.0, 20.0, rng)
	var second := BalanceV09ArmorRuntime.plan(view, raw, 20.0, 20.0, rng)
	check(first.reason == &"" and first == second and first.before == original and first.raw == raw_before, "captured owner plan repeats deterministically")
	check(view == original and raw == raw_before and rng.to_dict() == rng_before and _view(session) == original, "planner leaves DTO, owner and live RNG unchanged")
	check(first.calculation.natural_piercing == 1 and first.armor_spent == 30 and first.grant_changes.size() == 1 and first.grant_changes[0].before == 5 and first.grant_changes[0].after == 0, "grant drains before equipment")
	check(_spent(first.grant_changes) + _spent(first.item_changes) == first.armor_spent and first.item_changes.size() > 0, "integer deltas exactly account for armor spent")
	check(typeof(first.grant_changes[0].before) == TYPE_INT and typeof(first.grant_changes[0].after) == TYPE_INT and typeof(first.item_changes[0].before) == TYPE_INT and typeof(first.item_changes[0].after) == TYPE_INT, "delta fields retain integer types")
	check(first.p_num == 0 and first.p_den == 1 and first.hp_gain == 0 and first.total_healing == 0 and first.rows == first.calculation.rows, "legacy executor fields and v09 calculation agree")
	check(first.draws > 0 and first.rng_before == rng_before and first.rng_after != rng_before, "weighted item selection draws only cloned RNG")
	session.close()

func _single_and_grant() -> void:
	var session := BattleArmorSession.new()
	var owner := session.state.get_owner(session.units[1].id)
	for item: ItemInstance in owner._items.values():
		if item.get_definition().armor_max == 40: item.armor_remaining = 0
	var view := _view(session)
	var one := BalanceV09ArmorRuntime.plan(view, _raw(5), 20.0, 20.0, null)
	check(one.reason == &"" and one.draws == 0 and one.rng_before.is_empty() and one.rng_after.is_empty() and one.item_changes.size() == 1, "single equipped candidate needs no RNG")
	var target := session.units[1]
	target.armor.grants = [{"grant_id": 1, "source": "test", "remaining": 200, "expires": "battle", "battle_id": target.armor.battle_id}]
	target.armor.next_grant_id = 2
	var grant_only := BalanceV09ArmorRuntime.plan(_view(session), _raw(5), 20.0, 20.0, null)
	check(grant_only.reason == &"" and grant_only.calculation.natural_piercing == 0 and grant_only.grant_changes.size() == 1 and grant_only.grant_changes[0].before == 200 and grant_only.grant_changes[0].after == 195 and grant_only.item_changes.is_empty(), "temporary grant above equipment maximum blocks natural piercing and drains first")
	session.close()

func _fractional_whole_and_defenses() -> void:
	var session := BattleArmorSession.new()
	var target := session.units[1]
	target.armor.fractional = true
	for item: ItemInstance in session.state.get_owner(target.id)._items.values():
		if item.get_definition().armor_max > 0: item.armor_remaining = float(item.armor_remaining)
	var view := _view(session)
	var valid := BalanceV09ArmorRuntime.plan(view, _raw(5), 20.0, 20.0, session.context.get_rng())
	check(valid.reason == &"" and typeof(valid.armor_spent) == TYPE_INT, "fractional capability accepts whole stock as integer calculation")
	var fractional := view.duplicate(true)
	for item: Dictionary in fractional["items"]:
		if item["placement"] >= ItemOwnerState.EQUIPMENT_BASE:
			item["remaining"] = float(item["remaining"]) + 0.5
			break
	check(BalanceV09ArmorRuntime.plan(fractional, _raw(5), 20.0, 20.0, null).reason != &"", "fractional remaining rejects")
	var natural := view.duplicate(true)
	natural["state"]["natural"]["fire"] = 100
	check(BalanceV09ArmorRuntime.plan(natural, _raw(5), 20.0, 20.0, null).reason != &"", "legacy natural percentage rejects")
	var resistance := view.duplicate(true)
	resistance["items"][0]["resistances"]["physical"] = 100
	check(BalanceV09ArmorRuntime.plan(resistance, _raw(5), 20.0, 20.0, null).reason != &"", "legacy item percentage rejects")
	var perk := view.duplicate(true)
	perk["state"]["perks"] = [{"id": "old", "type": "physical", "branch": "armor", "bonus": 0}]
	check(BalanceV09ArmorRuntime.plan(perk, _raw(5), 20.0, 20.0, null).reason != &"", "legacy resistance perk rejects even at zero")
	session.close()

func _rng_and_shape() -> void:
	var session := BattleArmorSession.new()
	var view := _view(session)
	var malformed := view.duplicate(true)
	malformed["items"] = [123]
	check(BalanceV09ArmorRuntime.plan(malformed, _raw(5), 20.0, 20.0, null).reason == &"armor/invalid_hit", "nondictionary captured item rejects without typed-loop fault")
	malformed = view.duplicate(true)
	malformed["items"].append({"item_id": 7})
	check(BalanceV09ArmorRuntime.plan(malformed, _raw(5), 20.0, 20.0, null).reason == &"armor/invalid_hit", "malformed item dictionary rejects")
	check(BalanceV09ArmorRuntime.plan(view, _raw(30), 20.0, 20.0, null).reason == &"armor/rng_missing", "multiple armor candidates require RNG")
	check(BalanceV09ArmorRuntime.plan(view, _raw(30), 20.0, 20.0, NoCloneRng.new()).reason == &"armor/rng_not_cloneable", "bad RNG clone rejects")
	check(BalanceV09ArmorRuntime.plan(view, [], 20.0, 20.0, null).reason != &"", "empty raw rejects")
	var oversized: Array[Dictionary] = []
	for index: int in 129: oversized.append(_raw(0)[0])
	check(BalanceV09ArmorRuntime.plan(view, oversized, 20.0, 20.0, null).reason != &"", "raw component limit rejects")
	check(BalanceV09ArmorRuntime.plan(view, _raw(5), 20.5, 21.0, null).reason != &"", "fractional HP rejects")
	session.close()

func run() -> void:
	_captured_plan()
	_single_and_grant()
	_fractional_whole_and_defenses()
	_rng_and_shape()
	print("BALANCE V09 RUNTIME RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
