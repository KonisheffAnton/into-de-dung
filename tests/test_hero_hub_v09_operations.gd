extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")
func check(value: bool, label: String) -> void:
	if value: passed += 1
	else: failed += 1; printerr("FAIL V09 HUB OPERATIONS: " + label)

func _hiring() -> void:
	var profile := HeroHubState.create_v09(47)
	check(profile != null, "new profile")
	if profile == null: return
	var original_rng := profile.rng_state
	var original_gold := profile.gold
	for index: int in range(3):
		var candidate := profile.candidates[0].to_dict()
		check(profile.hire(0), "free L1 hire fills reserve")
		check(profile.heroes[candidate.id].to_dict() == candidate and profile.gold == original_gold, "shown candidate hired unchanged for zero")
		var replacement := profile.candidates[0].to_dict()
		replacement.id = candidate.id; replacement.name = candidate.name
		check(replacement == candidate and profile.rng_state == original_rng, "replacement is not a free ability or improvement reroll")
		check(HeroHubState.from_dict(profile.to_dict()) != null, "complete intrinsic set saved after hire")
	var full := profile.to_dict()
	check(not profile.hire(0) and profile.to_dict() == full, "full reserve refuses atomically")
	check(not profile.toggle_party(profile.party[0]) and profile.to_dict() == full, "cannot overflow reserve by removing party member")
	var selected := profile.candidates[1]
	check(selected.award_experience_tenths(1000), "authored level two candidate")
	check(selected.choose_improvement(selected.current_offer()[0], 0), "candidate has its one generated improvement")
	selected.hp_current = selected.max_hp()
	check(profile.buy_reserve_slot() and profile.reserve_capacity == 6 and profile.gold == original_gold - 50, "first additional reserve slot costs fifty")
	var id := selected.id
	check(profile.hire(1) and profile.gold == 0 and profile.heroes[id].level() == 2, "level two hire costs half total XP fifty")
	check(profile.heroes[id].direct.choices == selected.direct.choices, "experienced candidate keeps generated improvement")
	var before := profile.to_dict()
	check(not profile.buy_reserve_slot() and not profile.refresh_candidates() and profile.to_dict() == before, "unaffordable operations leave all resources IDs and RNG unchanged")
	profile.gold = 450
	for price: int in [75,100,125,150]:
		var old := profile.gold
		check(profile.buy_reserve_slot() and profile.gold == old - price, "reserve price sequence %d" % price)
	check(profile.reserve_capacity == 10 and profile.gold == 0, "five extra reserve slots cost five hundred in total")
	check(HeroHubState.from_dict(profile.to_dict()) != null, "expanded roster roundtrip")

func _refresh_and_gear() -> void:
	var profile := HeroHubState.create_v09(57)
	if profile == null: check(false, "refresh fixture"); return
	var retry := HeroHubState.from_dict(profile.to_dict())
	var before := profile.to_dict()
	check(profile.refresh_candidates() and retry.refresh_candidates(), "paid candidate refresh")
	check(profile.gold == 60 and profile.next_id == before.next_id + 5 and profile.rng_state != before.rng_state, "refresh charges forty and advances candidate allocation and RNG")
	check(profile.to_dict() == retry.to_dict(), "same persisted candidate transaction retries identically")
	check(profile.to_dict().heroes == before.heroes and profile.to_dict().items == before.items, "refresh preserves owned heroes and items")
	for candidate: HeroProgression in profile.candidates:
		check(candidate.level() == 1 and candidate.available_points() == 0, "level distribution remains existing L1 until separately defined")
	var saved := HeroHubState.from_dict(profile.to_dict())
	check(saved != null and saved.to_dict() == profile.to_dict(), "refresh persists exact candidates")
	var id: int = profile.heroes.keys()[0]
	var item := profile.equipped(id, "weapon")
	before = profile.to_dict()
	check(not item.is_empty() and not profile.unequip(item.id) and not profile.equip(item.id, id) and not profile.discard_item(item.id) and profile.to_dict() == before, "intrinsic gear cannot be removed replaced or discarded")
	for row: Dictionary in profile.items.values(): row.remaining = 0
	check(profile.restore_hub_armor(), "hub repairs complete intrinsic set")
	for row: Dictionary in profile.items.values():
		check(row.remaining == profile.item_definition(row.definition).armor_max, "all body and shield values restored")
	check(not profile.restore_hub_armor(), "already full armor produces no mutation")

func _respec() -> void:
	var profile := HeroHubState.create_v09(67)
	if profile == null: check(false, "respec fixture"); return
	var id: int = profile.party[0]
	var hero: HeroProgression = profile.heroes[id]
	check(hero.award_experience_tenths(27000), "level ten owned hero")
	for index: int in range(9):
		check(profile.choose_improvement(id, hero.current_offer()[0], index), "each saved improvement consumed once")
	var before := profile.to_dict()
	check(not profile.respec(id) and profile.to_dict() == before, "no shard refuses without reroll")
	profile.memory_shards = 1
	var xp := hero.xp_tenths
	var ability := hero.random_active
	var gold := profile.gold
	check(profile.respec(id) and profile.memory_shards == 0 and profile.gold == gold, "full reset charges one shard only")
	check(hero.xp_tenths == xp and hero.random_active == ability and hero.available_points() == 9 and hero.current_offer().size() == 3, "reset keeps XP and class active, saves first replacement offer")
	var restored := HeroHubState.from_dict(profile.to_dict())
	check(restored != null and restored.to_dict() == profile.to_dict(), "pending paid reset survives clone/reload")
	before = profile.to_dict()
	check(not profile.respec(id) and profile.to_dict() == before, "cannot reroll reset without another shard")
	var offer := hero.current_offer()
	check(profile.choose_improvement(id, offer[0], 0), "resume pending reset")
	before = profile.to_dict()
	check(not profile.choose_improvement(id, offer[0], 0) and profile.to_dict() == before, "stale improvement submission rejected")
	check(profile.heroes[id].direct.choices.size() == 1 and restored.heroes[id].direct.choices.is_empty(), "restored pending offers isolated")

func run() -> void:
	_hiring()
	_refresh_and_gear()
	_respec()
	print("V09 HUB OPERATIONS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
