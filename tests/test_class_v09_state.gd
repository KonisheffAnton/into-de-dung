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
		printerr("FAIL CLASS V09 STATE: " + label)


func _catalog_case(class_id: StringName, fixed_id: StringName, pool: Array[StringName], turns: Array[int]) -> void:
	check(ClassV09Catalog.fixed(class_id) == fixed_id, "fixed ability for " + String(class_id))
	var actual := ClassV09Catalog.random_pool(class_id)
	check(actual == pool and actual.size() == 3, "three ordered random abilities for " + String(class_id))
	check(ClassV09Catalog.class_of(fixed_id) == class_id, "fixed ability belongs to " + String(class_id))
	for index: int in pool.size():
		check(ClassV09Catalog.class_of(pool[index]) == class_id and ClassV09Catalog.cooldown(pool[index]) == turns[index], "random ability class and cooldown: " + String(pool[index]))
	var copy := ClassV09Catalog.random_pool(class_id)
	copy.clear()
	check(ClassV09Catalog.random_pool(class_id) == pool, "random pool copy is independent for " + String(class_id))


func _catalog() -> void:
	_catalog_case(&"shieldbearer", &"unit.raise_shields", [&"unit.cover", &"attack:v09_shield_bash", &"unit.fortify"], [1, 1, 2])
	_catalog_case(&"fighter", &"attack:warrior_cleave", [&"attack:warrior_kick", &"attack:v09_sweep", &"attack:v09_crush"], [0, 2, 1])
	_catalog_case(&"rogue", &"safe_retreat", [&"attack:v09_poison_blade", &"attack:v09_throw", &"unit.blind"], [1, 1, 2])
	_catalog_case(&"archer", &"unit.root_shot", [&"attack:v09_long_shot", &"attack:v09_push_shot", &"attack:v09_volley"], [1, 1, 2])
	_catalog_case(&"mage", &"attack:v09_fire_arrow", [&"unit.wet", &"unit.freeze", &"unit.armor_restore"], [0, 2, 2])
	for fixed_id: StringName in [&"unit.raise_shields", &"attack:warrior_cleave", &"safe_retreat", &"unit.root_shot", &"attack:v09_fire_arrow"]:
		check(ClassV09Catalog.cooldown(fixed_id) == (0 if fixed_id == &"safe_retreat" else 2 if fixed_id == &"unit.root_shot" else 1), "fixed cooldown: " + String(fixed_id))
	for old_id: StringName in [&"unit.raise_shields", &"unit.cover", &"attack:warrior_cleave", &"attack:warrior_kick", &"safe_retreat"]:
		check(ClassV09Catalog.is_legacy_runtime(old_id), "legacy runtime state: " + String(old_id))
	check(not ClassV09Catalog.is_legacy_runtime(&"attack:v09_fire_arrow") and not ClassV09Catalog.is_legacy_runtime(&"unit.root_shot"), "new cooldowns are not stored in old runtime")
	check(ClassV09Catalog.fixed(&"unknown") == &"" and ClassV09Catalog.random_pool(&"unknown").is_empty() and ClassV09Catalog.class_of(&"attack:unknown") == &"" and ClassV09Catalog.cooldown(&"attack:unknown") == -1, "unknown class and ability fail closed")
	check(ClassV09Catalog.managed_cooldowns(&"fighter", &"attack:v09_sweep") == [&"attack:v09_sweep"], "fighter manages selected new cooldown only")
	check(ClassV09Catalog.managed_cooldowns(&"archer", &"attack:v09_long_shot") == [&"attack:v09_long_shot", &"unit.root_shot"], "archer manages fixed and selected cooldown in sorted order")
	check(ClassV09Catalog.managed_cooldowns(&"shieldbearer", &"unit.cover").is_empty() and ClassV09Catalog.managed_cooldowns(&"rogue", &"safe_retreat").is_empty(), "legacy cooldowns are excluded and fixed cannot be selected")
	check(ClassV09Catalog.managed_cooldowns(&"fighter", &"unit.wet").is_empty() and ClassV09Catalog.managed_cooldowns(&"unknown", &"unit.wet").is_empty(), "cross-class cooldown selection fails closed")


