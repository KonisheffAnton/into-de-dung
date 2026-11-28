extends RefCounted
class_name ClassV09Kit

const FIRE_ARROW: StringName = &"v09_fire_arrow"
const CRUSH: StringName = &"v09_crush"
const THROW: StringName = &"v09_throw"
const POISON_BLADE: StringName = &"v09_poison_blade"
const LONG_SHOT: StringName = &"v09_long_shot"
const PUSH_SHOT: StringName = &"v09_push_shot"
const SWEEP: StringName = &"v09_sweep"
const VOLLEY: StringName = &"v09_volley"
const SHIELD_BASH: StringName = &"v09_shield_bash"

static func is_attack(id: StringName) -> bool:
	return id in [FIRE_ARROW, CRUSH, THROW, POISON_BLADE, LONG_SHOT, PUSH_SHOT, SWEEP, VOLLEY, SHIELD_BASH]

static func is_series(id: StringName) -> bool:
	return id in [SWEEP, VOLLEY]

static func has_hit_effect(id: StringName) -> bool:
	return id in [FIRE_ARROW, POISON_BLADE]

static func pushes_chain(id: StringName) -> bool:
	return id in [CRUSH, POISON_BLADE, LONG_SHOT, PUSH_SHOT, SWEEP, SHIELD_BASH]

static func damage_modifier(id: StringName) -> int:
	if id == FIRE_ARROW: return -1
	return -2 if id in [CRUSH, THROW, LONG_SHOT, PUSH_SHOT, SWEEP, VOLLEY] else 0

static func reach(id: StringName, ordinary: float) -> float:
	if id in [FIRE_ARROW, THROW]: return 3.0
	if id in [CRUSH, POISON_BLADE, SWEEP, SHIELD_BASH]: return 1.0
	return ordinary + 3.0 if id == LONG_SHOT else ordinary

## Возвращает исходное воздействие до крита/защиты; -1 сохраняет обычное I.
static func impact_override(id: StringName, ordinary: float) -> int:
	if id in [FIRE_ARROW, THROW, VOLLEY]: return 0
	if id == SWEEP: return 1
	if id in [PUSH_SHOT, SHIELD_BASH]: return 3
	if id != CRUSH: return -1
	if not BalanceV09Control.whole(ordinary) or ordinary > ArmorRuntime.MAX_EXACT_HP / 2: return -2
	return int(ordinary) * 2

static func ability_id(id: StringName) -> StringName:
	return StringName("attack:" + String(id))

static func definition(id: StringName) -> AttackDefinition:
	if not is_attack(id): return null
	var value := AttackDefinition.new()
	value.id = id
	value.profile = AttackRules.ARMOR_PROFILE
	value.critical_on_control = true
	value.chain_push = pushes_chain(id)
	value.cooldown_turns = ClassV09Catalog.cooldown(ability_id(id))
	return value

static func valid_definition(value: AttackDefinition) -> bool:
	return value != null and is_attack(value.id) and value.profile == AttackRules.ARMOR_PROFILE and value.damage_components.is_empty() and value.bleeding_policy == &"" and value.backstab_bonus_percent == 0 and value.critical_on_control and not value.entangle_on_physical_hp and not value.stun_on_physical_hp and not value.sneak_attack_enabled and not value.reaction_strike and value.chain_push == pushes_chain(value.id) and value.cooldown_turns == ClassV09Catalog.cooldown(ability_id(value.id))

## Выбранный старый приём и его capability не должны давать две случайные активки.
static func perks_valid(class_id: StringName, perks: Dictionary) -> bool:
	if not perks.has("class_v09"): return true
	var value: Dictionary = perks["class_v09"]
	if not ClassV09State.valid_for(class_id, value): return false
	if perks.has("cover_v09") != (value.random_active == "unit.cover"): return false
	if perks.has("kick_v09") != (value.random_active == "attack:warrior_kick"): return false
	if class_id == &"fighter" and not perks.has("warrior"): return false
	return true

