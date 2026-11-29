extends RefCounted
class_name ExpeditionV09Transitions

## Вызывается общей транзакцией на проверенной копии; отказ не публикует её.
static func apply(hub: HeroHubState, action: String, args: Dictionary) -> String:
	if action == "start": return _start(hub, args)
	var run := hub.expedition
	if hub.phase != "expedition" or run == null or not run.is_v09(): return "expedition/not_active"
	if action == "outcome": return _outcome(hub, args)
	if action == "reward": return _reward(hub, args)
	if action == "select_host":
		if run.phase == "battle" or run.host_hero_id != 0 or not ItemSimulationSnapshot._shape(args, {"hero":TYPE_INT}) or not hub.party.has(args.hero): return "expedition/host_unavailable"
		run.host_hero_id = args.hero; hub.mage_deck.host_hero_id = args.hero
		return ""
	if action == "choose": return _choose(hub, args)
	if action == "reinforce": return _reinforce(hub, args)
	if action == "deck_compose":
		if run.phase != "camp_departure" or not ItemSimulationSnapshot._shape(args, {"active_ids":TYPE_ARRAY}): return "expedition/deck_unavailable"
		var ids: Array[int] = []
		for id: Variant in args.active_ids:
			if typeof(id) != TYPE_INT or id < 1 or id >= run.next_card_id or ids.has(id): return "expedition/invalid_deck"
			ids.append(id)
		if ids.size() < 10: return "expedition/invalid_deck"
		ids.sort(); run.active_ids = ids
		return ""
	if action == "service":
		if run.phase != "service" or not ItemSimulationSnapshot._shape(args, {"kind":TYPE_STRING}) or args.kind not in ["heal", "repair"]: return "expedition/service_unavailable"
		# Новому бою ремонт не нужен; необязательная остановка лишь обновляет показанные остатки.
		if args.kind == "heal":
			for id: int in hub.party: hub.heroes[id].hp_current = hub.heroes[id].max_hp()
		else:
			for item: Dictionary in hub.items.values():
				if hub.party.has(item.hero_id): item.remaining = hub.item_definition(item.definition).armor_max
		_finish_service(run)
		return ""
	if action == "continue":
		if not args.is_empty(): return "expedition/exit_unavailable"
		if run.phase == "service": _finish_service(run); return ""
		if run.phase == "camp_departure": _resolve(run); return ""
		return "expedition/exit_unavailable"
	if action == "leave":
		if run.phase != "camp_departure" or not args.is_empty(): return "expedition/exit_unavailable"
		hub.battle_report = ExpeditionV09Report.begin(hub, true, true)
		return _finish(hub, false, false)
	if action == "choose_improvement":
		if run.phase == "battle" or not ItemSimulationSnapshot._shape(args, {"hero":TYPE_INT,"parameter":TYPE_STRING,"expected_choices":TYPE_INT}): return "expedition/invalid_improvement"
		var hero := hub.heroes.get(args.hero) as HeroProgression
		if hero == null: return "expedition/invalid_improvement"
		return "" if hero.choose_improvement(StringName(args.parameter), args.expected_choices) else "expedition/invalid_improvement"
	return "expedition/unknown_action"

static func _start(hub: HeroHubState, args: Dictionary) -> String:
	if hub.phase != "hub" or hub.party.is_empty() or hub.run_serial >= ExpeditionRunState.MAX_VALUE: return "expedition/cannot_start"
	for key: Variant in args:
		if typeof(key) != TYPE_STRING or key not in ["host_hero_id", "paid_reserve_ids"]: return "expedition/cannot_start"
	var host_id: int = hub.mage_deck.host_hero_id
	if args.has("host_hero_id") and (typeof(args.host_hero_id) != TYPE_INT or args.host_hero_id != host_id): return "expedition/cannot_start"
	if host_id == 0 or not hub.party.has(host_id): return "expedition/host_required"
	for hero: HeroProgression in hub.heroes.values():
		if hero.available_points() != 0: return "expedition/pending_improvements"
	var upkeep := ExpeditionV09Roster.plan_upkeep(hub, args.get("paid_reserve_ids", []))
	if upkeep.is_empty(): return "expedition/invalid_upkeep"
	var rng := RandomNumberGenerator.new(); rng.state = hub.expedition_rng_state
	var plan := ExpeditionRulesRegistry.generate_plan(int(rng.randi()), true, 9)
	if not ExpeditionGenerator.valid(plan): return "expedition/invalid_plan"
	var run := ExpeditionRunState.new()
	run.ruleset_id = ExpeditionRulesRegistry.DECK_V09
	run.run_id = hub.run_serial + 1; run.plan = plan; run.host_hero_id = host_id
	run.initial_party = hub.party.duplicate()
	run.paid_reserve.assign(upkeep.paid_reserve)
	run.upkeep_paid = upkeep.upkeep_paid
	for type_id: String in hub.mage_deck.base_types:
		run.cards.append({"id":run.next_card_id,"type_id":type_id,"origin":"base"})
		run.active_ids.append(run.next_card_id); run.next_card_id += 1
	hub.gold -= run.upkeep_paid
	hub.run_serial = run.run_id; hub.expedition_rng_state = rng.state
	if not hub.battle_report.is_empty(): hub.battle_report.open = false
	hub.expedition = run; hub.phase = "expedition"
	run.ordinary_item_ids = hub.battle_items()
	return _choose(hub, {"node":1})

