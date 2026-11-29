extends SceneTree

var passed: int = 0
var failed: int = 0

func _initialize() -> void: call_deferred("run")
func check(value: bool, label: String) -> void:
	if value: passed += 1
	else: failed += 1; printerr("FAIL V09 EXPEDITION START: " + label)

func _hub() -> HeroHubState:
	var hub := HeroHubState.create_v09(5369)
	hub.party.assign([1, 2, 3]); hub.mage_deck.host_hero_id = 1
	var veteran: HeroProgression = hub.heroes[4]
	veteran.award_experience_tenths(27000)
	for index: int in range(9): veteran.choose_improvement(veteran.current_offer()[0], index)
	for hero: HeroProgression in hub.heroes.values(): hero.hp_current = 1
	for item: Dictionary in hub.items.values(): item.remaining = 0
	return hub

func _start_and_save() -> void:
	var hub := _hub()
	var before := hub.to_dict()
	var result := ExpeditionTransitions.apply(hub, "start", {"paid_reserve_ids":[4]})
	check(result.is_ok(), "start V9 expedition with selected paid veteran: " + result.reason)
	if not result.is_ok(): return
	var started := result.profile
	var run := started.expedition
	check(hub.to_dict() == before and started != hub, "start publishes independent candidate without touching source")
	check(started.gold == 77 and run.upkeep_paid == 23 and run.paid_reserve == [{"hero_id":4,"level":10,"cost":23}], "L10 upkeep charged exactly once into saved ledger")
	check(run.initial_party == hub.party and run.fallen_ids.is_empty() and run.memory_shards == 0, "initial membership and empty death/reward ledgers saved")
	check(run.is_v09() and run.is_deck() and started.phase == "expedition" and run.phase == "battle" and run.route == [1] and run.battle_serial == 1, "opening and first checkpoint share one start transaction")
	for id: int in hub.party:
		check(started.heroes[id].hp_current == started.heroes[id].max_hp(), "party starts at full HP")
	check(started.heroes[4].hp_current == 1 and started.heroes[5].hp_current == 1 and started.heroes.has(5), "paid and unpaid reserve remain owned without premature deployment")
	check(started.equipped(1, "shield").remaining == 6 and started.equipped(1, "armor").remaining == 8, "new battle restores intrinsic shield and body separately")
	for item: Dictionary in started.items.values():
		if not hub.party.has(item.hero_id): check(item.remaining == 0, "reserve gear untouched by party refill")
	check(run.checkpoint.schema == 9 and run.checkpoint.has("inputs") and not run.checkpoint.has("legacy_inputs") and run.checkpoint.catalog_version == 9, "checkpoint explicitly stores V9 inputs and card catalog")
	check(run.to_dict().schema == 9 and run.plan.schema == 9 and run.cards.size() == 10, "run plan and card supply have matching versions")
	check(HeroHubState.from_dict(started.to_dict()) != null and ExpeditionRunState.from_dict(run.to_dict()) != null, "complete profile and standalone run roundtrip")
	var battle := HeroHubBattleFactory.create(started)
	check(not battle.is_empty(), "new factory accepts the complete V9 opening checkpoint")
	if not battle.is_empty(): battle.session.close()
	var repeated := ExpeditionTransitions.apply(hub, "start", {"paid_reserve_ids":[4]})
	check(repeated.is_ok() and repeated.profile.to_dict() == started.to_dict(), "failed-save retry can retain exactly the same RNG and upkeep result")
	var second := ExpeditionTransitions.apply(started, "start", {"paid_reserve_ids":[4]})
	check(not second.is_ok() and started.gold == 77, "already active expedition cannot charge upkeep again")
	var path := "user://v09-expedition-start-%d.save" % Time.get_ticks_usec()
	check(HeroHubStore.write_run(path, started).is_empty(), "write active V9 checkpoint")
	var loaded: HeroHubState = HeroHubStore.read_run(path, true, true).get("run")
	check(loaded != null and loaded.to_dict() == started.to_dict(), "reload preserves selected reserve and full start checkpoint")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _refusals() -> void:
	var hub := _hub()
	for args: Dictionary in [{"paid_reserve_ids":[1]}, {"paid_reserve_ids":[4,4]}, {"paid_reserve_ids":[5,4]}, {"paid_reserve_ids":[999]}, {"paid_reserve_ids":[4.0]}, {"paid_reserve_ids":"4"}, {"host_hero_id":2}, {"unknown":0}]:
		var before := hub.to_dict()
		var result := ExpeditionTransitions.apply(hub, "start", args)
		check(not result.is_ok() and hub.to_dict() == before, "invalid start refuses without resource or RNG mutation")
	hub.gold = 22
	var before := hub.to_dict()
	check(not ExpeditionTransitions.apply(hub, "start", {"paid_reserve_ids":[4]}).is_ok() and hub.to_dict() == before, "insufficient upkeep leaves source exact")
	check(ExpeditionTransitions.apply(hub, "start").is_ok(), "unpaid reserve can stay home even when upkeep cannot be afforded")
	hub.mage_deck.host_hero_id = 0
	check(not ExpeditionTransitions.apply(hub, "start").is_ok(), "host required before start")
	hub = _hub(); hub.memory_shards = 1
	check(hub.respec(4), "prepare paid reset in reserve")
	before = hub.to_dict()
	check(not ExpeditionTransitions.apply(hub, "start").is_ok() and hub.to_dict() == before, "pending reset even in home reserve blocks expedition without refund or reroll")

