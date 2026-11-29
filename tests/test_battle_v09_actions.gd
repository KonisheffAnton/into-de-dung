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
		printerr("FAIL BATTLE V09 ACTIONS: " + label)


func _hero(profile: HeroHubState, class_id: StringName) -> HeroProgression:
	for hero: HeroProgression in profile.heroes.values():
		if hero.class_id == class_id: return hero
	return null


func _fixture(class_id: StringName, selected: StringName, seed_value: int) -> Dictionary:
	var source: HeroHubState = HeroHubState.create_v09(seed_value)
	if source == null: return {}
	var selected_hero: HeroProgression = _hero(source, class_id)
	var mage: HeroProgression = _hero(source, &"mage")
	if selected_hero == null or mage == null: return {}
	selected_hero.random_active = selected
	var party: Array[int] = [selected_hero.id]
	if not party.has(mage.id): party.append(mage.id)
	for filler_class: StringName in [&"shieldbearer", &"fighter", &"rogue", &"archer"]:
		if party.size() == HeroHubState.MAX_PARTY: break
		var filler: HeroProgression = _hero(source, filler_class)
		if filler != null and not party.has(filler.id): party.append(filler.id)
	source.party.assign(party)
	source.mage_deck.host_hero_id = mage.id
	if HeroHubState.from_dict(source.to_dict()) == null: return {}
	var source_before: Dictionary = source.to_dict()
	var started: ExpeditionTransitionResult = ExpeditionTransitions.apply(source, "start")
	if not started.is_ok() or started.profile == null: return {}
	var bundle: Dictionary = HeroHubBattleFactory.create(started.profile)
	if bundle.is_empty(): return {}
	var session: BattleCoreReactionsSession = bundle.session
	var clock: BattleAbilityState = session.state.abilities
	clock.serials = [1, 1]
	clock.ended = [0, 1]
	clock.team = Faction.Type.PLAYER
	clock.stage = "active"
	clock.mage_allowed = true
	session.state.deck.mulligan_done = true
	var actor: UnitState = session.board.get_unit_by_id(bundle.hero_units[selected_hero.id])
	var capture := ItemSimulationSnapshot.capture(session.state, [])
	check(BattleAbilityState.valid(clock.to_dict()) and capture.code == ItemSnapshotResult.Code.OK,
		"real V9 factory graph has valid active deck clock and snapshot: " + capture.reason)
	return {"session": session, "actor": actor, "source": source, "source_before": source_before}


func _targets(session: BattleCoreReactionsSession, actor: UnitState, id: StringName) -> Array[int]:
	var result: Array[int] = []
	if id in [&"safe_retreat", &"unit.raise_shields", &"unit.fortify"]: return result
	if id == &"unit.cover":
		for unit: UnitState in session.units:
			if unit.faction == actor.faction and unit.id != actor.id:
				result.append(unit.id)
				return result
	for unit: UnitState in session.units:
		if unit.faction != actor.faction:
			result.append(unit.id)
			if id not in [&"attack:v09_sweep", &"attack:v09_volley"] or result.size() == 2: break
	return result


func _expected_type(id: StringName, value: Command) -> bool:
	if String(id).begins_with("attack:"): return value is AttackCommand
	if id == &"safe_retreat": return value is MoveCommand
	if id == &"unit.raise_shields": return value is RaiseShieldsCommand
	if id == &"unit.cover": return value is GuardCommand
	if id in [&"unit.blind", &"unit.fortify"]: return value is ClassV09EffectCommand
	return value is ClassV09SupportCommand


