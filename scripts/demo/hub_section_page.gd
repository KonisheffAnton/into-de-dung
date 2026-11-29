extends Control
class_name HubSectionPage

signal manage_requested
signal hire_requested(candidate_id: int)
signal party_requested(hero_id: int, join_party: bool)
signal equipment_requested(item_id: int, hero_id: int, equip_item: bool)
signal allocation_requested(hero_id: int, expected: Dictionary, delta: Array[int])
signal direct_development_requested(hero_id: int, expected: Dictionary, action: StringName)
signal economy_requested(action: StringName, expected: Dictionary)
signal skin_selection_requested(class_id: StringName, skin_id: StringName)
signal hero_route_requested(hero_id: int, destination: StringName)

@export var section_id: StringName = &"mercenaries"

const RESERVE_PAGE_SIZE: int = 3
const ITEMS_PAGE_SIZE: int = 6
var _profile: HeroHubState
var character_skins: Dictionary = {}
var skin_notice: String = ""
var _selected_hero_id: int = 0
var _selected_candidate: bool = false
var _mercenary_mode: StringName = &"owned"
var _last_owned_id: int = 0
var _last_candidate_id: int = 0
var _selected_item_id: int = 0
var _reserve_page: int = 0
var _items_page: int = 0
var _smith_type: String = "all"
var _smith_fit: bool = false
var _school_index: int = 0
var _skill_index: int = -1
var _development: HubHeroDevelopment = HubHeroDevelopment.new()

func _ready() -> void:
	_connect_controls()
	if section_id == &"smith":
		var type_filter := _slot("smith_type_filter") as OptionButton
		if type_filter != null:
			type_filter.add_item("Все", 0)
			type_filter.add_item("Оружие", 1)
			type_filter.add_item("Доспех", 2)
			type_filter.item_selected.connect(_on_smith_type_selected)
		var fit_filter := _slot("smith_fit_filter") as CheckButton
		if fit_filter != null: fit_filter.toggled.connect(_on_smith_fit_toggled)

func _on_smith_type_selected(index: int) -> void:
	_smith_type = ["all", "weapon", "armor"][index] if index >= 0 and index < 3 else "all"
	_items_page = 0
	if _profile != null: render_profile(_profile)

func _on_smith_fit_toggled(value: bool) -> void:
	_smith_fit = value
	_items_page = 0
	if _profile != null: render_profile(_profile)

func _input(event: InputEvent) -> void:
	if section_id != &"smith" or not event is InputEventKey or not event.pressed or event.keycode != KEY_ESCAPE: return
	if is_inside_tree() and _owns_smith_drag(get_viewport().gui_get_drag_data()):
		get_viewport().gui_cancel_drag()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and section_id == &"smith" and not is_visible_in_tree() and is_inside_tree() and _owns_smith_drag(get_viewport().gui_get_drag_data()):
		get_viewport().gui_cancel_drag()

func _owns_smith_drag(data: Variant) -> bool:
	return data is Dictionary and data.get("kind") == "hub_smith" and int(data.get("page_id", 0)) == get_instance_id()

func render_profile(profile: HeroHubState) -> void:
	_profile = profile
	if profile == null: return
	_connect_controls()
	match section_id:
		&"mercenaries":
			_render_mercenaries()
			_render_economy()
			_development.render(self, profile)
		&"smith": HubSmithPresenter.render(self, profile)
		&"schools": _render_schools()

func _connect_controls() -> void:
	for child: Node in find_children("*", "", true, false):
		if child is HubSkeletonCard:
			var card := child as HubSkeletonCard
			if not card.selected.is_connected(_on_selected): card.selected.connect(_on_selected)
		elif child is Button and child.has_meta(&"hub_action"):
			var button := child as Button
			var callback := _on_action.bind(String(child.get_meta(&"hub_action")))
			if not button.pressed.is_connected(callback): button.pressed.connect(callback)
		elif child is OptionButton and String(child.get_meta(&"hub_slot", "")) == "skin_choice":
			var choice := child as OptionButton
			if not choice.item_selected.is_connected(_on_skin_choice_selected): choice.item_selected.connect(_on_skin_choice_selected)

func _slot(key: String) -> Node:
	# Метаданные переживают переименование/перемещение; отсутствие элемента допустимо.
	for child: Node in find_children("*", "", true, false):
		if String(child.get_meta(&"hub_slot", "")) == key: return child
	return null

