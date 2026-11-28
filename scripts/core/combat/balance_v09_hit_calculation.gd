extends RefCounted
class_name BalanceV09HitCalculation

const _TYPES: Array[String] = ["physical", "fire"]
const _POLICIES: Array[String] = ["standard", "hp_only_natural", "hp_only_unresisted"]
const _MAX: int = ArmorRuntime.MAX_EXACT_HP

static func _failed(reason: StringName) -> Dictionary:
	return {"reason": reason}

static func _exact_keys(value: Dictionary, keys: Array[String]) -> bool:
	if value.size() != keys.size(): return false
	for key: Variant in value.keys():
		if typeof(key) != TYPE_STRING or not keys.has(key): return false
	return true

static func _whole(value: Variant) -> bool:
	return typeof(value) == TYPE_INT and value >= 0

static func _sum(left: int, right: int) -> int:
	return left + right if left >= 0 and right >= 0 and left <= _MAX and right <= _MAX - left else -1

static func _take(rows: Array[Dictionary], budget: int, type_filter: String = "", skip_unresisted: bool = false) -> int:
	var spent := 0
	for row: Dictionary in rows:
		if budget == 0: break
		if type_filter != "" and String(row["type"]) != type_filter: continue
		if skip_unresisted and row["policy"] == &"hp_only_unresisted": continue
		var part := mini(budget, int(row["after_protection"]))
		row["after_protection"] = int(row["after_protection"]) - part
		budget -= part
		spent += part
	return spent

static func _remaining(rows: Array[Dictionary]) -> int:
	var total := 0
	for row: Dictionary in rows:
		total = _sum(total, int(row["after_protection"]))
		if total < 0: return -1
	return total

