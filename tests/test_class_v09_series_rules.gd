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
		printerr("FAIL CLASS V09 SERIES RULES: " + label)


func _definitions() -> void:
	for id: StringName in [ClassV09Kit.SWEEP, ClassV09Kit.VOLLEY]:
		var definition := ClassV09Kit.definition(id)
		check(ClassV09Kit.is_series(id) and ClassV09Kit.is_attack(id) and definition != null and ClassV09Kit.valid_definition(definition), "series attack has a valid canonical definition: " + String(id))
		check(definition.profile == AttackRules.ARMOR_PROFILE and definition.critical_on_control and definition.damage_components.is_empty() and definition.cooldown_turns == 2, "series definition remains a physical CD2 class attack: " + String(id))
		check(ClassV09Catalog.class_of(ClassV09Kit.ability_id(id)) == (&"fighter" if id == ClassV09Kit.SWEEP else &"archer"), "series ability belongs to its class: " + String(id))
	check(ClassV09Kit.definition(ClassV09Kit.SWEEP).chain_push and not ClassV09Kit.definition(ClassV09Kit.VOLLEY).chain_push, "Sweep chains and Volley does not")
	check(not ClassV09Kit.is_series(ClassV09Kit.CRUSH) and not ClassV09Kit.is_series(&"unknown") and ClassV09Kit.definition(&"unknown") == null, "only the two selected attacks are series")
	check(ClassV09Kit.admission(null, null, ClassV09Kit.CRUSH, true) == &"class/invalid_series" and ClassV09Kit.admission(null, null, ClassV09Kit.SWEEP, true) == &"class/not_owned", "paid continuation gate refuses nonseries before ordinary ownership admission")
	check(ClassV09Kit.admission(null, null, &"unknown") == &"", "unrelated attack admission keeps legacy no-op behavior")


func _numbers() -> void:
	for id: StringName in [ClassV09Kit.CRUSH, ClassV09Kit.THROW, ClassV09Kit.LONG_SHOT, ClassV09Kit.PUSH_SHOT, ClassV09Kit.SWEEP, ClassV09Kit.VOLLEY]:
		check(ClassV09Kit.damage_modifier(id) == -2, "class physical skill subtracts two base damage: " + String(id))
	check(ClassV09Kit.damage_modifier(ClassV09Kit.FIRE_ARROW) == -1 and ClassV09Kit.damage_modifier(ClassV09Kit.POISON_BLADE) == 0, "existing Fire Arrow and Poison Blade modifiers remain unchanged")
	check(ClassV09Kit.reach(ClassV09Kit.SWEEP, 4.0) == 1.0 and ClassV09Kit.reach(ClassV09Kit.VOLLEY, 4.0) == 4.0, "Sweep is adjacent and Volley uses ordinary reach")
	check(ClassV09Kit.impact_override(ClassV09Kit.SWEEP, 7.0) == 1 and ClassV09Kit.impact_override(ClassV09Kit.VOLLEY, 7.0) == 0, "Sweep has fixed I1 and Volley has I0")
	check(ClassV09Kit.pushes_chain(ClassV09Kit.SWEEP) and not ClassV09Kit.pushes_chain(ClassV09Kit.VOLLEY), "Sweep uses the chain and Volley does not")
	check(ClassV09Kit.reach(ClassV09Kit.CRUSH, 4.0) == 1.0 and ClassV09Kit.reach(ClassV09Kit.THROW, 4.0) == 3.0 and ClassV09Kit.reach(ClassV09Kit.LONG_SHOT, 4.0) == 7.0 and ClassV09Kit.reach(ClassV09Kit.PUSH_SHOT, 4.0) == 4.0, "existing skill reaches remain unchanged")
	check(ClassV09Kit.impact_override(ClassV09Kit.CRUSH, 3.0) == 6 and ClassV09Kit.impact_override(ClassV09Kit.THROW, 3.0) == 0 and ClassV09Kit.impact_override(ClassV09Kit.PUSH_SHOT, 3.0) == 3 and ClassV09Kit.impact_override(ClassV09Kit.LONG_SHOT, 3.0) == -1, "existing impact overrides remain unchanged")


func run() -> void:
	_definitions()
	_numbers()
	print("CLASS V09 SERIES RULES RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
