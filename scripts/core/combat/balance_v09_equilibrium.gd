extends RefCounted
class_name BalanceV09Equilibrium

const _MAX: int = ArmorRuntime.MAX_EXACT_HP

static func _failed(reason: StringName) -> Dictionary:
	return {"reason": reason}

static func _valid_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT and value >= 0

static func _half_up(value: int) -> int:
	@warning_ignore("integer_division")
	return value / 2 + value % 2

## D хранит накопленное нарушение; резерв всегда выводится из текущего порога.
static func transition(base_max: int, disruption: int, rooted: bool, broken_while_rooted: bool, operation: String, amount: int = 0) -> Dictionary:
	if not _valid_number(base_max) or not _valid_number(disruption) or not _valid_number(amount): return _failed(&"balance/invalid_equilibrium")
	if base_max > _MAX or disruption > _MAX or amount > _MAX: return _failed(&"balance/overflow")
	if operation not in ["impact", "root", "unroot", "recover"]: return _failed(&"balance/invalid_equilibrium")
	if operation in ["root", "unroot"] and amount != 0: return _failed(&"balance/invalid_equilibrium")
	if broken_while_rooted and not rooted: return _failed(&"balance/invalid_equilibrium")
	if rooted and base_max > _MAX / 2: return _failed(&"balance/overflow")
	var effective_before := base_max * 2 if rooted else base_max
	if disruption > effective_before: return _failed(&"balance/invalid_equilibrium")
	var reserve_before := effective_before - disruption
	var effective_after := effective_before
	var balance_after := disruption
	var rooted_after := rooted
	var broken_after := broken_while_rooted
	var broke := false
	match operation:
		"impact":
			if amount > 0 and effective_before > 0 and amount >= reserve_before:
				# Пробой сбрасывает остаток удара: новый резерв зависит от обычного B.
				balance_after = effective_before - _half_up(base_max)
				broken_after = rooted
				broke = true
			elif effective_before > 0:
				balance_after += amount
		"root":
			if not rooted:
				if base_max > _MAX / 2: return _failed(&"balance/overflow")
				effective_after = base_max * 2
				balance_after = disruption * 2
				rooted_after = true
				broken_after = false
		"unroot":
			if rooted:
				effective_after = base_max
				var reserve := mini(reserve_before, base_max) if broken_while_rooted else _half_up(reserve_before)
				balance_after = base_max - reserve
				rooted_after = false
				broken_after = false
		"recover":
			balance_after = maxi(0, disruption - amount)
	var reserve_after := effective_after - balance_after
	return {"reason": &"", "balance_before": disruption, "balance_after": balance_after,
		"reserve_before": reserve_before, "reserve_after": reserve_after,
		"effective_max_before": effective_before, "effective_max_after": effective_after,
		"rooted_after": rooted_after, "broken_after": broken_after, "broke": broke}
