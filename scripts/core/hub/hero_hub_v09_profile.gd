extends RefCounted
class_name HeroHubV09Profile

const LIMIT: int = 1000000000
const SHAPE: Dictionary = {
	"schema":TYPE_INT,"heroes":TYPE_ARRAY,"party":TYPE_ARRAY,"candidates":TYPE_ARRAY,
	"items":TYPE_ARRAY,"phase":TYPE_STRING,"gold":TYPE_INT,"next_id":TYPE_INT,
	"next_item_id":TYPE_INT,"run_serial":TYPE_INT,"rng_state":TYPE_INT,
	"last_result":TYPE_STRING,"essence":TYPE_INT,"expedition_rng_state":TYPE_INT,
	"expedition":TYPE_DICTIONARY,"achievements":TYPE_DICTIONARY,"battle_report":TYPE_DICTIONARY,
	"mage_deck":TYPE_DICTIONARY,"h1_ruleset":TYPE_STRING,"hero_catalog_version":TYPE_INT,
	"reserve_capacity":TYPE_INT,"memory_shards":TYPE_INT,"migration_v09":TYPE_DICTIONARY,
}

static func create(seed_value: int) -> HeroHubState:
	var result := HeroHubState.new()
	result.rules_version = 9; result.hero_catalog_version = 4
	result.mage_deck = MageDeckProfile.initial(9)
	var rng := RandomNumberGenerator.new(); rng.seed = seed_value
	for class_id: StringName in HeroCatalog.class_ids(4):
		var hero := _new_hero(result, class_id, rng)
		if hero == null: return null
		result.heroes[hero.id] = hero
		if not _add_gear(result, hero): return null
		result.party.append(hero.id)
		if result.party.size() > HeroHubState.MAX_PARTY: result.party.pop_front()
	for class_id: StringName in HeroCatalog.class_ids(4):
		var hero := _new_hero(result, class_id, rng)
		if hero == null: return null
		result.candidates.append(hero)
	result.rng_state = rng.state
	var expedition_rng := RandomNumberGenerator.new(); expedition_rng.seed = seed_value ^ 0x553134
	result.expedition_rng_state = expedition_rng.state
	return from_dict(result.to_dict())

static func from_dict(data: Variant) -> HeroHubState:
	if not ItemSimulationSnapshot._shape(data, SHAPE) or data.schema != 9 or data.hero_catalog_version != 4: return null
	if data.phase not in ["hub", "expedition"] or data.h1_ruleset != "": return null
	if data.phase == "hub" and not data.expedition.is_empty(): return null
	if data.gold < 0 or data.gold > LIMIT or data.essence < 0 or data.essence > LIMIT or data.memory_shards < 0 or data.memory_shards > LIMIT: return null
	if data.next_id < 1 or data.next_id > LIMIT or data.next_item_id < 1 or data.next_item_id > LIMIT or data.run_serial < 0 or data.run_serial > LIMIT: return null
	if data.reserve_capacity < BalanceV09Rules.INITIAL_RESERVE_CAPACITY or data.reserve_capacity > LIMIT or data.last_result.length() > 1024: return null
	if data.heroes.size() > HeroHubState.MAX_ITEMS or data.party.size() > HeroHubState.MAX_PARTY or data.heroes.size() - data.party.size() > data.reserve_capacity: return null
	if data.candidates.size() != HeroCatalog.class_ids(4).size(): return null
	if not MageDeckProfile.valid(data.mage_deck) or data.mage_deck.catalog_version != 9 or not _valid_migration(data.migration_v09): return null
	var result := HeroHubState.new()
	result.rules_version = 9; result.hero_catalog_version = 4
	var ids: Dictionary = {}; var previous: int = 0
	for row: Variant in data.heroes:
		var hero := HeroProgression.from_dict(row)
		if hero == null or hero.direct == null or hero.id <= previous or hero.id >= data.next_id: return null
		result.heroes[hero.id] = hero; ids[hero.id] = true; previous = hero.id
	var classes: Dictionary = {}
	for row: Variant in data.candidates:
		var hero := HeroProgression.from_dict(row)
		if hero == null or hero.direct == null or ids.has(hero.id) or hero.id >= data.next_id or classes.has(hero.class_id): return null
		if hero.available_points() != 0 or hero.hp_current != hero.max_hp(): return null
		result.candidates.append(hero); ids[hero.id] = true; classes[hero.class_id] = true
	for id: Variant in data.party:
		if typeof(id) != TYPE_INT or not result.heroes.has(id) or result.party.has(id): return null
		result.party.append(id)
	if not HeroV09Gear.valid_rows(data.items, result.heroes, data.next_item_id): return null
	for row: Dictionary in data.items: result.items[row.id] = row.duplicate(true)
	result.mage_deck = data.mage_deck.duplicate(true)
	if result.mage_deck.host_hero_id != 0 and not result.party.has(result.mage_deck.host_hero_id): return null
	result.achievements = ProfileAchievements.from_dict(data.achievements)
	if result.achievements == null: return null
	result.gold = data.gold; result.essence = data.essence; result.memory_shards = data.memory_shards
	result.next_id = data.next_id; result.next_item_id = data.next_item_id; result.run_serial = data.run_serial
	result.rng_state = data.rng_state; result.expedition_rng_state = data.expedition_rng_state
	result.reserve_capacity = data.reserve_capacity; result.last_result = data.last_result
	result.migration_v09 = data.migration_v09.duplicate(true)
	result.phase = data.phase
	if data.phase == "expedition":
		result.expedition = ExpeditionRunState.from_dict(data.expedition)
		if result.expedition == null or not result.expedition.is_v09() or not result.expedition.valid_profile(result): return null
		if result.expedition.host_hero_id != result.mage_deck.host_hero_id: return null
	if not ExpeditionV09Report.valid(data.battle_report, result): return null
	result.battle_report = data.battle_report.duplicate(true)
	return result

