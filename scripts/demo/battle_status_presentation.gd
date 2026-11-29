extends RefCounted
class_name BattleStatusPresentation

## Один перевод опубликованных значений для обычного refresh, кадров и осмотра.
## Здесь нет ссылок на бой и нет предположения, что источник равен одному стаку.
static func entries(row: Dictionary) -> Array[Dictionary]:
	if row.get("rules_version", 0) == 9: return _v09_entries(row)
	var result: Array[Dictionary] = []
	var shield: Dictionary = row.get("shield", {})
	if not shield.is_empty(): _add(result, "shield", "Щит %s HP" % BattleEventText.amount_text(shield.hp), 0, int(shield.hits_left), "попаданий", true)
	var control: Dictionary = row.get("control", {})
	var elemental: Dictionary = row.get("elemental", {})
	var bleeding: Dictionary = row.get("bleeding", {})
	_add(result, "stunned", "Оглушён", 0, int(control.get("stunned_turns", 0)), "до конца ближайшего хода своей команды", true)
	_add(result, "frozen", "Заморожен", 0, int(elemental.get("frozen_turns", 0)), "концов хода своей команды", true)
	_add(result, "entangled", "Путы", 0, int(control.get("entangled_turns", 0)), "до конца ближайшего хода своей команды", true)
	_add(result, "bleeding", "Кровотечение", int(bleeding.get("stacks", 0)), int(bleeding.get("ticks_left", 0)), "тиков в начале своего хода", false)
	_add(result, "burning", "Горение", int(elemental.get("burning_stacks", 0)), int(elemental.get("burning_ticks", 0)), "тиков в начале своего хода", false)
	_add(result, "poison", "Яд", int(elemental.get("poison_stacks", 0)), int(elemental.get("poison_ticks", 0)), "тиков в начале своего хода", false)
	_add(result, "acid", "В кислоте", 0, int(elemental.get("acid_ticks", 0)), "ход., 10 брони/ход", false)
	_add(result, "wet", "Мокрый", 0, int(elemental.get("wet_turns", 0)), "концов хода своей команды", false)
	return result


