extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 COVER: " + label)

func _validity() -> void:
	var base := BalanceV09Cover.make()
	check(BalanceV09Cover.valid(base) and base == {"schema_version": 1, "target_id": 0, "expires_turn": 0, "ready_turn": 0}, "make creates exact inactive state")
	check(not BalanceV09Cover.valid(null) and not BalanceV09Cover.valid([]) and not BalanceV09Cover.valid({}), "non-DTO variants reject")
	var missing := base.duplicate(true)
	missing.erase("target_id")
	var extra := base.duplicate(true)
	extra["extra"] = 1
	check(not BalanceV09Cover.valid(missing) and not BalanceV09Cover.valid(extra), "missing or extra field rejects")
	var wrong_type := base.duplicate(true)
	wrong_type["target_id"] = 1.0
	var named_keys: Dictionary = {}
	for key: String in base: named_keys[StringName(key)] = base[key]
	check(not BalanceV09Cover.valid(wrong_type) and not BalanceV09Cover.valid(named_keys), "field and key types are exact")
	var malformed: Array[Dictionary] = []
	for wrong: int in [-1, 1, 2, ArmorRuntime.MAX_EXACT_HP + 1]:
		var invalid_ready := base.duplicate(true)
		invalid_ready["ready_turn"] = wrong
		malformed.append(invalid_ready)
	var invalid_target := base.duplicate(true)
	invalid_target["target_id"] = ActionContext.MAX_ID
	malformed.append(invalid_target)
	var impossible := base.duplicate(true)
	impossible["expires_turn"] = 2
	malformed.append(impossible)
	impossible = {"schema_version": 1, "target_id": 7, "expires_turn": 0, "ready_turn": 0}
	malformed.append(impossible)
	impossible = {"schema_version": 1, "target_id": 7, "expires_turn": 2, "ready_turn": 2}
	malformed.append(impossible)
	impossible = {"schema_version": 1, "target_id": 7, "expires_turn": ArmorRuntime.MAX_EXACT_HP, "ready_turn": ArmorRuntime.MAX_EXACT_HP}
	malformed.append(impossible)
	for value: Dictionary in malformed:
		check(not BalanceV09Cover.valid(value), "invalid bound or impossible timing rejects")
	check(BalanceV09Cover.valid({"schema_version": 1, "target_id": ActionContext.MAX_ID - 1, "expires_turn": 2, "ready_turn": 3}), "highest positive target ID remains valid")

func _transitions() -> void:
	var base := BalanceV09Cover.make()
	var activated := BalanceV09Cover.activate(base, 17, 1)
	check(activated.get("reason", &"invalid") == &"" and activated["after"] == {"schema_version": 1, "target_id": 17, "expires_turn": 2, "ready_turn": 3}, "activation lasts to next own start and sets cooldown")
	check(base == BalanceV09Cover.make() and activated["after"] != base, "activation keeps input unchanged")
	var active: Dictionary = activated["after"]
	var early := BalanceV09Cover.expire(active, 1)
	check(early.get("reason", &"invalid") == &"" and early["after"] == active, "early incoming turn preserves active cover")
	var due := BalanceV09Cover.expire(active, 2)
	check(due.get("reason", &"invalid") == &"" and due["after"] == {"schema_version": 1, "target_id": 0, "expires_turn": 0, "ready_turn": 3}, "due expiry clears target and retains cooldown")
	check(BalanceV09Cover.activate(due["after"], 18, 2).get("reason") == &"balance/invalid_cover", "one-turn cooldown rejects early repeat")
	var next := BalanceV09Cover.activate(due["after"], 18, 3)
	check(next.get("reason", &"invalid") == &"" and next["after"]["expires_turn"] == 4 and next["after"]["ready_turn"] == 5, "ready serial permits new target")
	check(BalanceV09Cover.expire(due["after"], 3)["after"] == due["after"], "expiry of inactive cover is idempotent")
	var detached: Dictionary = early["after"]
	detached["target_id"] = 19
	check(active["target_id"] == 17 and due["after"]["target_id"] == 0 and base["target_id"] == 0, "all transition results are independent copies")

func _refusals_and_edges() -> void:
	var base := BalanceV09Cover.make()
	var baseline := base.duplicate(true)
	for bad_target: int in [0, -1, ActionContext.MAX_ID]:
		check(BalanceV09Cover.activate(base, bad_target, 1).get("reason") == &"balance/invalid_cover", "nonpositive or out-of-range target rejects")
	check(BalanceV09Cover.activate(base, 1, 0).get("reason") == &"balance/invalid_cover", "serial zero cannot activate")
	var active: Dictionary = BalanceV09Cover.activate(base, 1, 1)["after"]
	check(BalanceV09Cover.activate(active, 2, 3).get("reason") == &"balance/invalid_cover", "active cover cannot be replaced before expiry")
	check(BalanceV09Cover.expire(base, 0).get("reason") == &"balance/invalid_cover" and BalanceV09Cover.expire(base, ArmorRuntime.MAX_EXACT_HP + 1).get("reason") == &"balance/invalid_cover", "invalid incoming serial rejects")
	check(BalanceV09Cover.activate(base, 1, ArmorRuntime.MAX_EXACT_HP - 1).get("reason") == &"balance/overflow", "activation refuses serial plus two overflow")
	var edge := BalanceV09Cover.activate(base, 1, ArmorRuntime.MAX_EXACT_HP - 2)
	check(edge.get("reason", &"invalid") == &"" and edge["after"]["ready_turn"] == ArmorRuntime.MAX_EXACT_HP and BalanceV09Cover.valid(edge["after"]), "last safe activation serial is accepted")
	check(BalanceV09Cover.expire(edge["after"], ArmorRuntime.MAX_EXACT_HP)["after"]["target_id"] == 0, "maximum incoming serial expires boundary layer")
	check(base == baseline and active["target_id"] == 1, "refusals and boundary transitions do not mutate inputs")

func run() -> void:
	_validity()
	_transitions()
	_refusals_and_edges()
	print("BALANCE V09 COVER RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
