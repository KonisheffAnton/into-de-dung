extends RefCounted
class_name UnitState

const SNAPSHOT_SCHEMA_VERSION := 10

## ЕДИНАЯ сущность юнита в игровой логике — фикс корневого дефекта C-1.
##
## ПРОБЛЕМА, КОТОРУЮ ЭТО РЕШАЕТ. До рефакторинга сущности "юнит" не
## существовало вовсе: её роль исполнял `StatsComponent` (мешок характеристик),
## ссылка на который лежала в `DamageInfo.attacker/target`,
## `AIDecisionContext.enemy_cells`, `InitiativeTimeline._participants` и во всех
## сигналах шины. Последствия:
##  - не было понятия фракции -> `AIDecisionContext` получал enemy_cells/
##    ally_cells заполненными ВРУЧНУЮ снаружи, ни одна система не могла сама
##    ответить "кто мне враг";
##  - не было позиции -> её таскали отдельным параметром везде (`unit_cell`,
##    `attacker_cell`), и она не имела владельца;
##  - не было состояния жив/мёртв -> смерть не обрабатывалась нигде;
##  - не было связи юнит <-> инвентарь <-> экипировка (собиралась вручную
##    через @export в сцене, консистентность не гарантировалась);
##  - сериализация была невозможна: `StatsComponent : Node`, стабильного id нет.
##
## ПОЧЕМУ RefCounted, А НЕ NODE (R-1/R-3): это игровое СОСТОЯНИЕ, а не
## представление. Оно должно жить без дерева сцены — чтобы работали unit-тесты,
## изолированная симуляция для AI-lookahead и sandbox-прогон превью (R-6:
## превью = прогон настоящей команды на КОПИИ состояния). Визуальная нода
## (спрайт, анимации) будет ОТДЕЛЬНО и будет ссылаться на `unit_id`.
##
## ПОЧЕМУ НЕ RESOURCE (R-1): `Resource` кэшируется `ResourceLoader` и
## разделяется между всеми владельцами. Хранение изменяемого состояния
## конкретного юнита в `Resource` — ровно тот дефект C-3, из-за которого
## сломалась система предметов.
##
## ГРАНИЦЫ ОТВЕТСТВЕННОСТИ: этот класс — ДАННЫЕ юнита. Он не двигает себя по
## карте (это `MoveCommand` + `BattleBoard`, который обновляет occupancy), не
## считает урон (`DamageResolver`) и не решает, чей ход (`InitiativeTimeline`).

## Стабильный идентификатор (R-4). Неизменен на протяжении жизни юнита.
var id: int = UnitId.NONE

## Правила сохраняются в снимке бойца; ноль оставляет прежнюю боевую логику.
var rules_version: int = 0
var status_order: Array[String] = []
var class_effects_v09: Array[Dictionary] = []
signal class_effects_changed

## Сторона конфликта. Заменяет ручное разделение на enemy_cells/ally_cells.
var faction: Faction.Type = Faction.Type.NEUTRAL

## Вид существа не зависит от стороны: приручённый враг остаётся отдельным видом.
var creature_kind: StringName = &"living"
## Ключ конкретного архетипа пуст у обычных юнитов.
var archetype_id: StringName = &""

## Логическая клетка на сетке.
## ВАЖНО: это ЕДИНСТВЕННОЕ место хранения позиции юнита, но авторитетным
## реестром "кто где стоит" является `BattleBoard.occupancy`. Менять позицию
## нужно ТОЛЬКО через board (иначе occupancy и unit.cell разойдутся).
var cell: Vector2i = Vector2i.ZERO

## Уровень высоты клетки, на которой стоит юнит (дублирует высоту тайла для
## быстрого доступа; источник правды — `BattleBoard.get_height()`).
var height: int = 0

## Производные характеристики (Attributes, R-2).
var stats: StatsBag

## Текущие ресурсы: HP, Balance (R-2). Смерть — здесь.
var vitals: Vitals

## Отображаемое имя для дебага/логов. Для UI будет ключ локализации (D-5.4).
var debug_name: String = ""

