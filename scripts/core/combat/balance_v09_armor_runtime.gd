extends RefCounted
class_name BalanceV09ArmorRuntime

static func _failed(reason: StringName = &"armor/invalid_hit") -> Dictionary:
	return {"reason": reason}

static func _whole(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and value >= 0 and value <= ArmorRuntime.MAX_EXACT_HP and float(value) == floorf(float(value))

static func _valid_view(view: Dictionary) -> bool:
	if not ItemSimulationSnapshot._shape(view, {"state": TYPE_DICTIONARY, "items": TYPE_ARRAY}): return false
	var state: Dictionary = view["state"]
	if not ArmorState.valid(state): return false
	if state["natural"]["physical"] != 0 or state["natural"]["fire"] != 0: return false
	for perk: Dictionary in state["perks"]:
		# Процентные legacy-перки требуют отдельной миграции, даже если bonus нулевой.
		if not perk.has("kind"): return false
	for grant: Dictionary in state["grants"]:
		if not _whole(grant["remaining"]): return false
	for item_value: Variant in view["items"]:
		if typeof(item_value) != TYPE_DICTIONARY: return false
		var item: Dictionary = item_value
		if not ItemSimulationSnapshot._shape(item, {"origin_owner": TYPE_INT, "origin_item": TYPE_INT, "item_id": TYPE_INT, "definition_id": TYPE_STRING, "maximum": TYPE_INT, "remaining": typeof(item.get("remaining")), "resistances": TYPE_DICTIONARY, "placement": TYPE_INT, "active": TYPE_BOOL}): return false
		if not _whole(item["maximum"]) or not _whole(item["remaining"]) or item["remaining"] > item["maximum"]: return false
		if not ArmorState.valid_resistances(item["resistances"]): return false
		if item["resistances"]["physical"] != 0 or item["resistances"]["fire"] != 0: return false
	return true

## Ремонт V9 заполняет предметы, сохраняя боевой режим и независимые слои защиты.
static func repair(view: Dictionary, volume: Variant, source: String) -> Dictionary:
	if not _valid_view(view) or not _whole(volume): return _failed(&"armor/overflow")
	if source.is_empty() or volume <= 0: return _failed(&"armor/zero_restore")
	var totals := ArmorRuntime.totals(view)
	if totals.is_empty() or not _whole(totals.get("maximum")) or not _whole(totals.get("current")): return _failed(&"armor/overflow")
	var missing := 0
	for item: Dictionary in view["items"]:
		if item["placement"] < ItemOwnerState.EQUIPMENT_BASE: continue
		var gap := int(item["maximum"]) - int(item["remaining"])
		if missing > ArmorRuntime.MAX_EXACT_HP - gap: return _failed(&"armor/overflow")
		missing += gap
	if missing == 0: return _failed(&"armor/full")
	return ArmorRecovery.restore(view, mini(int(volume), missing), source, false, true)

## План содержит только копии DTO; caller применяет deltas через защищённые команды.
static func plan(view: Dictionary, raw: Array[Dictionary], hp: float, hp_max: float, rng: ActionRngPort, options: Dictionary = {}) -> Dictionary:
	if not _whole(hp) or not _whole(hp_max) or hp > hp_max or raw.is_empty() or raw.size() > 128 or not _valid_view(view): return _failed()
	var values := ArmorRuntime.totals(view)
	if values.is_empty() or not _whole(values.get("maximum")) or not _whole(values.get("current")): return _failed()
	var calculation := BalanceV09HitCalculation.calculate(raw, int(values["current"]), int(values["maximum"]), int(hp), int(hp_max), options)
	if calculation.get("reason", &"armor/invalid_hit") != &"": return _failed(calculation["reason"])
	var after := view.duplicate(true)
	var remaining: int = calculation["armor_spent"]
	var order: Array = after["state"]["grants"].duplicate()
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["expires"] != b["expires"]: return a["expires"] == "battle"
		if a["battle_id"] != b["battle_id"]: return a["battle_id"] < b["battle_id"]
		return a["grant_id"] < b["grant_id"])
	var grant_changes: Array[Dictionary] = []
	for grant: Dictionary in order:
		var before: int = int(grant["remaining"])
		var spent := mini(remaining, before)
		if spent == 0: continue
		var next := before - spent
		grant_changes.append({"id": int(grant["grant_id"]), "before": before, "after": next})
		grant["remaining"] = next
		remaining -= spent
	var rng_copy: ActionRngPort = null
	var rng_before: Dictionary = rng.to_dict().duplicate(true) if rng != null else {}
	var draws := 0
	while remaining > 0:
		var candidates: Array[Dictionary] = []
		var weight := 0
		for item: Dictionary in after["items"]:
			if item["placement"] < ItemOwnerState.EQUIPMENT_BASE or item["remaining"] <= 0: continue
			if weight > ActionContext.MAX_ID - item["maximum"]: return _failed()
			weight += int(item["maximum"])
			candidates.append(item)
		if candidates.is_empty(): return _failed()
		var chosen: Dictionary = candidates[0]
		# В закреплённом наборе щит принимает обычный урон раньше доспеха.
		for candidate: Dictionary in candidates:
			if candidate["placement"] == ItemOwnerState.EQUIPMENT_BASE + EquipmentState.EquipSlot.SHIELD:
				chosen = candidate
				break
		if candidates.size() > 1 and chosen["placement"] != ItemOwnerState.EQUIPMENT_BASE + EquipmentState.EquipSlot.SHIELD:
			if rng_copy == null:
				if rng == null: return _failed(&"armor/rng_missing")
				rng_copy = rng.clone()
				if rng_copy == null or rng_copy == rng or rng_copy.get_script() != rng.get_script() or rng_copy.to_dict() != rng_before: return _failed(&"armor/rng_not_cloneable")
			var roll := rng_copy.next_int(&"combat", weight)
			if roll < 0 or roll >= weight: return _failed(&"armor/rng_failure")
			draws += 1
			for candidate: Dictionary in candidates:
				if roll < candidate["maximum"]:
					chosen = candidate
					break
				roll -= int(candidate["maximum"])
		var spent := mini(remaining, int(chosen["remaining"]))
		chosen["remaining"] = int(chosen["remaining"]) - spent
		remaining -= spent
	var item_changes: Array[Dictionary] = []
	for index: int in after["items"].size():
		var before: Dictionary = view["items"][index]
		var item: Dictionary = after["items"][index]
		if item["remaining"] != before["remaining"]:
			item_changes.append({"id": int(item["item_id"]), "before": int(before["remaining"]), "after": int(item["remaining"])})
	return {"reason": &"", "before": view.duplicate(true), "after": after, "raw": raw.duplicate(true),
		"p_num": 0, "p_den": 1, "rows": calculation["rows"].duplicate(true), "armor_spent": calculation["armor_spent"],
		"hp_before": calculation["hp_before"], "hp_after": calculation["hp_after"], "hp_loss": calculation["hp_loss"], "hp_gain": 0,
		"total_damage": calculation["total_damage"], "total_healing": 0, "grant_changes": grant_changes, "item_changes": item_changes,
		"draws": draws, "rng_before": rng_before, "rng_after": rng_copy.to_dict().duplicate(true) if rng_copy != null else rng_before,
		"calculation": calculation.duplicate(true)}
