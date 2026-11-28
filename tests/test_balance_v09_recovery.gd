extends SceneTree

const PlayerTurnFixture = preload("res://tests/fixtures/player_turn_fixture.gd")
const Forecast = preload("res://scripts/demo/turn_forecast.gd")

var passed: int = 0
var failed: int = 0
var callback_session: BattleCoreReactionsSession
var callback_other: UnitState
var callback_kind: StringName = &""

func _initialize() -> void: call_deferred("run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL BALANCE V09 RECOVERY: " + label)

func _mark(unit: UnitState, recovery: float, balance_max: float = 4.0, hp: float = 5.0, disruption: float = 2.0) -> void:
	unit.rules_version = 9
	unit.stats.set_base_value(StatTypes.StatType.HP_MAX, 10.0)
	unit.stats.set_base_value(StatTypes.StatType.BALANCE_MAX, balance_max)
	unit.stats.set_base_value(StatTypes.StatType.RECOVERY, recovery)
	# Исходный стенд уже содержит Путы; каждый сценарий задаёт контроль явно.
	unit.control.entangled_turns = 0
	unit.control.stunned_turns = 0
	unit.vitals.set_hp(hp)
	unit.vitals.set_balance(disruption)

func _snapshot(session: BattleCoreReactionsSession) -> Dictionary:
	var capture := ItemSimulationSnapshot.capture(session.state, [])
	return capture.snapshot.to_dict() if capture.code == ItemSnapshotResult.Code.OK else {}

func _turn_case(disruption: float) -> void:
	var session := PlayerTurnFixture.create()
	var target := session.units[1]
	_mark(target, 5.0, 4.0, 5.0, disruption)
	var before := _snapshot(session)
	var rng_before := session.context.get_rng().to_dict().duplicate(true)
	var counters_before := session.context.simulation_counters()
	var forecast := Forecast.build(session)
	check(forecast.status == ActionReceipt.APPLIED and not before.is_empty(), "forecast accepts marked unit")
	check(_snapshot(session) == before and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before, "forecast leaves live state unchanged")
	check(session.end_player_turn(), "actual player boundary succeeds")
	check(target.vitals.get_balance() == 0.0 and target.vitals.get_hp() == 6.0, "R5 B4 gives one HP with stored balance %.0f" % disruption)
	check(forecast.snapshot_after == _snapshot(session) and forecast.rng_after == session.context.get_rng().to_dict(), "forecast and actual boundary match")
	session.close()

func _direct_cases() -> void:
	var session := PlayerTurnFixture.create()
	var low := session.units[1]
	var capped := session.units[3]
	_mark(low, 4.0, 5.0, 5.0, 0.0)
	_mark(capped, 8.0, 4.0, 9.0, 2.0)
	var receipt := session._queue.submit(BattleTurnRefill.new([low.id, capped.id], session.context.get_revision(), Faction.Type.ENEMY), session.context)
	check(receipt.status == ActionReceipt.APPLIED and low.vitals.get_hp() == 5.0 and low.vitals.get_balance() == 0.0, "R <= B gives no HP at full reserve")
	check(capped.vitals.get_hp() == 10.0 and capped.vitals.get_balance() == 0.0, "HP gain caps at maximum")
	session.close()

	var roots := PlayerTurnFixture.create()
	var rooted := roots.units[1]
	_mark(rooted, 6.0, 5.0, 5.0, 2.0)
	rooted.control.entangled_turns = 1
	check(BalanceV09Recovery.maximum(rooted) == 10.0 and BalanceV09Recovery.hp_gain(rooted) == 0.0, "roots double effective B and inhibit R6 HP gain")
	var root_receipt := roots._queue.submit(BattleTurnRefill.new([rooted.id], roots.context.get_revision(), Faction.Type.ENEMY), roots.context)
	check(root_receipt.status == ActionReceipt.APPLIED and rooted.vitals.get_hp() == 5.0 and rooted.vitals.get_balance() == 0.0, "rooted unit recovers balance without HP")
	roots.close()

	var status := PlayerTurnFixture.create()
	var stunned := status.units[1]
	var frozen := status.units[3]
	_mark(stunned, 5.0)
	_mark(frozen, 5.0)
	stunned.control.stunned_turns = 1
	frozen.elemental.frozen_turns = 1
	var status_receipt := status._queue.submit(BattleTurnRefill.new([stunned.id, frozen.id], status.context.get_revision(), Faction.Type.ENEMY), status.context)
	check(status_receipt.status == ActionReceipt.APPLIED and stunned.vitals.get_hp() == 6.0 and frozen.vitals.get_hp() == 6.0, "stun and frozen do not block recovery")
	status.close()

	var death_case := PlayerTurnFixture.create()
	var dead := death_case.units[5]
	_mark(dead, 5.0)
	var death := death_case._queue.submit(DeathCommand.new(dead.id, DamageSource.new(&"test", 0, dead.cell)), death_case.context)
	check(death.status == ActionReceipt.APPLIED and not dead.is_alive(), "dead fixture uses death command")
	check(death_case.end_player_turn() and dead.vitals.get_hp() == 0.0 and dead.vitals.get_balance() == 2.0, "dead marked unit is excluded")
	death_case.close()

