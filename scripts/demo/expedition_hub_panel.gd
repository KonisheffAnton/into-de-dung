extends RefCounted
class_name ExpeditionHubPanel

static func render(host: HeroHubScreen) -> void:
	var run := host.run.expedition
	var page := host._page("ExpeditionPage")
	HubUI.text(page, ^"Title", "ПОХОД · пройдено %d/7 · добыча %d золота" % [run.resolved.size(),run.gold])
	HubUI.text(page, ^"Message", host._message).visible = not host._message.is_empty()
	for id: int in host.run.party:
		var hero: HeroProgression = host.run.heroes[id]
		var armor := host.run.equipped(id,"armor")
		var armor_text: String = "0/0"
		if run.is_v09():
			var body: ItemDef = host.run.item_definition(String(armor.definition)) if not armor.is_empty() else null
			var shield: Dictionary = host.run.equipped(id, "shield")
			var shield_def: ItemDef = host.run.item_definition(String(shield.definition)) if not shield.is_empty() else null
			var current: int = int(armor.get("remaining", 0)) + int(shield.get("remaining", 0))
			var maximum: int = (body.armor_max if body != null else 0) + (shield_def.armor_max if shield_def != null else 0)
			armor_text = "%d/%d" % [current, maximum]
			if shield_def != null: armor_text += " (доспех %d/%d, щит %d/%d)" % [int(armor.remaining), body.armor_max if body != null else 0, int(shield.remaining), shield_def.armor_max]
		else:
			armor_text = "%.1f/%d" % [float(armor.remaining),HeroGearCatalog.definition(armor.definition).armor_max] if not armor.is_empty() else "0/0"
		host._text_for_box(page.get_node("Party"), "%s · HP %.1f/%d · броня %s · свободные очки %d" % [hero.name,hero.hp_current,hero.max_hp(),armor_text,hero.available_points()],16)
	(page.get_node("LegacyRewards") as Control).visible = run.phase == "reward" and not run.is_deck()
	(page.get_node("Service") as Control).visible = run.phase == "service"
	(page.get_node("Camp") as Control).visible = run.phase == "camp_departure"
	match run.phase:
		"reward":
			if not run.is_deck():
				host._content = page.get_node("LegacyRewards/Choices") as VBoxContainer
				var rewards: Array = run.current_node().reward
				for index: int in rewards.size():
					var definition := ExpeditionCatalog.artifact(rewards[index])
					_action(host,host._content,definition.title,"reward_%d" % index,"reward",{"index":index})
					host._text(definition.description,15)
		"service":
			var node := run.current_node()
			HubUI.text(page, ^"Service/Title", ExpeditionCatalog.room_name(node.kind) + " · " + ExpeditionMapView.modifier_name(node.modifier))
			var heal := HubUI.bind(page, ^"Service/service_heal", host._expedition_action.bind("service",{"kind":"heal"}))
			heal.text = "Восстановить %d%% максимального HP всему отряду" % (50 if node.modifier == "healing" else 25)
			var repair := HubUI.bind(page, ^"Service/service_repair", host._expedition_action.bind("service",{"kind":"repair"}))
			repair.text = "Починить %d%% максимальной брони всему отряду" % (50 if node.modifier == "repair" else 25)
			if run.is_v09():
				heal.text = "Полностью восстановить HP отряда"
				repair.text = "Полностью восстановить броню и щиты отряда"
				_action(host, page.get_node("Service"), "Пропустить услуги", "service_skip_v09", "continue")
		"camp_departure":
			host._content = page.get_node("Camp/Deck") as VBoxContainer
			host._content.visible = run.is_deck()
			if run.is_deck(): MageDeckPanel.camp_editor(host)
			HubUI.bind(page, ^"Camp/camp_continue", host._expedition_action.bind("continue",{}))
			var leave := HubUI.bind(page, ^"Camp/camp_leave", host._expedition_action.bind("leave",{}))
			leave.text = "Вернуться в хаб · сохранить добычу и переработать " + ("найденные карты" if run.is_deck() else "артефакты")
			if run.is_v09(): _render_paid_reinforcement(host, page)
	var map := preload("res://scenes/demo/hub/expedition_map.tscn").instantiate() as ExpeditionMapView
	map.run = run
	map.set_meta(&"hub_dynamic", true)
	map.room_chosen.connect(func(id: int) -> void: host._expedition_action("choose",{"node":id}))
	page.get_node("Map").add_child(map)
	if run.is_deck() and run.host_hero_id == 0:
		# Не даём маршруту открыть комнату, пока живой отряд не выбрал носителя колоды.
		for button_node: Node in map.find_children("room_*", "Button", true, false):
			(button_node as Button).disabled = true
	var show_preparation: bool = run.phase == "route" or (run.is_v09() and run.phase == "camp_departure")
	(page.get_node("Preparation") as Control).visible = show_preparation
	if not show_preparation: return
	if run.is_deck() and run.host_hero_id == 0:
		var host_choice := VBoxContainer.new()
		host_choice.name = "HostReselection"
		host_choice.set_meta(&"hub_dynamic", true)
		# Выбор носителя — обязательный первый шаг после отчёта, поэтому он должен предшествовать длинной карте.
		page.add_child(host_choice)
		page.move_child(host_choice, page.get_node("Map").get_index())
		host._text_for_box(host_choice, "Прежний носитель погиб. Выберите нового носителя для продолжения.", 16)
		for hero_id: int in host.run.party:
			var candidate: HeroProgression = host.run.heroes.get(hero_id) as HeroProgression
			if candidate == null or candidate.hp_current <= 0.0: continue
			var class_definition := HeroCatalog.class_definition(candidate.class_id)
			var class_label := class_definition.display_name if class_definition != null else String(candidate.class_id)
			host._button_for(host_choice, "%s · %s" % [candidate.name, class_label], "select_host_%d" % hero_id, host._expedition_action.bind("select_host", {"hero": hero_id}))
	var selectors := page.get_node("Preparation/Selectors")
	var selectable_ids: Array[int] = host.run.party.duplicate()
	if run.is_v09():
		selectable_ids.clear()
		for id: int in host.run.heroes:
			var owned: HeroProgression = host.run.heroes[id]
			if owned.hp_current > 0.0: selectable_ids.append(id)
		selectable_ids.sort()
	if not selectable_ids.has(host.selected_hero_id): host.selected_hero_id = selectable_ids[0] if not selectable_ids.is_empty() else 0
	if run.is_v09():
		HubUI.text(page, ^"Preparation/Title", "РАЗВИТИЕ ГЕРОЕВ · выберите участника или резервиста")
	for id: int in selectable_ids:
		host._button_for(selectors,("• " if id == host.selected_hero_id else "") + (host.run.heroes[id] as HeroProgression).name,"select_%d" % id,host._select_hero.bind(id))
	HubUI.text(page, ^"Preparation/Hero", host._hero_detail(host.run.heroes[host.selected_hero_id]) if host.selected_hero_id != 0 else "Нет живых героев")
	host._content = page.get_node("Preparation/Allocation") as VBoxContainer
	if host.selected_hero_id != 0: host._allocation_controls()
	(page.get_node("Preparation/Deck") as Control).visible = run.is_deck()
	(page.get_node("Preparation/Artifacts") as Control).visible = not run.is_deck()
	if run.is_deck():
		HubUI.text(page, ^"Preparation/Deck", "Колода: %d активных, %d в хранении. Пересборка доступна у костра." % [run.active_ids.size(),run.cards.size()-run.active_ids.size()])
	else:
		host._content = page.get_node("Preparation/Artifacts/Entries") as VBoxContainer
		if run.artifacts.is_empty(): host._text("Пока пусто. Артефакт выбирается после каждой победы до финала.")
		for item: Dictionary in run.artifacts:
			var owner := "рюкзак" if item.hero_id == 0 else "%s · слот %d" % [(host.run.heroes[item.hero_id] as HeroProgression).name,item.slot]
			var entry := HubUI.instance("expedition_item", host._content)
			HubUI.text(entry, ^"Title", "%s #%d · %d/%d · %s" % [ExpeditionCatalog.artifact_name(item.definition),item.id,item.stacks,ExpeditionCatalog.artifact(item.definition).max_stacks,owner])
			HubUI.text(entry, ^"Description", ExpeditionCatalog.artifact(item.definition).description)
			var row := entry.get_node("Actions")
			if item.hero_id != 0: _action(host,row,"Снять в рюкзак","artifact_off_%d" % item.id,"artifact_unequip",{"item":item.id,"hero":0,"slot":0})
			for slot: int in range(1,4):
				_action(host,row,"Выбранному · слот %d" % slot,"artifact_%d_slot_%d" % [item.id,slot],"artifact_equip",{"item":item.id,"hero":host.selected_hero_id,"slot":slot})
			if item.definition == "spark":
				for other: Dictionary in run.artifacts:
					if other.id > item.id and other.definition == "spark":
						var merge := _action(host,row,"Объединить с #%d" % other.id,"merge_%d_%d" % [item.id,other.id],"artifact_merge",{"item":other.id,"target":item.id})
						merge.disabled = int(item.stacks) + int(other.stacks) > 3
	for id: int in run.ordinary_item_ids:
		var item: Dictionary = host.run.items[id]
		var definition: ItemDef = host.run.item_definition(String(item.definition)) if run.is_v09() else HeroGearCatalog.definition(item.definition)
		var owner := "рюкзак" if item.hero_id == 0 else (host.run.heroes[item.hero_id] as HeroProgression).name
		var entry := HubUI.instance("expedition_item", page.get_node("Preparation/Equipment"))
		var slot_name: String = host.run.item_slot(String(item.definition)) if run.is_v09() else HeroGearCatalog.slot(String(item.definition))
		var durability: String = ""
		if definition.armor_max > 0:
			if run.is_v09(): durability = " · %s %d/%d" % ["щит" if slot_name == "shield" else "доспех", int(item.remaining), definition.armor_max]
			else: durability = " · броня %.1f/%d" % [float(item.remaining), definition.armor_max]
		HubUI.text(entry, ^"Title", "%s #%d · %s%s" % [definition.display_name,id,owner,durability])
		(entry.get_node("Description") as Control).hide()
		if run.is_v09():
			(entry.get_node("Actions") as Control).hide()
			continue
		var row := entry.get_node("Actions")
		if item.hero_id != 0: _action(host,row,"Снять","gear_off_%d" % id,"unequip",{"item":id,"hero":0})
		var equip := _action(host,row,"Надеть выбранному","gear_on_%d" % id,"equip",{"item":id,"hero":host.selected_hero_id})
		equip.disabled = not HeroGearCatalog.allowed(item.definition,(host.run.heroes[host.selected_hero_id] as HeroProgression).class_id)

