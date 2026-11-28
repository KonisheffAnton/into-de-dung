extends RefCounted
class_name BalanceV09Attack

## База и дополнительные компоненты считаются раздельно: критический удар и
## преимущество позиции не умножают готовые эффекты предметов.
static func components(attack: float, modifier: int, critical: bool, damage_type: String, height_steps: int, flat_bonus: int, extras: Array[Dictionary]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var limit := ArmorRuntime.MAX_EXACT_HP
	if not is_finite(attack) or attack < 0.0 or attack > limit or attack != floorf(attack): return result
	if damage_type not in ["physical", "fire"] or flat_bonus < 0 or flat_bonus > limit: return result
	if not ArmorAttack.valid_extras(extras) or extras.size() > 127: return result
	var base := int(attack)
	if modifier > 0 and modifier > limit - base: return result
	base = maxi(0, base + modifier)
	if critical:
		if base > limit / 2: return result
		base *= 2
	var height := maxi(0, height_steps)
	if height > limit - base: return result
	base += height
	if flat_bonus > limit - base: return result
	base += flat_bonus
	var total := base
	result.append({"type": damage_type, "policy": "standard", "numerator": base, "denominator": 1, "source": "attack"})
	for extra: Dictionary in extras:
		if extra["numerator"] < 0 or extra["numerator"] > limit or extra["denominator"] > limit or extra["factor_num"] > limit or extra["factor_den"] > limit: return []
		var amount := ArmorFraction.make(extra["numerator"], extra["denominator"]).multiply(ArmorFraction.make(extra["factor_num"], extra["factor_den"]))
		if not amount.valid or amount.denominator != 1 or amount.numerator < 0 or amount.numerator > limit: return []
		if amount.numerator > limit - total: return []
		total += amount.numerator
		result.append({"type": extra["type"], "policy": extra["policy"], "numerator": amount.numerator, "denominator": 1, "source": extra["source"]})
	return result