func _callback(_old: float, _new: float) -> void:
	if callback_kind == &"other_hp": callback_other.vitals.set_hp(2.0)
	elif callback_kind == &"other_stat": callback_other.stats.set_base_value(StatTypes.StatType.RECOVERY, 8.0)
	elif callback_kind == &"rng": callback_session.context.get_rng().next_int(&"combat", 17)
	elif callback_kind == &"rules": callback_other.rules_version = 0

func _callback_case(signal_name: StringName, kind: StringName) -> void:
	var session := PlayerTurnFixture.create()
	var first := session.units[1]
	var second := session.units[3]
	_mark(first, 5.0)
	_mark(second, 5.0)
	callback_session = session
	callback_other = second
	callback_kind = kind
	var callback := Callable(self, "_callback")
	first.vitals.connect(signal_name, callback)
	check(not session.end_player_turn() and session.phase == BattleTacticalSession.Phase.FAULTED and session.last_receipt.reason == &"turn/invalid_recovery", "callback %s on %s faults" % [kind, signal_name])
	check(second.vitals.get_balance() == 2.0, "later unit balance remains unwritten")
	check(second.vitals.get_hp() == (2.0 if kind == &"other_hp" else 5.0), "later unit HP has only callback mutation")
	check(first.vitals.get_hp() == (5.0 if signal_name == &"balance_changed" else 6.0), "only completed prefix persists")
	first.vitals.disconnect(signal_name, callback)
	callback_session = null
	callback_other = null
	callback_kind = &""
	session.close()

func _snapshot_rules() -> void:
	var session := PlayerTurnFixture.create()
	var unit := session.units[1]
	_mark(unit, 5.0)
	var original := unit.to_snapshot_dict()
	check(original.get("rules_version") == 9 and UnitState.from_snapshot_dict(original).rules_version == 9, "snapshot roundtrips marker")
	var full := _snapshot(session)
	check(not full.is_empty(), "board and item snapshot admit marker")
	for value: Variant in [9.0, 0, 10]:
		var bad: Dictionary = original.duplicate(true)
		bad["rules_version"] = value
		check(not UnitState.validate_snapshot_dict(bad), "reject nonexact rules version %s" % str(value))
	var absent: Dictionary = original.duplicate(true)
	absent.erase("rules_version")
	check(UnitState.from_snapshot_dict(absent) != null and UnitState.from_snapshot_dict(absent).rules_version == 0, "absent marker restores legacy")
	for broken: Variant in [-1.0, 1.5, INF]:
		var bad_stat: Dictionary = original.duplicate(true)
		for entry: Dictionary in bad_stat["stats"]["stats"]:
			if entry["stat_type"] == StatTypes.StatType.RECOVERY: entry["stat"]["base_value"] = broken
		check(not UnitState.validate_snapshot_dict(bad_stat), "reject invalid recovery %s" % str(broken))
	var missing: Dictionary = original.duplicate(true)
	missing["stats"]["stats"] = missing["stats"]["stats"].filter(func(entry: Dictionary) -> bool: return entry["stat_type"] != StatTypes.StatType.RECOVERY)
	check(not UnitState.validate_snapshot_dict(missing), "reject missing recovery")
	check(unit.to_dict().is_empty(), "plain codec refuses V09 unit")
	var plain_stats := StatsBag.from_base_values({StatTypes.StatType.HP_MAX: 10.0, StatTypes.StatType.MOVE_RANGE: 5.0})
	var plain_unit := UnitState.create(Faction.Type.PLAYER, Vector2i.ZERO, plain_stats)
	var plain := plain_unit.to_dict()
	check(not plain.is_empty() and UnitState.from_dict(plain) != null, "plain legacy codec still works")
	plain["rules_version"] = 9
	check(UnitState.from_dict(plain) == null, "plain codec refuses marker")
	unit.stats.set_base_value(StatTypes.StatType.RECOVERY, 1.5)
	var recovery_stat: Stat = unit.stats._stats[StatTypes.StatType.RECOVERY]
	var dirty_before := recovery_stat._cache_dirty
	check(unit.to_snapshot_dict().is_empty() and recovery_stat._cache_dirty == dirty_before, "rejected runtime snapshot does not warm live stat cache")
	unit.vitals.set_balance(0.0)
	unit.vitals.set_hp(10.0)
	var invalid_refill := session._queue.submit(BattleTurnRefill.new([unit.id], session.context.get_revision(), Faction.Type.ENEMY), session.context)
	check(invalid_refill.status == ActionReceipt.REJECTED and unit.vitals.get_balance() == 0.0 and unit.vitals.get_hp() == 10.0, "invalid recovery rejects admission even with no potential write")
	check(int(StatTypes.StatType.RECOVERY) == int(StatTypes.StatType.MASTERY) + 1 and StatTypes.to_display_name(StatTypes.StatType.RECOVERY) == "Восстановление", "serialized stat ID appended")
	session.close()

func run() -> void:
	_turn_case(2.0)
	_turn_case(0.0)
	_direct_cases()
	_callback_case(&"balance_changed", &"other_hp")
	_callback_case(&"balance_changed", &"other_stat")
	_callback_case(&"hp_changed", &"rng")
	_callback_case(&"hp_changed", &"rules")
	_snapshot_rules()
	print("BALANCE V09 RECOVERY RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