## Профиль поведения ИИ (`.tres`). null для юнитов игрока.
var ai_profile: AIBehaviorProfile = null

## Осталось очков движения в текущем ходу. Это РЕСУРС хода (R-2): MOVE_RANGE —
## максимум (производная характеристика), а это — текущий остаток.
## Нужен для правила из DECISIONS.md: move -> attack -> остаток хода снова
## доступен (Поток A).
var move_points_left: float = 0.0
## Временный остаток входит в move_points_left, поэтому путь не считает его дважды.
var temporary_move_left: float = 0.0
## История фактического смещения, а не расхода движения; очищается своим refill.
var has_moved: bool = false

## Юнит уже атаковал в этом ходу (атака — одно действие за ход, движение —
## по очкам). Сбрасывается в begin_turn().
var has_attacked: bool = false

var action_resources: ActionResources = null
## Стойка принадлежит runtime; срок командного хода задаёт BattleTurnRefill.
var guard_stance: bool = false
var armor: ArmorState = null
var bleeding: BleedingState = null
var control: ControlState = null
var combat_perks: CombatPerksState = null
var elemental: ElementalState = null


## Фабрика: выдаёт новый id, создаёт Vitals на полном HP и заполняет очки хода.
## Это ЕДИНСТВЕННЫЙ штатный способ создать юнита в бою — гарантирует, что id
## уникален, а vitals ссылается именно на переданный StatsBag.
static func create(
	p_faction: Faction.Type,
	p_cell: Vector2i,
	p_stats: StatsBag,
	p_debug_name: String = ""
) -> UnitState:
	var unit := UnitState.new()
	unit.id = UnitId.next()
	unit.faction = p_faction
	unit.cell = p_cell
	unit.stats = p_stats
	unit.vitals = Vitals.new(p_stats, true)
	unit.debug_name = p_debug_name if not p_debug_name.is_empty() else "Unit#%d" % unit.id
	unit.refill_move_points()
	return unit


# --- Удобные обёртки -------------------------------------------------------

func is_alive() -> bool:
	return vitals != null and vitals.is_alive()


func is_hostile_to(other: UnitState) -> bool:
	if other == null:
		return false
	return Faction.is_hostile(faction, other.faction)


func is_friendly_to(other: UnitState) -> bool:
	if other == null:
		return false
	return Faction.is_friendly(faction, other.faction)


func get_stat(type: StatTypes.StatType) -> float:
	if stats == null:
		return 0.0
	return stats.get_value(type)


# --- Ход юнита -------------------------------------------------------------

## Начало хода: восстановить очки движения и сбросить флаги действий.
func begin_turn() -> void:
	if action_resources == null:
		refill_move_points()
		has_attacked = false
	else:
		try_refill_turn_resources()

func enable_action_resources() -> StringName:
	if action_resources != null:
		return &"resources/already_enabled"
	if id < UnitId.FIRST or id >= ActionResources.MAX_ID or stats == null or vitals == null or stats.get_script() != StatsBag or vitals.get_script() != Vitals or vitals._stats != stats:
		return &"resources/invalid_runtime"
	if not is_alive():
		return &"resources/dead_unit"
	for stat_type in [StatTypes.StatType.MAIN_ACTIONS_MAX, StatTypes.StatType.BONUS_ACTIONS_MAX, StatTypes.StatType.WEAPON_DAMAGE, StatTypes.StatType.ATTACK_RANGE]:
		if not stats.has_stat(stat_type):
			return &"resources/missing_stat"
	# Проверяем производные на отдельном bag: enable не имеет права прогреть
	# cache живого состояния, в том числе при последующем отказе.
	var evaluated := StatsBag.from_snapshot_dict(stats.to_snapshot_dict())
	if evaluated == null:
		return &"resources/invalid_stat"
	for stat_type in [StatTypes.StatType.MAIN_ACTIONS_MAX, StatTypes.StatType.BONUS_ACTIONS_MAX, StatTypes.StatType.WEAPON_DAMAGE, StatTypes.StatType.ATTACK_RANGE]:
		var value := evaluated.get_value(stat_type)
		if not is_finite(value):
			return &"resources/invalid_stat"
		if stat_type == StatTypes.StatType.ATTACK_RANGE and (value != floorf(value) or value < 1.0 or value > 4096.0):
			return &"resources/invalid_stat"
		if (stat_type == StatTypes.StatType.MAIN_ACTIONS_MAX or stat_type == StatTypes.StatType.BONUS_ACTIONS_MAX) and (value != floorf(value) or value < 0.0 or value > 4096.0):
			return &"resources/invalid_stat"
	action_resources = ActionResources.new(id)
	return &""

