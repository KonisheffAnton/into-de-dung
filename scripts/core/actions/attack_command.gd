extends Command
class_name AttackCommand

const MAX_ID: int = 9223372036854775807

var _actor_unit_id: int
var _target_unit_id: int
var _expected_actor_cell: Vector2i
var _expected_target_cell: Vector2i
var _attack_definition_id: StringName
var _expected_revision: int
var _reaction: bool = false
var _counter: bool = false
var _extra_attack: bool = false
var _series_targets: Array[int] = []
var _series_cells: Array[Vector2i] = []
var _series_followup: bool = false
var _application_group: int = 0

static func series(actor: UnitState, targets: Array[UnitState], definition_id: StringName, revision: int) -> AttackCommand:
	var first: UnitState = targets[0] if not targets.is_empty() else null
	var result := AttackCommand.new(actor.id if actor != null else 0, first.id if first != null else 0, actor.cell if actor != null else Vector2i.ZERO, first.cell if first != null else Vector2i.ZERO, definition_id, revision)
	for target: UnitState in targets:
		result._series_targets.append(target.id if target != null else 0)
		result._series_cells.append(target.cell if target != null else Vector2i.ZERO)
	return result

func is_series_followup() -> bool: return _series_followup

func get_series_target_ids() -> Array[int]:
	var result: Array[int] = _series_targets.duplicate()
	if result.is_empty(): result.append(_target_unit_id)
	return result

func series_followup(context: ActionContext, target_id: int, application_group: int = 0) -> AttackCommand:
	var next := copy_for_queue() as AttackCommand
	var board := context.get_state().get_board()
	next._series_followup = true
	next._target_unit_id = target_id
	next._expected_actor_cell = board.get_unit_by_id(_actor_unit_id).cell
	next._expected_target_cell = board.get_unit_by_id(target_id).cell
	next._expected_revision = context.get_revision()
	next._application_group = application_group
	return next

static func equipment_followup(actor: UnitState, target: UnitState, definition_id: StringName, revision: int, application_group: int = 0) -> AttackCommand:
	var result := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, definition_id, revision)
	result._extra_attack = true
	result._application_group = application_group
	return result

func is_equipment_followup() -> bool: return _extra_attack

static func equipment_attack_count(context: ActionContext, actor_id: int, definition_id: StringName) -> int:
	if context == null or context.get_state() == null or context.get_attack_rules() == null: return 0
	var state := context.get_state()
	var owner := state.get_owner(actor_id)
	var definition := context.get_attack_rules().get_definition(definition_id)
	if owner == null or definition == null or definition.profile != AttackRules.ARMOR_PROFILE or definition.reaction_strike: return 0
	var catalog: Dictionary = state.abilities.to_dict() if state.abilities != null else {"catalog": []}
	if String(definition_id) != MageDeckRules.default_attack_id(actor_id, catalog): return 0
	return owner.equipment_perk_count(&"extra_attack")

static func opportunity(actor: UnitState, target: UnitState, revision: int) -> AttackCommand:
	var result := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, &"opportunity_strike", revision)
	result._reaction = true
	return result

static func counterattack(actor: UnitState, target: UnitState, revision: int) -> AttackCommand:
	var result := AttackCommand.new(actor.id, target.id, actor.cell, target.cell, &"counter_strike", revision)
	result._reaction = true
	result._counter = true
	return result

func is_reaction() -> bool: return _reaction

func _init(actor_unit_id: int = 0, target_unit_id: int = 0, expected_actor_cell: Vector2i = Vector2i.ZERO, expected_target_cell: Vector2i = Vector2i.ZERO, attack_definition_id: StringName = &"", expected_revision: int = 0) -> void:
	_actor_unit_id = actor_unit_id
	_target_unit_id = target_unit_id
	_expected_actor_cell = expected_actor_cell
	_expected_target_cell = expected_target_cell
	_attack_definition_id = attack_definition_id
	_expected_revision = expected_revision

func get_kind() -> StringName:
	if _counter: return &"counterattack"
	return &"opportunity_attack" if _reaction else &"attack"

func copy_for_queue() -> Command:
	var result := AttackCommand.new(_actor_unit_id, _target_unit_id, _expected_actor_cell, _expected_target_cell, _attack_definition_id, _expected_revision)
	result._reaction = _reaction
	result._counter = _counter
	result._extra_attack = _extra_attack
	result._series_targets = _series_targets.duplicate()
	result._series_cells = _series_cells.duplicate()
	result._series_followup = _series_followup
	result._application_group = _application_group
	return result

