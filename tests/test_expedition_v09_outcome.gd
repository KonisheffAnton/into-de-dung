extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL EXPEDITION V09 OUTCOME: " + label)


func _hub(seed_value: int) -> HeroHubState:
	var source: HeroHubState = HeroHubState.create_v09(seed_value)
	if source == null: return null
	source.mage_deck.host_hero_id = source.party[0]
	if HeroHubState.from_dict(source.to_dict()) == null: return null
	var started: ExpeditionTransitionResult = ExpeditionTransitions.apply(source, "start")
	return started.profile if started.is_ok() else null


func _receipt(hub: HeroHubState) -> Dictionary:
	var run: ExpeditionRunState = hub.expedition
	var hp: Dictionary = {}
	var gear: Dictionary = {}
	for row: Dictionary in run.checkpoint.inputs.heroes:
		var hero: HeroProgression = hub.heroes[row.id]
		hp[row.id] = hero.max_hp()
	for row: Dictionary in run.checkpoint.inputs.items:
		gear[row.id] = hub.item_definition(row.definition).armor_max
	return {"run_id": run.run_id, "node_id": run.current_node().id, "serial": run.battle_serial,
		"ruleset_id": run.ruleset_id, "victory": true, "hp": hp, "gear": gear,
		"host_has_died": false}


func _reject(hub: HeroHubState, receipt: Dictionary, label: String) -> void:
	var profile_before: Dictionary = hub.to_dict()
	var receipt_before: Dictionary = receipt.duplicate(true)
	var rng_before: int = hub.rng_state
	var expedition_rng_before: int = hub.expedition_rng_state
	var result: Dictionary = ExpeditionV09Outcome.inspect(hub, receipt)
	check(result.size() == 1 and result.get("reason", &"") is StringName and result.get("reason", &"") != &"",
		label + " rejects with a reason and no partial success")
	check(hub.to_dict() == profile_before and var_to_bytes(receipt) == var_to_bytes(receipt_before) and hub.rng_state == rng_before
		and hub.expedition_rng_state == expedition_rng_before,
		label + " leaves source profile, receipt and RNG states untouched")


func _successful_outcomes() -> void:
	var hub: HeroHubState = _hub(98011)
	check(hub != null and hub.expedition != null and hub.expedition.is_v09() and hub.expedition.phase == "battle",
		"real V9 profile enters an active first-battle checkpoint")
	if hub == null: return
	var receipt: Dictionary = _receipt(hub)
	var profile_before: Dictionary = hub.to_dict()
	var receipt_before: Dictionary = receipt.duplicate(true)
	var result: Dictionary = ExpeditionV09Outcome.inspect(hub, receipt)
	check(result.get("reason", &"invalid") == &"" and result.get("deployed", []) == hub.party
		and result.get("dead", [1]).is_empty() and result.get("hp", {}) == receipt.hp
		and result.get("gear", {}) == receipt.gear and result.get("host_died", true) == false,
		"victory returns exact deployed order, full HP and gear without deaths")
	result.deployed.clear(); result.hp.clear(); result.gear.clear()
	check(receipt == receipt_before and hub.to_dict() == profile_before,
		"successful result owns detached arrays and dictionaries; profile and receipt remain unchanged")

	var partial: Dictionary = _receipt(hub)
	var fallen_id: int = hub.party[1]
	partial.hp[fallen_id] = 0
	var first_item: Dictionary = hub.expedition.checkpoint.inputs.items[0]
	partial.gear[first_item.id] = 0.0
	var partial_result: Dictionary = ExpeditionV09Outcome.inspect(hub, partial)
	check(partial_result.get("reason", &"invalid") == &"" and partial_result.get("dead", []) == [fallen_id]
		and partial_result.get("deployed", []) == hub.party and not partial_result.get("host_died", true)
		and partial_result.get("gear", {}).get(first_item.id) == 0.0,
		"partial victory preserves party order and accepts zero whole remaining gear")
	var host_loss: Dictionary = _receipt(hub)
	host_loss.hp[hub.expedition.host_hero_id] = 0.0
	host_loss.host_has_died = true
	var host_result: Dictionary = ExpeditionV09Outcome.inspect(hub, host_loss)
	check(host_result.get("reason", &"invalid") == &"" and host_result.get("dead", []) == [hub.expedition.host_hero_id]
		and host_result.get("host_died", false) and host_loss.victory,
		"host can die during an otherwise victorious battle")
	var defeat: Dictionary = _receipt(hub)
	for id: int in hub.party: defeat.hp[id] = 0
	defeat.victory = false; defeat.host_has_died = true
	var defeat_result: Dictionary = ExpeditionV09Outcome.inspect(hub, defeat)
	check(defeat_result.get("reason", &"invalid") == &"" and defeat_result.get("dead", []) == hub.party
		and defeat_result.get("host_died", false), "all deployed dead is a valid defeat")
	check(hub.to_dict() == profile_before, "all pure outcome inspections preserve the active expedition profile")


