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
		printerr("FAIL EXPEDITION V09 FLOW: " + label)


func _source(seed_value: int) -> HeroHubState:
	var hub: HeroHubState = HeroHubState.create_v09(seed_value)
	if hub == null: return null
	hub.gold = 1000
	hub.essence = 200
	hub.memory_shards = 3
	hub.mage_deck.host_hero_id = hub.party[0]
	return hub if HeroHubState.from_dict(hub.to_dict()) != null else null


func _reserve_ids(hub: HeroHubState) -> Array[int]:
	var result: Array[int] = []
	for key: Variant in hub.heroes.keys():
		if typeof(key) == TYPE_INT and not hub.party.has(key): result.append(key)
	result.sort()
	return result


func _advance(hub: HeroHubState, action: String, args: Dictionary = {}) -> HeroHubState:
	if hub == null: return null
	var before: Dictionary = hub.to_dict()
	var result: ExpeditionTransitionResult = ExpeditionTransitions.apply(hub, action, args)
	check(result.is_ok(), "%s applies: %s" % [action, result.reason])
	if not result.is_ok(): return null
	check(hub.to_dict() == before, action + " leaves its source profile unchanged")
	return result.profile


func _refuse(hub: HeroHubState, action: String, args: Dictionary, label: String) -> void:
	if hub == null: return
	var before: Dictionary = hub.to_dict()
	var args_before: Dictionary = args.duplicate(true)
	var result: ExpeditionTransitionResult = ExpeditionTransitions.apply(hub, action, args)
	check(not result.is_ok() and not result.reason.is_empty(), label + " rejects")
	check(hub.to_dict() == before and args == args_before, label + " preserves profile and arguments")


func _start(seed_value: int) -> Dictionary:
	var source: HeroHubState = _source(seed_value)
	if source == null: return {}
	var bench: Array[int] = _reserve_ids(source)
	if bench.size() < 2: return {}
	var paid: int = bench[0]
	var unpaid: int = bench[1]
	var hub: HeroHubState = _advance(source, "start", {"paid_reserve_ids":[paid]})
	if hub == null: return {}
	check(hub.expedition.phase == "battle" and hub.expedition.upkeep_paid == 5 and hub.gold == 995,
		"one level-one reservist costs five gold once before the first battle")
	return {"hub":hub,"paid":paid,"unpaid":unpaid,"source":source}


func _receipt(hub: HeroHubState) -> Dictionary:
	var run: ExpeditionRunState = hub.expedition
	var hp: Dictionary = {}
	var gear: Dictionary = {}
	for row: Dictionary in run.checkpoint.inputs.heroes:
		var hero: HeroProgression = hub.heroes[row.id]
		hp[row.id] = int(hero.max_hp())
	for row: Dictionary in run.checkpoint.inputs.items:
		gear[row.id] = hub.item_definition(row.definition).armor_max
	return {"run_id":run.run_id,"node_id":run.current_node().id,"serial":run.battle_serial,
		"ruleset_id":run.ruleset_id,"victory":true,"hp":hp,"gear":gear,"host_has_died":false}


func _clear_improvements(source: HeroHubState) -> HeroHubState:
	var hub: HeroHubState = source
	for unused: int in 30:
		if hub == null: return null
		var selected: int = 0
		for id: int in hub.heroes:
			if (hub.heroes[id] as HeroProgression).available_points() > 0:
				selected = id
				break
		if selected == 0: return hub
		var hero: HeroProgression = hub.heroes[selected]
		var offer: Array[StringName] = hero.current_offer()
		check(not offer.is_empty(), "pending improvement has a saved offer")
		if offer.is_empty(): return null
		hub = _advance(hub, "choose_improvement", {"hero":selected,"parameter":str(offer[0]),
			"expected_choices":hero.direct.choices.size()})
	check(false, "all pending improvements finish within thirty choices")
	return null