func get_actor_unit_id() -> int: return _actor_unit_id
func get_target_unit_id() -> int: return _target_unit_id
func get_expected_actor_cell() -> Vector2i: return _expected_actor_cell
func get_expected_target_cell() -> Vector2i: return _expected_target_cell
func get_attack_definition_id() -> StringName: return _attack_definition_id
func get_expected_revision() -> int: return _expected_revision

func validate(context: ActionContext) -> StringName:
	return _prepare(context).get("reason", &"")

func execute(context: ActionContext) -> CommandStepResult:
	var prepared := _prepare(context)
	if prepared.get("reason", &"") != &"":
		return CommandStepResult.faulted(&"attack/invalid_runtime")
	var actor: UnitState = prepared["actor"]
	var resources: ActionResources = prepared["resources"]
	var main_before := resources.get_main_left()
	var kick := _attack_definition_id == WarriorKit.KICK
	var v09_kick := kick and actor.rules_version == 9
	var main_cost := 0 if _reaction or _extra_attack or _series_followup or kick else 1
	var bonus_before := resources.get_bonus_left()
	var main_after := main_before - main_cost
	var target: UnitState = prepared["target"]
	var cover: UnitState = prepared.get("cover")
	var binding: BalancePushRules.Binding = prepared.get("p07_binding")
	var changes: Dictionary = {}
	var stopped: CombatPerksState = target.combat_perks
	var reaction_events: Array[Dictionary] = []
	var warrior_after: Dictionary = {}
	var kick_after: Dictionary = {}
	var class_after: Dictionary = {}
	if ClassV09Kit.is_attack(_attack_definition_id) and not _series_followup:
		class_after = actor.combat_perks.to_dict()
		class_after.class_v09 = ClassV09State.paid(class_after.class_v09, ClassV09Kit.ability_id(_attack_definition_id), context.get_state().abilities.serials[actor.faction])
		binding.spatial_guard = binding.spatial_guard.perks_phase(actor.id, actor.combat_perks, class_after)
	if v09_kick:
		kick_after = actor.combat_perks.to_dict()
		kick_after.kick_v09.used_serial = context.get_state().abilities.serials[actor.faction]
		binding.spatial_guard = binding.spatial_guard.perks_phase(actor.id, actor.combat_perks, kick_after)
	if _attack_definition_id == WarriorKit.CLEAVE:
		warrior_after = actor.combat_perks.to_dict()
		warrior_after.warrior.ready_turn = context.get_state().abilities.serials[actor.faction] + 2
		binding.spatial_guard = binding.spatial_guard.perks_phase(actor.id, actor.combat_perks, warrior_after)
	if _reaction:
		binding.spatial_guard = _reaction_payment_phase(binding.spatial_guard, actor)
		if not _counter:
			if stopped == null: stopped = CombatPerksState.new()
			var target_value := stopped.to_dict()
			target_value["movement_stopped"] = true
			binding.spatial_guard = binding.spatial_guard.perks_phase(target.id, stopped, target_value)
		reaction_events.append(_reaction_event(actor, target.id, CombatPerksState.Mode.COUNTERATTACK if _counter else CombatPerksState.Mode.OPPORTUNIST))
	if cover != null:
		binding.spatial_guard = _reaction_payment_phase(binding.spatial_guard, cover)
		reaction_events.append(_reaction_event(cover, target.id, CombatPerksState.Mode.COVER))
	# Готовим весь child до единственной мутации: между оплатой и Hit новых данных уже нет.
	var attack_kind: StringName = &"counterattacked" if _counter else (&"opportunity_attacked" if _reaction else &"attacked")
	var event := {"kind": attack_kind, "actor_unit_id": actor.id, "target_unit_id": target.id, "attack_definition_id": _attack_definition_id, "actor_cell": actor.cell, "target_cell": target.cell, "main_cost": main_cost, "main_before": main_before, "main_after": main_after}
	if _extra_attack: event["extra_attack"] = true
	if ClassV09Kit.is_series(_attack_definition_id):
		event["series_targets"] = get_series_target_ids()
		event["series_index"] = 1 if _series_followup else 0
	if v09_kick:
		event.merge({"move_cost": 2.0, "move_before": actor.move_points_left, "move_after": actor.move_points_left - 2.0, "kick_used_serial": kick_after.kick_v09.used_serial})
	elif kick: event.merge({"bonus_cost": 1, "bonus_before": bonus_before, "bonus_after": bonus_before - 1})
	if not warrior_after.is_empty(): event["warrior_ready_turn"] = warrior_after.warrior.ready_turn
	if not class_after.is_empty(): event["class_ready_turn"] = class_after.class_v09.ready_turns[String(ClassV09Kit.ability_id(_attack_definition_id))]
	if prepared.has("modifiers"): event["modifiers"] = prepared["modifiers"]
	var hit := AttackHitCommand.new(prepared["request"] as DamageRequest, actor, target, resources, actor.cell, target.cell, main_after, binding)
	hit.bind_bleeding(prepared.get("bleeding_policy", &""), _attack_definition_id)
	hit.bind_entangle(prepared.get("entangle_on_physical_hp", false))
	hit.bind_stun(prepared.get("stun_on_physical_hp", false))
	hit.bind_artifacts(prepared.get("artifact_values", {}), prepared.get("artifact_freeze_gate", false))
	hit.bind_class_effect(ClassV09Kit.has_hit_effect(_attack_definition_id))
	if main_cost > 0 and not resources.try_spend_main(main_cost):
		return CommandStepResult.faulted(&"attack/invalid_runtime")
	if v09_kick:
		actor.spend_move_points(2.0)
		actor.combat_perks.kick_v09 = kick_after.kick_v09.duplicate(true)
	elif kick and not resources.try_spend_bonus(1): return CommandStepResult.faulted(&"attack/invalid_runtime")
	if kick: changes[actor.id] = CombatPerkGuard.record(actor, actor.combat_perks)
	if not warrior_after.is_empty():
		actor.combat_perks.warrior = warrior_after.warrior.duplicate(true)
		changes[actor.id] = CombatPerkGuard.record(actor, actor.combat_perks)
	if not class_after.is_empty():
		actor.combat_perks.class_v09 = class_after.class_v09.duplicate(true)
		changes[actor.id] = CombatPerkGuard.record(actor, actor.combat_perks)
	if _reaction:
		_spend_reaction(actor)
		changes[actor.id] = CombatPerkGuard.record(actor, actor.combat_perks)
		if not _counter:
			target.combat_perks = stopped
			stopped.movement_stopped = true
			changes[target.id] = CombatPerkGuard.record(target, stopped)
	else:
		actor.has_attacked = true
		actor.guard_stance = false
	if cover != null:
		_spend_reaction(cover)
		changes[cover.id] = CombatPerkGuard.record(cover, cover.combat_perks)
	var events: Array[Dictionary] = [event]
	events.append_array(reaction_events)
	var result := CommandStepResult.applied(events, [hit], [], null, true)
	result.combat_perk_changes = changes
	return result

