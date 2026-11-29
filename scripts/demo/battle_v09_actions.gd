extends RefCounted
class_name BattleV09Actions

## Проекция не оплачивает действие: состояние и допустимость проверяет сама команда.
static func ids(actor: UnitState) -> Array[StringName]:
	var result: Array[StringName] = []
	if actor == null or actor.rules_version != 9 or actor.combat_perks == null: return result
	var fixed_id: StringName = ClassV09Catalog.fixed(actor.archetype_id)
	var perks: Dictionary = actor.combat_perks.to_dict()
	if fixed_id == &"" or not perks.has("class_v09"): return result
	var selected: Dictionary = perks["class_v09"]
	if not ClassV09State.valid_for(actor.archetype_id, selected) or not ClassV09Kit.perks_valid(actor.archetype_id, perks): return result
	result.append(fixed_id)
	result.append(StringName(selected["random_active"]))
	return result


static func command(context: ActionContext, actor_id: int, ability_id: StringName, targets: Array[int], path: Array[Vector2i] = []) -> Command:
	if context == null or context.get_state() == null or context.get_state().get_board() == null: return null
	var board: BattleBoard = context.get_state().get_board()
	var actor: UnitState = board.get_unit_by_id(actor_id)
	if actor == null or not actor.is_alive() or not ids(actor).has(ability_id): return null
	var revision: int = context.get_revision()
	if ability_id == &"safe_retreat":
		return MoveCommand.new(actor_id, path.duplicate(), revision, &"safe_retreat") if targets.is_empty() and path.size() >= 2 else null
	if not path.is_empty(): return null
	if ability_id == &"unit.raise_shields":
		return RaiseShieldsCommand.new(actor_id, revision) if targets.is_empty() else null
	if ability_id == &"unit.fortify":
		return ClassV09EffectCommand.new(actor_id, actor_id, ability_id, revision) if targets.is_empty() else null
	if String(ability_id).begins_with("attack:"):
		var raw_id := StringName(String(ability_id).trim_prefix("attack:"))
		if raw_id not in [WarriorKit.CLEAVE, WarriorKit.KICK] and not ClassV09Kit.is_attack(raw_id): return null
		if targets.is_empty() or targets.size() > (2 if ClassV09Kit.is_series(raw_id) else 1): return null
		var selected_targets: Array[UnitState] = []
		for target_id: int in targets:
			var candidate: UnitState = board.get_unit_by_id(target_id)
			if candidate == null or selected_targets.has(candidate): return null
			selected_targets.append(candidate)
		if ClassV09Kit.is_series(raw_id): return AttackCommand.series(actor, selected_targets, raw_id, revision)
		var single_target: UnitState = selected_targets[0]
		return AttackCommand.new(actor.id, single_target.id, actor.cell, single_target.cell, raw_id, revision)
	if targets.size() != 1: return null
	var other_target: UnitState = board.get_unit_by_id(targets[0])
	if other_target == null: return null
	if ability_id == &"unit.cover": return GuardCommand.new(actor_id, revision, CombatPerksState.Mode.COVER, other_target.id)
	if ability_id == &"unit.blind": return ClassV09EffectCommand.new(actor_id, other_target.id, ability_id, revision)
	if ClassV09Kit.is_support(ability_id): return ClassV09SupportCommand.new(actor_id, other_target.id, ability_id, revision)
	return null


static func label(id: StringName) -> String:
	match id:
		&"unit.raise_shields": return "Поднять щиты"
		&"unit.cover": return "Прикрытие"
		&"attack:v09_shield_bash": return "Удар щитом"
		&"unit.fortify": return "Укрепление позиции"
		&"attack:warrior_cleave": return "Рассекающий удар"
		&"attack:warrior_kick": return "Пинок"
		&"attack:v09_sweep": return "Размашистый удар"
		&"attack:v09_crush": return "Сокрушающий удар"
		&"safe_retreat": return "Безопасный отход"
		&"attack:v09_poison_blade": return "Отравленный кинжал"
		&"attack:v09_throw": return "Бросок кинжала"
		&"unit.blind": return "Ослепление"
		&"unit.root_shot": return "Опутывающий выстрел"
		&"attack:v09_long_shot": return "Дальний выстрел"
		&"attack:v09_push_shot": return "Отталкивающий выстрел"
		&"attack:v09_volley": return "Залп"
		&"attack:v09_fire_arrow": return "Огненная стрела"
		&"unit.wet": return "Облить"
		&"unit.freeze": return "Заморозить"
		&"unit.armor_restore": return "Восстановление брони"
	return ""


static func cost(id: StringName) -> String:
	if ClassV09Catalog.class_of(id) == &"": return ""
	if id == &"attack:warrior_kick": return "2 движения · раз за ход"
	if id == &"safe_retreat": return "2 движения + путь"
	if ClassV09Catalog.cooldown(id) == 0: return "1 основное · без отката"
	return "1 основное · откат %d" % ClassV09Catalog.cooldown(id)
