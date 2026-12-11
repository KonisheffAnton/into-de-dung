extends SceneTree

var passed: int = 0
var failed: int = 0
var viewport: SubViewport
var host: HeroHubScreen
var captures: String = ""

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): captures = argument.trim_prefix("--captures=")
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; printerr("FAIL MAGE DECK UI: " + label)

func _run() -> void:
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/demo/main_menu.tscn", "production menu route")
	var path := "user://mage-deck-ui-%d.save" % Time.get_ticks_usec()
	viewport = SubViewport.new(); viewport.size = Vector2i(1280,850)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport); viewport.notify_mouse_entered()
	await _open(path)
	check(host.run != null and not host.run.mage_deck.is_empty() and host.run.phase == "hub", "fresh deck profile")
	if host.run == null: quit(1); return
	var selected_profile := host._copy_run()
	check(selected_profile.select_mage_host(selected_profile.party[0]), "select host before starting deck expedition")
	host._commit(selected_profile)
	var original: Array = host.run.mage_deck.base_types.duplicate()
	await _press("ManageParty")
	await _press("deck_edit")
	await _press("deck_less_card_wet")
	await _press("deck_more_card_burning")
	check(host.deck_editing and host.deck_draft != original and host.run.mage_deck.base_types == original, "base edit remains draft")
	var deck_header := host.find_child("HubTitle",true,false) as Label
	check(deck_header != null and deck_header.text.contains("10/10"), "base count stays in fixed header")
	await _capture("deck-base-draft")
	await _press("deck_cancel")
	check(not host.deck_editing and host.run.mage_deck.base_types == original, "cancel keeps saved base")
	await _press("deck_edit")
	await _press("deck_less_card_wet")
	await _press("deck_more_card_burning")
	await _press("deck_save")
	check(not host.deck_editing and host.run.mage_deck.base_types.count("card.burning") == 1 and HeroHubStore.read_run(path).run.to_dict() == host.run.to_dict(), "save publishes exact base")
	var before_checkpoint := host.run.to_dict()
	await _press("DashboardBack")
	host.save_path = path + "/cannot-write"
	await _press("StartJourney")
	check(host._pending_save != null and host.run.to_dict() == before_checkpoint and host.battle_view == null, "failed checkpoint write blocks battle")
	var pending_checkpoint: Dictionary = host._pending_save.to_dict() if host._pending_save != null else {}
	host._expedition_action("start")
	check(host._pending_save != null and host._pending_save.to_dict() == pending_checkpoint, "pending checkpoint blocks second choice")
	host.save_path = path
	await _press("retry_save")
	check(host.run.expedition != null and host.run.expedition.is_deck() and host.run.expedition.route == [1], "production starts directly in the only opening room")
	check(host.find_children("room_*", "Button", true, false).is_empty(), "no initial route choice")
	check(host.run.to_dict() == pending_checkpoint and HeroHubStore.read_run(path).run.to_dict() == pending_checkpoint, "retry publishes exact checkpoint")
	await process_frame; await process_frame
	check(host.battle_view != null and host.run.expedition.phase == "battle", "saved checkpoint opens battle")
	check(not host._root_panel.is_visible_in_tree() and not host._dashboard.is_visible_in_tree(), "transparent battle HUD does not reveal underlying hub pages")
	if host.battle_view == null: _finish(); return
	await _level_restart(path)
	var demo := host.battle_view
	var session := host._battle_bundle.session as BattleCoreReactionsSession
	check(demo.size.x <= viewport.size.x and demo.size.y <= viewport.size.y and demo._instructions.get_global_rect().end.y <= float(viewport.size.y), "deck UI fits 1280x850")
	check(demo._instructions.text.is_empty() and not demo._instructions.visible, "active hub battle hides generic instruction boilerplate")
	var hand_bottom := demo._mage_row.get_global_rect().end.y
	check(absf(hand_bottom - float(viewport.size.y)) <= 1.0, "visible hand reaches the bottom edge at 1280x850")
	demo._refresh()
	check(demo._instructions.text.is_empty() and not demo._instructions.visible and demo._mage_row.get_global_rect().end.y == hand_bottom, "repeated refresh preserves empty instructions and hand placement")
	viewport.size = Vector2i(1280, 720)
	await process_frame
	await process_frame
	var column := demo.get_node("BattleHUD/Margin/Column") as VBoxContainer
	var content := column.get_node("Content") as Control
	var small_hand_rect := demo._mage_row.get_global_rect()
	var hand_bottom_diagnostic := "viewport=%s demo=%s column=%s min=%s content=%s min=%s hand=%s" % [viewport.size, demo.size,
		column.get_global_rect(), column.get_combined_minimum_size(), content.get_global_rect(), content.get_combined_minimum_size(), small_hand_rect]
	check(absf(small_hand_rect.end.y - float(viewport.size.y)) <= 1.0,
		"visible hand reaches the bottom edge at smaller viewport (" + hand_bottom_diagnostic + ")")
	viewport.size = Vector2i(1280, 850)
	await process_frame
	await process_frame
	check(demo._mage_label.get_global_rect().end.x <= float(viewport.size.x) and demo._mage_label.text.contains("Мана") and demo._mage_label.text.contains("добор") and demo._mage_label.text.contains("сыграно") and demo._mage_label.text.contains("замена:"), "deck counters fit visible header")
	check(session.is_deploying() and session.state.deck.hand_ids.size() == 5 and not session.state.deck.mulligan_done, "setup five card hand")
	demo.end_turn()
	check(session.is_deploying() and session.mage_deployment_confirmed and not session.state.deck.mulligan_done, "deployment must precede mulligan")
	await _capture("deck-mulligan")
	await _click(demo._card_buttons[0].global_position + demo._card_buttons[0].size * 0.5)
	check(demo._mulligan_ids.size() == 1, "real card button chooses one copy")
	await _click(demo._card_confirm_button.global_position + demo._card_confirm_button.size * 0.5)
	check(session.state.deck.mulligan_done and not session.is_deploying() and session.state.deck.hand_ids.size() == 5, "confirm starts with five cards")
	if session.phase == BattleTacticalSession.Phase.ENEMY_TURN:
		session._enemy_index = session._enemy_ids.size(); session.step_enemy()
	check(session.phase == BattleTacticalSession.Phase.PLAYER_TURN, "player card window")
	var reason_ids: Array[int] = session.state.deck.hand_ids.duplicate()
	var batch_reasons := session.mage_card_reasons(reason_ids)
	var parity := true
	for card_id: int in reason_ids: parity = parity and batch_reasons.get(card_id, &"missing") == session.mage_card_reason(card_id)
	check(parity, "batched reasons match singular API")
	var saved_mana: int = session.state.abilities.mana
	session.state.abilities.mana = 0
	check(session.mage_card_reasons(reason_ids) != batch_reasons, "batch observes mana changes between calls")
	session.state.abilities.mana = saved_mana
	var moved_id: int = reason_ids[0]
	var hand_index: int = session.state.deck.hand_ids.find(moved_id)
	session.state.deck.hand_ids.remove_at(hand_index)
	session.state.deck.draw_ids.append(moved_id)
	var moved_reasons := session.mage_card_reasons([moved_id])
	check(moved_reasons.get(moved_id, &"") == &"mage_card/not_in_hand", "batch observes hand changes between calls")
	session.state.deck.draw_ids.erase(moved_id)
	session.state.deck.hand_ids.insert(hand_index, moved_id)
	var saved_allowed: bool = session.state.abilities.mage_allowed
	session.state.abilities.mage_allowed = false
	var closed_reasons := session.mage_card_reasons(reason_ids)
	var closed_ok := true
	for card_id: int in reason_ids: closed_ok = closed_ok and closed_reasons.get(card_id, &"") == &"mage_card/window_closed"
	check(closed_ok, "batch observes window changes between calls")
	session.state.abilities.mage_allowed = saved_allowed
	# Сравниваем с опубликованной рукой после смены команды. Игрок видит перевод,
	# а машинный код причины проверяется отдельно через mage_card_reasons.
	await process_frame
	await process_frame
	var initial_buttons: Array[Dictionary] = []
	for slot: int in reason_ids.size():
		var button := demo._card_buttons[slot]
		initial_buttons.append({"disabled": button.disabled, "tooltip": button.tooltip_text})
	var saved_attack: String = session.state.card_effects.ordinary_attacks[0].attack_id
	var reference_revision := session.context.get_revision()
	session.state.card_effects.ordinary_attacks[0].attack_id = "invalid_binding"
	var invalid_reasons := session.mage_card_reasons(reason_ids)
	var invalid_ok := true
	for card_id: int in reason_ids: invalid_ok = invalid_ok and invalid_reasons.get(card_id, &"") == &"mage_card/capability_required"
	check(invalid_ok, "batch validates attack bindings on every call")
	await process_frame; await process_frame
	var panel_rejected := true
	for slot: int in reason_ids.size():
		var button := demo._card_buttons[slot]
		panel_rejected = panel_rejected and button.disabled and button.tooltip_text.ends_with(
			"\n" + demo._reason_text(&"mage_card/capability_required")) and button.tooltip_text != initial_buttons[slot].tooltip
	check(panel_rejected and session.context.get_revision() == reference_revision, "idle panel observes invalid reference without revision")
	check(not BattleExecutionWorker.can_transfer(session), "worker still rejects invalid live reference")
	session.state.card_effects.ordinary_attacks[0].attack_id = saved_attack
	check(session.mage_card_reasons(reason_ids) == batch_reasons, "batch recovers after reference restoration")
	await process_frame; await process_frame
	var panel_restored := true
	for slot: int in reason_ids.size():
		var button := demo._card_buttons[slot]
		panel_restored = panel_restored and button.tooltip_text == initial_buttons[slot].tooltip and button.disabled == initial_buttons[slot].disabled
	check(panel_restored and session.context.get_revision() == reference_revision, "idle panel refreshes restored reference without revision")
	session.state.abilities.mana = 0
	demo._refresh()
	var costly_id: int = session.state.deck.hand_ids[0]
	check(not demo._card_buttons[0].disabled, "unaffordable card remains selectable for free replace")
	await _click(demo._card_buttons[0].global_position + demo._card_buttons[0].size * 0.5)
	check(demo._card_selected_id == costly_id, "selected expensive copy")
	await _click(demo._card_replace_button.global_position + demo._card_replace_button.size * 0.5)
	check(session.state.abilities.mana == 0 and not session.state.deck.hand_ids.has(costly_id) and session.state.deck.replaced_serial == session.state.abilities.serials[0], "replace spends no mana and changes hand")
	# Во время показа HUD обязан брать зону и ману из кадра, а не из финальной сессии.
	var frame := ActionPresentationState.capture(session.state)
	demo._render_presentation_hud(frame)
	check(demo._mage_label.text.contains("0/2") and demo._mage_label.text.contains("добор %d" % session.state.deck.draw_ids.size()) and demo._card_buttons[0].disabled, "frame HUD shows mana, zones, disabled hand")
	demo._refresh()
	session.state.abilities.mana = 2
	var unit_slot := -1
	for slot: int in session.state.deck.hand_ids.size():
		var card := session.state.deck.card(session.state.deck.hand_ids[slot])
		var definition := MageCardCatalog.get_card(card.type_id)
		if definition != null and definition.target_policy not in ["valid_cell", "corpse_cell"]: unit_slot = slot; break
	check(unit_slot >= 0, "unit target available after replace")
	if unit_slot >= 0:
		demo._refresh()
		await _click(demo._card_buttons[unit_slot].global_position + demo._card_buttons[unit_slot].size * 0.5)
		var actor := session.board.get_unit_by_id(session.living_ids(Faction.Type.PLAYER)[0])
		var origin: Vector2i = actor.cell
		var empty := Vector2i(-1,-1)
		for zoom: float in [1.0,0.75]:
			if zoom < 1.0:
				demo.board_view.zoom_camera(zoom,demo.board_view.size * 0.5)
				await process_frame
			var rect := demo.board_view.get_global_rect()
			for y: int in session.board.height:
				for x: int in session.board.width:
					var candidate := Vector2i(x,y)
					var point := demo.board_view.global_position + demo.board_view.cell_center(candidate)
					if session.board.is_terrain_walkable(candidate) and not session.board.is_occupied(candidate) and rect.grow(-12).has_point(point) and Rect2(Vector2.ZERO,Vector2(viewport.size)).has_point(point) and demo.board_view.cell_at(point - demo.board_view.global_position) == candidate:
						empty = candidate; break
				if empty.x >= 0: break
			if empty.x >= 0: break
		check(empty.x >= 0, "empty board target")
		if empty.x >= 0: await _click(demo.board_view.global_position + demo.board_view.cell_center(empty))
		check(demo._card_selected_id == 0 and actor.cell == origin and not demo.attack_mode, "rejected target returns movement without moving")
	await _click(demo._end_turn_button.global_position + demo._end_turn_button.size * 0.5)
	check(session.state.deck.hand_ids.size() == 6, "end turn draws visible sixth card")
	await _capture("deck-six-card-hand")
	var saved := host.run.to_dict()
	viewport.remove_child(host); host.queue_free(); await process_frame
	await _open(path)
	check(host.run != null and host.run.to_dict() == saved and host.battle_view != null, "checkpoint reload exact profile")
	if host.battle_view != null:
		var restored := host._battle_bundle.session as BattleCoreReactionsSession
		check(restored.is_deploying() and restored.state.deck.hand_ids.size() == 5 and not restored.state.deck.mulligan_done, "reload starts independent battle hand")
	await _rewards_camp_and_return(path)
	await _final_reward_variants(path)
	_finish()