static func eligible(source: HeroHubState) -> bool:
	return source != null and source.rules_version == 0 and source.phase == "hub" and source.expedition == null and (source.battle_report.is_empty() or not source.battle_report.get("open", true))

static func hire(profile: HeroHubState, index: int) -> bool:
	if not _mutable_hub(profile) or index < 0 or index >= profile.candidates.size(): return false
	if profile.heroes.size() - profile.party.size() >= profile.reserve_capacity or profile.next_id >= LIMIT: return false
	var hero := profile.candidates[index]
	var price := BalanceV09Rules.hire_cost(hero.level())
	if price < 0 or price > profile.gold: return false
	var gear := HeroV09Gear.create_for(hero, profile.next_item_id)
	if gear.is_empty() or profile.items.size() + gear.items.size() > HeroHubState.MAX_ITEMS: return false
	# Новый ID не даёт бесплатного переброса показанного приёма и улучшений.
	var replacement := HeroProgression.from_dict(hero.to_dict())
	if replacement == null: return false
	replacement.id = profile.next_id
	replacement.name = "%s %d" % [HeroCatalog.class_definition(hero.class_id).display_name, replacement.id]
	profile.gold -= price
	profile.heroes[hero.id] = hero
	for item: Dictionary in gear.items: profile.items[item.id] = item
	profile.next_item_id = gear.next_item_id
	profile.next_id += 1
	profile.candidates[index] = replacement
	return true

static func buy_reserve_slot(profile: HeroHubState) -> bool:
	if not _mutable_hub(profile) or profile.reserve_capacity >= LIMIT: return false
	var price := BalanceV09Rules.reserve_slot_cost(profile.reserve_capacity - BalanceV09Rules.INITIAL_RESERVE_CAPACITY + 1)
	if price < 0 or price > profile.gold: return false
	profile.gold -= price
	profile.reserve_capacity += 1
	return true

static func refresh_candidates(profile: HeroHubState, paid: bool) -> bool:
	if not _mutable_hub(profile): return false
	var price := BalanceV09Rules.CANDIDATE_REFRESH_COST if paid else 0
	var classes := HeroCatalog.class_ids(4)
	if profile.gold < price or profile.next_id > LIMIT - classes.size(): return false
	var rng := RandomNumberGenerator.new(); rng.state = profile.rng_state
	var rows: Array[HeroProgression] = []
	for class_id: StringName in classes:
		var id := profile.next_id + rows.size()
		var name := "%s %d" % [HeroCatalog.class_definition(class_id).display_name, id]
		var hero := HeroProgression.create_direct(id, class_id, name, rng.randi())
		if hero == null: return false
		rows.append(hero)
	profile.gold -= price
	profile.next_id += rows.size()
	profile.candidates = rows
	profile.rng_state = rng.state
	return true