func _choose_next(hub: HeroHubState) -> HeroHubState:
	var nodes: Array[int] = hub.expedition.available_nodes()
	if nodes.is_empty(): return null
	var selected: int = nodes[0]
	for id: int in nodes:
		var kind: String = hub.expedition.plan.nodes[id - 1].kind
		if kind in ["battle","elite","final"]:
			selected = id
			break
	return _advance(hub, "choose", {"node":selected})


func _roundtrip(hub: HeroHubState, label: String) -> void:
	if hub == null: return
	var restored: HeroHubState = HeroHubState.from_dict(hub.to_dict())
	check(restored != null and restored.to_dict() == hub.to_dict(), label + " survives full profile codec")


func _partial_victory_and_camp() -> void:
	var fixture: Dictionary = _start(992901)
	check(not fixture.is_empty(), "partial-victory fixture starts")
	if fixture.is_empty(): return
	var hub: HeroHubState = fixture.hub
	var paid: int = fixture.paid
	var unpaid: int = fixture.unpaid
	var dead_id: int = hub.party[1]
	var surviving_id: int = hub.party[0]
	var dead_items: Array[int] = []
	for item: Dictionary in hub.items.values():
		if item.hero_id == dead_id: dead_items.append(item.id)
	var receipt: Dictionary = _receipt(hub)
	receipt.hp[dead_id] = 0
	receipt.hp[surviving_id] = 3
	var worn_id: int = 0
	for row: Dictionary in hub.expedition.checkpoint.inputs.items:
		if row.hero_id == surviving_id and hub.item_definition(row.definition).armor_max > 0:
			worn_id = row.id
			break
	if worn_id > 0: receipt.gear[worn_id] = 0
	var old_paid_xp: int = (hub.heroes[paid] as HeroProgression).xp_tenths
	var old_unpaid_xp: int = (hub.heroes[unpaid] as HeroProgression).xp_tenths
	var outcome: HeroHubState = _advance(hub, "outcome", receipt)
	if outcome == null: return
	check(not outcome.heroes.has(dead_id) and not outcome.party.has(dead_id)
		and outcome.expedition.fallen_ids == [dead_id], "dead deployed hero is permanently removed")
	var removed: bool = true
	for id: int in dead_items: removed = removed and not outcome.items.has(id)
	check(removed, "all intrinsic items of the dead hero are removed")
	check(outcome.gold == 995 and outcome.expedition.gold == 40 and outcome.expedition.upkeep_paid == 5,
		"first victory awards forty escrow gold; upkeep is charged once")
	check((outcome.heroes[paid] as HeroProgression).xp_tenths == old_paid_xp + 100
		and (outcome.heroes[unpaid] as HeroProgression).xp_tenths == old_unpaid_xp,
		"paid reservist receives ten percent XP; unpaid bench receives none")
	check(outcome.battle_report.get("schema") == 9 and outcome.battle_report.get("room_kind") == "battle"
		and outcome.battle_report.get("upkeep_paid") == 5
		and outcome.battle_report.get("escrow_gold") == 40,
		"saved V9 report exposes room, upkeep and escrow")
	var paid_row: bool = false
	for row: Dictionary in outcome.battle_report.heroes:
		if row.id == paid and row.paid_reserve: paid_row = true
	check(paid_row, "saved report marks the paid reservist")
	_roundtrip(outcome, "partial-victory report")
	var bad_report: Dictionary = outcome.to_dict()
	bad_report.battle_report.heroes[0].xp_after += 1
	check(HeroHubState.from_dict(bad_report) == null, "report codec rejects forged XP delta")
	bad_report = outcome.to_dict()
	for row: Dictionary in bad_report.battle_report.heroes:
		if row.id == surviving_id: row.paid_reserve = true
	check(HeroHubState.from_dict(bad_report) == null, "report codec rejects forged paid-reserve flag")
	bad_report = outcome.to_dict()
	for row: Dictionary in bad_report.battle_report.heroes:
		if row.id == surviving_id:
			row.participated = false
			row.xp_before = row.xp_after
			row.level_before = row.level_after
	check(HeroHubState.from_dict(bad_report) == null, "open report binds living participation to the actual deployed party")
	bad_report = outcome.to_dict()
	bad_report.battle_report.offered_types[0] = "card.return_to_life"
	check(HeroHubState.from_dict(bad_report) == null, "report codec rejects retired V1 card type")
	bad_report = outcome.to_dict()
	bad_report.battle_report.open = false
	check(HeroHubState.from_dict(bad_report) == null, "pending reward report cannot be closed in the codec")
	check(PostBattleRules.repair_quote(outcome, surviving_id).is_empty(),
		"V9 report offers no paid postbattle armor repair")
	var repair_before: Dictionary = outcome.to_dict()
	check(not outcome.repair_after_battle(surviving_id) and outcome.to_dict() == repair_before,
		"V9 paid postbattle repair refuses without changing profile")
	_refuse(outcome, "outcome", receipt, "duplicate outcome after reward phase")
	var rewarded: HeroHubState = _advance(outcome, "reward", {"index":0})
	if rewarded == null: return
	_refuse(rewarded, "reward", {"index":0}, "duplicate reward")
	rewarded = _clear_improvements(rewarded)
	if rewarded == null: return
	var next: HeroHubState = _choose_next(rewarded)
	if next == null: return
	for unused: int in 6:
		if next.expedition.phase == "battle": break
		if next.expedition.phase == "service":
			next = _advance(next, "continue")
		elif next.expedition.phase == "route":
			next = _choose_next(next)
		if next == null: return
	check(next.expedition.phase == "battle" and next.heroes[surviving_id].hp_current == next.heroes[surviving_id].max_hp()
		and (worn_id == 0 or next.items[worn_id].remaining == next.item_definition(next.items[worn_id].definition).armor_max),
		"next battle restores survivor HP and intrinsic armor after previous damage")