func try_refill_turn_resources() -> StringName:
	if action_resources == null:
		return &"resources/not_enabled"
	if id < UnitId.FIRST or id >= ActionResources.MAX_ID or stats == null or vitals == null or stats.get_script() != StatsBag or vitals.get_script() != Vitals or vitals._stats != stats:
		return &"resources/invalid_runtime"
	if action_resources.get_script() != ActionResources:
		return &"resources/invalid_runtime"
	if action_resources.validate(id) != &"":
		return &"resources/owner_id" if action_resources.get_owner_unit_id() != id else &"resources/value"
	if not is_alive():
		return &"resources/dead_unit"
	for stat_type in [StatTypes.StatType.MAIN_ACTIONS_MAX, StatTypes.StatType.BONUS_ACTIONS_MAX]:
		if not stats.has_stat(stat_type):
			return &"resources/missing_stat"
	if not stats.has_stat(StatTypes.StatType.MOVE_RANGE):
		return &"resources/missing_stat"
	# Чистая копия исключает прогрев cache live-состояния при отказе refill.
	var evaluated := StatsBag.from_snapshot_dict(stats.to_snapshot_dict())
	if evaluated == null:
		return &"resources/invalid_runtime"
	var main_value := evaluated.get_value(StatTypes.StatType.MAIN_ACTIONS_MAX)
	var bonus_value := evaluated.get_value(StatTypes.StatType.BONUS_ACTIONS_MAX)
	if not is_finite(main_value) or main_value != floorf(main_value) or main_value < 0.0 or main_value > 4096.0:
		return &"resources/invalid_maximum"
	if not is_finite(bonus_value) or bonus_value != floorf(bonus_value) or bonus_value < 0.0 or bonus_value > 4096.0:
		return &"resources/invalid_maximum"
	var move := evaluated.get_value(StatTypes.StatType.MOVE_RANGE)
	if not is_finite(move) or move < 0.0:
		return &"resources/invalid_maximum"
	var main_max := int(main_value)
	var bonus_max := int(bonus_value)
	action_resources._set_for_refill(main_max, bonus_max)
	move_points_left = move
	temporary_move_left = 0.0
	has_attacked = false
	has_moved = false
	return &""


func refill_move_points() -> void:
	move_points_left = get_stat(StatTypes.StatType.MOVE_RANGE)
	temporary_move_left = 0.0
	has_moved = false


func spend_move_points(amount: float) -> void:
	if rules_version == 9 and amount > 0.0: temporary_move_left = maxf(0.0, temporary_move_left - amount)
	move_points_left = maxf(0.0, move_points_left - amount)


static func valid_temporary_move(mode: int, total: float, temporary: float) -> bool:
	return is_finite(temporary) and temporary >= 0.0 and temporary <= 2.0 and temporary <= total and (mode == 9 or temporary == 0.0)


func can_move() -> bool:
	return is_alive() and move_points_left > 0.0


func can_attack() -> bool:
	if action_resources == null:
		return is_alive() and not has_attacked
	return is_alive() and action_resources.get_script() == ActionResources and action_resources.validate(id) == &"" and action_resources.get_main_left() >= 1


# --- Сериализация (R-4) ----------------------------------------------------