static func _reaction_payment_phase(guard: SpatialRules.Guard, unit: UnitState) -> SpatialRules.Guard:
	if unit.rules_version == 9: return guard.debit(unit.id, 0, 2.0)
	if unit.combat_perks.uses_bonus_actions: return guard.debit(unit.id, 0, 0.0, 1)
	var value := unit.combat_perks.to_dict()
	value["reaction_left"] = 0
	return guard.perks_phase(unit.id, unit.combat_perks, value)

static func _spend_reaction(unit: UnitState) -> void:
	# Полная подготовка уже проверила оба плательщика; до hit нет callbacks.
	if unit.rules_version == 9:
		unit.spend_move_points(2.0)
	elif unit.combat_perks.uses_bonus_actions:
		unit.action_resources.try_spend_bonus(1)
	else:
		unit.combat_perks.reaction_left = 0

static func _reaction_event(actor: UnitState, target_id: int, mode: int) -> Dictionary:
	if actor.rules_version == 9:
		return {"kind": &"reaction_v09_used", "actor_unit_id": actor.id, "target_unit_id": target_id, "mode": mode, "move_before": actor.move_points_left, "move_after": actor.move_points_left - 2.0}
	var event := {"kind": &"reaction_used", "actor_unit_id": actor.id, "target_unit_id": target_id, "mode": mode}
	if actor.combat_perks.uses_bonus_actions:
		var before := actor.action_resources.get_bonus_left()
		event.merge({"bonus_before": before, "bonus_after": before - 1, "bonus_cost": 1})
	else:
		event.merge({"charge_before": 1, "charge_after": 0})
	return event

