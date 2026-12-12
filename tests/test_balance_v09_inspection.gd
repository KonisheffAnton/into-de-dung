extends SceneTree

var passed: int = 0
var failed: int = 0
var captures: String = ""

func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--captures="): captures = arg.trim_prefix("--captures=")
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; printerr("FAIL V09 INSPECTION: " + label)

func _snapshot(session: BattleCoreReactionsSession) -> Dictionary:
	var captured := ItemSimulationSnapshot.capture(session.state, [])
	check(captured.code == ItemSnapshotResult.Code.OK, "fixture snapshot valid")
	return {"state": captured.snapshot.to_dict() if captured.snapshot != null else {},
		"rng":session.context.get_rng().to_dict(), "counters":session.context.simulation_counters()}

func _entry(row: Dictionary, id: String) -> Dictionary:
	for value: Dictionary in BattleStatusPresentation.entries(row):
		if value.id == id: return value
	return {}

func _status_cases() -> void:
	check(BattleForecastText.reason_text(&"status/armor_gate", true).contains("строго ниже половины"), "armor gate explains strict threshold")
	check(BattleForecastText.reason_text(&"attack/insufficient_move", true).contains("2 очка движения"), "kick failure explains movement cost")
	check(BattleForecastText.reason_text(&"cover/already_active", true).contains("уже действует"), "cover rejection explains existing effect")
	check(BattleForecastText.reason_text(&"class/targets_not_adjacent", true).contains("по стороне"), "series rejection explains geometry")
	check(not BattleForecastText.reason_text(&"private/unmapped_state", true).contains("private"), "unknown rejection never leaks internal code")
	var row := {"rules_version":9,"team_serial":2,"team_serials":[2,7],
		"protection_v09":{"shield_layers":[{"remaining":2,"expires_turn":3},{"remaining":5,"expires_turn":4}],
			"raised":{"active":true,"remaining":6}},
		"class_effects_v09":[{"kind":"blind","team":1,"expires_turn":8},
			{"kind":"fortify","team":0,"expires_turn":3},{"kind":"fortify","team":0,"expires_turn":3}],
		"fire_imbues":[{"expires_after_serial":2},{"expires_after_serial":4}],
		"cover_v09":{"target_id":12,"expires_turn":3},"cover_target_name":"Друг [b]","cover_ready":true,
		"bleeding":{"stacks":2,"ticks_left":3},"elemental":{"burning_stacks":3,"burning_ticks":2,
			"poison_queue":[{"numerator":2},{"numerator":1}],"acid_ticks":2,"frozen_turns":2,"wet_turns":3},
		"control":{"entangled_turns":1,"stunned_turns":1}}
	var before := row.duplicate(true)
	var details := BattleStatusPresentation.details(BattleStatusPresentation.entries(row))
	check(details.contains("7 HP") and details.contains("слоёв 2"), "shield aggregates partially depleted independent layers")
	check(_entry(row,"shield").remaining == 1, "shield nearest expiry uses target own serial")
	row.team_serial = 1
	check(_entry(row,"shield").duration_unit.contains("2-го следующего"), "shield expires at second following turn, not absolute turn two")
	check(_entry(row,"blind").duration_unit.contains("1-го следующего"), "caster clock expiry is relative to the next turn")
	row.team_serial = 2
	check(details.contains("+4 огня") and _entry(row,"fire_imbue").duration_unit.contains("этого"), "imbues sum and expire at end of current own turn")
	check(details.contains("−4 воздействия") and _entry(row,"blind").remaining == 1, "class effects count and use caster team clock")
	check(details.contains("2 HP/тик") and details.contains("4 HP/клетку"), "bleeding displays tick and movement costs")
	check(details.contains("6 огненного") and details.contains("3 HP/тик"), "burn multiplier and poison FIFO strengths")
	check(details.contains("3 брони/ход") and not details.contains("10 брони"), "acid armor only three")
	check(_entry(row,"frozen").duration_unit.contains("2"), "repeated freeze duration is explicit")
	check(_entry(row,"bleeding").duration_unit.contains("3") and _entry(row,"burning").duration_unit.contains("2"), "remaining ticks visible")
	check(_entry(row,"cover").title.contains("сейчас готово"), "cover readiness from published value")
	check(BattleStatusPresentation.details_bbcode(BattleStatusPresentation.entries(row)).contains("[lb]b]"), "published names escape BBCode")
	check(row == before, "formatter leaves DTO intact")
	row.protection_v09.raised = {"active":false,"blocked_root":3,"remaining":1}
	check(_entry(row,"raised_shield").title.contains("1/6"), "bound raised budget differs from fresh six")
	row.cover_ready = false
	check(_entry(row,"cover").title.contains("недоступно"), "cover can remain active but currently unavailable")
	var legacy := BattleStatusPresentation.details(BattleStatusPresentation.entries({"elemental":{"acid_ticks":2}}))
	check(legacy.contains("10 брони/ход"), "legacy acid presentation preserved")