func to_dict() -> Dictionary:
	if rules_version != 0 or has_moved or not class_effects_v09.is_empty() or temporary_move_left != 0.0 or not status_order.is_empty() or not identity_valid() or action_resources != null or guard_stance or armor != null or bleeding != null or control != null or combat_perks != null or elemental != null:
		return {}
	return {
		"id": id,
		"faction": int(faction),
		"creature_kind": String(creature_kind),
		"archetype_id": String(archetype_id),
		"cell_x": cell.x,
		"cell_y": cell.y,
		"height": height,
		"debug_name": debug_name,
		"move_points_left": move_points_left,
		"has_attacked": has_attacked,
		"stats": stats.to_dict() if stats != null else {},
		"vitals": vitals.to_dict() if vitals != null else {},
		"ai_profile_path": ai_profile.resource_path if ai_profile != null else "",
	}


static func from_dict(data: Dictionary) -> UnitState:
	if data.has("rules_version") or data.has("has_moved") or data.has("class_effects_v09") or data.has("temporary_move_left") or data.has("status_order") or data.has("armor") or data.has("bleeding") or data.has("control") or data.has("combat_perks") or data.has("elemental"):
		return null
	var creature_value: Variant = data.get("creature_kind", "living")
	var archetype_value: Variant = data.get("archetype_id", "")
	if typeof(creature_value) != TYPE_STRING or typeof(archetype_value) != TYPE_STRING:
		return null
	if not _identity_values_valid(StringName(creature_value), StringName(archetype_value)):
		return null
	var unit := UnitState.new()

	var id_int: int = data.get("id", UnitId.NONE)
	var faction_int: int = data.get("faction", int(Faction.Type.NEUTRAL))
	var cell_x: int = data.get("cell_x", 0)
	var cell_y: int = data.get("cell_y", 0)
	var height_int: int = data.get("height", 0)
	var name_str: String = data.get("debug_name", "")
	var mp_left: float = data.get("move_points_left", 0.0)
	var attacked: bool = data.get("has_attacked", false)
	var stats_dict: Dictionary = data.get("stats", {})
	var vitals_dict: Dictionary = data.get("vitals", {})
	var profile_path: String = data.get("ai_profile_path", "")

	unit.id = id_int
	unit.faction = faction_int as Faction.Type
	unit.creature_kind = StringName(creature_value)
	unit.archetype_id = StringName(archetype_value)
	unit.cell = Vector2i(cell_x, cell_y)
	unit.height = height_int
	unit.debug_name = name_str
	unit.move_points_left = mp_left
	unit.has_attacked = attacked
	unit.stats = StatsBag.from_dict(stats_dict)
	unit.vitals = Vitals.from_dict(vitals_dict, unit.stats)

	if not profile_path.is_empty() and ResourceLoader.exists(profile_path):
		unit.ai_profile = load(profile_path) as AIBehaviorProfile

	# Счётчик id должен обогнать загруженные значения, иначе новый юнит
	# получит существующий id и перезапишет его в occupancy (см. UnitId).
	if id_int >= UnitId.get_counter():
		UnitId.set_counter(id_int + 1)

	return unit


func to_snapshot_dict() -> Dictionary:
	return _checked_snapshot_data(false)


## Ссылкам колоды нужны только эти значения, но допуск бойца остаётся полным.
## Результат живёт один вызов; отсутствие revision не разрешает переиспользование.
func to_reference_dict() -> Dictionary:
	return _checked_snapshot_data(true)


func identity_valid() -> bool:
	return _identity_values_valid(creature_kind, archetype_id)


static func _identity_values_valid(kind: StringName, archetype: StringName) -> bool:
	return kind in [&"living", &"undead"] and String(archetype).to_utf8_buffer().size() <= 64


