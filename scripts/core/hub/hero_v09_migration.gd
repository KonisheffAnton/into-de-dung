extends RefCounted
class_name HeroV09Migration

## Чистая конверсия записи; исходный файл и архив принадлежат транзакции профиля.
static func convert(value: Variant, seed_value: int) -> Dictionary:
	var source := HeroProgression.from_dict(value)
	if source == null: return {}
	if source.direct != null: return {"hero":source,"legacy":{}}
	var class_id: StringName = &"fighter" if source.class_id == &"warrior" else source.class_id
	var hero := HeroProgression.create_direct(source.id, class_id, source.name, seed_value)
	if hero == null: return {}
	var level: int = source.level()
	var prior_threshold: int = 500 * level * (level - 1)
	var remainder: int = source.xp_tenths - prior_threshold
	var new_threshold: int = BalanceV09Rules.xp_total(level) * 10
	var new_span: int = BalanceV09Rules.xp_next(level) * 10
	# Legacy XP ограничен 1e9 десятых: эти произведения остаются в int64.
	# Округление вниз до десятой XP не переносит героя через следующий порог.
	hero.xp_tenths = new_threshold + remainder * new_span / (level * 1000)
	if hero.level() != level or not hero.direct.ensure_offer(level): return {}
	# Живые начинают новый баланс с полным новым HP; прежнее значение есть в архиве.
	hero.hp_current = hero.max_hp()
	var checked := HeroProgression.from_dict(hero.to_dict())
	return {"hero":checked,"legacy":source.to_dict()} if checked != null else {}