static func clock_valid(value: Dictionary, serial: int) -> bool:
	if not ClassV09State.valid(value) or serial < 0 or serial >= ActionContext.MAX_ID: return false
	for id: String in value.ready_turns:
		var ready: int = value.ready_turns[id]
		if serial == 0 and ready != 0: return false
		# Разность не переполняется даже у последнего допустимого serial.
		if ready > serial and ready - serial > ClassV09Catalog.cooldown(StringName(id)) + 1: return false
	return true

static func admission(context: ActionContext, actor: UnitState, id: StringName, paid_series: bool = false) -> StringName:
	if paid_series and not is_series(id): return &"class/invalid_series"
	if not is_attack(id): return &""
	return _owned_admission(context, actor, ability_id(id), paid_series)

static func is_support(id: StringName) -> bool:
	return id in [&"unit.wet", &"unit.freeze", &"unit.armor_restore", &"unit.root_shot"]

static func is_effect(id: StringName) -> bool:
	return id in [&"unit.blind", &"unit.fortify"]

static func effect_definition(id: StringName) -> AbilityDefinition:
	if not is_effect(id): return null
	var value := AbilityDefinition.new()
	value.ability_id = id; value.cooldown_turns = ClassV09Catalog.cooldown(id)
	return value

static func effect_admission(context: ActionContext, actor: UnitState, id: StringName) -> StringName:
	if not is_effect(id): return &"class/unknown_ability"
	var reason := _owned_admission(context, actor, id)
	if reason != &"": return reason
	var registered := context.get_state().abilities.definition(id)
	return &"" if registered != null and registered.to_dict() == effect_definition(id).to_dict() else &"ability/unregistered_action"

static func support_definition(id: StringName) -> AbilityDefinition:
	if not is_support(id): return null
	var value := AbilityDefinition.new()
	value.ability_id = id
	value.cooldown_turns = ClassV09Catalog.cooldown(id)
	return value

static func support_admission(context: ActionContext, actor: UnitState, id: StringName) -> StringName:
	if not is_support(id): return &"class/unknown_ability"
	var reason := _owned_admission(context, actor, id)
	if reason != &"": return reason
	var registered := context.get_state().abilities.definition(id)
	if registered == null or registered.to_dict() != support_definition(id).to_dict(): return &"ability/unregistered_action"
	return &""

static func _owned_admission(context: ActionContext, actor: UnitState, id: StringName, already_paid: bool = false) -> StringName:
	if context == null or context.get_state() == null or actor == null or actor.rules_version != 9 or actor.armor == null or actor.combat_perks == null: return &"class/not_owned"
	if actor.faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY]: return &"class/not_owned"
	var perks := actor.combat_perks.to_dict()
	if not perks.has("class_v09") or not perks_valid(actor.archetype_id, perks) or not ClassV09State.owns(perks.class_v09, id): return &"class/not_owned"
	var clock := context.get_state().abilities
	if clock == null or not BattleAbilityState.valid(clock.to_dict()) or not clock_valid(perks.class_v09, clock.serials[actor.faction]): return &"class/invalid_clock"
	if clock.stage != "active" or clock.team != actor.faction or BattleAbilityState.battle_over(context.get_state()): return &"class/not_active_turn"
	var serial: int = clock.serials[actor.faction]
	if already_paid:
		var cooldown := ClassV09Catalog.cooldown(id)
		if cooldown <= 0 or serial <= 0 or serial > ActionContext.MAX_ID - cooldown - 2: return &"class/cooldown"
		var ready: Variant = perks.class_v09.ready_turns.get(String(id), -1)
		if typeof(ready) != TYPE_INT or ready != serial + cooldown + 1: return &"class/cooldown"
	elif ClassV09State.paid(perks.class_v09, id, serial).is_empty(): return &"class/cooldown"
	return &""
