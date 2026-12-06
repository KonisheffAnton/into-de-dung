extends Command
class_name TrogScavengeCommand

var _actor_id: int
var _ability_id: StringName
var _revision: int

func _init(actor: int = 0, ability: StringName = &"", revision: int = 0) -> void:
	_actor_id = actor; _ability_id = ability; _revision = revision

func get_kind() -> StringName: return &"trog_scavenge"
func get_ability_id() -> StringName: return _ability_id
func copy_for_queue() -> Command: return TrogScavengeCommand.new(_actor_id, _ability_id, _revision)
func _values() -> Array: return [_actor_id, _ability_id, _revision]
func validate(context: ActionContext) -> StringName: return _prepare(context).get("reason", &"")

func _prepare(context: ActionContext) -> Dictionary:
	if context == null or context.get_state() == null or context.get_state().environment == null: return {"reason": &"trog/no_environment"}
	if _revision < 0 or _revision > ActionContext.MAX_ID - 2 or _revision != context.get_revision(): return {"reason": &"trog/stale_revision"}
	if _ability_id not in [TrogKit.DIG_BONES, TrogKit.DIG_CORPSES]: return {"reason": &"trog/unknown_ability"}
	var state := context.get_state()
	var board := state.get_board()
	if board == null: return {"reason": &"trog/invalid_state"}
	var actor := board.get_unit_by_id(_actor_id)
	if actor == null or not actor.is_alive() or not TrogKit.owns(actor): return {"reason": &"trog/not_owned"}
	if board.occupant_at(actor.cell) != actor or actor.action_resources == null or actor.armor == null: return {"reason": &"trog/invalid_actor"}
	var reason := ControlRules.action_reason(actor)
	if reason != &"": return {"reason": reason}
	if actor.action_resources.get_main_left() < 1: return {"reason": &"trog/insufficient_main"}
	var rules := context.get_move_rules()
	if rules == null or rules.validate() != &"" or not rules.allows(actor.id) or state.is_summon_pending(actor.id): return {"reason": &"trog/not_admitted"}
	if state.abilities != null and (state.abilities.stage != "active" or state.abilities.team != actor.faction): return {"reason": &"trog/wrong_turn"}
	if ItemSimulationSnapshot.capture(state, context.get_unsupported_runtime_ids()).code != ItemSnapshotResult.Code.OK or not TrogKit.armor_ready(state.get_owner(actor.id)): return {"reason": &"trog/invalid_state"}
	var bones := _ability_id == TrogKit.DIG_BONES
	var ids := TrogKit.remains(state, actor.cell, "bones" if bones else "fresh")
	if ids.is_empty(): return {"reason": &"trog/no_bones" if bones else &"trog/no_fresh_corpse"}
	var plan := TrogKit.bone_plan(state.get_owner(actor.id), ids.size()) if bones else {"tier": TrogKit.tier(actor), "cost": 1, "armor": TrogKit.current_armor(state.get_owner(actor.id))}
	if plan.is_empty(): return {"reason": &"trog/full_armor"}
	ids.resize(int(plan.cost))
	return {"reason": &"", "actor": actor, "ids": ids, "plan": plan}

