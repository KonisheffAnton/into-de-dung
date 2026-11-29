extends RefCounted
class_name ExpeditionV09Report

const SHAPE: Dictionary = {
	"schema":TYPE_INT,"ruleset_id":TYPE_STRING,"open":TYPE_BOOL,"source":TYPE_STRING,
	"run_id":TYPE_INT,"node_id":TYPE_INT,"serial":TYPE_INT,"title":TYPE_STRING,
	"victory":TYPE_BOOL,"completed":TYPE_BOOL,"heroes":TYPE_ARRAY,
	"gold_awarded":TYPE_INT,"essence_awarded":TYPE_INT,"gold_lost":TYPE_INT,"gold_scope":TYPE_STRING,
	"items":TYPE_ARRAY,"lost_items":TYPE_ARRAY,"achievements":TYPE_ARRAY,"points_awarded":TYPE_INT,"repairs":TYPE_ARRAY,
	"reward_state":TYPE_STRING,"offered_types":TYPE_ARRAY,"selected_type":TYPE_STRING,"selected_card_id":TYPE_INT,
	"recycled_count":TYPE_INT,"new_forge_types":TYPE_ARRAY,"return_reason":TYPE_STRING,"returned_cards":TYPE_ARRAY,
	"room_kind":TYPE_STRING,"upkeep_paid":TYPE_INT,"escrow_gold":TYPE_INT,"escrow_shards":TYPE_INT,
	"memory_shards_awarded":TYPE_INT,"memory_shards_lost":TYPE_INT,
}


static func begin(hub: HeroHubState, victory: bool, early: bool = false) -> Dictionary:
	var run: ExpeditionRunState = hub.expedition
	var node: Dictionary = run.current_node()
	# Общая функция создаёт только представление; старые лечение, XP и codec здесь не вызываются.
	var result: Dictionary = PostBattleRules.begin(hub, "expedition", node.id, run.battle_serial,
		"Досрочное возвращение" if early else ExpeditionCatalog.room_name(node.kind), victory, false)
	result.erase("artifact_selected")
	result.merge({"schema":9,"ruleset_id":ExpeditionRulesRegistry.DECK_V09,
		"reward_state":"pending" if victory and not early else "none",
		"offered_types":node.reward.duplicate() if victory and not early else [],
		"selected_type":"","selected_card_id":0,"recycled_count":0,"new_forge_types":[],
		"return_reason":"early" if early else "none","returned_cards":[],
		"room_kind":node.kind,"upkeep_paid":run.upkeep_paid,"escrow_gold":run.gold,"escrow_shards":run.memory_shards,
		"memory_shards_awarded":0,"memory_shards_lost":0}, true)
	var paid: Array[int] = []
	for entry: Dictionary in run.paid_reserve: paid.append(entry.hero_id)
	for row: Dictionary in result.heroes:
		row.hp_max = int(row.hp_max)
		row["paid_reserve"] = paid.has(row.id)
		if early: row.participated = false
	return result


static func update_rows(hub: HeroHubState, report: Dictionary, hp: Dictionary) -> void:
	for row: Dictionary in report.heroes:
		if row.participated:
			row.hp_after_battle = float(hp[row.id])
			row.hp_after_recovery = float(hp[row.id])
			row.alive = float(hp[row.id]) > 0.0
		var hero: HeroProgression = hub.heroes.get(row.id)
		if hero != null:
			row.xp_after = hero.xp_tenths
			row.level_after = hero.level()