func _defeat_after_reward() -> void:
	var fixture: Dictionary = _start(992902)
	if fixture.is_empty():
		check(false, "defeat fixture starts")
		return
	var hub: HeroHubState = fixture.hub
	var paid: int = fixture.paid
	var unpaid: int = fixture.unpaid
	hub = _advance(hub, "outcome", _receipt(hub))
	if hub == null: return
	hub = _advance(hub, "reward", {"index":0})
	hub = _clear_improvements(hub)
	if hub == null: return
	hub = _choose_next(hub)
	if hub == null: return
	for unused: int in 6:
		if hub.expedition.phase == "battle": break
		if hub.expedition.phase == "service": hub = _advance(hub, "continue")
		elif hub.expedition.phase == "route": hub = _choose_next(hub)
		if hub == null: return
	check(hub.expedition.phase == "battle", "route reaches next battle after first reward")
	if hub.expedition.phase != "battle": return
	var gained_paid: int = (hub.heroes[paid] as HeroProgression).xp_tenths
	var old_unpaid: int = (hub.heroes[unpaid] as HeroProgression).xp_tenths
	var receipt: Dictionary = _receipt(hub)
	for id: int in hub.party: receipt.hp[id] = 0
	receipt.victory = false; receipt.host_has_died = true
	var lost: HeroHubState = _advance(hub, "outcome", receipt)
	if lost == null: return
	check(lost.phase == "hub" and lost.expedition == null and lost.party.is_empty(),
		"total defeat ends expedition and removes deployed heroes")
	check(lost.gold == 995 and lost.memory_shards == 3 and lost.essence == 200,
		"defeat loses escrow gold and cards without awarding shards or essence")
	check((lost.heroes[paid] as HeroProgression).xp_tenths == gained_paid
		and (lost.heroes[unpaid] as HeroProgression).xp_tenths == old_unpaid,
		"living paid bench keeps earned XP; unpaid bench remains unchanged")
	check(lost.battle_report.get("return_reason") == "defeat" and lost.battle_report.get("gold_lost", 0) > 0
		and lost.battle_report.get("schema") == 9, "defeat report records lost escrow in V9 codec")
	_roundtrip(lost, "defeat report")


