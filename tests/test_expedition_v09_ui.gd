extends SceneTree

var passed: int = 0
var failed: int = 0
var viewport: SubViewport
var hub: HeroHubScreen
var path: String = ""
var paid_id: int = 0


func _initialize() -> void:
	call_deferred("_run")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL EXPEDITION V09 UI: " + label)


func _settle() -> void:
	for unused: int in 4: await process_frame


func _saved(label: String) -> void:
	var restored: HeroHubState = HeroHubStore.read_run(path).get("run") as HeroHubState
	check(restored != null and hub != null and restored.to_dict() == hub.run.to_dict(), label + " saved exact profile")


func _load(profile: HeroHubState) -> void:
	if hub != null:
		hub.queue_free()
		hub = null
		await _settle()
	check(profile != null and HeroHubStore.write_run(path, profile).is_empty(), "fixture saved in private test path")
	hub = (load("res://scenes/demo/hero_hub.tscn") as PackedScene).instantiate() as HeroHubScreen
	hub.save_path = path
	hub.skin_settings_path = path + ".skins"
	hub.expedition_mode = true
	hub.mage_deck_mode = true
	viewport.add_child(hub)
	await _settle()
	check(hub.run != null and hub.run.rules_version == 9 and hub._storage_error.is_empty(), "V9 screen loads saved expedition")


func _press(name_value: String) -> void:
	var button := hub.find_child(name_value, true, false) as Button
	check(button != null and button.is_visible_in_tree() and not button.disabled, name_value + " is an enabled visible UI button")
	if button == null or button.disabled or not button.is_visible_in_tree(): return
	button.pressed.emit()
	await _settle()


func _has_label(value: String) -> bool:
	for node: Node in hub.find_children("*", "Label", true, false):
		if (node as Label).is_visible_in_tree() and (node as Label).text.contains(value): return true
	return false


func _has_button_text(value: String) -> bool:
	for node: Node in hub.find_children("*", "Button", true, false):
		if (node as Button).is_visible_in_tree() and (node as Button).text.contains(value): return true
	return false


func _apply(profile: HeroHubState, action: String, args: Dictionary = {}) -> HeroHubState:
	if profile == null: return null
	var result: ExpeditionTransitionResult = ExpeditionTransitions.apply(profile, action, args)
	check(result.is_ok(), "synthetic route %s applies: %s" % [action, result.reason])
	return result.profile if result.is_ok() else null


func _receipt(profile: HeroHubState) -> Dictionary:
	var run: ExpeditionRunState = profile.expedition
	var hp: Dictionary = {}
	var gear: Dictionary = {}
	for row: Dictionary in run.checkpoint.inputs.heroes:
		hp[row.id] = int((profile.heroes[row.id] as HeroProgression).max_hp())
	for row: Dictionary in run.checkpoint.inputs.items:
		gear[row.id] = profile.item_definition(row.definition).armor_max
	return {"run_id":run.run_id,"node_id":run.current_node().id,"serial":run.battle_serial,
		"ruleset_id":run.ruleset_id,"victory":true,"hp":hp,"gear":gear,"host_has_died":false}


func _reward_fixture() -> Dictionary:
	# Ищем настоящий начальный узел с Ядом в тройке наград, не подменяя каталог/план.
	for seed_value: int in range(88100, 88200):
		var source: HeroHubState = HeroHubState.create_v09(seed_value)
		if source == null: continue
		source.gold = 1000
		source.mage_deck.host_hero_id = source.party[0]
		var reserve: Array[int] = []
		for id: int in source.heroes:
			if not source.party.has(id): reserve.append(id)
		reserve.sort()
		if reserve.is_empty(): continue
		var paid: HeroProgression = source.heroes[reserve[0]]
		if not paid.award_experience_tenths(900): continue
		var started: ExpeditionTransitionResult = ExpeditionTransitions.apply(source, "start", {"paid_reserve_ids":[reserve[0]]})
		if not started.is_ok(): continue
		var profile: HeroHubState = started.profile
		if not profile.expedition.current_node().reward.has("card.poison"): continue
		var receipt: Dictionary = _receipt(profile)
		receipt.hp[profile.party[1]] = 0
		receipt.hp[profile.party[0]] = 3
		var outcome: ExpeditionTransitionResult = ExpeditionTransitions.apply(profile, "outcome", receipt)
		if outcome.is_ok(): return {"profile":outcome.profile,"paid":reserve[0]}
	return {}


func _clear_party_improvements(profile: HeroHubState) -> HeroHubState:
	var current: HeroHubState = profile
	for unused: int in 20:
		var selected: int = 0
		for id: int in current.party:
			if (current.heroes[id] as HeroProgression).available_points() > 0:
				selected = id
				break
		if selected == 0: return current
		var hero: HeroProgression = current.heroes[selected]
		var offer: Array[StringName] = hero.current_offer()
		if offer.is_empty(): return null
		current = _apply(current, "choose_improvement", {"hero":selected,
			"parameter":str(offer[0]),"expected_choices":hero.direct.choices.size()})
		if current == null: return null
	return null


func _camp_service(profile: HeroHubState) -> HeroHubState:
	var current: HeroHubState = profile
	for unused: int in 18:
		if current == null: return null
		var run: ExpeditionRunState = current.expedition
		if run.phase == "service" and run.current_node().kind == "camp": return current
		match run.phase:
			"route":
				current = _clear_party_improvements(current)
				if current == null: return null
				var options: Array[int] = current.expedition.available_nodes()
				if options.is_empty(): return null
				current = _apply(current, "choose", {"node":options[0]})
			"battle": current = _apply(current, "outcome", _receipt(current))
			"reward": current = _apply(current, "reward", {"index":0})
			"service": current = _apply(current, "continue")
			_: return null
	return null