func _prepare(context: ActionContext, series_probe: bool = false) -> Dictionary:
	var result: Dictionary = {"reason": &""}
	if _actor_unit_id <= 0 or _actor_unit_id >= MAX_ID:
		result["reason"] = &"attack/invalid_actor_id"; return result
	if _target_unit_id <= 0 or _target_unit_id >= MAX_ID:
		result["reason"] = &"attack/invalid_target_id"; return result
	if _actor_unit_id == _target_unit_id:
		result["reason"] = &"attack/self_target"; return result
	if _attack_definition_id == &"" or String(_attack_definition_id).to_utf8_buffer().size() > AttackRules.MAX_DEFINITION_ID_BYTES:
		result["reason"] = &"attack/invalid_definition_id"; return result
	if _expected_revision < 0 or _expected_revision > MAX_ID - 2:
		result["reason"] = &"attack/invalid_revision"; return result
	if context == null or context.get_state() == null or context.get_state().get_board() == null:
		result["reason"] = &"attack/invalid_runtime"; return result
	var rules := context.get_attack_rules()
	if rules == null:
		result["reason"] = &"attack/rules_missing"; return result
	if rules.validate() != &"":
		result["reason"] = &"attack/invalid_rules"; return result
	var definition := rules.get_definition(_attack_definition_id)
	if definition == null:
		result["reason"] = &"attack/unknown_definition"; return result
	if definition.reaction_strike != _reaction or (_counter and not _reaction):
		result["reason"] = &"reaction/internal_definition"; return result
	if _extra_attack and (_reaction or equipment_attack_count(context, _actor_unit_id, _attack_definition_id) == 0):
		result["reason"] = &"attack/equipment_perk_required"; return result
	if (_series_followup or not _series_targets.is_empty() or not _series_cells.is_empty()) and (not ClassV09Kit.is_series(_attack_definition_id) or _reaction or _extra_attack): return {"reason": &"class/invalid_series"}
	if _series_followup and (_series_targets.size() != 2 or _target_unit_id != _series_targets[1]): return {"reason": &"class/invalid_series"}
	if _application_group != 0 and (not (_extra_attack or _series_followup) or _application_group < 1 or _application_group >= context._next_command_seq or context._current_root_id < 1): return {"reason": &"attack/invalid_group"}
	var state := context.get_state()
	var board := state.get_board()
	var armor_profile := definition.profile == AttackRules.ARMOR_PROFILE
	var spatial := definition.profile in [AttackRules.SPATIAL_PROFILE, AttackRules.ARMOR_PROFILE]
	if not spatial and board.has_half_heights():
		result["reason"] = &"attack/height_units_unsupported"; return result
	var actor := board.get_unit_by_id(_actor_unit_id)
	if actor == null:
		result["reason"] = &"attack/missing_actor"; return result
	if actor.id != _actor_unit_id:
		result["reason"] = &"attack/invalid_runtime"; return result
	if actor.rules_version == 9 and (_extra_attack or _series_followup) and _application_group == 0: return {"reason": &"attack/invalid_group"}
	# Реакция V9 наносит только A: legacy-политика раны из определения не наследуется.
	var bleeding_policy: StringName = &"" if actor.rules_version == 9 and _reaction else definition.bleeding_policy
	if not actor.is_alive():
		result["reason"] = &"attack/dead_actor"; return result
	var warrior_reason := WarriorKit.admission(context, actor, _attack_definition_id)
	if warrior_reason != &"": return {"reason": warrior_reason}
	var class_reason := ClassV09Kit.admission(context, actor, _attack_definition_id, _series_followup)
	if class_reason != &"": return {"reason": class_reason}
	var shield_base := -1
	if _attack_definition_id == ClassV09Kit.SHIELD_BASH:
		var shield := ClassV09EquipmentRuntime.shield(state.get_owner(actor.id))
		if shield.reason != &"": return shield
		if shield.remaining == 0: return {"reason": &"class/shield_broken"}
		shield_base = int(shield.maximum)
	var kick := _attack_definition_id == WarriorKit.KICK
	var control_reason := ControlRules.action_reason(actor)
	if control_reason != &"": result["reason"] = control_reason; return result
	var target := board.get_unit_by_id(_target_unit_id)
	if target == null:
		result["reason"] = &"attack/missing_target"; return result
	if target.id != _target_unit_id:
		result["reason"] = &"attack/invalid_runtime"; return result
	if not target.is_alive():
		result["reason"] = &"attack/dead_target"; return result
	if ClassV09Kit.has_hit_effect(_attack_definition_id) and not ElementalRules.valid_unit(target): return {"reason": &"class/invalid_target"}
	if actor.rules_version == 9 or target.rules_version == 9:
		if actor.rules_version != target.rules_version: return {"reason": &"balance/mixed_rules"}
		if not armor_profile: return {"reason": &"balance/armor_required"}
	if not spatial and (actor.control != null or target.control != null):
		result["reason"] = &"control/spatial_required"; return result
	if target.control != null and (target.control.get_script() != ControlState or not ControlState.valid(target.control.to_dict())):
		result["reason"] = &"control/invalid_state"; return result
	if definition.stun_on_physical_hp and not ControlRules.has_stunning_strike(actor):
		result["reason"] = &"perks/stunning_strike_required"; return result
	if (definition.entangle_on_physical_hp or definition.stun_on_physical_hp) and target.control == null:
		result["reason"] = &"control/capability_required"; return result
	if armor_profile and (actor.armor == null or target.armor == null):
		result["reason"] = &"armor/capability_required"; return result
	if bleeding_policy != &"" and (target.bleeding == null or not BleedingState.valid(target.bleeding.to_dict())):
		result["reason"] = &"bleeding/capability_required"; return result
	if not armor_profile and (actor.armor != null or target.armor != null):
		result["reason"] = &"armor/legacy_unsupported"; return result
	if actor.get_script() != UnitState or target.get_script() != UnitState or actor.stats == null or target.stats == null or actor.vitals == null or target.vitals == null or actor.stats.get_script() != StatsBag or target.stats.get_script() != StatsBag or actor.vitals.get_script() != Vitals or target.vitals.get_script() != Vitals or actor.vitals._stats != actor.stats or target.vitals._stats != target.stats or state.get_owner(actor.id) == null or state.get_owner(target.id) == null or state.get_owner(actor.id).get_owner() != actor or state.get_owner(target.id).get_owner() != target:
		result["reason"] = &"attack/invalid_runtime"; return result
	if not _reaction and _expected_revision != context.get_revision():
		result["reason"] = &"attack/stale_revision"; return result
	if _expected_actor_cell != actor.cell:
		result["reason"] = &"attack/actor_cell_mismatch"; return result
	if _expected_target_cell != target.cell:
		result["reason"] = &"attack/target_cell_mismatch"; return result
	if board.occupant_at(actor.cell) != actor:
		result["reason"] = &"attack/actor_not_placed"; return result
	if board.occupant_at(target.cell) != target:
		result["reason"] = &"attack/target_not_placed"; return result
	if not rules.allows(actor.id, target.id):
		result["reason"] = &"attack/not_admitted"; return result
	if _reaction:
		var mode: int = CombatPerksState.Mode.COUNTERATTACK if _counter else CombatPerksState.Mode.OPPORTUNIST
		var reaction_id: StringName = &"counter_strike" if _counter else &"opportunity_strike"
		if _attack_definition_id != reaction_id or not MeleeThreat.reaction_ready(context, actor, mode) or not MeleeThreat.threatens(context, actor, target):
			result["reason"] = &"reaction/not_eligible"; return result
	var resources := actor.action_resources
	if resources == null:
		result["reason"] = &"attack/resources_missing"; return result
	if resources.get_script() != ActionResources or resources.validate(actor.id) != &"":
		result["reason"] = &"attack/invalid_resources"; return result
	for stat_type in [StatTypes.StatType.MAIN_ACTIONS_MAX, StatTypes.StatType.BONUS_ACTIONS_MAX, StatTypes.StatType.WEAPON_DAMAGE, StatTypes.StatType.ATTACK_RANGE]:
		if not actor.stats.has_stat(stat_type):
			result["reason"] = &"attack/missing_stat"; return result
	var actor_copy := StatsBag.from_snapshot_dict(actor.stats.to_snapshot_dict())
	var target_copy := StatsBag.from_snapshot_dict(target.stats.to_snapshot_dict())
	if actor_copy == null or target_copy == null:
		result["reason"] = &"attack/invalid_stat"; return result
	# Старый снимок без нового stat означает ноль; чтение клона не трогает live cache.
	var piercing := actor_copy.get_value(StatTypes.StatType.PHYSICAL_PIERCING_PERCENT)
	if not is_finite(piercing) or piercing != floorf(piercing) or piercing < 0.0 or piercing > 100.0:
		result["reason"] = &"attack/invalid_piercing"; return result
	if piercing != 0.0 and not armor_profile:
		result["reason"] = &"attack/piercing_requires_armor"; return result
	var main_max := actor_copy.get_value(StatTypes.StatType.MAIN_ACTIONS_MAX)
	var bonus_max := actor_copy.get_value(StatTypes.StatType.BONUS_ACTIONS_MAX)
	var weapon := actor_copy.get_value(StatTypes.StatType.WEAPON_DAMAGE)
	if not _valid_maximum(main_max) or not _valid_maximum(bonus_max) or not is_finite(weapon):
		result["reason"] = &"attack/invalid_stat"; return result
	var reach := actor_copy.get_value(StatTypes.StatType.ATTACK_RANGE)
	if WarriorKit.is_skill(_attack_definition_id): reach = 1.0
	if ClassV09Kit.is_attack(_attack_definition_id): reach = ClassV09Kit.reach(_attack_definition_id, reach)
	if actor.rules_version == 9 and _reaction and not _counter: reach = minf(reach, 1.0)
	var reach_reason := series_reach_reason(context, actor, target, reach) if ClassV09Kit.is_series(_attack_definition_id) else (AttackReachCheck.inspect_spatial(board, actor, target, reach) if spatial else AttackReachCheck.inspect(board, actor, target, reach))
	if reach_reason != &"":
		result["reason"] = reach_reason; return result
	if kick:
		if actor.rules_version == 9:
			if not is_finite(actor.move_points_left) or actor.move_points_left < 2.0 or actor.move_points_left > ArmorRuntime.MAX_EXACT_HP: return {"reason": &"attack/insufficient_move"}
		elif resources.get_bonus_left() < 1: return {"reason": &"attack/insufficient_bonus"}
	if not _reaction and not _extra_attack and not _series_followup and not kick and resources.get_main_left() < 1:
		result["reason"] = &"attack/insufficient_main"; return result
	var strength := actor_copy.get_value(StatTypes.StatType.STRENGTH)
	var armor := target_copy.get_value(StatTypes.StatType.ARMOR)
	if not is_finite(strength) or not is_finite(armor):
		result["reason"] = &"attack/nonfinite_damage"; return result
	var signed_height_steps := board.get_height_steps(actor.cell) - board.get_height_steps(target.cell) if spatial else 0
	var backstab_percent: int = definition.backstab_bonus_percent if AttackModifiers.is_backstab(actor.cell, target.cell, target.faction) else 0
	var threats: Array[int] = []
	if definition.sneak_attack_enabled and MeleeThreat.has_sneak(actor): threats = MeleeThreat.participants(context, target)
	var sneak_percent := 50 if threats.size() >= 2 and threats.has(actor.id) else 0
	var critical: bool = (definition.critical_on_control and ControlRules.critical_target(target)) or ElementalRules.is_frozen(target)
	if actor.rules_version == 9 and (_reaction or kick): critical = false
	var critical_multiplier: int = 2 if critical else 1
	if definition.backstab_bonus_percent > 0 or definition.critical_on_control or definition.sneak_attack_enabled or ElementalRules.is_frozen(target):
		result["modifiers"] = {"backstab_percent": backstab_percent, "critical": critical}
		if definition.sneak_attack_enabled:
			result["modifiers"]["sneak_percent"] = sneak_percent
			result["modifiers"]["threat_ids"] = threats
	if armor_profile:
		var surrounding_allies := MeleeThreat.surrounding_allies(context, actor, target)
		if not surrounding_allies.is_empty():
			if not result.has("modifiers"): result["modifiers"] = {}
			result["modifiers"]["surround_percent"] = 10 * surrounding_allies.size()
			result["modifiers"]["surround_ally_ids"] = surrounding_allies
		var cover := MeleeThreat.cover_for(context, target)
		if actor.rules_version == 9 and cover != null: return {"reason": &"balance/legacy_protection"}
		var extras: Array[Dictionary] = definition.damage_components.duplicate(true)
		if state.deck != null:
			if not MageDeckRules.references_valid(context): return {"reason": &"deck/invalid_state"}
			var imbue_bonus: int = MageDeckRules.ordinary_bonus_amount(state, actor.id, _attack_definition_id) if not _reaction else 0
			if imbue_bonus > 0:
				extras.append({"type":"fire","policy":"standard","numerator":imbue_bonus,"denominator":1,"source":"card:fire_imbue","factor_num":1,"factor_den":1})
		if state.artifacts != null:
			if not BattleArtifactRules.references_valid(context): return {"reason": &"artifact/invalid_state"}
			if not _reaction and state.artifacts.ordinary(actor.id, _attack_definition_id):
				result["artifact_values"] = state.artifacts.to_dict()
				result["artifact_freeze_gate"] = ElementalRules.freeze_gate(ArmorRuntime.capture(state.get_owner(target.id)), target.rules_version == 9)
				var stacks := state.artifacts.stacks(actor.id, "spark")
				if stacks > 0 and state.artifacts.effect_allowed(actor.id, "spark"): extras.append({"type":"fire","policy":"standard","numerator":ExpeditionCatalog.SPARK_DAMAGE * stacks,"denominator":1,"source":"artifact:spark","factor_num":1,"factor_den":1})
		var raw := ArmorAttack.components(strength, weapon, signed_height_steps, target.guard_stance, extras, backstab_percent + sneak_percent, critical_multiplier, int(piercing), 30 if cover != null else 0, surrounding_allies.size())
		if actor.rules_version == 9:
			if piercing != 0.0: return {"reason": &"balance/legacy_piercing"}
			var class_bonus := 0
			var base_modifier := ClassV09Kit.damage_modifier(_attack_definition_id)
			if actor.archetype_id == &"rogue":
				for threat_id: int in MeleeThreat.participants(context, target):
					if threat_id != actor.id and actor.is_friendly_to(board.get_unit_by_id(threat_id)):
						class_bonus = 2
						break
			var damage_type := "fire" if actor.archetype_id == &"mage" else "physical"
			var ability_catalog: Dictionary = state.abilities.to_dict() if state.abilities != null else {"catalog": []}
			if actor.archetype_id == &"archer" and not actor.has_moved and String(_attack_definition_id) == MageDeckRules.default_attack_id(actor.id, ability_catalog): class_bonus = 1
			raw = BalanceV09Attack.components(float(shield_base) if shield_base >= 0 else strength + weapon, base_modifier, critical, damage_type, signed_height_steps, surrounding_allies.size() + class_bonus, extras)
			if actor.archetype_id == &"mage" and ElementalRules.burning(target):
				# Один резонанс на положительную огненную часть попадания до защит.
				# Добавка стихии тоже может дать её при нулевой базовой Атаке.
				for component: Dictionary in raw:
					if component["type"] == "fire" and component["numerator"] > 0:
						class_bonus = 2
						break
				if class_bonus > 0: raw = BalanceV09Attack.components(strength + weapon, base_modifier, critical, damage_type, signed_height_steps, surrounding_allies.size() + class_bonus, extras)
			result["modifiers"] = {"rules_version": 9, "critical": critical, "height_bonus": maxi(0, signed_height_steps), "surround_bonus": surrounding_allies.size(), "class_bonus": class_bonus}
			if _reaction:
				# Реакционный перехват — один физический A, без отдельного усиленного
				# применения, позиционных добавок и воздействия. Main остаётся нетронутым.
				raw = BalanceV09Attack.components(strength + weapon, 0, false, "physical", 0, 0, [])
				result["modifiers"] = {"rules_version": 9, "critical": false, "height_bonus": 0, "surround_bonus": 0, "class_bonus": 0}
			elif kick:
				raw = BalanceV09Attack.components(1.0, 0, false, "physical", 0, 0, [])
				result["modifiers"] = {"rules_version": 9, "critical": false, "height_bonus": 0, "surround_bonus": 0, "class_bonus": 0}
		elif actor.armor != null and actor.armor.fractional:
			var attribute_values := CharacterAttack.values(actor_copy)
			if attribute_values.is_empty(): result["reason"] = &"attack/invalid_stat"; return result
			if not result.has("modifiers"): result["modifiers"] = {}
			result.modifiers["character_attributes"] = attribute_values.duplicate()
			raw = CharacterAttack.components(2.0 * attribute_values.power if kick else strength, 0.0 if kick else weapon, signed_height_steps, target.guard_stance, extras, backstab_percent + sneak_percent, critical, int(piercing), 30 if cover != null else 0, surrounding_allies.size(), attribute_values, not kick)
		var request := ArmorAttack.request(target.id, raw, DamageSource.new(&"attack", 0, actor.cell, actor.id, actor.id))
		request.attack_group_id = _application_group if _application_group > 0 else context.damage_attack_group()
		var plan := ArmorHitExecutor.prepare(request, ArmorRuntime.capture(state.get_owner(target.id)), target.vitals.get_hp(), target_copy.get_value(StatTypes.StatType.HP_MAX), context.get_rng(), ElementalRules.is_frozen(target), context)
		if plan.get("reason", &"") != &"": result["reason"] = plan["reason"]; return result
		request.amount = float(plan["hp_before"] - plan["hp_after"])
		var impact_override := ClassV09Kit.impact_override(_attack_definition_id, actor_copy.get_value(StatTypes.StatType.IMPACT_POWER))
		var binding_result := BalancePushRules.prepare_attack(context, actor, target, 1.0 if kick and actor.rules_version == 9 else strength + weapon, request.amount, resources.get_main_left() - (0 if _reaction or _extra_attack or _series_followup or kick else 1), true, request, critical_multiplier, _reaction, cover, definition.chain_push, _extra_attack or _series_followup, kick, impact_override)
		if binding_result.get("reason", &"") != &"": return binding_result
		var binding: BalancePushRules.Binding = binding_result["binding"]
		var touches: int = int(binding.values.get("admission_board_touches", 0)) + (1 if plan["hp_after"] == 0 else 0)
		if board.board_version < 0 or board.board_version > MAX_ID - touches:
			result["reason"] = &"push/board_version_exhausted"; return result
		if ClassV09Kit.is_series(_attack_definition_id) and not series_probe:
			var series_reason := _series_reason(context)
			if series_reason != &"": return {"reason": series_reason}
		result.merge({"actor": actor, "target": target, "resources": resources, "request": request, "p07_binding": binding, "bleeding_policy": bleeding_policy, "entangle_on_physical_hp": definition.entangle_on_physical_hp, "stun_on_physical_hp": definition.stun_on_physical_hp, "cover": cover})
		return result
	var calculation := AttackDamageCalculation.calculate(strength, weapon, armor, spatial, signed_height_steps, target.guard_stance, backstab_percent, critical_multiplier)
	if calculation.reason != &"":
		result["reason"] = calculation.reason; return result
	var amount := calculation.hit_amount
	var source := DamageSource.new(&"attack", 0, actor.cell, actor.id, actor.id)
	var request := DamageRequest.new(target.id, amount, &"physical", &"bypass", source)
	if ActionHpExecutor.validate_damage(request, context) != &"":
		result["reason"] = &"attack/invalid_damage_request"; return result
	if board.board_version < 0 or (target.is_alive() and amount >= target.vitals.get_hp() and board.board_version > MAX_ID - 1):
		result["reason"] = &"attack/board_version_exhausted"; return result
	var p07_binding: BalancePushRules.Binding = null
	if definition.profile == AttackRules.BALANCE_PROFILE or spatial:
		var impact := actor_copy.get_value(StatTypes.StatType.IMPACT_POWER)
		var max_balance := target_copy.get_value(StatTypes.StatType.BALANCE_MAX)
		if not actor_copy.has_stat(StatTypes.StatType.IMPACT_POWER) or not target_copy.has_stat(StatTypes.StatType.BALANCE_MAX):
			result["reason"] = &"balance/missing_stat"; return result
		var p07 := BalancePushRules.prepare_attack(context, actor, target, calculation.raw_attack, amount, resources.get_main_left() - 1, spatial, null, critical_multiplier)
		if p07.get("reason", &"") != &"": return p07
		var binding_for_touches := p07.get("binding") as BalancePushRules.Binding
		var touches: int = int(binding_for_touches.values.get("admission_board_touches", 0)) if binding_for_touches != null else 0
		if touches > 0 and (board.board_version < 0 or board.board_version > MAX_ID - touches):
			result["reason"] = &"push/board_version_exhausted"; return result
		p07_binding = p07.get("binding") as BalancePushRules.Binding
	result.merge({"actor": actor, "target": target, "resources": resources, "request": request, "p07_binding": p07_binding})
	return result

