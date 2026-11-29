extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL EXPEDITION V09 ROSTER: " + label)


func _reserve_ids(hub: HeroHubState) -> Array[int]:
	var ids: Array[int] = []
	for id: int in hub.heroes:
		if not hub.party.has(id): ids.append(id)
	ids.sort()
	return ids


func _upkeep_plans() -> void:
	var hub := HeroHubState.create_v09(82091)
	check(hub != null and HeroHubState.from_dict(hub.to_dict()) != null, "valid V9 hub for pure upkeep")
	if hub == null: return
	var ids: Array[int] = _reserve_ids(hub)
	var before: Dictionary = hub.to_dict()
	var input: Array[int] = ids.duplicate()
	var planned: Dictionary = ExpeditionV09Roster.plan_upkeep(hub, ids)
	check(planned == {"paid_reserve":[{"hero_id":ids[0],"level":1,"cost":5},{"hero_id":ids[1],"level":1,"cost":5}],"upkeep_paid":10}, "each level-one reservist costs five")
	check(ExpeditionV09Roster.plan_upkeep(hub, []) == {"paid_reserve":[],"upkeep_paid":0}, "empty reserve selection has zero cost")
	check(hub.to_dict() == before and ids == input and hub.rng_state == before.rng_state and hub.expedition_rng_state == before.expedition_rng_state, "planning leaves heroes, currency and RNG untouched")
	var level_ten: HeroProgression = hub.heroes[ids[0]]
	var increase: int = BalanceV09Rules.xp_total(10) * 10
	check(level_ten.award_experience_tenths(increase) and level_ten.level() == 10 and HeroHubState.from_dict(hub.to_dict()) != null, "level-ten reservist remains valid direct hero")
	planned = ExpeditionV09Roster.plan_upkeep(hub, [ids[0]])
	check(planned.get("paid_reserve") == [{"hero_id":ids[0],"level":10,"cost":23}] and planned.get("upkeep_paid") == 23, "level ten upkeep follows five plus two per additional level")
	var unaffordable := HeroHubState.from_dict(hub.to_dict())
	unaffordable.gold = 22
	var unaffordable_before: Dictionary = unaffordable.to_dict()
	check(ExpeditionV09Roster.plan_upkeep(unaffordable, [ids[0]]).is_empty() and unaffordable.to_dict() == unaffordable_before, "unaffordable upkeep refuses without payment")
	check(ExpeditionV09Roster.plan_upkeep(hub, [hub.party[0]]).is_empty(), "active party member cannot be charged as reserve")
	check(ExpeditionV09Roster.plan_upkeep(hub, [999999]).is_empty(), "unknown hero ID rejected")
	check(ExpeditionV09Roster.plan_upkeep(hub, [ids[0],ids[0]]).is_empty() and ExpeditionV09Roster.plan_upkeep(hub, [ids[1],ids[0]]).is_empty(), "duplicate or unsorted selection rejected")
	check(ExpeditionV09Roster.plan_upkeep(hub, [float(ids[0])]).is_empty() and ExpeditionV09Roster.plan_upkeep(hub, [true]).is_empty() and ExpeditionV09Roster.plan_upkeep(hub, "ids").is_empty(), "strict array and integer ID types required")
	var dead := HeroHubState.from_dict(hub.to_dict())
	(dead.heroes[ids[0]] as HeroProgression).hp_current = 0.0
	check(ExpeditionV09Roster.plan_upkeep(dead, [ids[0]]).is_empty(), "dead or invalid saved reserve hero cannot enter upkeep plan")
	var legacy := HeroHubState.create(82091, 4)
	check(ExpeditionV09Roster.plan_upkeep(legacy, []).is_empty(), "legacy profile has no V9 upkeep planner")


func _more_than_initial_capacity() -> void:
	var hub := HeroHubState.create_v09(11201)
	hub.gold = 1000
	check(hub.buy_reserve_slot() and hub.reserve_capacity == 6, "paid reserve capacity increases beyond initial five")
	for unused: int in 4: check(hub.hire(0), "hire another owned level-one reservist")
	var ids: Array[int] = _reserve_ids(hub)
	var plan: Dictionary = ExpeditionV09Roster.plan_upkeep(hub, ids)
	check(ids.size() == 6 and plan.get("paid_reserve", []).size() == 6 and plan.get("upkeep_paid") == 30, "all six reservists can be selected; initial five is not a total cap")
	check(HeroHubState.from_dict(hub.to_dict()) != null and ExpeditionV09Roster.valid_ledger(hub.party, plan.paid_reserve, plan.upkeep_paid, []), "expanded reserve remains valid profile and departure ledger")