func _run() -> void:
	path = "user://expedition-v09-ui-%d-%d.save" % [OS.get_process_id(), Time.get_ticks_usec()]
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 850)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var fixture: Dictionary = _reward_fixture()
	check(not fixture.is_empty(), "real opening V9 reward offers poison and has a paid reservist")
	if fixture.is_empty():
		await _finish()
		return
	paid_id = fixture.paid
	await _load(fixture.profile)
	var report_page: VBoxContainer = hub._page("ReportPage")
	check(report_page.is_visible_in_tree() and hub.run.battle_report.schema == 9,
		"synthetic terminal receipt opens actual V9 report page")
	check(_has_label("оплаченный резерв") and _has_label("резерв без содержания")
		and _has_label("Содержание резерва: 5"), "report distinguishes both reserve roles and upkeep")
	var offer: Array = hub.run.battle_report.offered_types
	var poison_index: int = offer.find("card.poison")
	var poison: MageCardDefinition = MageCardCatalog.get_card("card.poison", 9)
	var reward_button := hub.find_child("reward_%d" % poison_index, true, false) as Button
	check(poison_index >= 0 and reward_button != null and reward_button.text.contains(poison.name)
		and reward_button.text.contains("%d маны" % poison.mana_cost) and _has_label(poison.description),
		"reward button and description use V9 Poison catalog definition")
	await _press("reward_%d" % poison_index)
	check(hub.run.expedition.phase == "route" and hub.run.battle_report.selected_type == "card.poison"
		and _has_label("Выбрана карта: " + poison.name), "reward action saves selected V9 card in report")
	await _press("continue_battle_report")
	check(not hub.run.battle_report.open and hub._page("ExpeditionPage").is_visible_in_tree(),
		"closing report reveals saved V9 route")
	_saved("report and reward")
	var service: HeroHubState = _camp_service(hub.run)
	check(service != null and service.expedition.phase == "service", "validated synthetic route reaches camp service")
	if service == null:
		await _finish()
		return
	var damaged: HeroHubState = HeroHubState.from_dict(service.to_dict())
	var survivor_id: int = damaged.party[0]
	damaged.heroes[survivor_id].hp_current = 2.0
	var armor: Dictionary = damaged.equipped(survivor_id, "armor")
	if not armor.is_empty(): armor.remaining = 0
	check(HeroHubState.from_dict(damaged.to_dict()) != null, "camp service fixture permits damaged survivor and intrinsic armor")
	await _load(damaged)
	check(_has_button_text("Полностью восстановить HP отряда")
		and _has_button_text("Полностью восстановить броню и щиты отряда"), "V9 service labels state full recovery")
	await _press("service_heal")
	check(hub.run.expedition.phase == "camp_departure"
		and hub.run.heroes[survivor_id].hp_current == hub.run.heroes[survivor_id].max_hp(),
		"full heal acts through service transition")
	await _load(damaged)
	await _press("service_repair")
	var repaired: Dictionary = hub.run.equipped(survivor_id, "armor")
	check(hub.run.expedition.phase == "camp_departure" and repaired.remaining == hub.run.item_definition(repaired.definition).armor_max,
		"full service repair restores intrinsic armor")
	await _load(damaged)
	await _press("service_skip_v09")
	check(hub.run.expedition.phase == "camp_departure" and hub.run.heroes[survivor_id].hp_current == 2.0
		and hub.run.equipped(survivor_id, "armor").remaining == 0,
		"skip leaves HP and armor unchanged")
	var reinforce := hub.find_child("reinforce_%d" % paid_id, true, false) as Button
	check(reinforce != null and reinforce.disabled and hub.run.heroes[paid_id].available_points() > 0,
		"paid reserve with pending improvement cannot reinforce yet")
	hub._select_hero(paid_id)
	await _settle()
	check(hub.selected_hero_id == paid_id and _has_label("Восстановление:"),
		"camp selector inspects living owned reserve direct stats")
	var paid_hero: HeroProgression = hub.run.heroes[paid_id]
	var parameter: StringName = paid_hero.current_offer()[0]
	await _press("direct_%s" % parameter)
	check(hub.run.heroes[paid_id].available_points() == 0,
		"camp allocation saves reservist's pending direct improvement")
	await _press("reinforce_%d" % paid_id)
	check(hub.run.party.has(paid_id) and hub.run.party.size() == 3,
		"enabled paid reserve button fills camp vacancy")
	_saved("camp reinforcement")
	await _press("camp_deck_edit")
	var poison_card_id: int = 0
	for record: Dictionary in hub.run.expedition.cards:
		if record.type_id == "card.poison" and record.origin == "found":
			poison_card_id = record.id
			break
	var camp_card := hub.find_child("camp_card_%d" % poison_card_id, true, false) as Button
	check(camp_card != null and camp_card.text.contains(poison.name),
		"camp deck row renders found Poison with V9 catalog")
	await _press("camp_deck_cancel")
	await _finish()


func _finish() -> void:
	if viewport != null:
		viewport.queue_free()
		await _settle()
	for suffix: String in ["", ".bak", ".tmp", ".skins"]:
		if FileAccess.file_exists(path + suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	print("EXPEDITION V09 UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