func _codec_boundaries() -> void:
	var result := ExpeditionTransitions.apply(_hub(), "start", {"paid_reserve_ids":[4]})
	if not result.is_ok(): check(false, "codec start fixture"); return
	var source := result.profile.to_dict()
	var bad: Dictionary = source.duplicate(true)
	bad.expedition.schema = 5
	check(HeroHubState.from_dict(bad) == null, "V09 ruleset rejects old run schema")
	bad = source.duplicate(true); bad.expedition.ruleset_id = ExpeditionRulesRegistry.DECK
	check(HeroHubState.from_dict(bad) == null, "new run cannot masquerade as old ruleset")
	bad = source.duplicate(true); bad.expedition.paid_reserve[0].cost += 1
	check(HeroHubState.from_dict(bad) == null, "upkeep cost tampering rejected")
	bad = source.duplicate(true); bad.expedition.paid_reserve[0].hero_id = 999
	check(HeroHubState.from_dict(bad) == null, "paid reserve must be current owned hero or recorded fallen")
	bad = source.duplicate(true); bad.expedition.paid_reserve[0].level = 11; bad.expedition.paid_reserve[0].cost = 25; bad.expedition.upkeep_paid = 25
	check(HeroHubState.from_dict(bad) == null, "current paid hero cannot be below original paid level")
	bad = source.duplicate(true); bad.expedition.memory_shards = 1
	check(HeroHubState.from_dict(bad) == null, "unearned boss shard rejected")
	bad = source.duplicate(true); bad.expedition.fallen_ids = [4]; bad.expedition.fallen = ["Already dead"]
	check(HeroHubState.from_dict(bad) == null, "fallen hero cannot still be owned")
	bad = source.duplicate(true); bad.expedition.checkpoint.inputs.heroes[0].hp_current = 1
	check(HeroHubState.from_dict(bad) == null and ExpeditionRunState.from_dict(bad.expedition) == null, "standalone V9 checkpoint rejects non-full HP")
	bad = source.duplicate(true); bad.expedition.checkpoint.inputs.items[1].remaining = 0
	check(HeroHubState.from_dict(bad) == null and ExpeditionRunState.from_dict(bad.expedition) == null, "standalone V9 checkpoint rejects non-full intrinsic armor")
	bad = source.duplicate(true); bad.expedition.checkpoint.inputs.heroes[0].random_active = "foreign"
	check(ExpeditionRunState.from_dict(bad.expedition) == null, "standalone checkpoint validates complete direct hero")
	bad = source.duplicate(true); bad.expedition.cards[0].type_id = "card.return_to_life"
	check(ExpeditionRunState.from_dict(bad.expedition) == null, "new run cannot contain removed card")
	bad = source.duplicate(true); bad.expedition.ordinary_item_ids.pop_back()
	check(HeroHubState.from_dict(bad) == null, "deployed item set must match exact current party")
	bad = source.duplicate(true); bad.expedition.catalog_version = 1
	check(HeroHubState.from_dict(bad) == null, "run catalog mismatch rejected")
	for replacement_id: int in [5, 4]:
		bad = source.duplicate(true)
		var replacement := HeroProgression.from_dict(source.heroes[replacement_id - 1])
		replacement.hp_current = replacement.max_hp()
		bad.expedition.checkpoint.inputs.heroes[1] = replacement.to_dict()
		var rows: Array[Dictionary] = []
		var item_ids: Array[int] = []
		var next_id: int = 1
		for hero_row: Dictionary in bad.expedition.checkpoint.inputs.heroes:
			var plan := HeroV09Gear.create_for(HeroProgression.from_dict(hero_row), next_id)
			rows.append_array(plan.items); next_id = plan.next_item_id
		for item: Dictionary in rows: item_ids.append(item.id)
		bad.expedition.checkpoint.inputs.items = rows
		bad.expedition.ordinary_item_ids = item_ids
		check(ExpeditionRunState.from_dict(bad.expedition) == null, "standalone checkpoint rejects unpaid substitute or omitted living initial member")
	bad = source.duplicate(true); bad.expedition.fallen_ids = [1]; bad.expedition.fallen = ["Host"]
	check(ExpeditionRunState.from_dict(bad.expedition) == null, "standalone checkpoint cannot deploy recorded fallen member")
	bad = source.duplicate(true)
	for item: Dictionary in bad.expedition.checkpoint.inputs.items: item.id += 100
	check(ExpeditionRunState.from_dict(bad.expedition) == null, "standalone checkpoint item IDs must match deployed item ledger")
	var clone := HeroHubState.from_dict(source)
	clone.expedition.paid_reserve[0].cost = 999
	check(result.profile.to_dict() == source, "ledger and checkpoint clones isolated")

func run() -> void:
	_start_and_save()
	_refusals()
	_codec_boundaries()
	print("V09 EXPEDITION START RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