func _text(key: String, value: String) -> void:
	var label := _slot(key) as Label
	if label != null: label.text = value

func _portrait(key: String, texture: Texture2D) -> void:
	var control := _slot(key) as TextureRect
	if control != null: control.texture = texture

func _action_enabled(action: String, enabled: bool) -> void:
	for child: Node in find_children("*", "Button", true, false):
		if String(child.get_meta(&"hub_action", "")) == action: (child as Button).disabled = not enabled

func _action_button(action: String) -> Button:
	for child: Node in find_children("*", "Button", true, false):
		if String(child.get_meta(&"hub_action", "")) == action: return child as Button
	return null

func _render_hero_slot(slot: String, hero: HeroProgression, candidate: bool = false) -> void:
	var card := _slot(slot) as HubSkeletonCard
	if card == null: return
	if hero == null:
		card.render_card("", "—")
		return
	var definition := HeroCatalog.class_definition(hero.class_id)
	var key := ("candidate:" if candidate else "hero:") + str(hero.id)
	var selected_skin := StringName(character_skins.get(hero.class_id, &""))
	card.render_card(key, definition.display_name, "Ур. %d" % hero.level(), "", HubSkeletonCard.hero_texture(hero.class_id, selected_skin))
	card.tooltip_text = hero.name

func _reserve_ids() -> Array[int]:
	var result: Array[int] = []
	for id: int in _profile.heroes:
		var hero: HeroProgression = _profile.heroes[id]
		if not _profile.party.has(id) and hero.hp_current > 0.0: result.append(id)
	return result

func _selected_hero() -> HeroProgression:
	if not _selected_candidate: return _profile.heroes.get(_selected_hero_id) as HeroProgression
	for hero: HeroProgression in _profile.candidates:
		if hero.id == _selected_hero_id: return hero
	return null

func _render_mercenaries() -> void:
	HubMercenaryPresenter.render(self, _profile)

func _render_skin_choice(hero: HeroProgression) -> void:
	var choice := _slot("skin_choice") as OptionButton
	var label := _slot("skin_label") as Label
	if choice == null: return
	choice.clear()
	var skin_ids: Array[StringName] = []
	if hero != null: skin_ids = CharacterSkinCatalog.ids(hero.class_id)
	var supported := not skin_ids.is_empty()
	choice.visible = supported
	if label != null: label.visible = supported
	if not supported:
		choice.disabled = true
		return
	for skin_id: StringName in skin_ids:
		var skin := CharacterSkinCatalog.definition(hero.class_id, skin_id)
		choice.add_item(skin.display_name if skin != null else String(skin_id))
		# ID в metadata не зависит от локализованной подписи пункта.
		choice.set_item_metadata(choice.item_count - 1, skin_id)
	var selected_skin := CharacterSkinCatalog.resolve_id(hero.class_id, StringName(character_skins.get(hero.class_id, &"")))
	for index: int in choice.item_count:
		if StringName(choice.get_item_metadata(index)) == selected_skin:
			choice.select(index)
			break
	choice.disabled = _profile == null or _profile.phase != "hub" or skin_ids.size() <= 1

func _on_skin_choice_selected(index: int) -> void:
	var choice := _slot("skin_choice") as OptionButton
	var hero := _selected_hero()
	if choice == null or hero == null or _profile == null or _profile.phase != "hub" or not is_visible_in_tree(): return
	if index < 0 or index >= choice.item_count or choice.disabled: return
	var skin_id := StringName(choice.get_item_metadata(index))
	if not CharacterSkinCatalog.ids(hero.class_id).has(skin_id): return
	skin_selection_requested.emit(hero.class_id, skin_id)

func _render_skin_notice() -> void:
	var notice := _slot("skin_notice") as Label
	if notice == null: return
	notice.text = skin_notice
	notice.visible = not skin_notice.is_empty()

