extends RefCounted
class_name WarriorKit

const CLEAVE: StringName = &"warrior_cleave"
const KICK: StringName = &"warrior_kick"

static func make() -> Dictionary:
	return {"ready_turn": 0}

static func valid(value: Variant) -> bool:
	return ItemSimulationSnapshot._shape(value, {"ready_turn": TYPE_INT}) and value.ready_turn >= 0 and value.ready_turn < ActionContext.MAX_ID

static func enabled(unit: UnitState) -> bool:
	return unit != null and unit.combat_perks != null and valid(unit.combat_perks.warrior)

static func valid_kick_v09(value: Variant) -> bool:
	return ItemSimulationSnapshot._shape(value, {"used_serial": TYPE_INT}) and value.used_serial >= 0 and value.used_serial < ActionContext.MAX_ID

static func kick_owned(unit: UnitState) -> bool:
	return unit != null and unit.rules_version == 9 and unit.archetype_id == &"fighter" and unit.combat_perks != null and valid_kick_v09(unit.combat_perks.kick_v09)

static func recovery_factor(unit: UnitState) -> float:
	if unit != null and unit.rules_version == 9: return 1.0
	return 1.2 if enabled(unit) else 1.0

static func recovery_amount(unit: UnitState, amount: float) -> float:
	# Новая выносливость принадлежит классу, а не legacy DTO отката способности.
	if unit != null and unit.rules_version == 9:
		return amount + 1.0 if amount > 0.0 and unit.archetype_id == &"fighter" else amount
	return amount * recovery_factor(unit)

static func class_recovery_factor(class_id: StringName) -> float:
	return 1.2 if class_id == &"fighter" else 1.0

static func is_skill(id: StringName) -> bool:
	return id in [CLEAVE, KICK]

static func admission(context: ActionContext, actor: UnitState, id: StringName) -> StringName:
	if not is_skill(id): return &""
	if actor == null or context == null or context.get_state() == null: return &"warrior/capability_required"
	var v09_kick := actor.rules_version == 9 and id == KICK
	if v09_kick:
		if not kick_owned(actor) or actor.armor == null: return &"warrior/capability_required"
	elif actor.rules_version == 9:
		if actor.archetype_id != &"fighter" or not enabled(actor) or actor.armor == null: return &"warrior/capability_required"
	elif not enabled(actor) or actor.armor == null or not actor.armor.fractional: return &"warrior/capability_required"
	var clock := context.get_state().abilities
	if clock == null or not BattleAbilityState.valid(clock.to_dict()): return &"warrior/invalid_clock"
	if clock.stage != "active" or clock.team != actor.faction or BattleAbilityState.battle_over(context.get_state()): return &"warrior/not_active_turn"
	if v09_kick and actor.combat_perks.kick_v09.used_serial >= clock.serials[actor.faction]: return &"warrior/already_used"
	if id == CLEAVE:
		var rules := context.get_attack_rules()
		var attack := rules.get_definition(id) if rules != null else null
		if attack == null or attack.bleeding_policy != (&"physical_hp" if actor.rules_version == 9 else &"bypass_hp_gate"): return &"warrior/definition_rules"
		var serial: int = clock.serials[actor.faction]
		if serial < actor.combat_perks.warrior.ready_turn: return &"warrior/cooldown"
		if serial > ActionContext.MAX_ID - 3: return &"warrior/clock_exhausted"
	return &""

static func definition(id: StringName, rules_version: int = 0) -> AttackDefinition:
	if not is_skill(id): return null
	var result := AttackDefinition.new()
	result.id = id
	result.profile = AttackRules.ARMOR_PROFILE
	result.chain_push = true
	result.critical_on_control = true
	if id == CLEAVE:
		result.bleeding_policy = &"physical_hp" if rules_version == 9 else &"bypass_hp_gate"
		result.cooldown_turns = 1
	return result

static func valid_definition(value: AttackDefinition) -> bool:
	if ClassV09Kit.is_attack(value.id): return ClassV09Kit.valid_definition(value)
	if not is_skill(value.id): return value.cooldown_turns == 0
	var policy_valid: bool = value.bleeding_policy in [&"bypass_hp_gate", &"physical_hp"] if value.id == CLEAVE else value.bleeding_policy == &""
	return value.profile == AttackRules.ARMOR_PROFILE and value.damage_components.is_empty() and value.backstab_bonus_percent == 0 and not value.entangle_on_physical_hp and not value.stun_on_physical_hp and not value.sneak_attack_enabled and not value.reaction_strike and value.chain_push and value.critical_on_control and value.cooldown_turns == (1 if value.id == CLEAVE else 0) and policy_valid