func _open(path: String) -> void:
	host = (load("res://scenes/demo/hero_hub.tscn") as PackedScene).instantiate() as HeroHubScreen
	host.save_path = path; host.expedition_mode = true; host.mage_deck_mode = true
	viewport.add_child(host)
	await process_frame; await process_frame

func _restart_values(session: BattleCoreReactionsSession) -> Dictionary:
	var units: Array[Dictionary] = []
	for unit: UnitState in session.units:
		units.append({"name": unit.debug_name, "cell": unit.cell, "hp": unit.vitals.get_hp(),
			"armor": ArmorRuntime.totals(ArmorRuntime.capture(session.state.get_owner(unit.id))),
			"main": unit.action_resources.get_main_left(), "bonus": unit.action_resources.get_bonus_left(),
			"guard": unit.guard_stance, "balance": unit.vitals.get_balance()})
	return {"units": units, "deck": session.state.deck.to_dict(), "rng": session.context.get_rng().to_dict(),
		"mana": session.state.abilities.mana, "environment": session.state.environment.to_dict()}

func _level_restart(path: String) -> void:
	# Проверяем настоящий checkpoint, не новый поход и не reset демонстрационного fixture.
	var demo := host.battle_view
	var session: BattleCoreReactionsSession = host._battle_bundle.session
	var checkpoint := host.run.to_dict()
	var disk := FileAccess.get_file_as_bytes(path)
	var beginning := _restart_values(session)
	var initial_journal := demo._journal.duplicate()
	check(demo._restart_button.is_visible_in_tree() and not demo._restart_button.disabled, "restart visible during deployment")
	check(viewport.get_visible_rect().encloses(demo._restart_button.get_global_rect()), "restart button fits viewport")
	await _capture("deck-level-restart")
	host.set_process(false); demo.set_process(false)
	demo.end_turn()
	demo._mulligan_ids = [session.state.deck.hand_ids[0]]
	demo._confirm_selected_mulligan()
	check(session.phase == BattleTacticalSession.Phase.ENEMY_TURN and demo.can_restart_checkpoint(), "restart allowed between enemy actions")
	session._enemy_index = session._enemy_ids.size(); session.step_enemy()
	session.selected_id = session.living_ids(Faction.Type.PLAYER)[0]
	var actor := session.selected_unit()
	actor.vitals.set_hp(actor.vitals.get_hp() - 3.0)
	for item: ItemInstance in session.state.get_owner(actor.id)._items.values():
		if item.armor_remaining > 0: item.armor_remaining -= 1
	session.context.get_rng().next_int(&"combat", 11)
	demo._refresh()
	demo._use_guard()
	check(demo._execution_worker.is_started() and demo.session == null, "restart fixture dispatches real worker")
	demo._sync_restart_button()
	check(demo._restart_button.disabled and not demo.can_restart_checkpoint(), "restart disabled before reading detached runtime")
	demo.reset_demo(); host._restart_checkpoint()
	check(host.battle_view == demo, "view and owner reject restart while worker owns session")
	var deadline := Time.get_ticks_msec() + 5000
	while demo._execution_worker.is_started() and Time.get_ticks_msec() < deadline:
		demo._poll_execution()
		if demo._execution_worker.is_started(): await process_frame
	check(not demo._execution_worker.is_started() and demo.is_presentation_pending(), "guard result enters presentation")
	demo.reset_demo(); host._restart_checkpoint()
	check(host.battle_view == demo and not demo.can_restart_checkpoint(), "restart also blocked while presentation pending")
	demo.skip_presentation()
	check(not demo.is_execution_pending() and _restart_values(session) != beginning, "battle progress differs before restart")
	viewport.size = Vector2i(1280, 720)
	await process_frame
	await process_frame
	for phase: int in [BattleTacticalSession.Phase.VICTORY, BattleTacticalSession.Phase.DEFEAT, BattleTacticalSession.Phase.MUTUAL_DESTRUCTION]:
		session.phase = phase as BattleTacticalSession.Phase
		demo._refresh()
		await process_frame
		await process_frame
		check(not demo._instructions.text.is_empty() and demo._instructions.visible and viewport.get_visible_rect().encloses(demo._instructions.get_global_rect()) and demo._instructions.get_global_rect().end.y <= demo._mage_row.get_global_rect().position.y and absf(demo._mage_row.get_global_rect().end.y - float(viewport.size.y)) <= 1.0, "terminal instructions and hand fit the 720px viewport")
		demo.reset_demo(); host._restart_checkpoint()
		check(host.battle_view == demo and not demo.can_restart_checkpoint(), "terminal outcome cannot be discarded by restart")
	session.phase = BattleTacticalSession.Phase.FAULTED
	demo._refresh()
	await process_frame
	await process_frame
	check(not demo._instructions.text.is_empty() and demo._instructions.visible and viewport.get_visible_rect().encloses(demo._instructions.get_global_rect()) and demo._instructions.get_global_rect().end.y <= demo._mage_row.get_global_rect().position.y and absf(demo._mage_row.get_global_rect().end.y - float(viewport.size.y)) <= 1.0, "fault instructions and hand fit the 720px viewport")
	viewport.size = Vector2i(1280, 850)
	await process_frame
	await process_frame
	session.phase = BattleTacticalSession.Phase.PLAYER_TURN
	host._pending_save = HeroHubState.from_dict(checkpoint)
	demo.reset_demo()
	check(host.battle_view == demo, "pending save blocks restart")
	host._pending_save = null
	host._storage_error = "test storage error"
	demo.reset_demo()
	check(host.battle_view == demo, "storage error blocks restart")
	host._storage_error = ""
	demo._refresh()
	await _press("Reset")
	var fresh: BattleCoreReactionsSession = host._battle_bundle.session
	check(fresh != session and fresh.is_deploying() and not fresh.mage_deployment_confirmed, "real restart click returns to fresh deployment")
	check(_restart_values(fresh) == beginning, "restart restores HP armor actions deck draw RNG and environment")
	check(host.run.to_dict() == checkpoint and FileAccess.get_file_as_bytes(path) == disk, "restart does not write save advance serial or award rewards")
	check(host.battle_view._card_selected_id == 0 and host.battle_view._mulligan_ids.is_empty() and host.battle_view._journal == initial_journal, "restart clears obsolete UI selections and journal")
	await _press("Reset")
	check(_restart_values(host._battle_bundle.session) == beginning and FileAccess.get_file_as_bytes(path) == disk, "repeated restart retains exact opening state")
	host.set_process(true)