static func valid(data: Dictionary, hub: HeroHubState) -> bool:
	if data.is_empty(): return true
	if hub == null or hub.rules_version != 9 or not ItemSimulationSnapshot._shape(data, SHAPE): return false
	if data.schema != 9 or data.ruleset_id != ExpeditionRulesRegistry.DECK_V09 or data.source != "expedition": return false
	if data.run_id < 1 or data.run_id > hub.run_serial or data.node_id < 1 or data.node_id > 14 or data.serial < 1 or data.serial > 6: return false
	if data.room_kind not in ["battle", "elite", "final", "camp"] or data.title.length() > 128: return false
	if data.return_reason not in ["none", "early", "completed", "defeat"] or data.reward_state not in ["none", "pending", "chosen", "skipped"]: return false
	if data.completed != (data.return_reason == "completed") or data.victory == (data.return_reason == "defeat"): return false
	if data.gold_scope != ("run" if data.return_reason == "none" else "hub"): return false
	if not data.repairs.is_empty() or not _names(data.items) or not _names(data.lost_items): return false
	for key: String in ["gold_awarded", "gold_lost", "essence_awarded", "upkeep_paid", "escrow_gold", "points_awarded"]:
		if data[key] < 0 or data[key] > ExpeditionRunState.MAX_VALUE: return false
	for key: String in ["escrow_shards", "memory_shards_awarded", "memory_shards_lost"]:
		if data[key] < 0 or data[key] > 1: return false
	if not _heroes(data, hub) or not _cards(data, hub) or not _achievements(data, hub): return false
	if data.return_reason == "none":
		if not data.victory or data.room_kind == "camp" or data.reward_state == "none" or data.gold_lost != 0: return false
		if hub.expedition == null or hub.expedition.run_id != data.run_id or (data.reward_state == "pending" and not data.open): return false
		if data.gold_awarded != ExpeditionCatalog.room(data.room_kind).gold or data.memory_shards_awarded != (1 if data.room_kind == "final" else 0) or data.memory_shards_lost != 0: return false
		if data.open:
			var run: ExpeditionRunState = hub.expedition
			if run == null or not run.is_v09() or run.run_id != data.run_id or run.current_node().id != data.node_id or run.battle_serial != data.serial: return false
			if data.room_kind != run.current_node().kind or data.offered_types != run.current_node().reward or data.escrow_gold != run.gold or data.escrow_shards != run.memory_shards or data.upkeep_paid != run.upkeep_paid: return false
			if run.phase != ("reward" if data.reward_state == "pending" else "route"): return false
			if data.reward_state == "chosen":
				var found: bool = false
				for card: Dictionary in run.cards:
					if card.id == data.selected_card_id and card.type_id == data.selected_type and card.origin == "found": found = true
				if not found: return false
	else:
		if data.open and hub.phase != "hub": return false
		if data.reward_state == "pending": return false
		var defeat: bool = data.return_reason == "defeat"
		if data.gold_awarded != (0 if defeat else data.escrow_gold + (BalanceV09Rules.RETURN_GOLD if data.completed else 0)): return false
		if data.gold_lost != (data.escrow_gold if defeat else 0): return false
		if data.memory_shards_awarded != (0 if defeat else data.escrow_shards) or data.memory_shards_lost != (data.escrow_shards if defeat else 0): return false
		if data.return_reason == "early":
			if data.room_kind != "camp" or data.reward_state != "none" or not data.achievements.is_empty() or data.points_awarded != 0: return false
		elif data.return_reason == "completed":
			if data.room_kind != "final" or data.reward_state not in ["chosen", "skipped"] or data.escrow_shards != 1: return false
		elif data.room_kind == "camp" or data.reward_state != "none": return false
	return true


static func _heroes(data: Dictionary, hub: HeroHubState) -> bool:
	if data.heroes.is_empty() or data.heroes.size() > HeroHubState.MAX_ITEMS: return false
	var shape := {"id":TYPE_INT,"name":TYPE_STRING,"participated":TYPE_BOOL,"paid_reserve":TYPE_BOOL,"alive":TYPE_BOOL,
		"xp_before":TYPE_INT,"xp_after":TYPE_INT,"level_before":TYPE_INT,"level_after":TYPE_INT,
		"hp_after_battle":TYPE_FLOAT,"hp_restored":TYPE_FLOAT,"hp_after_recovery":TYPE_FLOAT,"hp_max":TYPE_INT}
	var previous: int = 0
	var participants: int = 0
	var living: int = 0
	var xp: int = ExpeditionCatalog.room(data.room_kind).xp if data.room_kind != "camp" else 0
	for row: Variant in data.heroes:
		if not ItemSimulationSnapshot._shape(row, shape): return false
		if row.id <= previous or row.id >= hub.next_id or row.name.is_empty() or row.name.length() > 64: return false
		previous = row.id
		if row.xp_before < 0 or row.xp_after < row.xp_before or row.level_before != BalanceV09Rules.level_for_xp_tenths(row.xp_before) or row.level_after != BalanceV09Rules.level_for_xp_tenths(row.xp_after): return false
		var expected: int = xp * (10 if row.participated else (1 if row.paid_reserve else 0)) if data.victory and row.alive else 0
		if data.return_reason == "early": expected = 0
		if row.xp_after - row.xp_before != expected: return false
		if row.hp_max < 1 or row.hp_max > ExpeditionRunState.MAX_VALUE or row.hp_restored != 0.0 or row.hp_after_battle != row.hp_after_recovery: return false
		if not is_finite(row.hp_after_battle) or row.hp_after_battle < 0.0 or row.hp_after_battle > row.hp_max or row.hp_after_battle != floorf(row.hp_after_battle): return false
		if row.alive != (row.hp_after_battle > 0.0): return false
		if row.participated:
			participants += 1
			if row.alive: living += 1
		elif not row.alive: return false
		if data.open:
			var hero: HeroProgression = hub.heroes.get(row.id)
			if row.alive and (hero == null or hero.xp_tenths != row.xp_after): return false
			if not row.alive and hero != null: return false
			if hub.expedition != null:
				if row.alive and row.participated != hub.party.has(row.id): return false
				var paid: bool = false
				for entry: Dictionary in hub.expedition.paid_reserve:
					if entry.hero_id == row.id: paid = true
				if paid != row.paid_reserve: return false
	if data.return_reason == "early": return participants == 0
	return participants >= 1 and participants <= HeroHubState.MAX_PARTY and data.victory == (living > 0)