func _update_mercenary_action(hero: HeroProgression) -> void:
	if _profile.rules_version == 9:
		_update_direct_mercenary_action(hero)
		return
	var action_button := _action_button("mercenary_action")
	# Кнопка и подпись независимы: удаление одной не останавливает обновление другой.
	var action_text := "Нанять бесплатно" if _selected_candidate else "В отряд"
	var available := false
	var hint := ""
	if _profile.phase != "hub":
		hint = "Действие доступно только в хабе"
	elif _selected_candidate:
		if hero == null or not _profile.candidates.has(hero): hint = "Выберите доступного кандидата"
		elif _profile.heroes.size() >= HeroHubState.MAX_ROSTER: hint = "Достигнут предел состава: %d героев" % HeroHubState.MAX_ROSTER
		elif _profile.items.size() + 2 > HeroHubState.MAX_ITEMS: hint = "На складе нужны 2 свободных места для комплекта новичка"
		elif _profile.next_id >= 1000000000: hint = "Достигнут предел найма в этом профиле"
		else: available = true
	else:
		var current: HeroProgression = _profile.heroes.get(_selected_hero_id) as HeroProgression
		if current == null or current.hp_current <= 0.0:
			hint = "Выберите живого героя"
		elif _profile.party.has(current.id):
			action_text = "В резерв"
			available = true
		else:
			if _profile.party.size() >= HeroHubState.MAX_PARTY: hint = "Отряд заполнен: максимум %d героя" % HeroHubState.MAX_PARTY
			else: available = true
	if action_button != null:
		action_button.text = action_text
		action_button.disabled = not available
	if hint.is_empty():
		hint = "Бесплатно · новый герой появится в резерве" if _selected_candidate else "Перевод без стоимости"
	_text("mercenary_hint", hint)

func _update_direct_mercenary_action(hero: HeroProgression) -> void:
	var button := _action_button("mercenary_action")
	if button == null: return
	var available := _profile.phase == "hub" and hero != null
	var hint := "Перевод без стоимости"
	if _selected_candidate and hero != null:
		var price := BalanceV09Rules.hire_cost(hero.level())
		button.text = "Нанять · %d золота" % price
		var probe := HeroHubState.from_dict(_profile.to_dict())
		available = available and probe != null and probe.hire(_profile.candidates.find(hero))
		hint = "Новый герой появится в резерве" if available else "Недостаточно золота или свободных мест в резерве"
	else:
		var in_party := hero != null and _profile.party.has(hero.id)
		button.text = "В резерв" if in_party else "В отряд"
		available = available and hero.hp_current > 0.0 and ((_profile.heroes.size() - _profile.party.size() < _profile.reserve_capacity) if in_party else (_profile.party.size() < HeroHubState.MAX_PARTY))
		if not available: hint = "Нет свободного места или живой герой не выбран"
	button.disabled = not available
	_text("mercenary_hint", hint)

func _render_economy() -> void:
	var direct := _profile.rules_version == 9
	var buy := _action_button("reserve_slot")
	var refresh := _action_button("candidate_refresh")
	if buy != null:
		buy.visible = direct and _mercenary_mode == &"owned"
		var price := BalanceV09Rules.reserve_slot_cost(_profile.reserve_capacity - BalanceV09Rules.INITIAL_RESERVE_CAPACITY + 1)
		buy.text = "+1 место резерва · %d золота" % price
		buy.disabled = _profile.phase != "hub" or price < 0 or _profile.gold < price
	if refresh != null:
		refresh.visible = direct and _mercenary_mode == &"hire"
		refresh.text = "Обновить кандидатов · %d золота" % BalanceV09Rules.CANDIDATE_REFRESH_COST
		refresh.disabled = _profile.phase != "hub" or _profile.gold < BalanceV09Rules.CANDIDATE_REFRESH_COST
	if direct: _text("roster_count", "Отряд %d · резерв %d/%d" % [_profile.party.size(), _profile.heroes.size() - _profile.party.size(), _profile.reserve_capacity])

func _item_ids() -> Array[int]:
	var ids: Array[int] = []
	for id: int in _profile.items:
		if section_id == &"smith":
			var item: Dictionary = _profile.items[id]
			var kind := _profile.item_slot(String(item.get("definition", "")))
			if _smith_type != "all" and kind != _smith_type: continue
			if _smith_fit:
				var hero: HeroProgression = _profile.heroes.get(_selected_hero_id) as HeroProgression
				if hero == null: continue
				if _profile.rules_version == 9:
					if int(item.hero_id) != hero.id: continue
				elif not HeroGearCatalog.allowed(String(item.get("definition", "")), hero.class_id): continue
		ids.append(id)
	ids.sort()
	return ids

