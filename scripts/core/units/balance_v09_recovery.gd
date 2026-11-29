extends RefCounted
class_name BalanceV09Recovery

## Чтение снимка характеристики не меняет кэш живого бойца.
static func _value(unit: UnitState, stat_type: StatTypes.StatType) -> float:
	if unit == null or unit.stats == null or unit.stats.get_script() != StatsBag:
		return NAN
	var copy := StatsBag.from_snapshot_dict(unit.stats.to_snapshot_dict())
	if copy == null or not copy.has_stat(stat_type): return NAN
	return copy.snapshot_value_unchecked(stat_type)

static func amount(unit: UnitState) -> float:
	var value := _value(unit, StatTypes.StatType.RECOVERY)
	return value if is_finite(value) and value >= 0.0 and value == floorf(value) else 0.0

static func maximum(unit: UnitState) -> float:
	var base := _value(unit, StatTypes.StatType.BALANCE_MAX)
	if not is_finite(base) or base < 0.0: return 0.0
	var result := ControlRules.balance_maximum(unit, base)
	return result if is_finite(result) and result >= 0.0 else 0.0

static func hp_gain(unit: UnitState) -> float:
	if unit == null or unit.vitals == null or not unit.is_alive(): return 0.0
	var hp_max := _value(unit, StatTypes.StatType.HP_MAX)
	if not is_finite(hp_max) or hp_max < 0.0: return 0.0
	return minf(potential_hp(amount(unit), maximum(unit)), maxf(0.0, hp_max - unit.vitals.get_hp()))

## Общая формула для боя и показа последствий выбора прямого улучшения.
static func potential_hp(recovery: float, balance_max: float) -> float:
	return maxf(0.0, recovery - balance_max)
