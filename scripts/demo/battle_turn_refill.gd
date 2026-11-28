extends Command
class_name BattleTurnRefill

## Граница хода проходит через очередь, чтобы пополнение инвалидировало старые команды.
const BALANCE_RECOVERY: float = 1.0
var _ids: Array[int] = []
var _revision: int
var _faction: Faction.Type

func _init(ids: Array[int] = [], revision: int = 0, faction: Faction.Type = Faction.Type.PLAYER) -> void:
	_ids = ids.duplicate()
	_revision = revision
	_faction = faction

func get_kind() -> StringName: return &"battle_turn_refill"

func copy_for_queue() -> Command:
	return BattleTurnRefill.new(_ids, _revision, _faction)

func projected_effects(context: ActionContext) -> Dictionary:
	var effects := context.get_state().card_effects
	if effects == null: return {}
	var after := effects.to_dict()
	after.pending_revivals = after.pending_revivals.filter(func(id: int) -> bool: return not _ids.has(id))
	return after

func validate(context: ActionContext) -> StringName:
	if context == null or context.get_state() == null: return &"turn/closed"
	if context.get_revision() != _revision: return &"turn/stale_revision"
	if _ids.is_empty(): return &"turn/empty_team"
	if context.get_state().environment != null and ItemSimulationSnapshot.capture(context.get_state(), []).code != ItemSnapshotResult.Code.OK: return &"turn/invalid_environment"
	var seen: Dictionary = {}
	var move := context.get_move_rules()
	var attack := context.get_attack_rules()
	for id in _ids:
		var unit := context.get_state().get_board().get_unit_by_id(id)
		if unit == null or not unit.is_alive() or unit.faction != _faction or seen.has(id): return &"turn/invalid_unit"
		seen[id] = true
		if context.get_state().is_summon_pending(id):
			var admission := SummonAdmission.for_pending(move, attack, id, context.get_state())
			if admission.is_empty(): return &"summon/invalid_admission"
			move = admission["move"]
			attack = admission["attack"]
		# Проверяем всю команду до первой записи; плохой максимум не даёт частичный refill.
		var copy := UnitState.from_snapshot_dict(unit.to_snapshot_dict())
		if copy == null: return &"turn/invalid_unit"
		var reason := copy.try_refill_turn_resources()
		if reason != &"": return reason
	if _needs_recovery(context):
		if _recovery_guard(context) == null or ItemSimulationSnapshot.capture(context.get_state(), []).code != ItemSnapshotResult.Code.OK: return &"turn/invalid_recovery"
	return &""

func execute(context: ActionContext) -> CommandStepResult:
	var reason := validate(context)
	if reason != &"": return CommandStepResult.faulted(reason)
	var changed := false
	var perk_changes: Dictionary = {}
	# В старых боях без перков очередь не создаёт CombatPerkGuard и не принимает delta.
	var tracks_reactions := context.get_state().get_board().get_all_units().any(func(value: UnitState) -> bool: return value.combat_perks != null)
	for id in _ids:
		var unit := context.get_state().get_board().get_unit_by_id(id)
		reason = unit.try_refill_turn_resources()
		if reason != &"":
			var failure := CommandStepResult.faulted(reason)
			failure.state_changed = changed
			return failure
		changed = true
		unit.guard_stance = false
		if unit.armor != null and not unit.armor.raised_shield.is_empty():
			unit.armor.raised_shield = RaisedShield.expired(unit.armor.raised_shield)
		if unit.combat_perks != null:
			unit.combat_perks.movement_stopped = false
			if not unit.combat_perks.uses_bonus_actions:
				unit.combat_perks.reaction_left = 1 if MeleeThreat.has_reactions(unit) else 0
		# Дополнительные действия есть и у помощника без классовых перков.
		if tracks_reactions: perk_changes[id] = CombatPerkGuard.record(unit, unit.combat_perks)
		if context.get_state().is_summon_pending(id):
			var admission := SummonAdmission.for_pending(context.get_move_rules(), context.get_attack_rules(), id, context.get_state())
			context._move_rules = admission["move"]
			context._attack_rules = admission["attack"]
			if context.get_state().card_effects != null: context.get_state().card_effects.pending_revivals.erase(id)
			for record: Dictionary in context.get_state()._summons:
				if record["unit_id"] == id: record["pending"] = false
	var result := CommandStepResult.applied([], [], [], null, true)
	result.combat_perk_changes = perk_changes
	if _needs_recovery(context): _recover_balance(context, result)
	var first_team: int = context.get_state().abilities.first_team if context.get_state().abilities != null else int(Faction.Type.PLAYER)
	if result.status == CommandStepResult.APPLIED and int(_faction) == first_team and context.get_state().environment != null:
		context.get_state().environment.age_corpses()
	return result