static func _render_paid_reinforcement(host: HeroHubScreen, page: Control) -> void:
	var camp := page.get_node("Camp") as VBoxContainer
	var run: ExpeditionRunState = host.run.expedition
	var available: int = HeroHubState.MAX_PARTY - host.run.party.size()
	host._text_for_box(camp, "Подкрепление · свободных мест: %d · только оплаченный резерв" % available, 15)
	var listed: bool = false
	for entry: Dictionary in run.paid_reserve:
		var id: int = entry.hero_id
		var hero: HeroProgression = host.run.heroes.get(id) as HeroProgression
		if hero == null or hero.hp_current <= 0.0 or host.run.party.has(id): continue
		listed = true
		var button := _action(host, camp, "%s · ур. %d · в отряд" % [hero.name, hero.level()], "reinforce_%d" % id, "reinforce", {"hero":id})
		button.disabled = available <= 0 or hero.available_points() != 0
		if hero.available_points() != 0: button.tooltip_text = "Сначала распределите улучшения героя ниже"
	if not listed: host._text_for_box(camp, "Подходящих оплаченных резервистов нет", 14)

static func _action(host: HeroHubScreen, parent: Node, label: String, key: String, action: String, args: Dictionary = {}) -> Button:
	return host._button_for(parent,label,key,host._expedition_action.bind(action,args))
