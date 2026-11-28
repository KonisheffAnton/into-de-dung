extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL CLASS V09 EFFECTS: " + label)


func _record(kind: String = "blind", caster: int = 1, team: int = 0, expiry: int = 2) -> Dictionary:
	return {"kind": kind, "caster_id": caster, "team": team, "expires_turn": expiry}


func _shapes_and_boundaries() -> void:
	check(ClassV09Effects.valid([]) and ClassV09Effects.clock_valid([], [0, 0]), "empty effects and setup clock are valid")
	check(ClassV09Effects.valid([_record(), _record()]), "duplicate casters and kinds are valid independent layers")
	check(not ClassV09Effects.valid({}) and not ClassV09Effects.valid([1]), "wrong collection or element type rejected")
	var extra := _record()
	extra["unknown"] = 1
	check(not ClassV09Effects.valid([extra]), "extra record key rejected")
	var missing := _record()
	missing.erase("team")
	check(not ClassV09Effects.valid([missing]), "missing record key rejected")
	for bad: Variant in [&"blind", "wet", 1]:
		var record := _record()
		record["kind"] = bad
		check(not ClassV09Effects.valid([record]), "invalid kind type or value: " + str(bad))
	for bad: Variant in [0, -1, 1.0, true, ActionContext.MAX_ID]:
		var record := _record()
		record["caster_id"] = bad
		check(not ClassV09Effects.valid([record]), "invalid caster id: " + str(bad))
	for bad: Variant in [-1, 2, 0.0, true]:
		var record := _record()
		record["team"] = bad
		check(not ClassV09Effects.valid([record]), "invalid team: " + str(bad))
	for bad: Variant in [0, 1, -1, 2.0, true, ActionContext.MAX_ID]:
		var record := _record()
		record["expires_turn"] = bad
		check(not ClassV09Effects.valid([record]), "invalid expiration serial: " + str(bad))
	check(ClassV09Effects.valid([_record("fortify", ActionContext.MAX_ID - 1, 1, ActionContext.MAX_ID - 1)]), "largest representable caster and expiry accepted")
	check(not ClassV09Effects.blinded([_record("wet")]) and ClassV09Effects.impact_reduction([_record("wet")]) == 0, "queries fail closed for malformed input")


func _append_and_expire() -> void:
	var original: Array[Dictionary] = [_record()]
	var first := ClassV09Effects.appended(original, "fortify", 2, 0, 1)
	check(first.get("reason") == &"" and ClassV09Effects.valid(first.get("after")) and original.size() == 1, "append retains input and produces valid independent layer")
	var second := ClassV09Effects.appended(first["after"], "fortify", 2, 0, 1)
	check(second.get("reason") == &"" and second["after"].size() == 3 and ClassV09Effects.blinded(second["after"]) and ClassV09Effects.impact_reduction(second["after"]) == 4, "overlapping Blind and two Fortify layers stack independently")
	var changed: Array = second["after"]
	changed[0]["kind"] = "fortify"
	check(original[0]["kind"] == "blind" and first["after"][0]["kind"] == "blind", "append deep-copies each existing record")
	var other_team := ClassV09Effects.appended(first["after"], "blind", 3, 1, 2)
	check(other_team.get("reason") == &"" and ClassV09Effects.clock_valid(other_team["after"], [1, 2]), "two teams' current layers match their own source serials")
	var expired_team0 := ClassV09Effects.expired(other_team["after"], 0, 2)
	check(expired_team0.get("reason") == &"" and expired_team0["after"] == [_record("blind", 3, 1, 3)], "incoming team zero expires only its due layers and retains other team order")
	var retained := ClassV09Effects.expired(other_team["after"], 1, 2)
	check(retained.get("reason") == &"" and retained["after"] == other_team["after"], "earlier incoming serial preserves all layers")
	var expired_team1 := ClassV09Effects.expired(expired_team0["after"], 1, 3)
	check(expired_team1.get("reason") == &"" and expired_team1["after"].is_empty(), "other team's own next start expires remaining Blind")
	var copied: Array = retained["after"]
	copied[0]["caster_id"] = 99
	check(other_team["after"][0]["caster_id"] == 1 and original[0]["caster_id"] == 1, "expire output never aliases input or original")
	var bad_append := ClassV09Effects.appended(original, "wet", 2, 0, 1)
	check(bad_append.get("reason") == &"class/invalid_effect" and not bad_append.has("after") and original == [_record()], "invalid append rejects without mutating input")
	check(ClassV09Effects.expired(original, 2, 2).get("reason") == &"class/invalid_effect" and original == [_record()], "invalid expiry team rejects without mutation")


func _limits_and_clock() -> void:
	var last := ClassV09Effects.appended([], "fortify", ActionContext.MAX_ID - 1, 1, ActionContext.MAX_ID - 2)
	check(last.get("reason") == &"" and last["after"][0]["expires_turn"] == ActionContext.MAX_ID - 1 and ClassV09Effects.clock_valid(last["after"], [0, ActionContext.MAX_ID - 2]), "last bounded source serial remains representable")
	check(ClassV09Effects.appended([], "fortify", 1, 0, ActionContext.MAX_ID - 1).get("reason") == &"class/effect_limit", "source serial overflow refuses append")
	check(ClassV09Effects.appended([], "fortify", 0, 0, 1).get("reason") == &"class/invalid_effect" and ClassV09Effects.appended([], "blind", 1, 0, 0).get("reason") == &"class/invalid_effect", "invalid caster and zero source serial rejected")
	var layers: Array[Dictionary] = []
	for index: int in ClassV09Effects.MAX_RECORDS: layers.append(_record("fortify", index + 1, 0, 2))
	check(ClassV09Effects.valid(layers) and ClassV09Effects.impact_reduction(layers) == 8192, "4096 Fortify layers yield bounded additive impact reduction")
	var refused := ClassV09Effects.appended(layers, "blind", 1, 0, 1)
	check(refused.get("reason") == &"class/effect_limit" and not refused.has("after") and layers.size() == ClassV09Effects.MAX_RECORDS, "capacity refusal preserves input")
	layers.append(_record())
	check(not ClassV09Effects.valid(layers) and ClassV09Effects.impact_reduction(layers) == 0 and not ClassV09Effects.blinded(layers), "oversize list and queries fail closed")
	var current: Array[Dictionary] = [_record("blind", 1, 0, 2), _record("fortify", 2, 1, 3)]
	check(ClassV09Effects.clock_valid(current, [1, 2]), "each layer uses its source team's current serial")
	check(not ClassV09Effects.clock_valid(current, [0, 2]) and not ClassV09Effects.clock_valid(current, [2, 2]) and not ClassV09Effects.clock_valid(current, [1, 3]), "missing, advanced or stale source clock rejected")
	for malformed: Variant in [[], [1], [1.0, 2], [true, 2], [-1, 2], [ActionContext.MAX_ID, 2], {"0": 1, "1": 2}]:
		check(not ClassV09Effects.clock_valid(current, malformed), "malformed clock rejected: " + str(malformed))
	check(ClassV09Effects.expired(current, 0, 0).get("reason") == &"class/invalid_effect" and ClassV09Effects.expired(current, 1, ActionContext.MAX_ID).get("reason") == &"class/invalid_effect", "invalid incoming serials reject expiration")


func run() -> void:
	_shapes_and_boundaries()
	_append_and_expire()
	_limits_and_clock()
	print("CLASS V09 EFFECTS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
