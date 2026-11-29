extends RefCounted
class_name BattleReactionPresentation

## Причину показывает только подтверждённая запись того же шага, не прогноз.
static func cues(events: Array, step: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event: Dictionary in events:
		if int(event.get("command_seq", -1)) != int(step.get("command_seq", -2)): continue
		var kind := StringName(event.get("kind", &""))
		if kind == &"guarded" and step.get("kind") == &"guard":
			result.append(_cue(&"guard", event, "Стойка · " + mode_name(int(event.get("reaction_mode", 0)))))
		elif kind == &"opportunity_attacked" and step.get("kind") == &"opportunity_attack":
			if not _has_v09_reaction(events, event): result.append(_cue(&"opportunist", event, "Оппортунист"))
		elif kind == &"counterattacked" and step.get("kind") == &"counterattack":
			if not _has_v09_reaction(events, event): result.append(_cue(&"counterattack", event, "Контратака"))
		elif kind == &"reaction_v09_used":
			var mode: int = int(event.get("mode", 0))
			if mode == CombatPerksState.Mode.OPPORTUNIST and step.get("kind") == &"opportunity_attack":
				result.append(_cue(&"opportunist", event, "Оппортунист"))
			elif mode == CombatPerksState.Mode.COUNTERATTACK and step.get("kind") == &"counterattack":
				result.append(_cue(&"counterattack", event, "Контратака"))
		elif kind == &"cover_v09_used":
			result.append(_cue(&"cover", event, "Прикрытие"))
		elif kind == &"reaction_used" and int(event.get("mode", 0)) == CombatPerksState.Mode.COVER:
			for attack: Dictionary in events:
				if attack.get("kind") not in [&"attacked", &"opportunity_attacked", &"counterattacked"]: continue
				if attack.get("root_id") == event.get("root_id") and attack.get("command_seq") == event.get("command_seq") and attack.get("target_unit_id") == event.get("target_unit_id"):
					result.append(_cue(&"cover", event, "Прикрытие"))
					break
	return result


static func _has_v09_reaction(events: Array, attack: Dictionary) -> bool:
	for event: Dictionary in events:
		if event.get("kind") == &"reaction_v09_used" and event.get("command_seq") == attack.get("command_seq") \
				and event.get("actor_unit_id") == attack.get("actor_unit_id") and event.get("target_unit_id") == attack.get("target_unit_id"):
			return true
	return false

static func _cue(kind: StringName, event: Dictionary, title: String) -> Dictionary:
	var result := {"kind": kind, "actor_id": int(event.get("actor_unit_id", 0)), "target_id": int(event.get("target_unit_id", 0)), "title": title}
	if event.get("kind") in [&"reaction_v09_used", &"cover_v09_used"]:
		result["move_before"] = event.get("move_before", 0.0)
		result["move_after"] = event.get("move_after", 0.0)
	return result

static func mode_name(mode: int) -> String:
	match mode:
		CombatPerksState.Mode.OPPORTUNIST: return "Оппортунист"
		CombatPerksState.Mode.COVER: return "Прикрытие"
		CombatPerksState.Mode.COUNTERATTACK: return "Контратака"
	return "Защита"

static func details(view: Dictionary, names: Dictionary) -> String:
	if view.is_empty(): return ""
	if view.get("rules_version", 0) == 9: return _details_v09(view, names)
	var mode := int(view.get("mode", 0))
	var text := "Стойка: " + ("активна" if bool(view.get("guard", false)) else "снята")
	if bool(view.get("passive_opportunist", false)): text = "Пассивная реакция"
	if mode != 0:
		text += " · " + mode_name(mode)
		text += " · " + ("готов" if bool(view.get("ready", false)) else "не готов")
	if bool(view.get("owned", false)):
		if bool(view.get("uses_bonus", false)):
			text += "\nРеакция расходует 1 дополнительное действие. Запас восстанавливается в начале хода своей команды."
			if not bool(view.get("passive_opportunist", false)): text += " Выбор режима его не пополняет."
		else:
			text += "\nОбщий заряд реакции: %d/1. Восстанавливается в начале хода своей команды. Выбор режима не пополняет заряд." % int(view.get("charge", 0))
	if mode == CombatPerksState.Mode.COVER:
		text += "\nПрикрывает: %s. Урон получает союзник; прямое попадание ослаблено на 30%% до брони." % String(names.get(int(view.get("cover_target_id", 0)), "нет цели"))
		if not bool(view.get("cover_valid", false)): text += " Связь сейчас недоступна."
	return text


static func _details_v09(view: Dictionary, names: Dictionary) -> String:
	var mode: int = int(view.get("mode", 0))
	var text: String = "Охранная стойка: " + ("активна" if bool(view.get("guard", false)) else "снята")
	if bool(view.get("passive_opportunist", false)): text = "Пассивный Оппортунист"
	if mode != CombatPerksState.Mode.NONE:
		text += " · " + mode_name(mode)
		text += " · " + ("сейчас готов" if bool(view.get("ready", false)) else "сейчас не готов")
	if bool(view.get("owned", false)):
		text += "\nКаждое срабатывание стоит 2 движения. Запаса хватит на %d срабатываний при выполнении условий; ограничения числа за раунд нет. Движение пополняется в начале своего хода." % int(view.get("charge", 0))
	if mode == CombatPerksState.Mode.COVER:
		text += "\nПрикрывает: %s. Текущее соседство: %s; при атаке поглощает до 3 урона за 2 движения." % [
			String(names.get(int(view.get("cover_target_id", 0)), "нет цели")), "подходит" if bool(view.get("cover_valid", false)) else "не подходит"]
	return text

static func feedback(events: Array, step: Dictionary, before: Dictionary, after: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for cue: Dictionary in cues(events, step):
		var view: Dictionary = after.get("units", {}).get(cue.actor_id, {}).get("reaction_view", {})
		var cost := " · −1 доп." if bool(view.get("uses_bonus", false)) else " · заряд потрачен"
		if cue.has("move_before") and cue.has("move_after"):
			cost = " · движение %s → %s (−2)" % [BattleEventText.amount_text(cue.move_before), BattleEventText.amount_text(cue.move_after)]
		elif view.get("rules_version", 0) == 9:
			cost = " · −2 движения"
		result.append({"id": cue.actor_id, "text": String(cue.title) + (cost if cue.kind != &"guard" else "")})
	# Refill не содержит события: сравниваем соседние опубликованные снимки.
	if step.get("kind") == &"battle_turn_refill" and step.get("status") == &"APPLIED":
		for id: int in after.get("units", {}):
			var old: Dictionary = before.get("units", {}).get(id, {}).get("reaction_view", {})
			var current: Dictionary = after.units[id].get("reaction_view", {})
			if not bool(after.units[id].get("alive", false)): continue
			var parts: PackedStringArray = []
			if bool(old.get("guard", false)) and not bool(current.get("guard", false)): parts.append("Стойка снята")
			if current.get("rules_version", 0) == 9 and bool(current.get("owned", false)):
				if float(after.units[id].get("move", 0.0)) > float(before.get("units", {}).get(id, {}).get("move", 0.0)):
					parts.append("Движение пополнено; реакций сейчас %d" % int(current.get("charge", 0)))
			elif current.get("rules_version", 0) != 9 and bool(current.get("uses_bonus", false)):
				if int(after.units[id].get("bonus", 0)) > int(before.get("units", {}).get(id, {}).get("bonus", 0)): parts.append("Доп. действие восстановлено")
			elif int(current.get("charge", 0)) > int(old.get("charge", 0)): parts.append("Заряд реакции восстановлен")
			if not parts.is_empty(): result.append({"id": id, "text": " · ".join(parts)})
	return result
