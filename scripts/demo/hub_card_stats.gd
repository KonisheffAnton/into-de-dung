extends RefCounted
class_name HubCardStats

static func attack_base(profile: HeroHubState, hero: HeroProgression, starting_gear: bool = false) -> float:
	if profile == null or hero == null:
		return 0.0
	if profile.rules_version == 9:
		var direct_values: Dictionary = hero.combat_values()
		return float(direct_values.get("attack", 0))
	var class_definition := HeroCatalog.class_definition(hero.class_id)
	if class_definition == null:
		return 0.0
	var weapon: Dictionary = profile.equipped(hero.id, "weapon")
	# Кандидат ещё не владеет предметами профиля, но при найме получает классовое оружие.
	if starting_gear:
		weapon = {"definition": "weapon:" + String(hero.class_id)}
	# Отсутствие оружия сохраняет нулевую базу, а магический посох использует классовый огненный вклад.
	var weapon_value := 0.0 if weapon.is_empty() else _weapon_damage(String(weapon.get("definition", "")), class_definition.weapon_damage)
	return (3.0 + weapon_value) * CharacterAttributeRules.power_multiplier(float(hero.attributes()[0]))

static func number_text(value: float) -> String:
	return "%d" % roundi(value) if is_equal_approx(value, roundf(value)) else "%.1f" % value

static func tooltip_summary(profile: HeroHubState, hero: HeroProgression, starting_gear: bool = false) -> String:
	if profile == null or hero == null: return ""
	if profile.rules_version == 9: return direct_summary(hero)
	return "Базовый урон до защиты: %s\nЗдоровье: %s / %s" % [number_text(attack_base(profile, hero, starting_gear)), number_text(hero.hp_current), number_text(hero.max_hp())]

static func direct_summary(hero: HeroProgression) -> String:
	if hero == null or hero.direct == null: return ""
	var values: Dictionary = hero.combat_values()
	for key: String in ["hp", "attack", "movement", "impact", "balance", "recovery"]:
		if not values.has(key): return ""
	return "Здоровье: %s / %d\nАтака: %d\nДвижение: %d\nВоздействие: %d\nРавновесие: %d\nВосстановление: %d" % [
		number_text(hero.hp_current), int(values.hp), int(values.attack), int(values.movement),
		int(values.impact), int(values.balance), int(values.recovery)]

static func direct_improvement_note(hero: HeroProgression, param: StringName) -> String:
	if hero == null or hero.direct == null or param not in [&"balance", &"recovery"]: return ""
	var before := hero.combat_values()
	var after := before.duplicate()
	after[param] = int(after[param]) + BalanceV09Rules.improvement(hero.class_id, param)
	return "Регенерация HP за свой ход: %d → %d.\nРавна восстановлению сверх максимума равновесия, минимум 0; фактическое лечение ограничено недостающим HP." % [
		int(BalanceV09Recovery.potential_hp(before.recovery, before.balance)),
		int(BalanceV09Recovery.potential_hp(after.recovery, after.balance))]

static func _weapon_damage(key: String, fallback: int) -> float:
	var definition := HeroGearCatalog.definition(key)
	if definition == null:
		return float(fallback)
	if String(definition.id) == "weapon:mage":
		return float(fallback)
	for effect: ItemEffect in definition.effects:
		if effect is StatModifierEffect and (effect as StatModifierEffect).stat_type == StatTypes.StatType.WEAPON_DAMAGE:
			return (effect as StatModifierEffect).value
	return 0.0