func _all_saved_choices() -> void:
	var classes: Array[StringName] = [&"shieldbearer", &"fighter", &"rogue", &"archer", &"mage"]
	var count: int = 0
	for class_id: StringName in classes:
		for selected: StringName in ClassV09Catalog.random_pool(class_id):
			count += 1
			var fixture: Dictionary = _fixture(class_id, selected, 76000 + count)
			check(not fixture.is_empty(), "factory builds selected V9 class action " + String(selected))
			if fixture.is_empty(): continue
			var session: BattleCoreReactionsSession = fixture.session
			var actor: UnitState = fixture.actor
			var expected: Array[StringName] = [ClassV09Catalog.fixed(class_id), selected]
			check(BattleV09Actions.ids(actor) == expected, "projection gives exactly fixed then saved random for " + String(selected))
			var capture := ItemSimulationSnapshot.capture(session.state, [])
			var before: Dictionary = capture.snapshot.to_dict() if capture.snapshot != null else {}
			var rng_before: Dictionary = session.context.get_rng().to_dict().duplicate(true)
			var counters_before: Dictionary = session.context.simulation_counters()
			var revision_before: int = session.context.get_revision()
			var allocator_before: int = UnitId.get_counter()
			for id: StringName in expected:
				var targets: Array[int] = _targets(session, actor, id)
				var path: Array[Vector2i] = []
				if id == &"safe_retreat": path = [actor.cell, actor.cell + Vector2i.RIGHT]
				var original_targets: Array[int] = targets.duplicate()
				var original_path: Array[Vector2i] = path.duplicate()
				var built: Command = BattleV09Actions.command(session.context, actor.id, id, targets, path)
				check(built != null and _expected_type(id, built), "canonical class action builds the expected command type: " + String(id))
				check(targets == original_targets and path == original_path, "command construction leaves caller arrays untouched: " + String(id))
				if built is AttackCommand:
					check((built as AttackCommand).get_series_target_ids() == targets, "attack preserves selected target order: " + String(id))
				if built is MoveCommand:
					check((built as MoveCommand)._movement_kind == &"safe_retreat" and (built as MoveCommand)._path == path,
						"retreat preserves the requested path and movement kind")
				check(not BattleV09Actions.label(id).is_empty() and not BattleV09Actions.cost(id).is_empty(),
					"canonical action has a Russian label and resource hint: " + String(id))
			var after_capture := ItemSimulationSnapshot.capture(session.state, [])
			check(after_capture.snapshot != null and after_capture.snapshot.to_dict() == before
				and session.context.get_rng().to_dict() == rng_before and session.context.simulation_counters() == counters_before
				and session.context.get_revision() == revision_before and UnitId.get_counter() == allocator_before
				and fixture.source.to_dict() == fixture.source_before,
				"class action projection leaves live battle, hub source, RNG and counters untouched: " + String(selected))
			check(actor.action_resources.try_spend_main(1) and BattleV09Actions.ids(actor) == expected,
				"action identity remains fixed after main resource is spent: " + String(selected))
			session.close()
	check(count == 15, "all fifteen saved random class choices crossed the real factory boundary")