static func _choose(hub: HeroHubState, args: Dictionary) -> String:
	var run := hub.expedition
	if not ItemSimulationSnapshot._shape(args, {"node":TYPE_INT}) or run.phase != "route" or not run.available_nodes().has(args.node): return "expedition/node_unavailable"
	if run.host_hero_id == 0: return "expedition/host_required"
	var node: Dictionary = run.plan.nodes[args.node - 1]
	if not hub.battle_report.is_empty(): hub.battle_report.open = false
	if node.kind in ["battle", "elite", "final"]:
		for id: int in hub.party:
			if hub.heroes[id].available_points() != 0: return "expedition/pending_improvements"
		run.route.append(args.node)
		for id: int in hub.party: hub.heroes[id].hp_current = hub.heroes[id].max_hp()
		for item: Dictionary in hub.items.values():
			if hub.party.has(item.hero_id): item.remaining = hub.item_definition(item.definition).armor_max
		run.phase = "battle"; run.battle_serial += 1
		run.checkpoint = ExpeditionRunState.make_checkpoint(hub, node.battle_seed)
	elif node.kind == "cache":
		var amount: int = ExpeditionCatalog.RICH_CACHE_GOLD if node.modifier == "rich" else ExpeditionCatalog.CACHE_GOLD
		if run.gold > ExpeditionRunState.MAX_VALUE - amount: return "expedition/overflow"
		run.route.append(args.node); run.gold += amount; run.resolved.append(args.node)
	else:
		run.route.append(args.node); run.phase = "service"
	return ""


static func _outcome(hub: HeroHubState, receipt: Dictionary) -> String:
	var checked: Dictionary = ExpeditionV09Outcome.inspect(hub, receipt)
	if checked.reason != &"": return String(checked.reason)
	var run: ExpeditionRunState = hub.expedition
	var report: Dictionary = ExpeditionV09Report.begin(hub, receipt.victory)
	for id: int in checked.deployed: hub.heroes[id].hp_current = float(checked.hp[id])
	for id: int in checked.gear: hub.items[id].remaining = checked.gear[id]
	for id: int in checked.dead:
		run.fallen.append(hub.heroes[id].name)
		run.fallen_ids.append(id)
		hub.party.erase(id)
		hub.heroes.erase(id)
	# Неотъемлемые вещи погибшего не становятся складскими предметами другого класса.
	for id: int in hub.items.keys():
		if checked.dead.has(hub.items[id].hero_id): hub.items.erase(id)
	run.ordinary_item_ids = hub.battle_items()
	if checked.host_died:
		run.host_hero_id = 0; hub.mage_deck.host_hero_id = 0
	run.checkpoint.clear()
	if not receipt.victory:
		ExpeditionV09Report.update_rows(hub, report, checked.hp)
		hub.battle_report = report
		return _finish(hub, true, false)
	var reward: Dictionary = _reward_values(run.current_node().kind)
	if run.gold > ExpeditionRunState.MAX_VALUE - int(reward.gold): return "expedition/overflow"
	run.gold += int(reward.gold)
	run.memory_shards += int(reward.shards)
	var paid: Array[int] = []
	for entry: Dictionary in run.paid_reserve: paid.append(entry.hero_id)
	for id: int in hub.heroes:
		var multiplier: int = 10 if checked.deployed.has(id) else (1 if paid.has(id) else 0)
		if multiplier > 0 and not hub.heroes[id].award_experience_tenths(int(reward.xp) * multiplier): return "expedition/overflow"
	report.gold_awarded = reward.gold
	report.memory_shards_awarded = reward.shards
	report.escrow_gold = run.gold; report.escrow_shards = run.memory_shards
	ExpeditionV09Report.update_rows(hub, report, checked.hp)
	var previous_points: int = hub.achievements.total_points
	report.achievements = hub.achievements.record(true, checked.dead.is_empty(), run.current_node().kind == "final")
	report.points_awarded = hub.achievements.total_points - previous_points
	hub.battle_report = report
	run.phase = "reward"
	return ""