func _state_shape_and_ownership() -> void:
	var shield := ClassV09State.make(&"shieldbearer", &"unit.cover")
	check(shield == {"random_active": "unit.cover", "ready_turns": {}} and ClassV09State.valid_for(&"shieldbearer", shield), "legacy-owned shield choice has exact empty ready map")
	check(ClassV09State.owns(shield, &"unit.raise_shields") and ClassV09State.owns(shield, &"unit.cover") and not ClassV09State.owns(shield, &"attack:v09_shield_bash"), "only fixed and selected random ability are owned")
	check(not ClassV09State.valid_for(&"fighter", shield), "cross-class state rejected")
	check(ClassV09State.make(&"fighter", &"attack:warrior_cleave").is_empty() and ClassV09State.make(&"fighter", &"unit.wet").is_empty() and ClassV09State.make(&"unknown", &"unit.wet").is_empty(), "fixed-as-random, cross-class and unknown choices rejected")
	var archer := ClassV09State.make(&"archer", &"attack:v09_long_shot")
	check(archer == {"random_active": "attack:v09_long_shot", "ready_turns": {"attack:v09_long_shot": 0, "unit.root_shot": 0}} and ClassV09State.valid(archer), "Archer has exactly two managed cooldowns")
	var another := ClassV09State.make(&"archer", &"attack:v09_long_shot")
	archer["ready_turns"]["unit.root_shot"] = 4
	check(another["ready_turns"]["unit.root_shot"] == 0, "separate states do not share nested ready map")
	var malformed := another.duplicate(true)
	malformed["unexpected"] = true
	check(not ClassV09State.valid(malformed), "outer extra key rejected")
	malformed = another.duplicate(true)
	malformed.erase("ready_turns")
	check(not ClassV09State.valid(malformed), "missing ready map rejected")
	malformed = another.duplicate(true)
	malformed["random_active"] = &"attack:v09_long_shot"
	check(not ClassV09State.valid(malformed), "StringName selection rejected; serialized selection is String")
	malformed = another.duplicate(true)
	malformed["random_active"] = "unit.root_shot"
	check(not ClassV09State.valid(malformed), "fixed ability cannot occupy random slot")
	malformed = another.duplicate(true)
	malformed["ready_turns"].erase("unit.root_shot")
	check(not ClassV09State.valid(malformed), "missing fixed cooldown rejected")
	malformed = another.duplicate(true)
	malformed["ready_turns"]["other"] = 0
	check(not ClassV09State.valid(malformed), "unowned cooldown rejected")
	malformed = another.duplicate(true)
	malformed["ready_turns"] = {&"unit.root_shot": 0, "attack:v09_long_shot": 0}
	check(not ClassV09State.valid(malformed), "StringName map key rejected")
	for invalid_ready: Variant in [-1, 0.0, true, ActionContext.MAX_ID]:
		malformed = another.duplicate(true)
		malformed["ready_turns"]["unit.root_shot"] = invalid_ready
		check(not ClassV09State.valid(malformed), "invalid ready serial rejected: " + str(invalid_ready))
	check(not ClassV09State.valid([]) and not ClassV09State.valid({}) and not ClassV09State.owns({}, &"unit.cover"), "non-state input fails closed")


func _payment() -> void:
	var fighter := ClassV09State.make(&"fighter", &"attack:v09_sweep")
	var paid := ClassV09State.paid(fighter, &"attack:v09_sweep", 1)
	check(ClassV09State.valid(paid) and paid["ready_turns"]["attack:v09_sweep"] == 4 and fighter["ready_turns"]["attack:v09_sweep"] == 0, "CD2 at own serial one skips two own serials without mutating input")
	check(ClassV09State.paid(paid, &"attack:v09_sweep", 2).is_empty() and ClassV09State.paid(paid, &"attack:v09_sweep", 3).is_empty(), "CD2 unavailable during cooldown")
	var later := ClassV09State.paid(paid, &"attack:v09_sweep", 4)
	check(later.get("ready_turns", {}).get("attack:v09_sweep", -1) == 7 and paid["ready_turns"]["attack:v09_sweep"] == 4, "CD2 available at ready serial, output copy independent")
	var mage := ClassV09State.make(&"mage", &"unit.wet")
	var fire := ClassV09State.paid(mage, &"attack:v09_fire_arrow", 1)
	check(fire.get("ready_turns", {}).get("attack:v09_fire_arrow", -1) == 3 and ClassV09State.paid(fire, &"attack:v09_fire_arrow", 2).is_empty(), "CD1 skips next own serial")
	check(ClassV09State.paid(fire, &"attack:v09_fire_arrow", 3).get("ready_turns", {}).get("attack:v09_fire_arrow", -1) == 5, "CD1 resumes at third own serial")
	var wet := ClassV09State.paid(mage, &"unit.wet", 1)
	check(wet == mage and ClassV09State.valid(wet), "cooldown-zero selected ability preserves state")
	wet["ready_turns"]["attack:v09_fire_arrow"] = 9
	check(mage["ready_turns"]["attack:v09_fire_arrow"] == 0, "cooldown-zero payment still returns an independent copy")
	var shield := ClassV09State.make(&"shieldbearer", &"unit.cover")
	check(ClassV09State.paid(shield, &"unit.cover", 1).is_empty() and ClassV09State.paid(shield, &"unit.raise_shields", 1).is_empty(), "legacy positive cooldowns remain with their existing runtime")
	var rogue := ClassV09State.make(&"rogue", &"unit.blind")
	check(ClassV09State.paid(rogue, &"safe_retreat", 1) == rogue, "legacy zero-cooldown fixed action can be paid without new state")
	check(ClassV09State.paid(fighter, &"attack:v09_crush", 1).is_empty() and ClassV09State.paid(fighter, &"attack:warrior_cleave", 1).is_empty(), "unselected random and legacy fixed cooldown are not managed")
	check(ClassV09State.paid(fighter, &"attack:v09_sweep", 0).is_empty() and ClassV09State.paid(fighter, &"attack:v09_sweep", ActionContext.MAX_ID).is_empty(), "invalid serials rejected")
	var last := ClassV09State.paid(fighter, &"attack:v09_sweep", ActionContext.MAX_ID - 4)
	check(last.get("ready_turns", {}).get("attack:v09_sweep", -1) == ActionContext.MAX_ID - 1 and ClassV09State.valid(last), "last bounded CD2 payment remains representable")
	check(ClassV09State.paid(fighter, &"attack:v09_sweep", ActionContext.MAX_ID - 3).is_empty(), "CD2 overflow boundary rejected")


func run() -> void:
	_catalog()
	_state_shape_and_ownership()
	_payment()
	print("CLASS V09 STATE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