func _complete_route() -> void:
	var fixture: Dictionary = _start(992903)
	if fixture.is_empty():
		check(false, "completion fixture starts")
		return
	var hub: HeroHubState = fixture.hub
	var paid: int = fixture.paid
	var initial_rng: int = hub.rng_state
	var fights: int = 0
	var normal_count: int = 0
	var elite_count: int = 0
	var total_xp: int = 0
	var cache_gold: int = 0
	for unused: int in 25:
		if hub == null or hub.phase == "hub": break
		match hub.expedition.phase:
			"battle":
				fights += 1
				var kind: String = hub.expedition.current_node().kind
				if kind == "battle":
					normal_count += 1
					total_xp += 100
				elif kind == "elite":
					elite_count += 1
					total_xp += 150
				else:
					total_xp += 200
				hub = _advance(hub, "outcome", _receipt(hub))
			"reward":
				hub = _advance(hub, "reward", {"index":0})
			"route":
				hub = _clear_improvements(hub)
				if hub != null:
					hub = _choose_next(hub)
					if hub != null and hub.expedition.current_node().kind == "cache":
						cache_gold += ExpeditionCatalog.RICH_CACHE_GOLD if hub.expedition.current_node().modifier == "rich" else ExpeditionCatalog.CACHE_GOLD
			"service", "camp_departure":
				hub = _advance(hub, "continue")
			_:
				check(false, "known V9 route phase")
				return
	if hub == null: return
	check(hub.phase == "hub" and hub.expedition == null and fights >= 3,
		"successful route reaches final reward and returns to hub")
	if hub.phase != "hub": return
	check(hub.gold == 995 + hub.battle_report.escrow_gold + 100 and hub.memory_shards == 4,
		"completion banks all escrow plus one hundred return gold and one shard")
	check(hub.battle_report.escrow_gold == normal_count * 40 + elite_count * 60 + 80 + cache_gold
		and hub.battle_report.gold_awarded == hub.battle_report.escrow_gold + 100,
		"escrow sums literal room rewards 40/60/80 plus caches; final banks one hundred")
	var deployed_xp: int = (hub.heroes[hub.party[0]] as HeroProgression).xp_tenths
	check((hub.heroes[paid] as HeroProgression).xp_tenths == total_xp and deployed_xp == total_xp * 10,
		"paid bench receives one tenth of each room XP; deployed hero receives full XP")
	check(hub.battle_report.return_reason == "completed" and hub.battle_report.room_kind == "final"
		and hub.battle_report.memory_shards_awarded == 1 and hub.battle_report.upkeep_paid == 5,
		"completed report retains final room, shard and single upfront upkeep")
	check(hub.essence == 200 + hub.battle_report.recycled_count * 10,
		"each returned found card contributes ten essence")
	var discovered: Array = hub.mage_deck.forge_discovered_types
	var distinct: Dictionary = {}
	for type_id: String in discovered: distinct[type_id] = true
	check(distinct.size() == discovered.size() and hub.battle_report.returned_cards.size() == 10 + hub.battle_report.recycled_count,
		"returned cards keep unique discovered types and include inactive found copies")
	check(hub.heroes.has(paid) and hub.rng_state != initial_rng,
		"paid bench survives and hub candidates refresh at return")
	_roundtrip(hub, "completed report")
	_refuse(hub, "reward", {"index":0}, "reward after final return")
	_refuse(hub, "outcome", {}, "outcome after final return")