func _forecast_cases(session: BattleCoreReactionsSession, actor: UnitState) -> void:
	session.state.abilities.serials = [1,1]
	session.state.abilities.ended = [0,1]
	session.state.abilities.team = 0
	session.state.abilities.stage = "active"
	session.state.abilities.mage_allowed = true
	session.state.deck.mulligan_done = true
	session.phase = BattleTacticalSession.Phase.PLAYER_TURN
	session.selected_id = actor.id
	var target: UnitState = session.board.get_unit_by_id(session.living_ids(Faction.Type.ENEMY)[0])
	var cell := actor.cell + Vector2i.RIGHT
	session.board.set_terrain(cell,TerrainType.Type.FLOOR)
	session.board.set_height_steps(cell,session.board.get_height_steps(actor.cell))
	check(session.board.move_unit(target,cell), "preview target placed adjacent")
	target.armor.protection_v09 = BalanceV09Protection.add_shield(target.armor.protection_v09,1).after
	var before := _snapshot(session)
	var names: Dictionary[int,String] = {}
	for unit: UnitState in session.units: names[unit.id] = unit.debug_name
	var attack := AttackForecast.build(session.context, session._queue, AttackCommand.new(actor.id,target.id,actor.cell,target.cell,session.actor_loadouts[actor.id].attack_id,session.context.get_revision()))
	check(attack.status == ActionReceipt.APPLIED, "real attack forecast executes")
	var attack_text := BattleForecastText.attack(attack,actor.debug_name,target.debug_name,target.id,names,[],true,true)
	check(attack_text.contains("Магический щит") and attack_text.contains("после защит") and not attack_text.contains("Бонусные"), "actual attack forecast displays integer absorption without legacy row fields")
	var raise_simulation := ForecastSimulation.run(session.context,session._queue,RaiseShieldsCommand.new(actor.id,session.context.get_revision()))
	var raised := GuardForecast.from_simulation(raise_simulation,actor.id)
	var raised_text := BattleForecastText.guard(raised,actor.debug_name,&"raise_shields",true)
	check(raised.status == ActionReceipt.APPLIED and raised_text.contains("запас 6") and not raised_text.contains("90%") and not raised_text.contains("Бонусные"), "real Raise forecast uses six and main movement resources")
	var guard := GuardForecast.build(session.context,session._queue,GuardCommand.new(actor.id,session.context.get_revision()))
	check(guard.status == ActionReceipt.APPLIED and BattleForecastText.guard(guard,actor.debug_name,&"guard",true).contains("−2"), "real Guard forecast shows flat protection")
	var move_cell := actor.cell + Vector2i.LEFT
	session.board.set_terrain(move_cell,TerrainType.Type.FLOOR)
	session.board.set_height_steps(move_cell,session.board.get_height_steps(actor.cell))
	var move_before := _snapshot(session)
	var move := MoveForecast.build(session.context,session._queue,MoveCommand.new(actor.id,[actor.cell,move_cell],session.context.get_revision()))
	check(move.status == ActionReceipt.APPLIED, "real move forecast executes")
	var move_text := BattleForecastText.move(move,move_cell,false,false,false,names,[],true)
	check(not move_text.to_lower().contains("бонус") and move_text.contains("Движение"), "move forecast removes bonus actions")
	check(_snapshot(session) == move_before, "forecasts and formatted text preserve graph RNG and counters")
	check(not before.is_empty(), "pre-preview graph captured")
	var reaction := ActionPresentationState.capture_reaction_view(session.state,actor)
	var reaction_text := BattleReactionPresentation.details(reaction,names)
	check(reaction_text.contains("2 движения") and not reaction_text.contains("дополнительное"), "real reaction view shows movement price")
	actor.class_effects_v09.assign([{"kind":"blind","caster_id":target.id,"team":1,"expires_turn":2}])
	var blinded := ActionPresentationState.capture_reaction_view(session.state,actor)
	var blinded_text := BattleReactionPresentation.details(blinded,names)
	check(not blinded.ready and blinded.charge == 2 and blinded_text.contains("сейчас не готов")
		and blinded_text.contains("при выполнении условий") and not blinded_text.contains("Доступно сейчас"), "blind disables reaction while movement budget remains")
	actor.class_effects_v09.clear()
	var event := {"kind":&"reaction_v09_used","actor_unit_id":actor.id,"target_unit_id":target.id,"mode":CombatPerksState.Mode.OPPORTUNIST,"move_before":4.0,"move_after":2.0}
	check(BattleEventText.format_event(event,names,true,false,"").contains("4 → 2"), "reaction event logs exact movement spent")
	target.armor.protection_v09 = BalanceV09Protection.activate(BalanceV09Protection.make(),1).after
	actor.stats.set_base_value(StatTypes.StatType.STRENGTH,2.0)
	var weak := AttackForecast.build(session.context,session._queue,AttackCommand.new(actor.id,target.id,actor.cell,target.cell,session.actor_loadouts[actor.id].attack_id,session.context.get_revision()))
	check(weak.status == ActionReceipt.APPLIED, "actual hit partially consumes raised protection")
	if weak.status == ActionReceipt.APPLIED:
		var raised_entry := _entry(weak.units[target.id].after,"raised_shield")
		check(raised_entry.title.contains("4/6") and not raised_entry.title.contains("текущей")
			and raised_entry.duration_unit.contains("не защищает от новой атаки"), "post-hit raised remainder cannot promise another protected attack")

