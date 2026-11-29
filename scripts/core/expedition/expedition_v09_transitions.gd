extends RefCounted
class_name ExpeditionV09Transitions

## Вызывается общей транзакцией на проверенной копии; отказ не публикует её.
static func apply(hub: HeroHubState, action: String, args: Dictionary) -> String:
	if action == "start": return _start(hub, args)
	var run := hub.expedition
	if hub.phase != "expedition" or run == null or not run.is_v09(): return "expedition/not_active"
	if action == "choose": return _choose(hub, args)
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
	hub.expedition = run; hub.phase = "expedition"
	run.ordinary_item_ids = hub.battle_items()
	return _choose(hub, {"node":1})

static func _choose(hub: HeroHubState, args: Dictionary) -> String:
	var run := hub.expedition
	if not ItemSimulationSnapshot._shape(args, {"node":TYPE_INT}) or run.phase != "route" or not run.available_nodes().has(args.node): return "expedition/node_unavailable"
	if run.host_hero_id == 0: return "expedition/host_required"
	var node: Dictionary = run.plan.nodes[args.node - 1]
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