func _camp_reinforcement() -> void:
	var fixture: Dictionary = _start(992904)
	if fixture.is_empty():
		check(false, "camp fixture starts")
		return
	var hub: HeroHubState = fixture.hub
	var paid: int = fixture.paid
	var unpaid: int = fixture.unpaid
	var old_host: int = hub.expedition.host_hero_id
	var receipt: Dictionary = _receipt(hub)
	receipt.hp[old_host] = 0
	receipt.host_has_died = true
	hub = _advance(hub, "outcome", receipt)
	if hub == null: return
	check(hub.expedition.host_hero_id == 0 and hub.mage_deck.host_hero_id == 0,
		"host death clears expedition and deck host binding")
	_refuse(hub, "reinforce", {"hero":paid}, "reinforcement outside camp departure")
	hub = _advance(hub, "reward", {"index":0})
	if hub == null: return
	var replacement_host: int = hub.party[0]
	hub = _advance(hub, "select_host", {"hero":replacement_host})
	if hub == null: return
	check(hub.expedition.host_hero_id == replacement_host and hub.mage_deck.host_hero_id == replacement_host,
		"living survivor becomes the host after prior host death")
	for unused: int in 18:
		if hub == null or hub.expedition.phase == "camp_departure": break
		match hub.expedition.phase:
			"route":
				hub = _clear_improvements(hub)
				if hub != null: hub = _choose_next(hub)
			"battle": hub = _advance(hub, "outcome", _receipt(hub))
			"reward": hub = _advance(hub, "reward", {"index":0})
			"service": hub = _advance(hub, "continue")
			_: return
	if hub == null: return
	check(hub.expedition.phase == "camp_departure" and hub.expedition.current_node().kind == "camp",
		"opening route reaches camp departure with paid bench still available")
	if hub.expedition.phase != "camp_departure": return
	_refuse(hub, "reinforce", {"hero":unpaid}, "unpaid bench reinforcement")
	_refuse(hub, "reinforce", {"hero":hub.party[0]}, "current-party reinforcement")
	_refuse(hub, "reinforce", {"hero":hub.next_id + 1}, "foreign reinforcement")
	hub = _clear_improvements(hub)
	if hub == null: return
	var count_before: int = hub.party.size()
	var paid_xp_before: int = (hub.heroes[paid] as HeroProgression).xp_tenths
	var unpaid_xp_before: int = (hub.heroes[unpaid] as HeroProgression).xp_tenths
	hub = _advance(hub, "reinforce", {"hero":paid})
	if hub == null: return
	check(hub.party.size() == count_before + 1 and hub.party.has(paid),
		"paid living reservist fills the camp vacancy")
	_refuse(hub, "reinforce", {"hero":paid}, "duplicate or full-party reinforcement")
	_roundtrip(hub, "camp reinforcement and host selection")
	hub = _advance(hub, "continue")
	if hub == null: return
	for unused: int in 6:
		if hub.expedition.phase == "battle": break
		if hub.expedition.phase == "route":
			hub = _clear_improvements(hub)
			if hub != null: hub = _choose_next(hub)
		elif hub.expedition.phase == "service": hub = _advance(hub, "continue")
		if hub == null: return
	check(hub.expedition.phase == "battle" and hub.party.has(paid),
		"reinforced reservist deploys in the next combat")
	if hub.expedition.phase != "battle": return
	var kind: String = hub.expedition.current_node().kind
	var expected_xp: int = 150 if kind == "elite" else (200 if kind == "final" else 100)
	hub = _advance(hub, "outcome", _receipt(hub))
	if hub == null: return
	check((hub.heroes[paid] as HeroProgression).xp_tenths == paid_xp_before + expected_xp * 10
		and (hub.heroes[unpaid] as HeroProgression).xp_tenths == unpaid_xp_before,
		"deployed paid reservist receives full room XP once; unpaid bench receives none")