func _needs_recovery(context: ActionContext) -> bool:
	for id: int in _ids:
		var unit := context.get_state().get_board().get_unit_by_id(id)
		if unit.rules_version == 9:
			if (unit.vitals.get_balance() > 0.0 and BalanceV09Recovery.amount(unit) > 0.0) or BalanceV09Recovery.hp_gain(unit) > 0.0: return true
		elif unit.vitals.get_balance() > 0.0: return true
	return false

func _recovery_guard(context: ActionContext) -> SpatialRules.Guard:
	var units: Array[UnitState] = []
	var stats: Dictionary = {}
	# Сигнал одного бойца не должен незаметно менять следующего получателя
	# восстановления, другие живые тела или состояние поля.
	for unit: UnitState in context.get_state().get_board().get_all_units():
		if not unit.is_alive(): continue
		if unit.stats == null: return null
		units.append(unit)
		stats[unit.id] = unit.stats._stats.keys()
	return SpatialRules.capture_guard(context, units, [], stats)

func _recover_balance(context: ActionContext, result: CommandStepResult) -> void:
	var guard := _recovery_guard(context)
	var snapshot := ItemSimulationSnapshot.capture(context.get_state(), [])
	if guard == null or snapshot.code != ItemSnapshotResult.Code.OK:
		result.status = CommandStepResult.FAULTED
		result.reason = &"turn/invalid_recovery"
		return
	var ids := _ids.duplicate()
	var faction := _faction
	var revision := _revision
	var counters := context.simulation_counters()
	var admission := SummonAdmission.values(context)
	var rng := context.get_rng()
	var rng_before := rng.to_dict().duplicate(true) if rng != null else {}
	var expected_values := snapshot.snapshot.to_dict()
	var item_refs := _item_refs(context.get_state())
	for id: int in ids:
		var unit: UnitState = guard.refs.participants[id].unit
		var before: float = guard.values.participants[id].balance
		var recovery := BalanceV09Recovery.amount(unit) if unit.rules_version == 9 else BALANCE_RECOVERY
		var after := maxf(0.0, before - recovery)
		if after != before:
			var expected := guard.balance_phase(id, after)
			for row: Dictionary in expected_values.board_snapshot.board.units:
				if int(row.id) == id: row.vitals.balance = after
			# Уменьшение накопленного нарушения не запускает новый пробой.
			unit.vitals.set_balance(after)
			if not _recovery_matches(context, expected, expected_values, ids, faction, revision, counters, admission, rng, rng_before, item_refs):
				result.status = CommandStepResult.FAULTED
				result.reason = &"turn/invalid_recovery"
				return
			guard = expected
		if unit.rules_version != 9: continue
		var gain := BalanceV09Recovery.hp_gain(unit)
		if gain <= 0.0: continue
		var hp_after: float = guard.values.participants[id].hp + gain
		var expected_hp := guard.hit_hp_phase(id, hp_after, false)
		for row: Dictionary in expected_values.board_snapshot.board.units:
			if int(row.id) == id: row.vitals.hp = hp_after
		# heal_checked пишет ровно рассчитанную прибавку и проверяет callback после сигнала.
		var checkpoint := func() -> StringName:
			return &"" if _recovery_matches(context, expected_hp, expected_values, ids, faction, revision, counters, admission, rng, rng_before, item_refs) else &"turn/invalid_recovery"
		var mutation := unit.vitals.heal_checked(gain, checkpoint)
		if mutation.reason != &"" or not mutation.hp_written:
			result.status = CommandStepResult.FAULTED
			result.reason = &"turn/invalid_recovery"
			return
		guard = expected_hp

func _recovery_matches(context: ActionContext, expected: SpatialRules.Guard, values: Dictionary, ids: Array[int], faction: Faction.Type, revision: int, counters: Dictionary, admission: Dictionary, rng: ActionRngPort, rng_before: Dictionary, item_refs: Array) -> bool:
	if _ids != ids or _faction != faction or _revision != revision or not expected.check(context) or context.simulation_counters() != counters or SummonAdmission.values(context) != admission or context.get_rng() != rng or (rng != null and rng.to_dict() != rng_before): return false
	# Полный снимок ловит предметы и прочие значения вне узкого spatial guard.
	var actual := ItemSimulationSnapshot.capture(context.get_state(), [])
	return actual.code == ItemSnapshotResult.Code.OK and actual.snapshot.to_dict() == values and _item_refs(context.get_state()) == item_refs

func _item_refs(state: ItemSimulationState) -> Array:
	var result: Array = []
	for owner: ItemOwnerState in state.get_owners():
		result.append([owner, owner._items.duplicate(), owner._definitions.duplicate()])
		for item: ItemInstance in owner._items.values():
			result.append([item, item._definition, item._effects.duplicate()])
	return result