static func _valid_maximum(value: float) -> bool:
	return is_finite(value) and value == floorf(value) and value >= 0.0 and value <= 4096.0

func series_reach_reason(context: ActionContext, actor: UnitState, target: UnitState, reach: float) -> StringName:
	var other: UnitState = null
	if _attack_definition_id == ClassV09Kit.VOLLEY:
		for id: int in _series_targets:
			if id != target.id: other = context.get_state().get_board().get_unit_by_id(id)
	# Проекция исключает только второго выбранного врага, сохраняя доску и стены.
	return AttackReachCheck.inspect_spatial_cells(context.get_state().get_board(), actor.cell, actor.faction, target.cell, reach, other)

func _series_reason(context: ActionContext) -> StringName:
	var ids := get_series_target_ids()
	if ids.size() < 1 or ids.size() > 2 or (ids.size() == 2 and ids[0] == ids[1]): return &"class/invalid_series"
	if _series_targets.is_empty() != _series_cells.is_empty(): return &"class/invalid_series"
	if not _series_targets.is_empty() and _series_cells.size() != ids.size(): return &"class/invalid_series"
	if _target_unit_id != ids[1 if _series_followup else 0]: return &"class/invalid_series"
	var board := context.get_state().get_board()
	var actor := board.get_unit_by_id(_actor_unit_id)
	for index: int in ids.size():
		var target := board.get_unit_by_id(ids[index])
		if target == null or not actor.is_hostile_to(target): return &"class/enemy_required"
		if not _series_followup:
			if not target.is_alive(): return &"attack/dead_target"
			if not _series_cells.is_empty() and target.cell != _series_cells[index]: return &"attack/target_cell_mismatch"
	if _attack_definition_id == ClassV09Kit.VOLLEY and ids.size() == 2:
		var first := board.get_unit_by_id(ids[0])
		var second := board.get_unit_by_id(ids[1])
		# Гибель первого не отменяет второй выстрел по уже выбранной цели.
		if first.is_alive() and second.is_alive() and absi(first.cell.x - second.cell.x) + absi(first.cell.y - second.cell.y) != 1: return &"class/targets_not_adjacent"
	if not _series_followup and ids.size() == 2:
		var probe := copy_for_queue() as AttackCommand
		probe._target_unit_id = ids[1]
		probe._expected_target_cell = board.get_unit_by_id(ids[1]).cell
		return probe._prepare(context, true).get("reason", &"")
	return &""