func _render_schools() -> void:
	_text("school_title", "Школа %d" % (_school_index + 1))
	_text("skill_title", "Выберите узел" if _skill_index < 0 else "Узел %d" % (_skill_index + 1))
	_text("skill_detail", "Место для описания умения.\nСостав и связи ещё не выбраны.")
	for child: Node in find_children("*", "Button", true, false):
		var action := String(child.get_meta(&"hub_action", ""))
		if action.begins_with("school_"): (child as Button).set_pressed_no_signal(action == "school_%d" % _school_index)
		elif action.begins_with("skill_"): (child as Button).set_pressed_no_signal(action == "skill_%d" % _skill_index)

func _on_selected(key: String) -> void:
	var parts := key.split(":")
	if _profile == null or parts.size() != 2: return
	var previous_id := _selected_hero_id
	var previous_candidate := _selected_candidate
	match parts[0]:
		"hero", "candidate":
			_selected_candidate = parts[0] == "candidate"
			_mercenary_mode = &"hire" if _selected_candidate else &"owned"
			_selected_hero_id = int(parts[1])
		"item": _selected_item_id = int(parts[1])
	if section_id == &"mercenaries" and (previous_id != _selected_hero_id or previous_candidate != _selected_candidate):
		_development.close(self)
	render_profile(_profile)

func _on_action(action: String) -> void:
	if action in ["reserve_slot", "candidate_refresh"]:
		var button := _action_button(action)
		if section_id != &"mercenaries" or _profile == null or _profile.rules_version != 9 or _profile.phase != "hub" or not is_visible_in_tree() or button == null or not button.is_visible_in_tree() or button.disabled: return
		economy_requested.emit(&"buy_reserve_slot" if action == "reserve_slot" else &"refresh_candidates", _profile.to_dict())
		return
	if action in ["mercenaries_owned", "mercenaries_hire"]:
		if section_id != &"mercenaries" or not is_visible_in_tree() or _profile == null: return
		_development.close(self)
		_mercenary_mode = &"hire" if action == "mercenaries_hire" else &"owned"
		_selected_candidate = _mercenary_mode == &"hire"
		_selected_hero_id = _last_candidate_id if _selected_candidate else _last_owned_id
		render_profile(_profile)
		return
	if action == "hero_smith":
		var button := _action_button(action)
		if section_id != &"mercenaries" or _selected_candidate or not is_visible_in_tree() or button == null or not button.is_visible_in_tree() or button.disabled: return
		hero_route_requested.emit(_selected_hero_id, &"smith")
		return
	if section_id == &"mercenaries" and _development.handle_action(self, _profile, action):
		if _profile != null: render_profile(_profile)
		return
	if action == "manage":
		if section_id == &"smith" and _profile != null and _profile.rules_version == 9: return
		manage_requested.emit()
		return
	if action == "mercenary_action":
		var action_button := _action_button(action)
		# Скрытая страница/кнопка не должна запускать действие через устаревший callback.
		if section_id != &"mercenaries" or not is_visible_in_tree() or action_button == null or not action_button.is_visible_in_tree() or _profile == null: return
		if _profile.phase != "hub": return
		if _selected_candidate:
			var candidate: HeroProgression = _selected_hero()
			if _profile.rules_version == 9:
				_update_direct_mercenary_action(candidate)
				if not action_button.disabled: hire_requested.emit(candidate.id)
				return
			if candidate == null or not _profile.candidates.has(candidate) or _profile.heroes.size() >= HeroHubState.MAX_ROSTER or _profile.items.size() + 2 > HeroHubState.MAX_ITEMS or _profile.next_id >= 1000000000: return
			hire_requested.emit(candidate.id)
		else:
			var current: HeroProgression = _profile.heroes.get(_selected_hero_id) as HeroProgression
			if current == null or current.hp_current <= 0.0 or not _profile.heroes.has(current.id): return
			var join_party := not _profile.party.has(current.id)
			if join_party and _profile.party.size() >= HeroHubState.MAX_PARTY: return
			party_requested.emit(current.id, join_party)
		return
	if section_id == &"smith" and HubSmithPresenter.handle_action(self, _profile, action):
		if _profile != null: render_profile(_profile)
		return
	match action:
		"items_prev": _items_page -= 1
		"items_next": _items_page += 1
		"reserve_prev": _reserve_page -= 1
		"reserve_next": _reserve_page += 1
	if action.begins_with("school_"):
		_school_index = clampi(int(action.trim_prefix("school_")), 0, 3)
		_skill_index = -1
	elif action.begins_with("skill_"): _skill_index = clampi(int(action.trim_prefix("skill_")), 0, 5)
	if _profile != null: render_profile(_profile)