func _ledger_validation() -> void:
	var party: Array[int] = [3, 1, 2]
	var paid: Array[Dictionary] = [
		{"hero_id":4,"level":1,"cost":5},
		{"hero_id":6,"level":10,"cost":23},
	]
	var party_before: Array[int] = party.duplicate()
	var paid_before: Array[Dictionary] = paid.duplicate(true)
	var fallen: Array[int] = [6, 1, 4]
	check(ExpeditionV09Roster.valid_ledger(party, paid, 28, fallen), "ledger preserves party order and accepts deaths in any order")
	check(ExpeditionV09Roster.valid_ledger(party, [], 0, []), "departure without paid reserve is valid")
	check(party == party_before and paid == paid_before and fallen == [6, 1, 4], "ledger checks never mutate their inputs")
	check(not ExpeditionV09Roster.valid_ledger([], paid, 28, []) and not ExpeditionV09Roster.valid_ledger([1,2,3,4], [], 0, []), "initial party must have one through maximum party size")
	check(not ExpeditionV09Roster.valid_ledger([1,1], [], 0, []) and not ExpeditionV09Roster.valid_ledger([1.0], [], 0, []) and not ExpeditionV09Roster.valid_ledger([1000000000], [], 0, []), "initial party IDs must be unique plain bounded integers")
	var bad: Array = paid.duplicate(true)
	bad[0].hero_id = 1
	check(not ExpeditionV09Roster.valid_ledger(party, bad, 28, []), "paid reserve must be disjoint from initial party")
	bad = paid.duplicate(true); bad[1].hero_id = 4
	check(not ExpeditionV09Roster.valid_ledger(party, bad, 28, []), "duplicate paid hero ID rejected")
	bad = paid.duplicate(true); bad[0].hero_id = 7
	check(not ExpeditionV09Roster.valid_ledger(party, bad, 28, []), "paid hero IDs must be sorted")
	bad = paid.duplicate(true); bad[1].cost = 22
	check(not ExpeditionV09Roster.valid_ledger(party, bad, 27, []), "tampered upkeep cost rejected even when total matches")
	bad = paid.duplicate(true); bad[0].level = 0
	check(not ExpeditionV09Roster.valid_ledger(party, bad, 28, []), "paid level must be positive")
	bad = paid.duplicate(true); bad[0].level = 1.0
	check(not ExpeditionV09Roster.valid_ledger(party, bad, 28, []), "float level representation rejected")
	bad = paid.duplicate(true); bad[0].extra = true
	check(not ExpeditionV09Roster.valid_ledger(party, bad, 28, []), "unknown ledger row key rejected")
	bad = []
	for row: Dictionary in paid: bad.append(row.duplicate(true))
	bad[0] = 123
	check(not ExpeditionV09Roster.valid_ledger(party, bad, 28, []), "malformed row rejected without typed assignment")
	check(not ExpeditionV09Roster.valid_ledger(party, paid, 27, []) and not ExpeditionV09Roster.valid_ledger(party, paid, 28.0, []), "exact bounded integer total required")
	check(not ExpeditionV09Roster.valid_ledger(party, paid, 28, [999]) and not ExpeditionV09Roster.valid_ledger(party, paid, 28, [1,1]) and not ExpeditionV09Roster.valid_ledger(party, paid, 28, [1.0]), "fallen IDs must be unique members of departed union")
	var overflow_cost: int = BalanceV09Rules.upkeep(250000000)
	var costly: Array[Dictionary] = [{"hero_id":4,"level":250000000,"cost":overflow_cost},{"hero_id":5,"level":250000000,"cost":overflow_cost}]
	check(overflow_cost == 500000003 and not ExpeditionV09Roster.valid_ledger([1], costly, 1000000000, []), "otherwise valid costs cannot overflow bounded sum")
	var too_many: Array[Dictionary] = []
	for index: int in HeroHubState.MAX_ITEMS:
		too_many.append({"hero_id":index + 2,"level":1,"cost":5})
	check(not ExpeditionV09Roster.valid_ledger([1], too_many, HeroHubState.MAX_ITEMS * 5, []), "party plus paid union is bounded without fixed five-reserve cap")


func run() -> void:
	_upkeep_plans()
	_more_than_initial_capacity()
	_ledger_validation()
	print("EXPEDITION V09 ROSTER RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