func execute(context: ActionContext) -> CommandStepResult:
	var prepared := _prepare(context)
	if prepared.reason != &"": return CommandStepResult.faulted(prepared.reason)
	var state := context.get_state()
	var actor: UnitState = prepared.actor
	var owner := state.get_owner(actor.id)
	var bones := _ability_id == TrogKit.DIG_BONES
	var before_tier := TrogKit.tier(actor)
	var before_hp := actor.vitals.get_hp()
	var before_armor := TrogKit.current_armor(owner)
	var after_hp := before_hp if bones else minf(actor.get_stat(StatTypes.StatType.HP_MAX), before_hp + 5.0)
	var main_before := actor.action_resources.get_main_left()
	var seal := _values()
	# Вся плата и останки записаны до первого внешнего сигнала.
	if not actor.action_resources.try_spend_main(1): return CommandStepResult.faulted(&"trog/invalid_actor")
	for id: int in prepared.ids:
		if bones: state.environment.consume_corpse(id)
		else:
			for record: Dictionary in state.environment.corpses:
				if record.id == id:
					record.remains = "bones"; record.fresh_turns_left = 0; record.fresh_round_pending = false
	if not TrogKit.write_armor(owner, int(prepared.plan.tier), float(prepared.plan.armor)):
		var failed := CommandStepResult.faulted(&"trog/invalid_armor")
		failed.state_changed = true
		return failed
	actor.archetype_id = TrogKit.FORMS[int(prepared.plan.tier)]
	actor.debug_name = TrogKit.name_for_tier(int(prepared.plan.tier))
	actor.guard_stance = false
	actor.has_attacked = true
	var event := {"kind": &"trog_scavenged", "actor_unit_id": actor.id, "target_unit_id": actor.id,
		"ability_id": _ability_id, "cell": actor.cell, "corpse_ids": prepared.ids.duplicate(),
		"tier_before": before_tier, "tier_after": int(prepared.plan.tier), "main_before": main_before, "main_after": main_before - 1,
		"armor_before": before_armor, "armor_after": float(prepared.plan.armor), "hp_before": before_hp, "hp_after": after_hp}
	var result := CommandStepResult.applied([event], [], [], null, true)
	var captured := ItemSimulationSnapshot.capture(state, [])
	var guard := SpatialRules.capture_guard(context, [actor], [actor.cell], {actor.id: [StatTypes.StatType.HP_MAX]})
	if captured.code != ItemSnapshotResult.Code.OK or guard == null: return _fault(result)
	var expected := captured.snapshot.to_dict()
	var counters := context.simulation_counters()
	var admission := SummonAdmission.values(context)
	var rng := context.get_rng().to_dict().duplicate(true)
	var expected_unit: Dictionary = {}
	for row: Dictionary in expected.board_snapshot.board.units:
		if row.id == actor.id: expected_unit = row
	if expected_unit.is_empty(): return _fault(result)
	if before_tier != int(prepared.plan.tier):
		var values := {StatTypes.StatType.STRENGTH: TrogKit.damage(int(prepared.plan.tier)), StatTypes.StatType.WEAPON_DAMAGE: 0.0, StatTypes.StatType.ATTACK_RANGE: 1.0}
		for type: int in values:
			var copy := StatsBag.from_snapshot_dict(expected_unit.stats)
			copy.set_base_value(type as StatTypes.StatType, values[type])
			expected_unit.stats = copy.to_snapshot_dict()
			actor.stats.set_base_value(type as StatTypes.StatType, values[type])
			if not _checkpoint(context, state, expected, guard, counters, admission, rng, seal): return _fault(result)
	if after_hp > before_hp:
		expected_unit.vitals.hp = after_hp
		guard = guard.hit_hp_phase(actor.id, after_hp, false)
		var checkpoint := func() -> StringName:
			return &"" if _checkpoint(context, state, expected, guard, counters, admission, rng, seal) else &"trog/invalid_mutation"
		var mutation := actor.vitals.heal_checked(after_hp - before_hp, checkpoint)
		var source := DamageSource.new(&"creature", actor.id, actor.cell, actor.id, actor.id)
		result.events.append(ActionHpExecutor._draft(&"healed", actor.id, source, mutation.hp_before, mutation.hp_after, mutation.hp_after - mutation.hp_before, true, true))
		if mutation.reason != &"": return _fault(result)
	if before_armor != float(prepared.plan.armor):
		actor.armor.changed.emit(&"trog_scavenge", 0, before_armor, float(prepared.plan.armor))
	if not _checkpoint(context, state, expected, guard, counters, admission, rng, seal): return _fault(result)
	return result

func _checkpoint(context: ActionContext, state: ItemSimulationState, expected: Dictionary, guard: SpatialRules.Guard, counters: Dictionary, admission: Dictionary, rng: Dictionary, seal: Array) -> bool:
	if _values() != seal or context.get_state() != state or context.simulation_counters() != counters or SummonAdmission.values(context) != admission or context.get_rng().to_dict() != rng or not guard.check(context): return false
	var actual := ItemSimulationSnapshot.capture(state, [])
	return actual.code == ItemSnapshotResult.Code.OK and actual.snapshot.to_dict() == expected

static func _fault(result: CommandStepResult) -> CommandStepResult:
	result.status = CommandStepResult.FAULTED; result.reason = &"trog/invalid_mutation"
	return result

static func valid_draft(event: Dictionary) -> bool:
	if not ItemSimulationSnapshot._shape(event, {"kind": TYPE_STRING_NAME, "actor_unit_id": TYPE_INT, "target_unit_id": TYPE_INT, "ability_id": TYPE_STRING_NAME, "cell": TYPE_VECTOR2I, "corpse_ids": TYPE_ARRAY, "tier_before": TYPE_INT, "tier_after": TYPE_INT, "main_before": TYPE_INT, "main_after": TYPE_INT, "armor_before": TYPE_FLOAT, "armor_after": TYPE_FLOAT, "hp_before": TYPE_FLOAT, "hp_after": TYPE_FLOAT}): return false
	if event.kind != &"trog_scavenged" or event.actor_unit_id <= 0 or event.actor_unit_id >= ActionContext.MAX_ID or event.target_unit_id != event.actor_unit_id: return false
	if event.ability_id not in [TrogKit.DIG_BONES, TrogKit.DIG_CORPSES] or event.tier_before not in [0, 1, 2, 3] or event.tier_after < event.tier_before or event.tier_after > 3: return false
	if event.main_before < 1 or event.main_before > 4096 or event.main_after != event.main_before - 1: return false
	var ids: Array = event.corpse_ids
	if ids.is_empty() or ids.size() > 4: return false
	var last := 0
	for id: Variant in ids:
		if typeof(id) != TYPE_INT or id <= last or id >= ActionContext.MAX_ID: return false
		last = id
	for key: String in ["hp_before", "hp_after", "armor_before", "armor_after"]:
		if not CombatAmount.valid(event[key]): return false
	if event.hp_before <= 0.0 or event.hp_after < event.hp_before or event.hp_after > event.hp_before + 5.0 or event.armor_after < event.armor_before or event.armor_after > TrogKit.armor_max(event.tier_after): return false
	if event.ability_id == TrogKit.DIG_CORPSES:
		return ids.size() == 1 and event.tier_after == event.tier_before and event.armor_after == event.armor_before
	return event.hp_after == event.hp_before and ids.size() >= maxi(1, event.tier_after - event.tier_before) and ids.size() <= maxi(1, event.tier_after - event.tier_before + 1)