static func _mutable_hub(profile: HeroHubState) -> bool:
	return profile != null and profile.rules_version == 9 and profile.phase == "hub" and from_dict(profile.to_dict()) != null

## Преобразование кандидата не пишет файл; исходный профиль остаётся доступен до commit.
static func migrate(source: HeroHubState) -> HeroHubState:
	if not eligible(source): return null
	var original := source.to_dict()
	var checked := HeroHubState.from_dict(original)
	if checked == null: return null
	var result := HeroHubState.new()
	result.rules_version = 9; result.hero_catalog_version = 4
	result.next_id = checked.next_id; result.next_item_id = checked.next_item_id
	result.gold = checked.gold; result.essence = checked.essence; result.run_serial = checked.run_serial
	result.expedition_rng_state = checked.expedition_rng_state
	result.achievements = ProfileAchievements.from_dict(checked.achievements.to_dict())
	result.party.assign(checked.party)
	var rng := RandomNumberGenerator.new(); rng.state = checked.rng_state
	var ids := checked.heroes.keys(); ids.sort()
	for id: int in ids:
		var converted := HeroV09Migration.convert(checked.heroes[id].to_dict(), rng.randi())
		if converted.is_empty(): return null
		var hero: HeroProgression = converted.hero
		result.heroes[hero.id] = hero
		if not _add_gear(result, hero): return null
	var seen: Dictionary = {}
	for candidate: HeroProgression in checked.candidates:
		var converted := HeroV09Migration.convert(candidate.to_dict(), rng.randi())
		if converted.is_empty(): return null
		var hero: HeroProgression = converted.hero
		result.candidates.append(hero); seen[hero.class_id] = true
	for class_id: StringName in HeroCatalog.class_ids(4):
		if seen.has(class_id): continue
		var hero := _new_hero(result, class_id, rng)
		if hero == null: return null
		result.candidates.append(hero)
	result.rng_state = rng.state
	result.reserve_capacity = maxi(BalanceV09Rules.INITIAL_RESERVE_CAPACITY, result.heroes.size() - result.party.size())
	var deck := {"profile":MageDeckProfile.initial(9),"removed_types":[],"base_replacements":[]} if checked.mage_deck.is_empty() else MageDeckProfile.migrate_v09(checked.mage_deck)
	if deck.is_empty(): return null
	result.mage_deck = deck.profile
	result.migration_v09 = {"source_profile":original,"removed_types":deck.removed_types,"base_replacements":deck.base_replacements}
	result.last_result = "Баланс обновлён. Выберите доступные улучшения героев перед следующим походом."
	return from_dict(result.to_dict())

static func _valid_migration(value: Dictionary) -> bool:
	if value.is_empty(): return true
	if not ItemSimulationSnapshot._shape(value, {"source_profile":TYPE_DICTIONARY,"removed_types":TYPE_ARRAY,"base_replacements":TYPE_ARRAY}): return false
	if value.source_profile.get("schema") != HeroHubState.SCHEMA_VERSION: return false
	var source := HeroHubState.from_dict(value.source_profile)
	if not eligible(source): return false
	var expected := {"removed_types":[],"base_replacements":[]} if source.mage_deck.is_empty() else MageDeckProfile.migrate_v09(source.mage_deck)
	return not expected.is_empty() and value.removed_types == expected.removed_types and value.base_replacements == expected.base_replacements

static func _new_hero(profile: HeroHubState, class_id: StringName, rng: RandomNumberGenerator) -> HeroProgression:
	if profile.next_id >= LIMIT: return null
	var name := "%s %d" % [HeroCatalog.class_definition(class_id).display_name, profile.next_id]
	var hero := HeroProgression.create_direct(profile.next_id, class_id, name, rng.randi())
	if hero != null: profile.next_id += 1
	return hero

static func _add_gear(profile: HeroHubState, hero: HeroProgression) -> bool:
	var plan := HeroV09Gear.create_for(hero, profile.next_item_id)
	if plan.is_empty() or profile.items.size() + plan.items.size() > HeroHubState.MAX_ITEMS: return false
	for item: Dictionary in plan.items: profile.items[item.id] = item
	profile.next_item_id = plan.next_item_id
	return true
