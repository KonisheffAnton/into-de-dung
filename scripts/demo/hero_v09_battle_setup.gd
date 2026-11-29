extends RefCounted
class_name HeroV09BattleSetup


static func stats_for(hero: HeroProgression) -> StatsBag:
	if hero == null or hero.get_script() != HeroProgression or hero.direct == null or HeroProgression.from_dict(hero.to_dict()) == null: return null
	return _stats(hero.combat_values())


static func stats_for_class(class_id: StringName) -> StatsBag:
	var values: Dictionary = BalanceV09Rules.class_base(class_id)
	return _stats(values) if not values.is_empty() else null


static func _stats(values: Dictionary) -> StatsBag:
	if values.is_empty(): return null
	return StatsBag.from_base_values({
		StatTypes.StatType.HP_MAX: float(values["hp"]),
		StatTypes.StatType.ARMOR: 0.0,
		StatTypes.StatType.STRENGTH: float(values["attack"]),
		StatTypes.StatType.WEAPON_DAMAGE: 0.0,
		StatTypes.StatType.IMPACT_POWER: float(values["impact"]),
		StatTypes.StatType.BALANCE_MAX: float(values["balance"]),
		StatTypes.StatType.MOVE_RANGE: float(values["movement"]),
		StatTypes.StatType.RECOVERY: float(values["recovery"]),
		StatTypes.StatType.MAIN_ACTIONS_MAX: 1.0,
		StatTypes.StatType.BONUS_ACTIONS_MAX: 0.0,
		StatTypes.StatType.ATTACK_RANGE: float(values["attack_range"]),
		StatTypes.StatType.PHYSICAL_PIERCING_PERCENT: 0.0,
	})


static func perks_for(class_id: StringName, random_active: StringName) -> CombatPerksState:
	if not ClassV09Catalog.random_pool(class_id).has(random_active): return null
	var perks := CombatPerksState.new()
	perks.uses_bonus_actions = true
	perks.class_v09 = ClassV09State.make(class_id, random_active)
	if class_id == &"fighter":
		perks.warrior = WarriorKit.make()
		if random_active == &"attack:warrior_kick": perks.kick_v09 = {"used_serial": 0}
	if random_active == &"unit.cover": perks.cover_v09 = BalanceV09Cover.make()
	if class_id == &"shieldbearer": perks.definition.passive_opportunist = true
	var dto: Dictionary = perks.to_dict()
	return perks if not dto.is_empty() and ClassV09Kit.perks_valid(class_id, dto) else null
