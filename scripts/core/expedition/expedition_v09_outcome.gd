extends RefCounted
class_name ExpeditionV09Outcome

const _RECEIPT_SHAPE: Dictionary = {
	"run_id": TYPE_INT, "node_id": TYPE_INT, "serial": TYPE_INT, "ruleset_id": TYPE_STRING,
	"victory": TYPE_BOOL, "hp": TYPE_DICTIONARY, "gear": TYPE_DICTIONARY, "host_has_died": TYPE_BOOL,
}


static func _failed(reason: StringName) -> Dictionary:
	return {"reason": reason}


static func _whole(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and value >= 0 and float(value) == floorf(float(value))


## Результат боя проверяется по неизменённым входам checkpoint до каких-либо выплат и потерь.
static func inspect(hub: HeroHubState, receipt: Dictionary) -> Dictionary:
	if hub == null or hub.rules_version != 9 or hub.phase != "expedition" or hub.expedition == null: return _failed(&"expedition/invalid_profile")
	var run: ExpeditionRunState = hub.expedition
	if not run.is_v09() or run.phase != "battle": return _failed(&"expedition/invalid_profile")
	if HeroHubState.from_dict(hub.to_dict()) == null: return _failed(&"expedition/invalid_profile")
	var checkpoint: Dictionary = run.checkpoint
	if not ItemSimulationSnapshot._shape(checkpoint.get("inputs"), {"heroes": TYPE_ARRAY, "items": TYPE_ARRAY, "seed": TYPE_INT}): return _failed(&"expedition/invalid_profile")
	if not ItemSimulationSnapshot._shape(receipt, _RECEIPT_SHAPE): return _failed(&"expedition/invalid_receipt")
	if receipt["ruleset_id"] != run.ruleset_id: return _failed(&"expedition/invalid_ruleset")
	if receipt["run_id"] != run.run_id or receipt["node_id"] != run.current_node().get("id") or receipt["serial"] != run.battle_serial: return _failed(&"expedition/stale_receipt")
	var inputs: Dictionary = checkpoint["inputs"]
	var deployed: Array[int] = []
	for row: Dictionary in inputs["heroes"]: deployed.append(row["id"])
	if deployed != hub.party or receipt["hp"].size() != deployed.size() or receipt["gear"].size() != inputs["items"].size(): return _failed(&"expedition/incomplete_receipt")
	var dead: Array[int] = []
	var living: int = 0
	var hp: Dictionary = receipt["hp"]
	for id: Variant in hp:
		if typeof(id) != TYPE_INT or not deployed.has(id): return _failed(&"expedition/invalid_hp")
		var hero: HeroProgression = hub.heroes.get(id)
		if hero == null or not _whole(hp[id]) or float(hp[id]) > hero.max_hp(): return _failed(&"expedition/invalid_hp")
	for id: int in deployed:
		if not hp.has(id): return _failed(&"expedition/incomplete_receipt")
		if float(hp[id]) == 0.0: dead.append(id)
		else: living += 1
	if receipt["victory"] != (living > 0): return _failed(&"expedition/invalid_victory")
	if not hp.has(run.host_hero_id) or receipt["host_has_died"] != (float(hp[run.host_hero_id]) == 0.0): return _failed(&"expedition/invalid_host")
	var gear: Dictionary = receipt["gear"]
	var expected_gear: Dictionary = {}
	for row: Dictionary in inputs["items"]: expected_gear[row["id"]] = row["definition"]
	for id: Variant in gear:
		if typeof(id) != TYPE_INT or not expected_gear.has(id) or not _whole(gear[id]): return _failed(&"expedition/invalid_gear")
		var definition: ItemDef = hub.item_definition(expected_gear[id])
		if definition == null or float(gear[id]) > float(definition.armor_max): return _failed(&"expedition/invalid_gear")
	for id: int in expected_gear:
		if not gear.has(id): return _failed(&"expedition/incomplete_receipt")
	return {"reason": &"", "deployed": deployed.duplicate(), "dead": dead.duplicate(),
		"hp": hp.duplicate(true), "gear": gear.duplicate(true), "host_died": receipt["host_has_died"]}
