extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 CONTROL STATE: " + label)

func _vitals(maximum: float = 5.0) -> Vitals:
	var stats := StatsBag.from_base_values({StatTypes.StatType.HP_MAX: 10.0, StatTypes.StatType.BALANCE_MAX: maximum})
	return Vitals.new(stats)

func _ok(_stage: StringName) -> StringName:
	return &""

func _control_codec() -> void:
	var legacy := ControlState.new()
	var old := legacy.to_dict()
	check(old == {"schema_version": 1, "stunned_turns": 0, "entangled_turns": 0} and ControlState.valid(old), "false flag preserves exact legacy three-key DTO")
	var old_copy := ControlState.from_dict(old)
	check(old_copy != null and not old_copy.broken_while_entangled and old_copy.to_dict() == old, "legacy roundtrip defaults history false")
	legacy.entangled_turns = 1
	legacy.broken_while_entangled = true
	var marked := legacy.to_dict()
	var new_copy := ControlState.from_dict(marked)
	check(marked.size() == 4 and marked["broken_while_entangled"] == true and ControlState.valid(marked), "true history appears only as optional key")
	check(new_copy != null and new_copy.broken_while_entangled and new_copy.to_dict() == marked, "new history roundtrips")
	var bad := marked.duplicate(true)
	bad["broken_while_entangled"] = false
	check(not ControlState.valid(bad) and ControlState.from_dict(bad) == null, "explicit false optional key rejects")
	bad = marked.duplicate(true)
	bad["broken_while_entangled"] = 1
	check(not ControlState.valid(bad), "nonboolean history rejects")
	bad = marked.duplicate(true)
	bad["entangled_turns"] = 0
	check(not ControlState.valid(bad), "history without roots rejects")
	bad = marked.duplicate(true)
	bad["extra"] = true
	check(not ControlState.valid(bad), "unknown control field rejects")

func _impact() -> void:
	var normal := _vitals()
	var phases: Array[StringName] = []
	var checkpoint := func(stage: StringName) -> StringName:
		phases.append(stage)
		return &""
	var first := normal.add_spatial_impact(5.0, checkpoint, 1, true)
	check(first.reason == &"" and first.broke and first.balance_written and first.broken_emitted and first.balance_max == 5.0 and first.balance_after == 2.0 and normal.get_balance() == 2.0, "normal B5 break leaves D2")
	check(phases == [&"balance_written", &"balance_done"], "V09 impact retains checkpoint order")
	var rooted := _vitals()
	rooted.set_balance(6.0)
	var rooted_break := rooted.add_spatial_impact(4.0, Callable(self, "_ok"), 2, true)
	check(rooted_break.reason == &"" and rooted_break.broke and rooted_break.balance_max == 10.0 and rooted_break.balance_after == 7.0 and rooted.get_balance() == 7.0, "rooted B5 D6 impact4 breaks to D7")
	var repeated := rooted.add_spatial_impact(3.0, Callable(self, "_ok"), 2, true)
	check(repeated.reason == &"" and repeated.broke and repeated.balance_after == 7.0 and rooted.get_balance() == 7.0, "rooted threshold can break repeatedly without spill")
	var zero := _vitals(0.0)
	var zero_phases: Array[StringName] = []
	var zero_checkpoint := func(stage: StringName) -> StringName:
		zero_phases.append(stage)
		return &""
	var immune := zero.add_spatial_impact(10.0, zero_checkpoint, 1, true)
	check(immune.reason == &"" and not immune.broke and not immune.balance_written and zero.get_balance() == 0.0 and zero_phases == [&"balance_done"], "zero B is immune without write")
	var large := _vitals(float(ArmorRuntime.MAX_EXACT_HP))
	var overflow := large.add_spatial_impact(1.0, Callable(self, "_ok"), 2, true)
	check(overflow.reason == &"spatial/invalid_mutation" and not overflow.balance_written and large.get_balance() == 0.0, "rooted maximum overflow rejects before write")
	var fractional := normal.add_spatial_impact(0.5, Callable(self, "_ok"), 1, true)
	check(fractional.reason == &"spatial/invalid_mutation" and normal.get_balance() == 2.0, "fractional V09 impact rejects")

func _callback_boundaries() -> void:
	var unit := _vitals()
	var accepted := [true]
	var breaks := [0]
	unit.balance_changed.connect(func(_old: float, _new: float) -> void: accepted[0] = false)
	unit.balance_broken.connect(func() -> void: breaks[0] += 1)
	var checkpoint := func(stage: StringName) -> StringName:
		return &"test/callback" if stage == &"balance_written" and not accepted[0] else &""
	var fault := unit.add_spatial_impact(5.0, checkpoint, 1, true)
	check(fault.reason == &"test/callback" and fault.balance_written and fault.broke and not fault.broken_emitted and breaks[0] == 0 and unit.get_balance() == 2.0, "callback fault retains D prefix and aborts broken signal")
	var written := _vitals()
	var changed := [0]
	var mutate := func(_old: float, after: float) -> void:
		changed[0] += 1
		if after == 3.0: written.set_balance(4.0)
	written.balance_changed.connect(mutate)
	var write_checkpoint := func(stage: StringName) -> StringName:
		return &"test/callback" if stage == &"balance_written" and written.get_balance() != 3.0 else &""
	var receipt := written.write_balance_checked(3.0, write_checkpoint)
	check(receipt.reason == &"test/callback" and receipt.balance_written and receipt.balance_before == 0.0 and receipt.balance_after == 3.0 and written.get_balance() == 4.0 and changed[0] == 2, "checked write receipt records own prefix despite callback mutation")
	var invalid := written.write_balance_checked(1.5, Callable(self, "_ok"))
	check(invalid.reason == &"spatial/invalid_mutation" and not invalid.balance_written and written.get_balance() == 4.0, "checked write rejects fractional target")
	written.balance_changed.disconnect(mutate)

func run() -> void:
	_control_codec()
	_impact()
	_callback_boundaries()
	print("BALANCE V09 CONTROL STATE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
