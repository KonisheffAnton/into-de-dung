extends SceneTree

var passed: int = 0
var failed: int = 0
var viewport: SubViewport
var hub: HeroHubScreen
var merc: HubSectionPage
var path: String
var hero_id: int

func _initialize() -> void:
	call_deferred("_run")

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL HUB V09 UI: " + label)

func _settle() -> void:
	for frame: int in 4: await process_frame

func _run() -> void:
	path = "user://hub-v09-ui-%d-%d.save" % [OS.get_process_id(), Time.get_ticks_usec()]
	var initial := HeroHubState.create_v09(73031)
	initial.gold = 200; initial.memory_shards = 1
	hero_id = initial.party[0]
	check(initial.heroes[hero_id].award_experience_tenths(2500), "two earned improvements")
	initial.mage_deck.host_hero_id = hero_id
	check(HeroHubStore.write_run(path, initial).is_empty(), "fixture saved")
	viewport = SubViewport.new(); viewport.size = Vector2i(1280, 850)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	await _load_hub()
	check(hub.run.rules_version == 9 and hub._dashboard._start_button.disabled, "pending improvements block launch")
	hub._on_hub_tab_requested(&"mercenaries")
	merc._on_selected("hero:%d" % hero_id)
	merc._on_action("development_open")
	await _settle()
	var hero: HeroProgression = hub.run.heroes[hero_id]
	var original := hero.to_dict()
	var bytes := FileAccess.get_file_as_bytes(path)
	check(merc._slot("development_panel").is_visible_in_tree(), "direct panel opened")
	check(not merc._action_button("development_plus_0").visible and not merc._action_button("development_apply").visible, "old allocation hidden")
	check((merc._slot("development_preview") as Label).text.contains("Восстановление: 2"), "all six direct stats shown")
	for index: int in 3:
		var button := merc._action_button("development_choose_%d" % index)
		check(button.is_visible_in_tree() and not button.disabled and button.text.contains("→"), "three concrete choices")
		check(button.tooltip_text == HubCardStats.direct_improvement_note(hero, hero.current_offer()[index]), "choice shows exact regeneration consequence")
	for pass_index: int in 3: hub._render()
	merc._on_action("development_close"); merc._on_action("development_open")
	check(hub.run.heroes[hero_id].to_dict() == original and FileAccess.get_file_as_bytes(path) == bytes, "render reopen preserves offer RNG and file")
	await _check_layout()
	var parameter: StringName = hero.current_offer()[0]
	merc._on_action("development_choose_0")
	await _settle()
	hero = hub.run.heroes[hero_id]
	check(hero.direct.choices == [parameter] and hero.available_points() == 1, "choice immediately commits exactly one improvement")
	_check_saved("chosen improvement")
	var once := hub.run.to_dict()
	hub._on_direct_development_requested(hero_id, original, parameter)
	check(hub.run.to_dict() == once, "stale choice rejected")
	hub._on_hub_tab_requested(&"smith")
	hub._on_direct_development_requested(hero_id, hero.to_dict(), hero.current_offer()[0])
	check(hub.run.to_dict() == once, "hidden development request rejected")
	await _smith()
	hub._on_hub_tab_requested(&"mercenaries")
	var before_failure := hub.run.to_dict()
	var expected := hero.to_dict()
	hub.save_path = path + "/blocked"
	merc._on_action("development_choose_0")
	check(hub._pending_save != null and hub.run.to_dict() == before_failure, "failed write leaves published profile intact")
	var pending := hub._pending_save.to_dict()
	hub._on_direct_development_requested(hero_id, expected, hero.current_offer()[0])
	check(hub._pending_save.to_dict() == pending, "failure does not replace retry candidate")
	hub.save_path = path; hub._retry_save()
	check(hub.run.to_dict() == pending and hub._pending_save == null, "retry commits same offer once")
	_check_saved("retry")
	merc._on_action("development_respec")
	hero = hub.run.heroes[hero_id]
	check(hub.run.memory_shards == 0 and hero.available_points() == 2 and hero.direct.choices.is_empty(), "reset spends one shard and persists two new choices")
	var reset := hero.to_dict()
	merc._on_action("development_respec")
	check(hero.to_dict() == reset and hub.run.memory_shards == 0, "forced unaffordable reset inert")
	_check_saved("reset")
	hub.queue_free(); await _settle(); await _load_hub()
	check(hub.run.heroes[hero_id].to_dict() == reset, "reset resumes identical saved offer after reload")
	hub._on_hub_tab_requested(&"mercenaries")
	merc._on_selected("hero:%d" % hero_id); merc._on_action("development_open")
	for index: int in 2: merc._on_action("development_choose_0")
	check(hub.run.heroes[hero_id].available_points() == 0, "all reset choices finish")
	merc._on_action("development_close")
	var old_economy := hub.run.to_dict()
	merc._on_action("reserve_slot")
	check(hub.run.reserve_capacity == 6 and hub.run.gold == 150, "reserve slot price 50 saved")
	hub._on_economy_requested(&"buy_reserve_slot", old_economy)
	check(hub.run.reserve_capacity == 6 and hub.run.gold == 150, "stale reserve purchase rejected")
	merc._on_action("mercenaries_hire")
	var old_candidates := hub.run.candidates[0].to_dict()
	merc._on_action("candidate_refresh")
	check(hub.run.gold == 110 and hub.run.candidates[0].to_dict() != old_candidates, "refresh costs 40 and publishes new candidates")
	check(merc._action_button("mercenary_action").text.contains("0 золота"), "level one free hire price visible")
	var owned_before := hub.run.heroes.size()
	merc._on_action("mercenary_action")
	check(hub.run.heroes.size() == owned_before + 1 and hub.run.gold == 110, "hire adds intrinsic-equipped hero to reserve")
	await _deck()
	await _upkeep_and_route()
	viewport.queue_free(); await _settle()
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path + suffix): DirAccess.remove_absolute(path + suffix)
	print("HUB V09 UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)

func _load_hub() -> void:
	hub = (load("res://scenes/demo/hero_hub.tscn") as PackedScene).instantiate() as HeroHubScreen
	hub.save_path = path; hub.expedition_mode = true; hub.mage_deck_mode = true
	hub.skin_settings_path = path + ".skins"
	viewport.add_child(hub); await _settle()
	merc = hub._dashboard._section_pages[&"mercenaries"]
	check(hub.run != null and hub._storage_error.is_empty(), "profile loaded")

func _check_saved(label: String) -> void:
	var loaded: HeroHubState = HeroHubStore.read_run(path).get("run")
	check(loaded != null and loaded.to_dict() == hub.run.to_dict(), label + " persisted")

func _smith() -> void:
	var page: HubSectionPage = hub._dashboard._section_pages[&"smith"]
	for id: int in hub.run.heroes:
		page._selected_hero_id = id; page.render_profile(hub.run)
		var hero: HeroProgression = hub.run.heroes[id]
		for slot_name: String in ["weapon", "armor", "shield", "helmet", "boots"]:
			var slot := page._slot("smith_%s_slot" % slot_name) as HubSmithSlot
			check(slot.visible == (slot_name != "shield" or hero.class_id == &"shieldbearer"), "class controls shield existence")
			check(slot.smith_page == null and slot.disabled, "intrinsic slot cannot drag or replace")
		if hero.class_id == &"shieldbearer":
			check(page._slot("smith_armor_slot").text == "8/8" and page._slot("smith_shield_slot").text == "6/6", "body eight shield six visible")
			await _capture("smith")
	var before := hub.run.to_dict()
	page._on_action("smith_unequip"); page._on_action("smith_equipment")
	page._on_action("manage")
	check(hub._hub_tab == &"smith" and not page._action_button("manage").visible, "intrinsic gear has no obsolete management route")
	var item: Dictionary = hub.run.items.values()[0]
	hub._on_smith_equipment_requested(item.id, item.hero_id, false)
	check(hub.run.to_dict() == before, "stale gear callbacks inert")
	await _settle()

func _upkeep_and_route() -> void:
	hub._on_hub_tab_requested(&"expedition"); await _settle()
	check(not hub._dashboard._start_button.disabled, "completed improvements permit launch")
	var reserve_id: int = 0
	for id: int in hub.run.heroes:
		if not hub.run.party.has(id): reserve_id = id; break
	hub._dashboard._on_upkeep_toggled(true, reserve_id)
	check(hub._dashboard.paid_reserve_ids() == [reserve_id] and hub._dashboard.upkeep_total() == 5, "selected paid reserve cost shown")
	await _capture("upkeep")
	var before := hub.run.to_dict()
	_check_saved("upkeep selection leaves disk unchanged")
	check(hub.run.to_dict() == before, "upkeep selection stays draft")
	hub.save_path = path + "/blocked"
	hub._start_battle(); await _settle()
	check(hub._pending_save != null and hub.run.to_dict() == before and hub._dashboard.paid_reserve_ids() == [reserve_id], "failed start preserves paid reserve draft and wallet")
	var candidate := hub._pending_save.to_dict()
	hub.save_path = path; hub._retry_save(); await _settle()
	check(hub.run.to_dict() == candidate and hub._dashboard._paid_reserve_ids.is_empty(), "successful start retry consumes draft exactly once")
	check(hub.run.phase == "expedition" and hub.run.expedition.phase == "battle" and hub.run.gold == 105, "start charges selected upkeep once")
	check(hub.run.expedition.paid_reserve.size() == 1 and hub.run.expedition.paid_reserve[0].hero_id == reserve_id, "paid roster persisted")
	# Дальше проверяется экран маршрута на валидном receipt; это не симуляция победы в бою.
	var expedition := hub.run.expedition
	var hp: Dictionary = {}; var gear: Dictionary = {}
	for row: Dictionary in expedition.checkpoint.inputs.heroes: hp[row.id] = int(hub.run.heroes[row.id].max_hp())
	for row: Dictionary in expedition.checkpoint.inputs.items: gear[row.id] = hub.run.item_definition(row.definition).armor_max
	var result := ExpeditionTransitions.apply(hub.run, "outcome", {"run_id":expedition.run_id,"node_id":expedition.current_node().id,"serial":expedition.battle_serial,"ruleset_id":expedition.ruleset_id,"victory":true,"hp":hp,"gear":gear,"host_has_died":false})
	check(result.is_ok(), "route fixture validated")
	hub._clear_battle(); hub._commit(result.profile)
	hub._expedition_action("reward", {"index":-1})
	hub._mutate(&"dismiss_battle_report", [])
	hub._select_hero(reserve_id); await _settle()
	check(hub.selected_hero_id == reserve_id and hub._page("ExpeditionPage").is_visible_in_tree(), "reserve can be inspected during expedition")
	var gear_controls := hub._page("ExpeditionPage").get_node("Preparation/Equipment").find_children("gear_*", "Button", true, false)
	check(gear_controls.is_empty(), "route intrinsic gear has no replacement actions")
	_check_saved("route")

func _check_layout() -> void:
	for size: Vector2i in [Vector2i(1024,720), Vector2i(1280,850), Vector2i(1920,1080)]:
		viewport.size = size; await _settle()
		var panel := merc._slot("development_panel") as Control
		var visible: Array[Control] = []
		for child: Node in panel.get_children():
			if child is Control and child.is_visible_in_tree(): visible.append(child)
		for control: Control in visible: check(panel.get_global_rect().grow(1).encloses(control.get_global_rect()), "direct control inside panel")
		for i: int in visible.size():
			for j: int in range(i + 1, visible.size()): check(not visible[i].get_global_rect().intersects(visible[j].get_global_rect()), "direct controls do not overlap")
	viewport.size = Vector2i(1280,850); await _settle()
	await _capture("development")

func _deck() -> void:
	hub._on_hub_tab_requested(&"deck"); await _settle()
	var page := hub._dashboard._deck_page
	check(page._catalog_version == 9 and page._catalog.size() == 15, "deck shows fifteen v09 cards")
	for card: MageCardDefinition in page._catalog:
		check(card.id != "card.return_life", "removed card absent")
	var before := hub.run.to_dict()
	var first: String = hub.run.mage_deck.base_types[0]
	hub._base_deck_action("remove", first, &"deck")
	check(hub.deck_editing and hub.deck_draft.size() == 9 and hub.run.to_dict() == before, "v09 editor preserves profile until save")
	hub._base_deck_action("add", first, &"deck")
	hub._base_deck_action("save", "", &"deck")
	check(not hub.deck_editing and hub._pending_save == null and hub.run.mage_deck.catalog_version == 9, "v09 base deck validated and saved")
	_check_saved("deck")
	await _capture("deck")

func _capture(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await _settle(); await RenderingServer.frame_post_draw
	var picture := viewport.get_texture().get_image()
	check(picture != null and picture.save_png("user://v09-hub-%s.png" % label) == OK, "render captured " + label)