## Малые DTO компонентов живут только в вызове; большой stats DTO аудит не строит.
func _validated_snapshot_components() -> Dictionary:
	if get_script() != UnitState or stats == null or vitals == null or stats.get_script() != StatsBag or vitals.get_script() != Vitals or ai_profile != null:
		return {}
	if rules_version != 0 and rules_version != 9: return {}
	if has_moved and rules_version != 9: return {}
	if not ClassV09Effects.valid(class_effects_v09) or (not class_effects_v09.is_empty() and (rules_version != 9 or faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY])): return {}
	if not valid_temporary_move(rules_version, move_points_left, temporary_move_left): return {}
	if bleeding != null and (action_resources == null or armor == null):
		return {}
	if bleeding != null and bleeding.get_script() != BleedingState:
		return {}
	var elemental_data: Dictionary = {}
	if elemental != null:
		if elemental.get_script() != ElementalState: return {}
		elemental_data = elemental.to_dict()
		if not ElementalState.valid(elemental_data): return {}
	var control_data: Dictionary = {}
	if control != null:
		if control.get_script() != ControlState or action_resources == null: return {}
		control_data = control.to_dict()
		if not ControlState.valid(control_data) or (rules_version != 9 and control_data.has("broken_while_entangled")): return {}
	if not identity_valid() or vitals._stats != stats or id < UnitId.FIRST or int(faction) < 0 or int(faction) > 2 or not is_finite(move_points_left) or move_points_left < 0.0:
		return {}
	if not stats.snapshot_runtime_valid():
		return {}
	if rules_version == 9:
		for recovery_type: StatTypes.StatType in [StatTypes.StatType.RECOVERY, StatTypes.StatType.BALANCE_MAX, StatTypes.StatType.HP_MAX]:
			if not stats.has_stat(recovery_type): return {}
			var recovery_value := stats.snapshot_value_unchecked(recovery_type)
			if not is_finite(recovery_value) or recovery_value < 0.0 or recovery_value != floorf(recovery_value): return {}
	var vital_data := vitals.to_dict()
	if not BalancePoints.valid(vitals.get_balance()): return {}
	if typeof(vital_data["hp"]) != TYPE_FLOAT or typeof(vital_data["balance"]) != TYPE_FLOAT or typeof(vital_data["is_alive"]) != TYPE_BOOL or not is_finite(vital_data["hp"]) or not is_finite(vital_data["balance"]) or vital_data["hp"] < 0.0 or vital_data["balance"] < 0.0:
		return {}
	if action_resources != null:
		if action_resources.get_script() != ActionResources or action_resources.validate(id) != &"": return {}
	if guard_stance and action_resources == null: return {}
	var armor_data: Dictionary = {}
	var bleeding_data: Dictionary = {}
	if armor != null:
		if armor.get_script() != ArmorState or action_resources == null: return {}
		armor_data = armor.to_dict()
		if not ArmorState.valid(armor_data): return {}
		if rules_version != 9 and armor_data.has("protection_v09"): return {}
		if bleeding != null:
			bleeding_data = bleeding.to_dict()
			if not BleedingState.valid(bleeding_data): return {}
	var perks_data: Dictionary = {}
	if combat_perks != null:
		if action_resources == null or combat_perks.get_script() != CombatPerksState:
			return {}
		perks_data = combat_perks.to_dict()
		if perks_data.is_empty() or (combat_perks.mode == CombatPerksState.Mode.COVER and combat_perks.cover_target_id == id): return {}
		if not combat_perks.cover_v09.is_empty() and (rules_version != 9 or archetype_id != &"shieldbearer" or combat_perks.cover_v09.target_id == id or combat_perks.mode == CombatPerksState.Mode.COVER): return {}
		if not combat_perks.kick_v09.is_empty() and (rules_version != 9 or archetype_id != &"fighter" or faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY]): return {}
		if not combat_perks.class_v09.is_empty() and (rules_version != 9 or faction not in [Faction.Type.PLAYER, Faction.Type.ENEMY] or not ClassV09Kit.perks_valid(archetype_id, perks_data)): return {}
	if elemental != null:
		if action_resources == null or armor == null or bleeding == null or not bleeding.stacked or not bleeding_data.get("stacked", false): return {}
		if elemental_data["burning_stacks"] > 0 and bleeding_data["stacks"] > 0: return {}
	elif bleeding_data.get("stacked", false): return {}
	if (bleeding_data.has("contributions") or elemental_data.has("burning_contributions")) and not armor_data.get("fractional", false): return {}
	if armor != null:
		var maximum := 0.0
		if stats._stats.has(StatTypes.StatType.HP_MAX):
			var hp_stat := stats._stats[StatTypes.StatType.HP_MAX] as Stat
			maximum = hp_stat.snapshot_value_unchecked()
		if not _armor_hp_values_valid(vital_data["hp"], maximum, armor.fractional): return {}
	if rules_version == 9:
		if not BalanceV09StatusOrder.matches(status_order, elemental_data, bleeding_data): return {}
		if elemental_data.get("poison_stacks", 0) > 0 and not elemental_data.has("poison_queue"): return {}
	if rules_version != 9 and elemental_data.has("poison_queue"): return {}
	if rules_version != 9 and not status_order.is_empty(): return {}
	var components := {"vitals": vital_data}
	if not status_order.is_empty(): components["status_order"] = status_order.duplicate()
	if action_resources != null: components["action_resources"] = action_resources.to_snapshot_dict()
	if armor != null: components["armor"] = armor_data
	if bleeding != null: components["bleeding"] = bleeding_data
	if control != null: components["control"] = control_data
	if combat_perks != null: components["combat_perks"] = perks_data
	if elemental != null: components["elemental"] = elemental_data
	return components