func _early_leave_with_inactive_found_cards() -> void:
	var fixture: Dictionary = _start(992905)
	if fixture.is_empty():
		check(false, "early-leave fixture starts")
		return
	var hub: HeroHubState = fixture.hub
	for unused: int in 18:
		if hub == null or hub.expedition.phase == "camp_departure": break
		match hub.expedition.phase:
			"battle": hub = _advance(hub, "outcome", _receipt(hub))
			"reward": hub = _advance(hub, "reward", {"index":0})
			"route":
				hub = _clear_improvements(hub)
				if hub != null: hub = _choose_next(hub)
			"service": hub = _advance(hub, "continue")
			_: return
	if hub == null: return
	check(hub.expedition.phase == "camp_departure" and hub.expedition.cards.size() > 10,
		"camp has at least one found card to deactivate")
	if hub.expedition.phase != "camp_departure" or hub.expedition.cards.size() <= 10: return
	var base_ids: Array[int] = []
	for id: int in range(1, 11): base_ids.append(id)
	hub = _advance(hub, "deck_compose", {"active_ids":base_ids})
	if hub == null: return
	check(hub.expedition.active_ids == base_ids, "camp deck composition leaves found cards inactive")
	var expected_escrow: int = hub.expedition.gold
	var found_count: int = hub.expedition.cards.size() - 10
	var expected_found_types: Dictionary = {}
	for card: Dictionary in hub.expedition.cards:
		if card.origin == "found": expected_found_types[card.type_id] = true
	var rng_before: int = hub.rng_state
	var next_id_before: int = hub.next_id
	var left: HeroHubState = _advance(hub, "leave")
	if left == null: return
	check(left.phase == "hub" and left.expedition == null and left.gold == 995 + expected_escrow
		and left.memory_shards == 3, "early exit banks escrow without completion gold or boss shard")
	check(left.battle_report.return_reason == "early" and left.battle_report.gold_awarded == expected_escrow
		and left.battle_report.escrow_shards == 0 and left.battle_report.memory_shards_awarded == 0,
		"early-exit report records escrow without completion reward")
	check(left.essence == 200 + found_count * 10 and left.battle_report.recycled_count == found_count,
		"each found copy yields ten essence even when inactive")
	var inactive_count: int = 0
	for card: Dictionary in left.battle_report.returned_cards:
		if card.origin == "found" and not card.was_active: inactive_count += 1
	check(inactive_count == found_count, "all found cards record inactive return disposition")
	var all_discovered: bool = true
	for type_id: String in expected_found_types:
		all_discovered = all_discovered and left.mage_deck.forge_discovered_types.has(type_id)
	check(all_discovered, "inactive found card types enter the persistent discovery set")
	check(left.rng_state != rng_before and left.next_id == next_id_before + HeroCatalog.class_ids(4).size(),
		"early return refreshes candidate IDs and RNG exactly once")
	_roundtrip(left, "early-exit report and inactive cards")
	_refuse(left, "leave", {}, "duplicate early exit")
	check(left.dismiss_battle_report() and not left.battle_report.open,
		"early-exit report can be dismissed after return")
	for unused: int in 30:
		var selected: int = 0
		for id: int in left.heroes:
			if (left.heroes[id] as HeroProgression).available_points() > 0:
				selected = id
				break
		if selected == 0: break
		var hero: HeroProgression = left.heroes[selected]
		var offer: Array[StringName] = hero.current_offer()
		if offer.is_empty():
			check(false, "hub improvement has an offer before restart")
			return
		check(left.choose_improvement(selected, offer[0], hero.direct.choices.size()),
			"hub resolves earned improvement before next expedition")
	check(HeroHubState.from_dict(left.to_dict()) != null, "closed V9 report remains valid after hub improvements")
	var restarted: HeroHubState = _advance(left, "start", {"paid_reserve_ids":[]})
	check(restarted != null and restarted.expedition != null and restarted.expedition.phase == "battle",
		"closed prior report admits a fresh V9 expedition")


func run() -> void:
	_partial_victory_and_camp()
	_defeat_after_reward()
	_complete_route()
	_camp_reinforcement()
	_early_leave_with_inactive_found_cards()
	print("EXPEDITION V09 FLOW RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