static func _reward(hub: HeroHubState, args: Dictionary) -> String:
	var run: ExpeditionRunState = hub.expedition
	if run.phase != "reward" or not ItemSimulationSnapshot._shape(args, {"index":TYPE_INT}) or args.index < -1 or args.index > 2: return "expedition/reward_unavailable"
	var report: Dictionary = hub.battle_report
	if report.get("ruleset_id") != ExpeditionRulesRegistry.DECK_V09 or report.get("reward_state") != "pending": return "expedition/invalid_report"
	if args.index >= 0:
		var type_id: String = run.current_node().reward[args.index]
		run.cards.append({"id":run.next_card_id,"type_id":type_id,"origin":"found"})
		run.active_ids.append(run.next_card_id)
		report.selected_type = type_id; report.selected_card_id = run.next_card_id
		run.next_card_id += 1
	report.reward_state = "skipped" if args.index == -1 else "chosen"
	run.reward_decisions.append({"node_id":run.current_node().id,"choice_index":args.index})
	if run.current_node().kind == "final": return _finish(hub, false, true)
	_resolve(run)
	return ""


static func _finish(hub: HeroHubState, defeat: bool, completed: bool) -> String:
	var run: ExpeditionRunState = hub.expedition
	var report: Dictionary = hub.battle_report
	report.return_reason = "defeat" if defeat else ("completed" if completed else "early")
	report.completed = completed; report.gold_scope = "hub"
	report.escrow_gold = run.gold; report.escrow_shards = run.memory_shards
	var new_types: Array[String] = []
	for card: Dictionary in run.cards:
		var disposition: String = "expired" if card.origin == "base" else ("lost" if defeat else "recycled")
		report.returned_cards.append({"id":card.id,"type_id":card.type_id,"origin":card.origin,"was_active":run.active_ids.has(card.id),"disposition":disposition})
		if disposition == "recycled":
			report.recycled_count += 1
			if not hub.mage_deck.forge_discovered_types.has(card.type_id) and not new_types.has(card.type_id): new_types.append(card.type_id)
	var gold: int = 0 if defeat else run.gold + (BalanceV09Rules.RETURN_GOLD if completed else 0)
	var essence: int = int(report.recycled_count) * 10
	var shards: int = 0 if defeat else run.memory_shards
	if hub.gold > ExpeditionRunState.MAX_VALUE - gold or hub.essence > ExpeditionRunState.MAX_VALUE - essence or hub.memory_shards > ExpeditionRunState.MAX_VALUE - shards: return "expedition/overflow"
	hub.gold += gold; hub.essence += essence; hub.memory_shards += shards
	report.gold_awarded = gold; report.gold_lost = run.gold if defeat else 0
	report.essence_awarded = essence
	report.memory_shards_awarded = shards; report.memory_shards_lost = run.memory_shards if defeat else 0
	new_types.sort(); report.new_forge_types = new_types
	hub.mage_deck.forge_discovered_types.append_array(new_types)
	hub.mage_deck.forge_discovered_types.sort()
	hub.last_result = "%s. Золото +%d, эссенция +%d, осколки памяти +%d. %s" % [
		"Поражение" if defeat else ("Поход завершён" if completed else "Досрочное возвращение"), gold, essence, shards,
		"Погибли: " + ", ".join(run.fallen) if not run.fallen.is_empty() else "Все герои вернулись."]
	hub.expedition = null; hub.phase = "hub"
	hub.restore_hub_armor()
	if not HeroHubV09Profile.refresh_candidates(hub, false): return "expedition/overflow"
	return ""


static func _reinforce(hub: HeroHubState, args: Dictionary) -> String:
	var run: ExpeditionRunState = hub.expedition
	if run.phase != "camp_departure" or run.current_node().kind != "camp" or not ItemSimulationSnapshot._shape(args, {"hero":TYPE_INT}): return "expedition/reinforcement_unavailable"
	if hub.party.size() >= HeroHubState.MAX_PARTY or hub.party.has(args.hero) or not hub.heroes.has(args.hero): return "expedition/reinforcement_unavailable"
	var paid: bool = false
	for entry: Dictionary in run.paid_reserve:
		if entry.hero_id == args.hero: paid = true
	var hero: HeroProgression = hub.heroes[args.hero]
	if not paid or run.fallen_ids.has(args.hero) or hero.hp_current <= 0.0: return "expedition/reinforcement_unavailable"
	if hero.available_points() != 0: return "expedition/pending_improvements"
	hub.party.append(args.hero)
	run.ordinary_item_ids = hub.battle_items()
	return ""


static func _finish_service(run: ExpeditionRunState) -> void:
	if run.current_node().kind == "camp": run.phase = "camp_departure"
	else: _resolve(run)


static func _resolve(run: ExpeditionRunState) -> void:
	run.resolved.append(run.route.back())
	run.phase = "route"


static func _reward_values(kind: String) -> Dictionary:
	var key: StringName = &"boss" if kind == "final" else (&"elite" if kind == "elite" else &"normal")
	return {"xp":BalanceV09Rules.reward_xp(key),"gold":BalanceV09Rules.reward_gold(key),"shards":1 if kind == "final" else 0}
