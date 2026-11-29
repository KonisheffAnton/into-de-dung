extends RefCounted
class_name BattleCompactForecastPresenter

## Адаптер уже опубликованных прогнозов. Здесь нет нового исполнения или захвата runtime.
static func publish(demo: BattleDemo) -> void:
	if not demo.core_reactions_mode or demo.is_execution_pending(): return
	var board := demo.board_view
	if board == null or board.compact_forecast == null: return
	var value: RefCounted
	var title := ""
	var pending := false
	var attack := false
	var primary := board.displayed_selected_id
	var cell := board._view_unit_cell(primary)
	var catalog_version: int = 1
	if demo.session != null and demo.session.state != null and demo.session.state.deck != null:
		catalog_version = demo.session.state.deck.catalog_version
	if demo._environment_forecast_pending or demo._environment_forecast != null:
		title = "Окружение · при нынешней расстановке"
		value = demo._environment_forecast
		pending = demo._environment_forecast_pending
		primary = UnitId.NONE
		cell = Vector2i(-1, -1)
	elif demo._turn_forecast_pending or demo._turn_forecast != null:
		title = "Конец хода · до действий противника"
		value = demo._turn_forecast
		pending = demo._turn_forecast_pending
		primary = UnitId.NONE
		cell = Vector2i(-1, -1)
	elif demo._action_forecast_pending:
		title = _card_title(demo._action_forecast_effect, catalog_version) if demo._action_forecast_kind == &"mage_card" else _action_title(demo._action_forecast_kind)
		pending = true
		if demo._action_forecast_target_id > 0: primary = demo._action_forecast_target_id
		cell = demo._action_forecast_cell if demo._action_forecast_cell.x >= 0 else board._view_unit_cell(primary)
	elif demo._armor_forecast != null:
		title = "Восстановление брони"
		value = demo._armor_forecast
	elif demo._elemental_forecast != null:
		title = _card_title(demo._action_forecast_effect, catalog_version) if demo._action_forecast_kind == &"mage_card" else demo._elemental_effect_label(demo._action_forecast_effect)
		value = demo._elemental_forecast
		primary = demo._action_forecast_target_id
		cell = board._view_unit_cell(primary)
		if AbilityDefinition.is_cell_spell(demo._action_forecast_effect): cell = demo._action_forecast_cell
		if demo._action_forecast_kind == &"mage_card" and demo._action_forecast_effect in [&"card.summon", &"card.raise"]: cell = demo._action_forecast_cell
	elif demo._guard_forecast != null:
		title = "Поднять щиты" if demo._action_forecast_kind == &"raise_shields" else "Стойка"
		value = demo._guard_forecast
		if demo._guard_forecast_target > 0: primary = demo._guard_forecast_target
		cell = board._view_unit_cell(primary)
	elif demo._raise_forecast != null:
		title = "Поднять тело"
		value = demo._raise_forecast
		cell = demo._raise_forecast_cell
	elif demo._move_forecast_pending or demo._move_forecast != null:
		title = "Безопасный отход" if demo._move_forecast_retreat else "Движение"
		value = demo._move_forecast
		pending = demo._move_forecast_pending
		cell = demo._move_forecast_cell
	elif demo._item_forecast != null:
		title = "Призыв" if demo._item_forecast_kind == &"summon" else "Лечение"
		value = demo._item_forecast
		if demo._item_forecast_kind == &"summon": cell = demo._item_forecast_cell
	elif demo._attack_forecast_pending or demo._forecast != null:
		attack = true
		title = {&"entangle": "Опутывающий удар", &"rune": "Кровавая руна", &"stun": "Оглушающий удар"}.get(demo._attack_forecast_variant, "Атака")
		var raw_id := StringName(String(demo._attack_forecast_variant).get_slice(":", 0))
		if ClassV09Kit.is_attack(raw_id) or WarriorKit.is_skill(raw_id): title = BattleV09Actions.label(ClassV09Kit.ability_id(raw_id))
		value = demo._forecast
		pending = demo._attack_forecast_pending
		primary = demo._forecast_target_id
		cell = demo._forecast_cell
	if title.is_empty():
		board.compact_forecast.publish({}, cell, board)
		return
	var names := board.displayed_names()
	if attack: title += " · %s → %s" % [names.get(demo._attack_forecast_actor, "Боец"), names.get(primary, "Цель")]
	elif names.has(primary): title += " · " + String(names[primary])
	var units: Dictionary = {}
	var events: Array = []
	var status: StringName = &""
	var reason: StringName = &""
	if value != null and not pending:
		status = value.get("status")
		reason = value.get("reason")
		events = value.get("events")
		if value is ForecastSimulation or value is TurnForecast:
			var before: Dictionary = value.get("units_before")
			var after: Dictionary = value.get("units_after")
			for id: int in before: units[id] = {"before": before[id], "after": after.get(id)}
			for id: int in after:
				if not units.has(id): units[id] = {"before": null, "after": after[id]}
		else: units = value.get("units")
		for id: int in units:
			var after: Variant = units[id].get("after")
			if after is Dictionary and after.has("name"): names[id] = after.name
	if value is MoveForecast and not pending:
		var stop_positions := BattleForecastText.move_stop_positions(value as MoveForecast)
		if not stop_positions.is_empty(): title += " · " + stop_positions
	var model := BattleCompactForecast.build(title, status, demo._reason_text(reason), units, events, primary, names, pending)
	if demo._action_forecast_kind == &"raise_shields" and value is GuardForecast and status == ActionReceipt.APPLIED:
		var actor := demo.session.board.get_unit_by_id(demo._guard_forecast_actor)
		model.text += "\nПервая атака: поглощает до 6 урона · откат 1" if actor != null and actor.rules_version == 9 else "\nПервая атака: −90% урона · откат 1"
	if value is TurnForecast and status == ActionReceipt.APPLIED:
		var phases := {BattleTacticalSession.Phase.ENEMY_TURN: "Ход противника", BattleTacticalSession.Phase.VICTORY: "Победа", BattleTacticalSession.Phase.DEFEAT: "Поражение", BattleTacticalSession.Phase.MUTUAL_DESTRUCTION: "Обе команды погибли"}
		model.text += "\n" + String(phases.get(value.phase_after, "Переход завершён"))
	board.compact_forecast.publish(model, cell, board)

static func _action_title(kind: StringName) -> String:
	return {&"armor": "Восстановление брони", &"elemental": "Способность", &"guard": "Стойка", &"raise_shields": "Поднять щиты", &"raise": "Поднять тело", &"summon": "Призыв", &"heal": "Лечение"}.get(kind, "Действие")

static func _card_title(type_id: StringName, catalog_version: int = 1) -> String:
	var definition := MageCardCatalog.get_card(String(type_id), catalog_version)
	return definition.name if definition != null else "Карта мага"