func _checked_snapshot_data(reference_only: bool) -> Dictionary:
	var components := _validated_snapshot_components()
	if components.is_empty(): return {}
	if reference_only:
		return {"id": id, "faction": int(faction), "vitals": {"is_alive": components["vitals"]["is_alive"]}}
	# Stats уже проверены в этом синхронном вызове; данные не публикуются до сборки.
	var result := {"schema_version": SNAPSHOT_SCHEMA_VERSION, "id": id, "faction": int(faction),
		"creature_kind": String(creature_kind), "archetype_id": String(archetype_id),
		"cell_x": cell.x, "cell_y": cell.y, "height": height,
		"debug_name": debug_name, "ai_profile_path": "",
		"move_points_left": move_points_left, "has_attacked": has_attacked,
		"stats": stats._snapshot_data_unchecked(), "guard_stance": guard_stance}
	result.merge(components)
	if rules_version == 9: result["rules_version"] = 9
	if temporary_move_left > 0.0: result["temporary_move_left"] = temporary_move_left
	if has_moved: result["has_moved"] = true
	if not class_effects_v09.is_empty(): result["class_effects_v09"] = class_effects_v09.duplicate(true)
	return result


static func from_snapshot_dict(data: Dictionary) -> UnitState:
	if not validate_snapshot_dict(data): return null
	var unit := UnitState.new()
	unit.id = data["id"]
	unit.rules_version = data.get("rules_version", 0)
	unit.status_order.assign(data.get("status_order", []))
	unit.faction = data["faction"] as Faction.Type
	unit.creature_kind = StringName(data["creature_kind"])
	unit.archetype_id = StringName(data["archetype_id"])
	unit.cell = Vector2i(data["cell_x"], data["cell_y"])
	unit.height = data["height"]
	unit.debug_name = data["debug_name"]
	unit.move_points_left = data["move_points_left"]
	unit.temporary_move_left = data.get("temporary_move_left", 0.0)
	unit.has_moved = data.get("has_moved", false)
	unit.class_effects_v09.assign(data.get("class_effects_v09", []).duplicate(true))
	unit.has_attacked = data["has_attacked"]
	unit.stats = StatsBag.from_snapshot_dict(data["stats"])
	unit.vitals = Vitals.from_dict(data["vitals"], unit.stats)
	if data.has("action_resources"):
		unit.action_resources = ActionResources.from_snapshot_dict(data["action_resources"], unit.id)
		if unit.action_resources == null: return null
	unit.guard_stance = data["guard_stance"]
	if data.has("armor"):
		unit.armor = ArmorState.from_dict(data["armor"])
		if unit.armor == null: return null
	if data.has("bleeding"):
		unit.bleeding = BleedingState.from_dict(data["bleeding"])
		if unit.bleeding == null: return null
	if data.has("control"):
		unit.control = ControlState.from_dict(data["control"])
		if unit.control == null: return null
	if data.has("combat_perks"):
		unit.combat_perks = CombatPerksState.from_dict(data["combat_perks"])
		if unit.combat_perks == null or (unit.combat_perks.mode == CombatPerksState.Mode.COVER and unit.combat_perks.cover_target_id == unit.id): return null
	if data.has("elemental"):
		unit.elemental = ElementalState.from_dict(data["elemental"])
		if unit.elemental == null: return null
	return unit


