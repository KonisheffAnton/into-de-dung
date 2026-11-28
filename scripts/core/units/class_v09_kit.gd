extends RefCounted
class_name ClassV09Kit

const FIRE_ARROW: StringName = &"v09_fire_arrow"

static func is_attack(id: StringName) -> bool:
	return id == FIRE_ARROW

static func ability_id(id: StringName) -> StringName:
	return StringName("attack:" + String(id))

static func definition(id: StringName) -> AttackDefinition:
	if not is_attack(id): return null
	var value := AttackDefinition.new()
	value.id = id
	value.profile = AttackRules.ARMOR_PROFILE
	value.critical_on_control = true
	value.cooldown_turns = ClassV09Catalog.cooldown(ability_id(id))
	return value

static func valid_definition(value: AttackDefinition) -> bool:
	return value != null and is_attack(value.id) and value.profile == AttackRules.ARMOR_PROFILE and value.damage_components.is_empty() and value.bleeding_policy == &"" and value.backstab_bonus_percent == 0 and value.critical_on_control and not value.entangle_on_physical_hp and not value.stun_on_physical_hp and not value.sneak_attack_enabled and not value.reaction_strike and not value.chain_push and value.cooldown_turns == ClassV09Catalog.cooldown(ability_id(value.id))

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

static func admission(context: ActionContext, actor: UnitState, id: StringName) -> StringName:
	if not is_attack(id): return &""
	if context == null or context.get_state() == null or actor == null or actor.rules_version != 9 or actor.armor == null or actor.combat_perks == null: return &"class/not_owned"
	if actor.faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY]: return &"class/not_owned"
	var perks := actor.combat_perks.to_dict()
	if not perks.has("class_v09") or not perks_valid(actor.archetype_id, perks) or not ClassV09State.owns(perks.class_v09, ability_id(id)): return &"class/not_owned"
	var clock := context.get_state().abilities
	if clock == null or not BattleAbilityState.valid(clock.to_dict()) or not clock_valid(perks.class_v09, clock.serials[actor.faction]): return &"class/invalid_clock"
	if clock.stage != "active" or clock.team != actor.faction or BattleAbilityState.battle_over(context.get_state()): return &"class/not_active_turn"
	if ClassV09State.paid(perks.class_v09, ability_id(id), clock.serials[actor.faction]).is_empty(): return &"class/cooldown"
	return &""