func _outcome_for(profile: HeroHubState) -> Dictionary:
	var hp: Dictionary = {}; var gear: Dictionary = {}
	for id: int in profile.party: hp[id] = float((profile.heroes[id] as HeroProgression).max_hp())
	for item: Dictionary in profile.expedition.checkpoint.legacy_inputs.items: gear[item.id] = item.remaining
	return {"ruleset_id":ExpeditionRulesRegistry.DECK,"run_id":profile.run_serial,
		"node_id":profile.expedition.current_node().id,"serial":profile.expedition.battle_serial,
		"victory":true,"hp":hp,"gear":gear,"host_has_died":false}

func _fixture_battle_outcome() -> void:
	check(host.run.expedition.phase == "battle", "fixture entered battle")
	if host.run.expedition.phase != "battle": return
	var result := ExpeditionTransitions.apply(host.run,"outcome",_outcome_for(host.run))
	check(result.is_ok(), "battle outcome fixture " + result.reason)
	if result.is_ok(): host._commit(result.profile)
	await process_frame; await process_frame

func _rewards_camp_and_return(path: String) -> void:
	await _fixture_battle_outcome()
	check(host.run.expedition.phase == "reward" and host.run.battle_report.open, "reward waits for decision")
	check(host._root_panel.is_visible_in_tree(), "hub report is restored after transparent battle closes")
	await _capture("deck-reward")
	var cards_before: int = host.run.expedition.cards.size()
	await _press("reward_0")
	check(host.run.expedition.cards.size() == cards_before + 1 and host.run.battle_report.reward_state == "chosen", "reward choice adds found copy")
	check(HeroHubStore.read_run(path).run.to_dict() == host.run.to_dict(), "chosen reward persisted")
	await _press("continue_battle_report")
	var rewards_seen: int = 1
	for unused: int in 20:
		if host.run.expedition == null or host.run.expedition.phase == "camp_departure": break
		match host.run.expedition.phase:
			"route": await _press("room_%d" % host.run.expedition.available_nodes()[0])
			"battle": await _fixture_battle_outcome()
			"reward":
				if rewards_seen == 1:
					await _press("reward_skip")
					check(host.run.battle_report.reward_state == "skipped", "second reward explicit skip")
				else: await _press("reward_skip")
				rewards_seen += 1
				await _press("continue_battle_report")
			"service": await _press("service_heal")
	check(rewards_seen >= 2 and host.run.expedition.phase == "camp_departure", "route reaches camp after choose and skip")
	if host.run.expedition.phase != "camp_departure": return
	await _capture("deck-camp")
	var found_id: int = 0
	for card: Dictionary in host.run.expedition.cards:
		if card.origin == "found": found_id = card.id; break
	check(found_id > 0 and host.run.expedition.active_ids.has(found_id), "found card active at camp")
	if found_id <= 0: return
	var active_before: Array = host.run.expedition.active_ids.duplicate()
	await _press("camp_deck_edit")
	await _press("camp_card_%d" % found_id)
	check(host.deck_editing and not host.deck_draft.has(found_id) and host.run.expedition.active_ids == active_before, "camp edit remains draft")
	await _press("camp_deck_cancel")
	check(not host.deck_editing and host.run.expedition.active_ids == active_before, "camp cancel keeps found active")
	await _press("camp_deck_edit")
	await _press("camp_card_%d" % found_id)
	await _press("camp_deck_save")
	check(not host.run.expedition.active_ids.has(found_id) and host.run.expedition.cards.any(func(card: Dictionary) -> bool: return card.id == found_id), "found copy saved as passive")
	check(HeroHubStore.read_run(path).run.to_dict() == host.run.to_dict(), "camp composition persisted")
	await _capture("deck-camp-passive")
	await _press("camp_leave")
	check(host.run.phase == "hub" and host.run.battle_report.open and host.run.battle_report.return_reason == "early", "early return opens report")
	check(host.run.battle_report.returned_cards.any(func(card: Dictionary) -> bool: return card.id == found_id and not card.was_active), "early report includes passive found copy")
	await _capture("deck-return-report")
	var report := host.run.to_dict()
	viewport.remove_child(host); host.queue_free(); await process_frame
	await _open(path)
	check(host.run != null and host.run.to_dict() == report and host.run.battle_report.open, "reload keeps open return report")
	await _press("continue_battle_report")
	check(not host.run.battle_report.open and HeroHubStore.read_run(path).run.to_dict() == host.run.to_dict(), "Continue closes report once")