func run() -> void:
	_status_cases()
	var upgraded := HeroProgression.create_direct(987, &"fighter", "Опытный", 46)
	upgraded.xp_tenths = BalanceV09Rules.xp_total(6) * 10
	upgraded.direct.choices.assign([&"recovery",&"recovery",&"recovery",&"recovery",&"recovery"])
	check(HeroProgression.from_dict(upgraded.to_dict()) != null, "R7 B5 upgrade fixture valid")
	var prior := upgraded.to_dict()
	check(HubCardStats.direct_improvement_note(upgraded,&"balance").contains("2 → 1"), "balance improvement previews lower HP regeneration")
	check(HubCardStats.direct_improvement_note(upgraded,&"recovery").contains("2 → 3"), "recovery improvement previews higher HP regeneration")
	check(upgraded.to_dict() == prior, "regeneration preview leaves saved choices and RNG intact")
	var profile := HeroHubState.create_v09(44391)
	var hero_id: int = 0
	for hero: HeroProgression in profile.heroes.values():
		if hero.class_id == &"shieldbearer": hero_id = hero.id; hero.random_active = &"unit.cover"
	profile.party.assign([hero_id])
	for hero: HeroProgression in profile.heroes.values():
		if profile.party.size() < 3 and hero.id != hero_id: profile.party.append(hero.id)
	profile.mage_deck.host_hero_id = hero_id
	var started := ExpeditionTransitions.apply(profile,"start")
	check(started.is_ok(), "production v09 profile starts")
	var bundle := HeroHubBattleFactory.create(started.profile)
	check(not bundle.is_empty(), "production factory creates graph")
	if bundle.is_empty(): quit(1); return
	var session: BattleCoreReactionsSession = bundle.session
	var actor: UnitState = session.board.get_unit_by_id(bundle.hero_units[hero_id])
	var baseline := _snapshot(session)
	var frame := ActionPresentationState.capture(session.state)
	var row: Dictionary = frame.units[actor.id]
	var options := BattleInspectionText.Options.new()
	options.core_reactions = true
	var troglodyte: UnitState
	for unit: UnitState in session.units:
		if TroglodyteKit.owns(unit): troglodyte = unit
	check(troglodyte != null, "opening includes the tamed troglodyte")
	if troglodyte != null:
		var creature := BattleCharacterCardData.live(troglodyte, session.state, session.actor_loadouts[troglodyte.id], options)
		var published := BattleCharacterCardData.frame(frame.units[troglodyte.id], {"is_troglodyte": true})
		for card: Dictionary in [creature, published]:
			check(card.details_text.contains("50% недостающего здоровья с округлением вверх")
				and card.status_bbcode.contains("с округлением вверх"), "v09 live and published cards explain rounded healing")
	var live := BattleCharacterCardData.live(actor,session.state,session.actor_loadouts[actor.id],options)
	var shown := BattleCharacterCardData.frame(row,{"class_label":"Щитоносец"})
	var inspection := BattleInspectionText.build_live(actor,session.state,options)
	check(row.rules_version == 9 and row.attack == 6 and row.recovery == 2 and row.movement_max == 4, "published direct stats are current values")
	check(live.attributes_text == shown.attributes_text and live.actions_text == shown.actions_text, "live and published direct card agree")
	check(shown.attributes_text.contains("Атака  6") and shown.attributes_text.contains("Восстановление  2") and shown.attributes_text.contains("Щит  6 / 6"), "direct stats and real shield in card")
	check(not shown.actions_text.contains("Доп.") and not inspection.contains("Бонус:"), "v09 has no obsolete bonus resource")
	check(not shown.attributes_text.contains("Ловкость") and not inspection.contains("90%") and not inspection.contains("30%"), "v09 hides legacy attributes and percentages")
	check(_snapshot(session) == baseline, "inspection and capture preserve snapshot RNG counters")
	row.protection_v09.shield_layers.append({"id":1,"remaining":5,"expires_turn":2,"order":1})
	row.class_effects_v09.append({"kind":"fortify","caster_id":actor.id,"team":0,"expires_turn":1})
	row.fire_imbues.append({"unit_id":actor.id,"source_card_id":1,"expires_after_serial":2})
	row.team_serials[0] = 1
	check(actor.armor.protection_v09.shield_layers.is_empty() and actor.class_effects_v09.is_empty()
		and session.state.card_effects.fire_imbues.is_empty() and session.state.abilities.serials[0] == 0, "published nested values are independent copies")
	row.hp = 3.0; row.attack = 9.0; row.recovery = 7.0; row.main = 0
	row.guard = true
	row.fire_imbues.append({"unit_id":actor.id,"source_card_id":2,"expires_after_serial":3})
	shown = BattleCharacterCardData.frame(row,{"class_label":"Щитоносец"})
	check(shown.hp_text.begins_with("3 /") and shown.attributes_text.contains("Атака  9")
		and shown.attributes_text.contains("Восстановление  7") and shown.actions_text.contains("Основное  0"), "frame uses captured values rather than future live stats")
	check(shown.status_text.contains("+4 огня") and shown.status_text.contains("−2 урона"), "published layers and guard use v09 rules")
	var deck_row := {"catalog_version":9,"cards":[{"id":5,"type_id":"card.shield"}]}
	var card_text := BattleFrameText.card(deck_row,5)
	check(card_text.text.contains("2 маны") and card_text.tooltip.contains("5 урона"), "published card uses v09 catalog")
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280,720)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var view := (load("res://scenes/demo/battle/hero_hub_battle.tscn") as PackedScene).instantiate() as HeroHubBattleView
	view.supplied_session = session
	viewport.add_child(view)
	view.set_process(false)
	for unused: int in 4: await process_frame
	view._open_character_card(actor.id)
	view.session = null
	view._render_presentation_hud(frame)
	check(view._character_card.attributes_label.text.contains("Атака  9") and view._character_card.status_label.get_parsed_text().contains("+4 огня"), "real card renders detached published v09 frame")
	view.board_view.show_presentation_state(frame)
	view._displayed_unit_hovered(actor.id)
	check(view._compact_inspection.get_parsed_text().contains("Магический щит"), "detached board hover includes v09 shield")
	var hover := view.board_view.displayed_unit_details(actor.id)
	check(not hover.contains("доп.") and hover.contains("половина") and not hover.contains("запас вновь полный"), "board tooltip uses current equilibrium and action rules")
	check(hover.contains("6/6") and not hover.contains("Запас исчерпан"), "fresh zero disruption shows full balance and no exhaustion")
	view.session = session
	check(_snapshot(session) == baseline, "published rendering does not mutate real graph")
	if not captures.is_empty() and DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute(captures)
		for unused: int in 3: await process_frame
		await RenderingServer.frame_post_draw
		check(viewport.get_texture().get_image().save_png(captures.path_join("v09-published-inspection.png")) == OK, "capture published inspection")
		for focus: String in ["attributes", "statuses"]:
			var content: Control = view._character_card.attributes_label if focus == "attributes" else view._character_card.status_label
			view._character_card.scroll_container.scroll_vertical = int(content.position.y)
			for unused: int in 3: await process_frame
			await RenderingServer.frame_post_draw
			check(viewport.get_texture().get_image().save_png(captures.path_join("v09-published-" + focus + ".png")) == OK, "capture published " + focus)
		view._character_card.scroll_container.scroll_vertical = 0
		view._refresh()
		view._open_character_card(actor.id)
		for unused: int in 3: await process_frame
		await RenderingServer.frame_post_draw
		check(viewport.get_texture().get_image().save_png(captures.path_join("v09-live-inspection.png")) == OK, "capture live inspection")
	_forecast_cases(session,actor)
	view.queue_free()
	await process_frame
	viewport.queue_free()
	await process_frame
	print("V09 INSPECTION RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