func _shape_and_ownership() -> void:
	var fixture: Dictionary = _fixture(&"fighter", &"attack:v09_sweep", 81234)
	check(not fixture.is_empty(), "shape fixture builds a Fighter with selected Sweep")
	if fixture.is_empty(): return
	var session: BattleCoreReactionsSession = fixture.session
	var actor: UnitState = fixture.actor
	var enemies: Array[int] = _targets(session, actor, &"attack:v09_sweep")
	var empty_path: Array[Vector2i] = []
	var path: Array[Vector2i] = [actor.cell, actor.cell + Vector2i.RIGHT]
	var sweep: Command = BattleV09Actions.command(session.context, actor.id, &"attack:v09_sweep", enemies, empty_path)
	check(sweep is AttackCommand and (sweep as AttackCommand).get_series_target_ids() == enemies,
		"Sweep construction retains two distinct targets in selection order")
	var reversed: Array[int] = [enemies[1], enemies[0]]
	var reversed_command: Command = BattleV09Actions.command(session.context, actor.id, &"attack:v09_sweep", reversed)
	check(reversed_command is AttackCommand and (reversed_command as AttackCommand).get_series_target_ids() == reversed,
		"series construction preserves reverse selection order")
	check(BattleV09Actions.command(session.context, actor.id, &"attack:v09_sweep", [], empty_path) == null
		and BattleV09Actions.command(session.context, actor.id, &"attack:v09_sweep", [enemies[0], enemies[0]], empty_path) == null
		and BattleV09Actions.command(session.context, actor.id, &"attack:v09_sweep", [enemies[0], enemies[1], actor.id], empty_path) == null
		and BattleV09Actions.command(session.context, actor.id, &"attack:v09_sweep", [ActionContext.MAX_ID - 1], empty_path) == null,
		"series refuses empty, duplicate, three-target and missing-target shapes")
	check(BattleV09Actions.command(session.context, actor.id, &"attack:warrior_cleave", enemies, empty_path) == null
		and BattleV09Actions.command(session.context, actor.id, &"attack:warrior_cleave", [enemies[0]], path) == null
		and BattleV09Actions.command(session.context, actor.id, &"unit.blind", [enemies[0]], empty_path) == null
		and BattleV09Actions.command(session.context, actor.id, &"attack:v09_crush", [enemies[0]], empty_path) == null
		and BattleV09Actions.command(session.context, actor.id, &"unlisted", [enemies[0]], empty_path) == null,
		"single-hit arity, non-retreat path and unowned or unknown actions refuse construction")
	actor.rules_version = 0
	check(BattleV09Actions.ids(actor).is_empty() and BattleV09Actions.command(session.context, actor.id, &"attack:v09_sweep", enemies) == null,
		"legacy actor receives no V9 projection")
	session.close()
	check(BattleV09Actions.ids(null).is_empty() and BattleV09Actions.command(null, 0, &"unit.wet", []) == null,
		"missing actor or context produces no action")
	for case_name: String in ["cover", "fortify", "blind", "wet"]:
		var class_id: StringName = &"shieldbearer" if case_name in ["cover", "fortify"] else (&"rogue" if case_name == "blind" else &"mage")
		var selected: StringName = StringName("unit." + case_name)
		var extra: Dictionary = _fixture(class_id, selected, 81900 + ["cover", "fortify", "blind", "wet"].find(case_name))
		check(not extra.is_empty(), "target-shape fixture builds selected " + case_name)
		if extra.is_empty(): continue
		var extra_session: BattleCoreReactionsSession = extra.session
		var extra_actor: UnitState = extra.actor
		var enemy_id: int = _targets(extra_session, extra_actor, &"unit.blind")[0]
		var own_id: int = extra_actor.id
		if case_name == "cover":
			check(BattleV09Actions.command(extra_session.context, own_id, &"unit.cover", []) == null
				and BattleV09Actions.command(extra_session.context, own_id, &"unit.raise_shields", [enemy_id]) == null,
				"Cover needs one target while Raise Shields takes none")
		if case_name == "fortify":
			check(BattleV09Actions.command(extra_session.context, own_id, &"unit.fortify", [own_id]) == null,
				"Fortify self-target is implicit and rejects an explicit target")
		if case_name == "blind":
			check(BattleV09Actions.command(extra_session.context, own_id, &"unit.blind", []) == null
				and BattleV09Actions.command(extra_session.context, own_id, &"unit.blind", [enemy_id, own_id]) == null
				and BattleV09Actions.command(extra_session.context, own_id, &"safe_retreat", [], [extra_actor.cell]) == null
				and BattleV09Actions.command(extra_session.context, own_id, &"safe_retreat", [enemy_id], path) == null,
				"Blind takes exactly one target; Retreat takes no target and at least two path cells")
		if case_name == "wet":
			check(BattleV09Actions.command(extra_session.context, own_id, &"unit.wet", []) == null
				and BattleV09Actions.command(extra_session.context, own_id, &"unit.wet", [enemy_id], path) == null,
				"support spell takes one target and no movement path")
		extra_session.close()


func _labels_and_costs() -> void:
	check(BattleV09Actions.cost(&"attack:warrior_kick") == "2 движения · раз за ход"
		and BattleV09Actions.cost(&"safe_retreat") == "2 движения + путь"
		and BattleV09Actions.cost(&"unit.wet") == "1 основное · без отката"
		and BattleV09Actions.label(&"attack:warrior_kick") == "Пинок",
		"movement exceptions and no-cooldown Wet have precise hints")
	check(BattleV09Actions.label(&"unlisted").is_empty() and BattleV09Actions.cost(&"unlisted").is_empty(),
		"unknown action has no misleading label or cost")


func run() -> void:
	_all_saved_choices()
	_shape_and_ownership()
	_labels_and_costs()
	print("BATTLE V09 ACTIONS RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