func _final_pending_fixture(seed: int) -> HeroHubState:
	var profile := HeroHubState.create(seed)
	profile.enable_mage_deck()
	if not profile.select_mage_host(profile.party[0]): return null
	var start := ExpeditionTransitions.apply(profile,"start")
	if not start.is_ok(): return null
	profile = start.profile
	for unused: int in 40:
		if profile.expedition == null: return null
		if profile.expedition.phase == "reward" and profile.expedition.current_node().kind == "final": return profile
		var result: ExpeditionTransitionResult = null
		match profile.expedition.phase:
			"route": result = ExpeditionTransitions.apply(profile,"choose",{"node":profile.expedition.available_nodes()[0]})
			"battle": result = ExpeditionTransitions.apply(profile,"outcome",_outcome_for(profile))
			"reward":
				result = ExpeditionTransitions.apply(profile,"reward",{"index":0})
				if result.is_ok() and result.profile.battle_report.open: result.profile.dismiss_battle_report()
			"service": result = ExpeditionTransitions.apply(profile,"service",{"kind":"heal"})
			"camp_departure": result = ExpeditionTransitions.apply(profile,"continue")
			_: return null
		if result == null or not result.is_ok(): return null
		profile = result.profile
	return null

func _final_reward_variants(path: String) -> void:
	var pending := _final_pending_fixture(5410)
	check(pending != null and pending.expedition.current_node().kind == "final" and pending.battle_report.open, "final pending reward fixture")
	if pending == null: return
	for choice: int in [0,-1]:
		host._commit(HeroHubState.from_dict(pending.to_dict()))
		await process_frame; await process_frame
		check(host.run.expedition.phase == "reward", "final UI pending before decision")
		await _capture("deck-final-pending-%s" % ("choose" if choice == 0 else "skip"))
		await _press("reward_0" if choice == 0 else "reward_skip")
		check(host.run.phase == "hub" and host.run.battle_report.open and host.run.battle_report.return_reason == "completed", "final choice opens completed report")
		check(host.run.battle_report.reward_state == ("chosen" if choice == 0 else "skipped"), "final choice/skip recorded")
		check(HeroHubStore.read_run(path).run.to_dict() == host.run.to_dict(), "final decision persisted")
		await _capture("deck-final-report-%s" % ("choose" if choice == 0 else "skip"))
		await _press("continue_battle_report")

