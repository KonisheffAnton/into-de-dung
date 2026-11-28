extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 EQUILIBRIUM: " + label)

func _valid(result: Dictionary, label: String) -> void:
	check(result.get("reason", &"invalid") == &"" and result.balance_before + result.reserve_before == result.effective_max_before and result.balance_after + result.reserve_after == result.effective_max_after and result.balance_after >= 0 and result.reserve_after >= 0, label + " conservation")

func _sequence() -> void:
	var rooted := BalanceV09Equilibrium.transition(5, 0, false, false, "root")
	_valid(rooted, "root full B5")
	check(rooted.effective_max_after == 10 and rooted.reserve_after == 10 and rooted.balance_after == 0 and rooted.rooted_after and not rooted.broken_after, "root doubles maximum and reserve")
	var reapply := BalanceV09Equilibrium.transition(5, rooted.balance_after, rooted.rooted_after, rooted.broken_after, "root")
	_valid(reapply, "root reapply")
	check(reapply.effective_max_after == 10 and reapply.reserve_after == 10 and not reapply.broke, "root reapply does not quadruple")
	var broken := BalanceV09Equilibrium.transition(5, reapply.balance_after, true, false, "impact", 10)
	_valid(broken, "rooted break")
	check(broken.broke and broken.broken_after and broken.balance_after == 7 and broken.reserve_after == 3 and broken.effective_max_after == 10, "rooted break leaves ceil(B/2) reserve")
	var healed := BalanceV09Equilibrium.transition(5, broken.balance_after, true, broken.broken_after, "recover", 2)
	_valid(healed, "rooted recovery")
	check(healed.balance_after == 5 and healed.reserve_after == 5 and healed.broken_after, "recovery subtracts D and preserves history")
	var unrooted := BalanceV09Equilibrium.transition(5, healed.balance_after, true, healed.broken_after, "unroot")
	_valid(unrooted, "unroot after break")
	check(unrooted.effective_max_after == 5 and unrooted.reserve_after == 5 and unrooted.balance_after == 0 and not unrooted.rooted_after and not unrooted.broken_after, "unroot after break does not halve again")

func _odd_and_repeated() -> void:
	var root_partial := BalanceV09Equilibrium.transition(5, 2, false, false, "root")
	_valid(root_partial, "partial root")
	check(root_partial.effective_max_after == 10 and root_partial.balance_after == 4 and root_partial.reserve_after == 6, "root doubles both disruption and reserve")
	var odd := BalanceV09Equilibrium.transition(5, 5, true, false, "unroot")
	_valid(odd, "odd reserve")
	check(odd.reserve_before == 5 and odd.reserve_after == 3 and odd.balance_after == 2, "prebreak odd reserve halves upward")
	var normal_break := BalanceV09Equilibrium.transition(5, 0, false, false, "impact", 5)
	_valid(normal_break, "normal break")
	check(normal_break.broke and not normal_break.broken_after and normal_break.reserve_after == 3 and normal_break.balance_after == 2, "normal B5 break resets to three reserve")
	var again := BalanceV09Equilibrium.transition(5, normal_break.balance_after, false, false, "impact", 3)
	_valid(again, "repeated normal break")
	check(again.broke and again.reserve_after == 3 and again.balance_after == 2, "normal break can repeat at its new threshold")
	var overshoot := BalanceV09Equilibrium.transition(5, 4, false, false, "impact", 100)
	check(overshoot.broke and overshoot.reserve_after == 3 and overshoot.balance_after == 2, "overshoot does not spill past break reset")
	var idle := BalanceV09Equilibrium.transition(5, 2, false, false, "impact", 0)
	check(not idle.broke and idle.balance_after == 2 and idle.reserve_after == 3, "impact zero is no-op")
	var reapply_broken := BalanceV09Equilibrium.transition(5, 7, true, true, "root")
	check(reapply_broken.broken_after and reapply_broken.balance_after == 7 and reapply_broken.reserve_after == 3, "reapply rooted state keeps break history")
	var no_unroot := BalanceV09Equilibrium.transition(5, 2, false, false, "unroot")
	check(no_unroot.balance_after == 2 and no_unroot.reserve_after == 3, "unroot without roots is no-op")

func _limits() -> void:
	var zero := BalanceV09Equilibrium.transition(0, 0, false, false, "impact", 10)
	_valid(zero, "zero maximum")
	check(not zero.broke and zero.balance_after == 0 and zero.reserve_after == 0, "zero B is immune to impact")
	check(BalanceV09Equilibrium.transition(5, 6, false, false, "recover", 1).reason == &"balance/invalid_equilibrium", "D above effective maximum rejects")
	check(BalanceV09Equilibrium.transition(5, 0, false, true, "impact", 1).reason == &"balance/invalid_equilibrium", "broken history without roots rejects")
	check(BalanceV09Equilibrium.transition(5, 0, false, false, "root", 1).reason == &"balance/invalid_equilibrium", "root with amount rejects")
	check(BalanceV09Equilibrium.transition(5, 0, false, false, "unknown").reason == &"balance/invalid_equilibrium", "unknown operation rejects")
	check(BalanceV09Equilibrium.transition(-1, 0, false, false, "impact", 1).reason == &"balance/invalid_equilibrium", "negative B rejects")
	var large: int = ArmorRuntime.MAX_EXACT_HP
	check(BalanceV09Equilibrium.transition(large, 0, false, false, "root").reason == &"balance/overflow", "root doubling overflow rejects")
	check(BalanceV09Equilibrium.transition(large, 0, true, false, "impact", 1).reason == &"balance/overflow", "rooted input maximum overflow rejects")
	check(BalanceV09Equilibrium.transition(5, 0, false, false, "impact", large + 1).reason == &"balance/overflow", "impact magnitude overflow rejects")

func run() -> void:
	_sequence()
	_odd_and_repeated()
	_limits()
	print("BALANCE V09 EQUILIBRIUM RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