static func validate_snapshot_dict(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY: return false
	var d: Dictionary = data
	if typeof(d.get("schema_version")) != TYPE_INT or d["schema_version"] != SNAPSHOT_SCHEMA_VERSION: return false
	var required := ["schema_version", "id", "faction", "creature_kind", "archetype_id", "cell_x", "cell_y", "height", "debug_name", "ai_profile_path", "move_points_left", "has_attacked", "stats", "vitals", "guard_stance"]
	if d.has("rules_version"):
		if typeof(d["rules_version"]) != TYPE_INT or d["rules_version"] != 9: return false
		required.append("rules_version")
	if d.has("temporary_move_left"):
		if not d.has("rules_version") or typeof(d["temporary_move_left"]) != TYPE_FLOAT or d["temporary_move_left"] <= 0.0: return false
		required.append("temporary_move_left")
	if d.has("has_moved"):
		if not d.has("rules_version") or typeof(d["has_moved"]) != TYPE_BOOL or not d["has_moved"]: return false
		required.append("has_moved")
	if d.has("class_effects_v09"):
		if not d.has("rules_version") or d.get("faction") not in [0, 1] or not ClassV09Effects.valid(d["class_effects_v09"]) or d["class_effects_v09"].is_empty(): return false
		required.append("class_effects_v09")
	if d.has("status_order"):
		if not d.has("rules_version") or not BalanceV09StatusOrder.valid(d["status_order"]) or d["status_order"].is_empty(): return false
		required.append("status_order")
	for optional_key in ["action_resources", "armor", "bleeding", "control", "combat_perks", "elemental"]:
		if d.has(optional_key): required.append(optional_key)
	if not _has_exact_string_keys(d, required): return false
	for key in ["schema_version", "id", "faction", "cell_x", "cell_y", "height"]:
		if typeof(d[key]) != TYPE_INT: return false
	if d["id"] < UnitId.FIRST or d["faction"] < 0 or d["faction"] > 2 or d["cell_x"] < -2147483648 or d["cell_x"] > 2147483647 or d["cell_y"] < -2147483648 or d["cell_y"] > 2147483647: return false
	if typeof(d["debug_name"]) != TYPE_STRING or typeof(d["ai_profile_path"]) != TYPE_STRING or not d["ai_profile_path"].is_empty() or typeof(d["move_points_left"]) != TYPE_FLOAT or not is_finite(d["move_points_left"]) or d["move_points_left"] < 0.0 or typeof(d["has_attacked"]) != TYPE_BOOL: return false
	if not valid_temporary_move(d.get("rules_version", 0), d["move_points_left"], d.get("temporary_move_left", 0.0)): return false
	if typeof(d["creature_kind"]) != TYPE_STRING or typeof(d["archetype_id"]) != TYPE_STRING: return false
	if not _identity_values_valid(StringName(d["creature_kind"]), StringName(d["archetype_id"])): return false
	if typeof(d["guard_stance"]) != TYPE_BOOL: return false
	if not StatsBag.validate_snapshot_dict(d["stats"]): return false
	if d.has("rules_version"):
		var recovery_stats := StatsBag.from_snapshot_dict(d["stats"])
		if recovery_stats == null: return false
		for recovery_type: StatTypes.StatType in [StatTypes.StatType.RECOVERY, StatTypes.StatType.BALANCE_MAX, StatTypes.StatType.HP_MAX]:
			if not recovery_stats.has_stat(recovery_type): return false
			var recovery_value := recovery_stats.snapshot_value_unchecked(recovery_type)
			if not is_finite(recovery_value) or recovery_value < 0.0 or recovery_value != floorf(recovery_value): return false
	if d.has("action_resources") and not ActionResources.validate_snapshot_dict(d["action_resources"], d["id"]): return false
	if d.has("armor") and not ArmorState.valid(d["armor"]): return false
	if not d.has("rules_version") and d.get("armor", {}).has("protection_v09"): return false
	if d.has("bleeding") and not BleedingState.valid(d["bleeding"]): return false
	if d.has("control") and (not ControlState.valid(d["control"]) or (not d.has("rules_version") and d["control"].has("broken_while_entangled"))): return false
	if d.has("combat_perks"):
		if not CombatPerksState.valid(d["combat_perks"]): return false
		if d["combat_perks"].get("mode") == CombatPerksState.Mode.COVER and d["combat_perks"].get("cover_target_id") == d["id"]: return false
		if d["combat_perks"].has("cover_v09") and (not d.has("rules_version") or d.archetype_id != "shieldbearer" or d.combat_perks.cover_v09.target_id == d.id or d.combat_perks.mode == CombatPerksState.Mode.COVER): return false
		if d["combat_perks"].has("kick_v09") and (not d.has("rules_version") or d.archetype_id != "fighter" or d.faction not in [0, 1]): return false
		if d["combat_perks"].has("class_v09") and (not d.has("rules_version") or d.faction not in [0, 1] or not ClassV09Kit.perks_valid(StringName(d.archetype_id), d["combat_perks"])): return false
	if d.has("elemental") and not ElementalState.valid(d["elemental"]): return false
	if d.has("rules_version") and not BalanceV09StatusOrder.matches(d.get("status_order", []), d.get("elemental", {}), d.get("bleeding", {})): return false
	if d.get("elemental", {}).has("poison_queue") and not d.has("rules_version"): return false
	if d.has("rules_version") and d.get("elemental", {}).get("poison_stacks", 0) > 0 and not d.get("elemental", {}).has("poison_queue"): return false
	if (d.get("bleeding", {}).has("contributions") or d.get("elemental", {}).has("burning_contributions")) and not d.get("armor", {}).get("fractional", false): return false
	var has_actions: bool = d.has("action_resources")
	if (d["guard_stance"] or d.has("armor") or d.has("control") or d.has("combat_perks")) and not has_actions: return false
	if d.has("bleeding") and (not has_actions or not d.has("armor")): return false
	if d.has("elemental"):
		if not has_actions or not d.has("armor") or not d.has("bleeding"): return false
		if not d["bleeding"].get("stacked", false): return false
		if d["elemental"]["burning_stacks"] > 0 and d["bleeding"]["stacks"] > 0: return false
	elif d.has("bleeding") and d["bleeding"].get("stacked", false):
		return false
	if typeof(d["vitals"]) != TYPE_DICTIONARY: return false
	var v: Dictionary = d["vitals"]
	if not _has_exact_string_keys(v, ["hp", "balance", "is_alive"]): return false
	if typeof(v["hp"]) != TYPE_FLOAT or not is_finite(v["hp"]) or v["hp"] < 0.0: return false
	if typeof(v["balance"]) != TYPE_FLOAT or not is_finite(v["balance"]) or v["balance"] < 0.0: return false
	if not BalancePoints.valid(v["balance"]): return false
	if d.has("armor"):
		if not _snapshot_armor_hp_valid(v["hp"], d["stats"], d.armor.get("fractional", false)): return false
	return typeof(v["is_alive"]) == TYPE_BOOL


static func _snapshot_armor_hp_valid(hp: float, bag: Dictionary, fractional: bool = false) -> bool:
	var maximum := 0.0
	for entry: Dictionary in bag["stats"]:
		if entry["stat_type"] == StatTypes.StatType.HP_MAX:
			var hp_stat := Stat.from_snapshot_dict(entry["stat"])
			if hp_stat == null: return false
			maximum = hp_stat.get_value()
			break
	return _armor_hp_values_valid(hp, maximum, fractional)


static func _armor_hp_values_valid(hp: float, maximum: float, fractional: bool = false) -> bool:
	return CombatAmount.valid(hp) and CombatAmount.valid(maximum) and hp <= maximum and (fractional or (hp == floorf(hp) and maximum == floorf(maximum)))


static func _has_exact_string_keys(value: Dictionary, required: Array) -> bool:
	if value.keys().size() != required.size(): return false
	for key in value.keys():
		if typeof(key) != TYPE_STRING or not required.has(key): return false
	return true
