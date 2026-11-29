extends RefCounted
class_name ExpeditionV09Roster

const LIMIT: int = 1000000000


static func plan_upkeep(hub: HeroHubState, ids: Variant) -> Dictionary:
	if hub == null or hub.rules_version != 9 or hub.phase != "hub" or HeroHubState.from_dict(hub.to_dict()) == null: return {}
	if typeof(ids) != TYPE_ARRAY or ids.size() > HeroHubState.MAX_ITEMS: return {}
	var paid: Array[Dictionary] = []
	var previous: int = 0
	var total: int = 0
	for value: Variant in ids:
		if typeof(value) != TYPE_INT or value <= previous or value >= LIMIT or not hub.heroes.has(value) or hub.party.has(value): return {}
		var hero: HeroProgression = hub.heroes[value]
		if hero == null or hero.direct == null or hero.hp_current <= 0.0: return {}
		var level: int = hero.level()
		var cost: int = BalanceV09Rules.upkeep(level)
		if cost < 0 or cost > LIMIT or total > LIMIT - cost: return {}
		paid.append({"hero_id": value, "level": level, "cost": cost})
		total += cost
		previous = value
	if total > hub.gold: return {}
	return {"paid_reserve": paid, "upkeep_paid": total}


static func valid_ledger(initial_party: Variant, paid: Variant, total: Variant, fallen_ids: Variant) -> bool:
	if typeof(initial_party) != TYPE_ARRAY or initial_party.size() < 1 or initial_party.size() > HeroHubState.MAX_PARTY: return false
	if typeof(paid) != TYPE_ARRAY or paid.size() > HeroHubState.MAX_ITEMS or initial_party.size() + paid.size() > HeroHubState.MAX_ITEMS: return false
	if typeof(total) != TYPE_INT or total < 0 or total > LIMIT or typeof(fallen_ids) != TYPE_ARRAY: return false
	var known: Dictionary = {}
	for value: Variant in initial_party:
		if typeof(value) != TYPE_INT or value < 1 or value >= LIMIT or known.has(value): return false
		known[value] = true
	var previous: int = 0
	var sum: int = 0
	for value: Variant in paid:
		if not ItemSimulationSnapshot._shape(value, {"hero_id": TYPE_INT, "level": TYPE_INT, "cost": TYPE_INT}): return false
		var row: Dictionary = value
		var hero_id: int = row.hero_id
		var level: int = row.level
		var cost: int = row.cost
		if hero_id <= previous or hero_id >= LIMIT or known.has(hero_id) or level < 1: return false
		var expected: int = BalanceV09Rules.upkeep(level)
		if expected < 0 or expected > LIMIT or cost != expected or sum > LIMIT - cost: return false
		known[hero_id] = true
		sum += cost
		previous = hero_id
	if sum != total or fallen_ids.size() > known.size(): return false
	var fallen: Dictionary = {}
	for value: Variant in fallen_ids:
		if typeof(value) != TYPE_INT or not known.has(value) or fallen.has(value): return false
		fallen[value] = true
	return true