func _malformed_receipts() -> void:
	var hub: HeroHubState = _hub(98012)
	check(hub != null, "malformed matrix starts from a real V9 battle")
	if hub == null: return
	var base: Dictionary = _receipt(hub)
	var changed: Dictionary = base.duplicate(true)
	changed["extra"] = 1
	_reject(hub, changed, "extra receipt field")
	for key: String in ["run_id", "node_id", "serial"]:
		changed = base.duplicate(true); changed[key] = int(changed[key]) + 1
		_reject(hub, changed, "stale " + key)
	changed = base.duplicate(true); changed.ruleset_id = "u14-deck-v1"
	_reject(hub, changed, "wrong ruleset")
	changed = base.duplicate(true); changed.erase("host_has_died")
	_reject(hub, changed, "missing host flag")
	var hero_id: int = hub.party[0]
	changed = base.duplicate(true); changed.hp.erase(hero_id)
	_reject(hub, changed, "missing deployed HP")
	changed = base.duplicate(true); changed.hp[hub.next_id + 1] = 1
	_reject(hub, changed, "foreign HP")
	changed = base.duplicate(true); changed.hp.erase(hero_id); changed.hp[str(hero_id)] = 1
	_reject(hub, changed, "string hero key")
	for value: Variant in [-1, 1.5, true, NAN, (hub.heroes[hero_id] as HeroProgression).max_hp() + 1.0]:
		changed = base.duplicate(true); changed.hp[hero_id] = value
		_reject(hub, changed, "invalid HP value " + str(value))
	changed = base.duplicate(true); changed.victory = false
	_reject(hub, changed, "victory with living deployed")
	changed = base.duplicate(true); changed.host_has_died = true
	_reject(hub, changed, "host death flag with living host")
	var item: Dictionary = hub.expedition.checkpoint.inputs.items[0]
	changed = base.duplicate(true); changed.gear.erase(item.id)
	_reject(hub, changed, "missing checkpoint gear")
	changed = base.duplicate(true); changed.gear[hub.next_item_id + 1] = 0
	_reject(hub, changed, "foreign gear")
	changed = base.duplicate(true); changed.gear.erase(item.id); changed.gear[str(item.id)] = 0
	_reject(hub, changed, "string item key")
	for value: Variant in [-1, 0.5, false, NAN, hub.item_definition(item.definition).armor_max + 1]:
		changed = base.duplicate(true); changed.gear[item.id] = value
		_reject(hub, changed, "invalid gear value " + str(value))
	var dead_host: Dictionary = base.duplicate(true)
	dead_host.hp[hub.expedition.host_hero_id] = 0
	_reject(hub, dead_host, "dead host with false death flag")
	var all_dead: Dictionary = base.duplicate(true)
	for id: int in hub.party: all_dead.hp[id] = 0
	all_dead.host_has_died = true
	_reject(hub, all_dead, "victory flag with all deployed dead")


func _invalid_profile() -> void:
	var hub: HeroHubState = _hub(98013)
	check(hub != null, "profile rejection starts from a real checkpoint")
	if hub == null: return
	var receipt: Dictionary = _receipt(hub)
	var legacy: HeroHubState = HeroHubState.create(98014)
	check(ExpeditionV09Outcome.inspect(legacy, receipt).get("reason", &"") != &"",
		"legacy hub cannot claim a V9 outcome")
	hub.expedition.checkpoint["inputs"]["items"].pop_back()
	_reject(hub, receipt, "checkpoint inputs altered after battle start")


func run() -> void:
	_successful_outcomes()
	_malformed_receipts()
	_invalid_profile()
	print("EXPEDITION V09 OUTCOME RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