func _press(name: String) -> void:
	await process_frame; await process_frame
	var button := host.find_child(name, true, false) as Button
	check(button != null and not button.disabled, "button " + name)
	if button == null or button.disabled: return
	var parent := button.get_parent()
	while parent != null:
		if parent is ScrollContainer: (parent as ScrollContainer).ensure_control_visible(button)
		parent = parent.get_parent()
	await process_frame; await process_frame
	await _click(button.global_position + button.size * 0.5)

func _click(position: Vector2) -> void:
	var motion := InputEventMouseMotion.new(); motion.position = position; motion.global_position = position
	viewport.push_input(motion,true); await process_frame
	var event := InputEventMouseButton.new(); event.button_index = MOUSE_BUTTON_LEFT; event.position = position; event.global_position = position
	event.pressed = true; viewport.push_input(event,true); await process_frame
	event.pressed = false; viewport.push_input(event,true)
	await process_frame
	if host.battle_view != null: await preload("res://tests/fixtures/battle_execution_wait.gd").settle(self,host.battle_view)

func _capture(label: String) -> void:
	if captures.is_empty(): return
	var directory := captures if captures.is_absolute_path() else ProjectSettings.globalize_path("res://" + captures)
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		check(false, "PNG directory " + label)
		return
	await process_frame; await process_frame
	var image := viewport.get_texture().get_image()
	check(image != null and image.save_png(directory.path_join(label + ".png")) == OK, "PNG " + label)

func _finish() -> void:
	if host != null: host.queue_free()
	viewport.queue_free()
	print("MAGE DECK UI RESULTS: %d passed, %d failed" % [passed,failed])
	quit(0 if failed == 0 else 1)