static func _v09_entries(row: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var own_serial: int = int(row.get("team_serial", 0))
	var protection: Dictionary = _dictionary(row.get("protection_v09", {}))
	var layers: Array = protection.get("shield_layers", [])
	var shield_hp: int = 0
	var shield_count: int = 0
	var shield_expiry: int = 0
	for value: Variant in layers:
		if typeof(value) != TYPE_DICTIONARY: continue
		var layer: Dictionary = value
		shield_hp += int(layer.get("remaining", 0))
		shield_count += 1
		var expiry: int = int(layer.get("expires_turn", 0))
		if shield_expiry == 0 or expiry < shield_expiry: shield_expiry = expiry
	if shield_count > 0:
		_v09_add(result, "shield", "Магический щит: %d HP, слоёв %d" % [shield_hp, shield_count],
			maxi(1, shield_expiry - own_serial), "ближайший слой: до начала %d-го следующего своего хода" % maxi(1, shield_expiry - own_serial), true)
	var raised: Dictionary = _dictionary(protection.get("raised", {}))
	if bool(raised.get("active", false)):
		_v09_add(result, "raised_shield", "Поднять щиты: запас 6, ожидает попадания", 1,
			"до первого положительного попадания или следующего своего хода", true)
	elif int(raised.get("blocked_root", 0)) > 0:
		_v09_add(result, "raised_shield", "Поднять щиты: остаток %d/6 только для уже принятого применения" % int(raised.get("remaining", 0)), 1,
			"не защищает от новой атаки; запись очищается к следующему своему ходу", true)
	var serials: Array = row.get("team_serials", [0, 0])
	var effects: Array = row.get("class_effects_v09", [])
	for kind: String in ["blind", "fortify"]:
		var count: int = 0
		var nearest: int = 0
		for value: Variant in effects:
			if typeof(value) != TYPE_DICTIONARY: continue
			var effect: Dictionary = value
			if effect.get("kind") != kind: continue
			count += 1
			var team: int = int(effect.get("team", -1))
			var current: int = int(serials[team]) if team >= 0 and team < serials.size() else 0
			var remaining: int = maxi(1, int(effect.get("expires_turn", 0)) - current)
			if nearest == 0 or remaining < nearest: nearest = remaining
		if count > 0:
			var title: String = "Слепота: реакция и прикрытие недоступны" if kind == "blind" else "Укрепление: −%d воздействия" % (count * 2)
			if count > 1: title += " · слоёв %d" % count
			_v09_add(result, kind, title, nearest,
				"до начала %d-го следующего хода команды источника" % nearest, true)
	var imbues: Array = row.get("fire_imbues", [])
	var imbue_expiry: int = 0
	for value: Variant in imbues:
		if typeof(value) != TYPE_DICTIONARY: continue
		var effect: Dictionary = value
		var expiry: int = int(effect.get("expires_after_serial", 0))
		if imbue_expiry == 0 or expiry < imbue_expiry: imbue_expiry = expiry
	if not imbues.is_empty():
		var end_distance: int = imbue_expiry - own_serial
		var end_text: String = "до конца этого хода" if end_distance <= 0 else "до конца %d-го следующего своего хода" % end_distance
		_v09_add(result, "fire_imbue", "Огненное усиление: +%d огня к обычной атаке, слоёв %d" % [imbues.size() * 2, imbues.size()],
			maxi(1, end_distance), "ближайший слой: " + end_text, true)
	var cover: Dictionary = _dictionary(row.get("cover_v09", {}))
	if int(cover.get("target_id", 0)) > 0:
		var target_name: String = String(row.get("cover_target_name", ""))
		if target_name.is_empty(): target_name = "цель #%d" % int(cover.target_id)
		var readiness: String = "сейчас готово" if bool(row.get("cover_ready", false)) else "сейчас недоступно"
		_v09_add(result, "cover", "Прикрытие: %s · 2 движения за до 3 урона · %s" % [target_name, readiness],
			maxi(1, int(cover.get("expires_turn", 0)) - own_serial), "до начала следующего своего хода", true)
	var control: Dictionary = _dictionary(row.get("control", {}))
	var elemental: Dictionary = _dictionary(row.get("elemental", {}))
	var bleeding: Dictionary = _dictionary(row.get("bleeding", {}))
	var stun_turns: int = int(control.get("stunned_turns", 0))
	var frozen_turns: int = int(elemental.get("frozen_turns", 0))
	var entangled_turns: int = int(control.get("entangled_turns", 0))
	_v09_add(result, "stunned", "Оглушён", stun_turns, "%d концов хода своей команды" % stun_turns, true)
	_v09_add(result, "frozen", "Заморожен", frozen_turns, "%d концов хода своей команды" % frozen_turns, true)
	_v09_add(result, "entangled", "Путы", entangled_turns, "%d концов хода своей команды" % entangled_turns, true)
	var bleed_stacks: int = int(bleeding.get("stacks", 0))
	var bleed_ticks: int = int(bleeding.get("ticks_left", 0))
	_v09_add(result, "bleeding", "Кровотечение: %d HP/тик, %d HP/клетку" % [bleed_stacks, bleed_stacks * 2],
		bleed_ticks, "%d тиков в начале своего хода" % bleed_ticks, false)
	var burn_stacks: int = int(elemental.get("burning_stacks", 0))
	var burn_ticks: int = int(elemental.get("burning_ticks", 0))
	_v09_add(result, "burning", "Горение: %d огненного урона/тик" % (burn_stacks * 2),
		burn_ticks, "%d тиков в начале своего хода" % burn_ticks, false)
	var poison_queue: Array = elemental.get("poison_queue", [])
	var poison_total: int = 0
	for value: Variant in poison_queue:
		if typeof(value) == TYPE_DICTIONARY: poison_total += int(value.get("numerator", 0))
	_v09_add(result, "poison", "Яд: %d HP/тик, затем уходит старейший стак" % poison_total,
		poison_queue.size(), "%d тиков в начале своего хода; после каждого снимается старейший стак" % poison_queue.size(), false)
	var acid_ticks: int = int(elemental.get("acid_ticks", 0))
	_v09_add(result, "acid", "Кислота: 3 брони/ход, без урона HP", acid_ticks,
		"%d ходов в начале своего хода" % acid_ticks, false)
	var wet_turns: int = int(elemental.get("wet_turns", 0))
	_v09_add(result, "wet", "Мокрый", wet_turns, "%d концов хода своей команды" % wet_turns, false)
	return result


static func _dictionary(value: Variant) -> Dictionary:
	return value if typeof(value) == TYPE_DICTIONARY else {}


static func _v09_add(result: Array[Dictionary], id: String, title: String, remaining: int, duration: String, embodied: bool) -> void:
	if remaining <= 0: return
	result.append({"id":id,"title":title,"stacks":0,"remaining":remaining,"duration_unit":duration,
		"embodied":embodied,"exact_duration":true})

static func _add(result: Array[Dictionary], id: String, title: String, stacks: int, remaining: int, unit: String, embodied: bool) -> void:
	if remaining <= 0: return
	result.append({"id": id, "title": title, "stacks": stacks, "remaining": remaining, "duration_unit": unit, "embodied": embodied})

static func has(values: Array[Dictionary], id: String) -> bool:
	return values.any(func(entry: Dictionary) -> bool: return entry.id == id)

static func summary(values: Array[Dictionary]) -> String:
	var labels: PackedStringArray = []
	for entry: Dictionary in values:
		labels.append(String(entry.title) + (" ×%d" % int(entry.stacks) if int(entry.stacks) > 0 else ""))
	return " · ".join(labels)

static func color(id: String) -> Color:
	match id:
		"bleeding": return Color("#ef6666")
		"entangled": return Color("#b68a5c")
		"stunned": return Color("#f2f1e8")
		"poison": return Color("#51965d")
		"acid": return Color("#b3ee38")
		"burning": return Color("#ef9a56")
		"frozen": return Color("#9ddcff")
		"wet": return Color("#8fc7d8")
		"shield": return Color("#d9c98a")
		"raised_shield": return Color("#d9c98a")
		"blind": return Color("#b9a9d9")
		"fortify": return Color("#8ebbaa")
		"fire_imbue": return Color("#f2a56e")
		"cover": return Color("#b4c8dc")
		_: return Color("#e0ddcb")

static func escape_bbcode(text: String) -> String:
	return text.replace("[", "[lb]")

static func summary_bbcode(values: Array[Dictionary], icon_pixels: int = 0) -> String:
	var labels: PackedStringArray = []
	for entry: Dictionary in values:
		var label := escape_bbcode(String(entry.get("title", "")))
		if int(entry.get("stacks", 0)) > 0: label += " ×%d" % int(entry.stacks)
		labels.append(_icon_prefix(entry, icon_pixels) + _colored(String(entry.get("id", "")), label))
	return " · ".join(labels)

static func details(values: Array[Dictionary]) -> String:
	var lines: PackedStringArray = []
	for entry: Dictionary in values:
		var duration := String(entry.duration_unit)
		if not bool(entry.get("exact_duration", false)) and entry.id not in ["stunned", "entangled"]: duration = "%d %s" % [int(entry.remaining), duration]
		var stacks := "стаки: %d · " % int(entry.stacks) if int(entry.stacks) > 0 else ""
		lines.append("%s — %sсрок: %s" % [entry.title, stacks, duration])
	return "\n".join(lines) if not lines.is_empty() else "Состояний нет."

static func details_bbcode(values: Array[Dictionary], icon_pixels: int = 0) -> String:
	var lines: PackedStringArray = []
	for entry: Dictionary in values:
		var duration := String(entry.get("duration_unit", ""))
		if not bool(entry.get("exact_duration", false)) and String(entry.get("id", "")) not in ["stunned", "entangled"]:
			duration = "%d %s" % [int(entry.get("remaining", 0)), duration]
		var stacks := "стаки: %d · " % int(entry.get("stacks", 0)) if int(entry.get("stacks", 0)) > 0 else ""
		var line := "%s — %sсрок: %s" % [String(entry.get("title", "")), stacks, duration]
		lines.append(_icon_prefix(entry, icon_pixels) + _colored(String(entry.get("id", "")), escape_bbcode(line)))
	return "\n".join(lines) if not lines.is_empty() else escape_bbcode("Состояний нет.")

static func _colored(id: String, text: String) -> String:
	return "[color=#%s]%s[/color]" % [color(id).to_html(false), text]

static func _icon_prefix(entry: Dictionary, pixels: int) -> String:
	if pixels <= 0: return ""
	var icon := BattleConditionIcons.bbcode(StringName(entry.get("id", "")), pixels)
	return icon + " " if not icon.is_empty() else ""

static func event_feedback(event: Dictionary) -> String:
	var field := ""
	match StringName(event.get("kind", &"")):
		&"bleeding_changed": field = "bleeding"
		&"elemental_changed": field = "elemental"
		&"control_changed": field = "control"
		_: return ""
	var before := entries({field: event.get("before", {})})
	var after := entries({field: event.get("after", {})})
	var parts: PackedStringArray = []
	for old: Dictionary in before:
		if not has(after, old.id): parts.append("− " + String(old.title))
	for current: Dictionary in after:
		var previous: Dictionary = {}
		for old: Dictionary in before:
			if old.id == current.id: previous = old
		if previous.is_empty(): parts.append("+ " + String(current.title))
		elif int(current.stacks) != int(previous.stacks): parts.append("%s ×%d" % [current.title, int(current.stacks)])
		elif int(current.remaining) != int(previous.remaining):
			parts.append("%s · %d %s" % [current.title, int(current.remaining), "тиков" if current.id in ["bleeding", "burning", "poison"] else "своих ходов"])
		elif String(event.get("reason", "")) in ["refreshed", "stun_refreshed"]: parts.append(String(current.title) + " · обновлено")
	# Тик — факт события, а не выдуманное изменение HP или новый стак.
	if String(event.get("reason", "")) in ["tick", "burn_tick", "poison_tick"]:
		var name := "Кровотечение" if field == "bleeding" else ("Яд" if String(event.get("reason", "")) == "poison_tick" else "Горение")
		return "Тик: " + name + (" · снято" if after.is_empty() else "")
	return " · ".join(parts)