static func calculate(raw: Array[Dictionary], armor_current: int, armor_max: int, hp: int, hp_max: int, options: Dictionary = {}) -> Dictionary:
	for value: int in [armor_current, armor_max, hp, hp_max]:
		if value < 0: return _failed(&"balance/invalid_hit")
		if value > _MAX: return _failed(&"balance/overflow")
	# Временные grants дают запас сверх штатного максимума экипировки.
	if hp > hp_max: return _failed(&"balance/invalid_hit")
	var allowed: Array[String] = ["type_reduction", "common_reduction", "raised_remaining", "cover_ids", "shield_layers", "fixed_physical_piercing"]
	for key: Variant in options.keys():
		if typeof(key) != TYPE_STRING or not allowed.has(key): return _failed(&"balance/invalid_hit")
	var type_reduction: Variant = options.get("type_reduction", {})
	if typeof(type_reduction) != TYPE_DICTIONARY: return _failed(&"balance/invalid_hit")
	for key: Variant in type_reduction.keys():
		if typeof(key) != TYPE_STRING or not _TYPES.has(key) or not _whole(type_reduction[key]): return _failed(&"balance/invalid_hit")
		if int(type_reduction[key]) > _MAX: return _failed(&"balance/overflow")
	for key: String in ["common_reduction", "raised_remaining", "fixed_physical_piercing"]:
		var value: Variant = options.get(key, 0)
		if not _whole(value): return _failed(&"balance/invalid_hit")
		if int(value) > _MAX: return _failed(&"balance/overflow")
	var cover_ids: Variant = options.get("cover_ids", [])
	var shield_layers: Variant = options.get("shield_layers", [])
	if typeof(cover_ids) != TYPE_ARRAY or typeof(shield_layers) != TYPE_ARRAY: return _failed(&"balance/invalid_hit")
	var seen_covers: Dictionary = {}
	var covers_sorted: Array[int] = []
	for value: Variant in cover_ids:
		if typeof(value) != TYPE_INT or value <= 0 or seen_covers.has(value): return _failed(&"balance/invalid_hit")
		seen_covers[value] = true
		covers_sorted.append(value)
	covers_sorted.sort()
	var shields_after: Array[Dictionary] = []
	var seen_shields: Dictionary = {}
	for value: Variant in shield_layers:
		if typeof(value) != TYPE_DICTIONARY: return _failed(&"balance/invalid_hit")
		var shield: Dictionary = value
		if not _exact_keys(shield, ["id", "remaining", "expires_turn", "order"]): return _failed(&"balance/invalid_hit")
		for field: String in ["id", "remaining", "expires_turn", "order"]:
			if not _whole(shield[field]): return _failed(&"balance/invalid_hit")
			if int(shield[field]) > _MAX: return _failed(&"balance/overflow")
		if int(shield["id"]) == 0 or seen_shields.has(shield["id"]): return _failed(&"balance/invalid_hit")
		seen_shields[shield["id"]] = true
		shields_after.append(shield.duplicate(true))
	var groups: Dictionary = {}
	var raw_before := 0
	for component: Dictionary in raw:
		if not _exact_keys(component, ["type", "policy", "numerator", "denominator", "source"]): return _failed(&"balance/invalid_hit")
		if typeof(component["type"]) != TYPE_STRING or not _TYPES.has(component["type"]) or typeof(component["policy"]) != TYPE_STRING or not _POLICIES.has(component["policy"]): return _failed(&"balance/invalid_hit")
		if typeof(component["source"]) != TYPE_STRING or String(component["source"]).is_empty(): return _failed(&"balance/invalid_hit")
		if not _whole(component["numerator"]) or not _whole(component["denominator"]) or component["denominator"] == 0: return _failed(&"balance/invalid_hit")
		if int(component["numerator"]) > _MAX or int(component["denominator"]) > _MAX: return _failed(&"balance/overflow")
		if int(component["numerator"]) % int(component["denominator"]) != 0: return _failed(&"balance/invalid_hit")
		var damage: int = int(component["numerator"]) / int(component["denominator"])
		raw_before = _sum(raw_before, damage)
		if raw_before < 0: return _failed(&"balance/overflow")
		var group_key: String = String(component["type"]) + "/" + String(component["policy"])
		if not groups.has(group_key): groups[group_key] = {"D": 0, "sources": []}
		var group: Dictionary = groups[group_key]
		group["D"] = _sum(int(group["D"]), damage)
		if int(group["D"]) < 0: return _failed(&"balance/overflow")
		group["sources"].append(StringName(component["source"]))
	var rows: Array[Dictionary] = []
	for damage_type: String in _TYPES:
		for policy: String in _POLICIES:
			var key := damage_type + "/" + policy
			if not groups.has(key): continue
			var group: Dictionary = groups[key]
			var sources: Array = group["sources"]
			sources.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
			rows.append({"type": StringName(damage_type), "policy": StringName(policy), "D": int(group["D"]), "after_protection": int(group["D"]), "H_direct": 0, "B_damage": 0, "armor_spent": 0, "overflow": 0, "hp_damage": 0, "sources": sources})
	var type_absorbed := 0
	for damage_type: String in _TYPES:
		var absorbed := _take(rows, int(type_reduction.get(damage_type, 0)), damage_type, true)
		type_absorbed = _sum(type_absorbed, absorbed)
		if type_absorbed < 0: return _failed(&"balance/overflow")
	var common_absorbed := _take(rows, int(options.get("common_reduction", 0)), "", true)
	var raised_before: int = options.get("raised_remaining", 0)
	var raised_absorbed := _take(rows, raised_before)
	var covers: Array[Dictionary] = []
	for cover_id: int in covers_sorted:
		if _remaining(rows) == 0: break
		var covered := _take(rows, 3)
		if covered > 0: covers.append({"unit_id": cover_id, "absorbed": covered})
	var shield_order: Array[int] = []
	for index: int in shields_after.size(): shield_order.append(index)
	shield_order.sort_custom(func(a: int, b: int) -> bool:
		var left: Dictionary = shields_after[a]
		var right: Dictionary = shields_after[b]
		if left["expires_turn"] != right["expires_turn"]: return left["expires_turn"] < right["expires_turn"]
		if left["order"] != right["order"]: return left["order"] < right["order"]
		return left["id"] < right["id"])
	var shield_changes: Array[Dictionary] = []
	for index: int in shield_order:
		if _remaining(rows) == 0: break
		var shield: Dictionary = shields_after[index]
		var before: int = shield["remaining"]
		var absorbed := _take(rows, before)
		if absorbed == 0: continue
		shield["remaining"] = before - absorbed
		shield_changes.append({"id": shield["id"], "before": before, "after": shield["remaining"], "absorbed": absorbed})
	var after_protection := _remaining(rows)
	if after_protection < 0: return _failed(&"balance/overflow")
	var natural_budget := 1 if armor_max > 0 and 2 * armor_current < armor_max else 0
	var fixed_budget: int = options.get("fixed_physical_piercing", 0)
	var armor_after := armor_current
	var natural_used := 0
	var fixed_used := 0
	var total_damage := 0
	for row: Dictionary in rows:
		var remaining: int = row["after_protection"]
		var direct := remaining if row["policy"] != &"standard" else 0
		if row["policy"] == &"standard":
			var natural := mini(remaining, natural_budget)
			natural_budget -= natural
			natural_used += natural
			direct += natural
			remaining -= natural
			if row["type"] == &"physical":
				var fixed := mini(remaining, fixed_budget)
				fixed_budget -= fixed
				fixed_used += fixed
				direct += fixed
				remaining -= fixed
			row["B_damage"] = remaining
			var armor_spent := mini(armor_after, remaining)
			armor_after -= armor_spent
			row["armor_spent"] = armor_spent
			row["overflow"] = remaining - armor_spent
		row["H_direct"] = direct
		row["hp_damage"] = direct + int(row["overflow"])
		total_damage = _sum(total_damage, int(row["hp_damage"]))
		if total_damage < 0: return _failed(&"balance/overflow")
	var hp_loss := mini(hp, total_damage)
	return {"reason": &"", "rows": rows, "raw_before": raw_before, "sum_after_protection": after_protection,
		"type_absorbed": type_absorbed, "common_absorbed": common_absorbed, "raised_absorbed": raised_absorbed,
		"raised_after": raised_before - raised_absorbed, "covers": covers, "shield_changes": shield_changes,
		"shields_after": shields_after, "natural_piercing": natural_used, "fixed_piercing": fixed_used,
		"armor_before": armor_current, "armor_after": armor_after, "armor_spent": armor_current - armor_after,
		"hp_before": hp, "hp_after": hp - hp_loss, "hp_loss": hp_loss, "overkill": total_damage - hp_loss,
		"total_damage": total_damage, "total_healing": 0}