static func _cards(data: Dictionary, hub: HeroHubState) -> bool:
	if data.offered_types.size() != (0 if data.reward_state == "none" else 3): return false
	var offered: Dictionary = {}
	for type_id: Variant in data.offered_types:
		if typeof(type_id) != TYPE_STRING or MageCardCatalog.get_card(type_id, 9) == null or offered.has(type_id): return false
		offered[type_id] = true
	if data.reward_state == "chosen":
		if not offered.has(data.selected_type) or data.selected_card_id < 11 or data.selected_card_id > 16: return false
	elif data.selected_type != "" or data.selected_card_id != 0: return false
	if data.return_reason == "none": return data.returned_cards.is_empty() and data.new_forge_types.is_empty() and data.recycled_count == 0 and data.essence_awarded == 0
	if data.returned_cards.size() < 10 or data.returned_cards.size() > 16: return false
	var base: Array = []
	var found: Dictionary = {}
	var active_count: int = 0
	var recycled: int = 0
	var selected_found: bool = false
	var previous: int = 0
	for card: Variant in data.returned_cards:
		if not ItemSimulationSnapshot._shape(card, {"id":TYPE_INT,"type_id":TYPE_STRING,"origin":TYPE_STRING,"was_active":TYPE_BOOL,"disposition":TYPE_STRING}): return false
		if card.id != previous + 1 or MageCardCatalog.get_card(card.type_id, 9) == null or card.origin != ("base" if card.id <= 10 else "found"): return false
		previous = card.id
		if card.origin == "base": base.append(card.type_id)
		if card.was_active: active_count += 1
		if card.disposition != ("expired" if card.origin == "base" else ("lost" if data.return_reason == "defeat" else "recycled")): return false
		if card.disposition == "recycled":
			recycled += 1; found[card.type_id] = true
		if card.id == data.selected_card_id and card.type_id == data.selected_type: selected_found = true
	if not MageCardCatalog.valid_base(base, 9) or active_count < 10 or data.recycled_count != recycled or data.essence_awarded != recycled * 10: return false
	if data.reward_state == "chosen" and not selected_found: return false
	var previous_type: String = ""
	for type_id: Variant in data.new_forge_types:
		if typeof(type_id) != TYPE_STRING or type_id <= previous_type or not found.has(type_id) or not hub.mage_deck.forge_discovered_types.has(type_id): return false
		previous_type = type_id
	return true


static func _achievements(data: Dictionary, hub: HeroHubState) -> bool:
	var seen: Array[String] = []
	var points: int = 0
	for id: Variant in data.achievements:
		if typeof(id) != TYPE_STRING or seen.has(id) or not hub.achievements.unlocked.has(id): return false
		seen.append(id)
		for definition: ProfileAchievementDefinition in ProfileAchievements.definitions():
			if definition.id == id: points += definition.points
	return points == data.points_awarded


static func _names(values: Array) -> bool:
	if values.size() > HeroHubState.MAX_ITEMS: return false
	for value: Variant in values:
		if typeof(value) != TYPE_STRING or value.length() > 128: return false
	return true
