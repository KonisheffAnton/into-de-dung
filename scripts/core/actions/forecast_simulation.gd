extends RefCounted
class_name ForecastSimulation

## Общая изоляция известных команд; это не executor произвольного кода.
var status: StringName = ActionReceipt.REJECTED
var reason: StringName = &""
var events: Array[Dictionary] = []
var steps: Array[Dictionary] = []
var snapshot_before: Dictionary = {}
var snapshot_after: Dictionary = {}
var rng_after: Dictionary = {}
var counters_after: Dictionary = {}
var admission_before: Dictionary = {}
var admission_after: Dictionary = {}
var units_before: Dictionary = {}
var units_after: Dictionary = {}
var items: Dictionary = {}
var corpses_before: Dictionary = {}
var corpses_after: Dictionary = {}

class Prepared extends RefCounted:
	var reason: StringName = &""
	var snapshot: ItemSimulationSnapshot
	var definitions: Dictionary = {}
	var context: ActionContext
	var queue: ActionQueue
	var command: Command
	var consumed: bool = false
	var clone_requested: bool = false
	var cloned_state: ItemSimulationState

	static func rejected(value: StringName) -> Prepared:
		var result := Prepared.new()
		result.reason = value
		return result

static func rejected(value: StringName) -> ForecastSimulation:
	var result := ForecastSimulation.new()
	result.reason = value
	return result

static func run(context: ActionContext, queue: ActionQueue, command: Command) -> ForecastSimulation:
	return run_prepared(prepare(context, queue, command))

## Вызывается владельцем live: после возврата пакет не читает живое состояние.
static func prepare(context: ActionContext, queue: ActionQueue, command: Command, use_clone: bool = false) -> Prepared:
	if context == null or queue == null: return Prepared.rejected(&"session/closed")
	if context.is_busy() or queue._busy: return Prepared.rejected(&"BUSY")
	if context.is_faulted() or queue._faulted: return Prepared.rejected(&"CONTEXT_FAULTED")
	if context.get_script() != ActionContext or queue.get_script() != ActionQueue: return Prepared.rejected(&"preview/unsupported_context")
	if not AbilityCatalog.attack_references_valid(context): return Prepared.rejected(&"ability/attack_catalog")
	if not MageDeckRules.references_valid(context): return Prepared.rejected(&"deck/attack_catalog")
	if context.get_state().artifacts != null and not BattleArtifactRules.references_valid(context): return Prepared.rejected(&"artifact/attack_catalog")
	if command == null or command.get_script() not in [TrogScavengeCommand, CannibalizeCommand, AttackCommand, UseHealingItemCommand, UseSummoningItemCommand, MoveCommand, RaiseCorpseCommand, GuardCommand, RaiseShieldsCommand, RestoreArmorCommand, CollapsePhaseCommand, ElementalCastCommand, ClassV09SupportCommand, ClassV09EffectCommand, MageCastCommand, PlayMageCardCommand, MageDeckChangeCommand, ConfirmMageMulliganCommand, BleedingTurnCommand]: return Prepared.rejected(&"preview/unsupported_command")
	var capture := ItemSimulationSnapshot.capture(context.get_state(), context.get_unsupported_runtime_ids())
	if capture.code != ItemSnapshotResult.Code.OK: return Prepared.rejected(StringName(capture.reason))
	return _prepare_captured(context, queue, command, capture.snapshot, use_clone)


## Только внутри синхронного захвата владельца, до исполнения первой команды.
## Для вариантов BT общим остаётся лишь входной DTO, каждый пакет одноразовый.
static func _prepare_captured(context: ActionContext, queue: ActionQueue, command: Command,
		snapshot: ItemSimulationSnapshot, use_clone: bool) -> Prepared:
	var original_rng := context.get_rng()
	if original_rng == null: return Prepared.rejected(&"preview/rng_missing")
	# Базовый порт не бросает случайных чисел; неизвестный порт обязан дать точную копию.
	var rng_copy := ActionRngPort.new() if original_rng.get_script() == ActionRngPort else original_rng.clone()
	if rng_copy == null or rng_copy == original_rng or rng_copy.get_script() != original_rng.get_script(): return Prepared.rejected(&"preview/rng_not_cloneable")
	if rng_copy.to_dict() != original_rng.to_dict(): return Prepared.rejected(&"preview/rng_state_mismatch")
	var catalogue := ForecastDefinitionCopy.copy_catalog(context.get_state())
	if catalogue.reason != &"": return Prepared.rejected(catalogue.reason)
	var definitions := catalogue.definitions
	var prepared := Prepared.new()
	prepared.snapshot = snapshot
	prepared.definitions = definitions
	# Пустая оболочка переносит правила/счётчики штатным copy API, не удерживая live board.
	prepared.context = context.copy_for_simulation(ItemSimulationState.new(null, [], [], []), rng_copy)
	prepared.queue = queue.copy_for_simulation()
	prepared.command = command.copy_for_queue()
	if prepared.context == null or prepared.queue == null: return Prepared.rejected(&"preview/context_copy_failed")
	prepared.clone_requested = use_clone
	if use_clone:
		# Capture и сборка идут в одном вызове владельца live. DTO остаётся для
		# before и безопасного возврата к restore; сохранённого допуска здесь нет.
		var board_copy := CheckedBoardClone.copy_board_unchecked(context.get_state().get_board())
		prepared.cloned_state = ItemSimulationSnapshot._build_checked_state(snapshot._data, definitions, board_copy)
	return prepared

## Вызывается только текущим владельцем до передачи или после join.
static func discard_prepared(prepared: Prepared) -> void:
	if prepared == null: return
	if prepared.cloned_state != null:
		close(prepared.cloned_state)
		prepared.cloned_state = null
	prepared.consumed = true
	prepared.snapshot = null
	prepared.definitions = {}
	prepared.context = null
	prepared.queue = null
	prepared.command = null

## Main переносит ссылки в недоступный вызывающему пакет до запуска Thread.
static func take_prepared(prepared: Prepared) -> Prepared:
	if prepared == null or prepared.consumed: return null
	var owned := Prepared.new()
	owned.reason = prepared.reason
	owned.snapshot = prepared.snapshot
	owned.definitions = prepared.definitions
	owned.context = prepared.context
	owned.queue = prepared.queue
	owned.command = prepared.command
	owned.clone_requested = prepared.clone_requested
	owned.cloned_state = prepared.cloned_state
	prepared.cloned_state = null
	discard_prepared(prepared)
	return owned

static func _reject_prepared(prepared: Prepared, reason: StringName) -> ForecastSimulation:
	discard_prepared(prepared)
	return rejected(reason)

## Одноразовая передача владения: читать/менять пакет параллельно с исполнением нельзя.
static func run_prepared(prepared: Prepared) -> ForecastSimulation:
	return _run_prepared(prepared, false)


## Внутренний путь оценки BT: сохраняет результат submit, опуская только DTO-поля,
## которые _score не читает, чтобы не копировать глубокие деревья для каждого кандидата.
static func _run_for_ai(prepared: Prepared) -> ForecastSimulation:
	return _run_prepared(prepared, true)


static func _run_prepared(prepared: Prepared, for_ai: bool) -> ForecastSimulation:
	if prepared == null or prepared.consumed: return rejected(&"preview/request_consumed")
	prepared.consumed = true
	if prepared.reason != &"": return _reject_prepared(prepared, prepared.reason)
	if prepared.command == null or prepared.command.get_script() not in [TrogScavengeCommand, CannibalizeCommand, AttackCommand, UseHealingItemCommand, UseSummoningItemCommand, MoveCommand, RaiseCorpseCommand, GuardCommand, RaiseShieldsCommand, RestoreArmorCommand, CollapsePhaseCommand, ElementalCastCommand, ClassV09SupportCommand, ClassV09EffectCommand, MageCastCommand, PlayMageCardCommand, MageDeckChangeCommand, ConfirmMageMulliganCommand, BleedingTurnCommand]: return _reject_prepared(prepared, &"preview/unsupported_command")
	if prepared.snapshot == null or prepared.context == null or prepared.queue == null or prepared.context.get_script() != ActionContext or prepared.queue.get_script() != ActionQueue: return _reject_prepared(prepared, &"preview/context_copy_failed")
	var state_copy := prepared.cloned_state
	prepared.cloned_state = null
	if state_copy == null:
		var restored := prepared.snapshot.instantiate(prepared.definitions)
		if restored.code != ItemSnapshotResult.Code.OK: return _reject_prepared(prepared, StringName(restored.reason))
		state_copy = restored.state
	var context_copy := prepared.context
	context_copy._state = state_copy
	var queue_copy := prepared.queue
	var command := prepared.command
	var rng_copy := context_copy.get_rng()
	var result := ForecastSimulation.new()
	var is_move: bool = command.get_script() == MoveCommand
	var item_use: bool = command.get_script() in [UseHealingItemCommand, UseSummoningItemCommand]
	var raise_corpse: bool = command.get_script() in [RaiseCorpseCommand, CannibalizeCommand, TrogScavengeCommand]
	var mage_summon: bool = command is MageCastCommand and AbilityDefinition.is_cell_spell((command as MageCastCommand).spell_id)
	if mage_summon and (command as MageCastCommand).spell_id == &"mage.test_raise": raise_corpse = true
	if command is PlayMageCardCommand:
		var card: Dictionary = state_copy.deck.card(command.card_instance_id)
		mage_summon = card.get("type_id") in ["card.summon","card.raise"]
		raise_corpse = card.get("type_id") == "card.raise"
	var omit_ai_details: bool = for_ai and command.get_script() in [AttackCommand, MoveCommand,
		GuardCommand, RaiseShieldsCommand, ClassV09SupportCommand, ClassV09EffectCommand]
	result.units_before = unit_values(state_copy.get_board(), state_copy, item_use or raise_corpse or mage_summon)
	if raise_corpse: result.corpses_before = corpse_values(state_copy)
	if not omit_ai_details:
		result.snapshot_before = prepared.snapshot.to_dict()
		result.admission_before = SummonAdmission.values(context_copy)
	var actor_id: int = 0
	var item_id: int = 0
	if command is UseHealingItemCommand:
		actor_id = (command as UseHealingItemCommand)._actor_id
		item_id = (command as UseHealingItemCommand)._item_id
	elif command is UseSummoningItemCommand:
		actor_id = (command as UseSummoningItemCommand)._actor_id
		item_id = (command as UseSummoningItemCommand)._item_id
	var item_before := _item_values(state_copy, actor_id, item_id)
	var receipt := queue_copy.submit(command, context_copy)
	result.status = receipt.status
	result.reason = receipt.reason
	result.events = receipt.get_events()
	if not omit_ai_details:
		result.steps = receipt.get_steps()
		result.rng_after = rng_copy.to_dict().duplicate(true)
		result.counters_after = context_copy.simulation_counters()
		result.admission_after = SummonAdmission.values(context_copy)
	var after_capture := ItemSimulationSnapshot.capture(state_copy, [])
	if after_capture.code == ItemSnapshotResult.Code.OK:
		if not omit_ai_details: result.snapshot_after = after_capture.snapshot.to_dict()
	elif result.status == ActionReceipt.APPLIED or (is_move and result.status == ActionReceipt.INTERRUPTED):
		result.status = ActionReceipt.FAULTED
		result.reason = &"preview/result_snapshot_failed"
	# FAULTED сохраняет prefix в снимках/журнале, но не выдаёт готовые полосы/помощника.
	if result.status == ActionReceipt.APPLIED or (is_move and result.status == ActionReceipt.INTERRUPTED):
		result.units_after = unit_values(state_copy.get_board(), state_copy, item_use or raise_corpse or mage_summon)
		if raise_corpse: result.corpses_after = corpse_values(state_copy)
		if not item_before.is_empty():
			result.items[item_id] = {"actor_id": actor_id, "before": item_before, "after": _item_values(state_copy, actor_id, item_id)}
	close(state_copy)
	return result

static func corpse_values(state: ItemSimulationState) -> Dictionary:
	var result: Dictionary = {}
	if state == null or state.environment == null: return result
	for corpse: Dictionary in state.environment.corpses:
		result[corpse["id"]] = corpse.duplicate(true)
	return result

static func _item_values(state: ItemSimulationState, actor_id: int, item_id: int) -> Dictionary:
	var owner := state.get_owner(actor_id)
	var item: ItemInstance = owner._items.get(item_id) if owner != null else null
	return {"charges": item.get_charges_left()} if item != null else {}

static func unit_values(board: BattleBoard, state: ItemSimulationState = null, include_identity: bool = false) -> Dictionary:
	var result: Dictionary = {}
	for unit in board.get_all_units():
		result[unit.id] = {"hp": unit.vitals.get_hp(), "hp_max": unit.get_stat(StatTypes.StatType.HP_MAX), "balance": unit.vitals.get_balance(), "balance_max": unit.vitals.get_balance_max(), "cell": unit.cell, "alive": unit.is_alive(), "main": unit.action_resources.get_main_left() if unit.action_resources != null else 0, "bonus": unit.action_resources.get_bonus_left() if unit.action_resources != null else 0, "move": unit.move_points_left, "guard_stance": unit.guard_stance}
		if include_identity:
			result[unit.id].merge({"id": unit.id, "name": unit.debug_name, "owner_unit_id": state.summon_owner_id(unit.id), "pending": state.is_summon_pending(unit.id), "summoned": state.is_summon(unit.id), "mage_summon": state.is_mage_summon(unit.id)})
		if unit.armor != null:
			result[unit.id]["armor_state"] = unit.armor.to_dict()
			var armor := ArmorRuntime.totals(ArmorRuntime.capture(state.get_owner(unit.id))) if state != null else {}
			if not armor.is_empty():
				result[unit.id]["armor_current"] = armor["current"]
				result[unit.id]["armor_max"] = armor["maximum"]
		if unit.bleeding != null:
			result[unit.id]["bleeding"] = unit.bleeding.to_dict()
		if unit.combat_perks != null:
			result[unit.id]["combat_perks"] = unit.combat_perks.to_dict()
		if unit.armor != null and not unit.armor.raised_shield.is_empty():
			result[unit.id]["raised_shield"] = unit.armor.raised_shield.duplicate(true)
		if unit.elemental != null:
			result[unit.id]["elemental"] = unit.elemental.to_dict()
		if unit.control != null:
			result[unit.id]["control"] = unit.control.to_dict()
			result[unit.id]["balance_max"] = ControlRules.balance_maximum(unit, unit.get_stat(StatTypes.StatType.BALANCE_MAX))
		result[unit.id].merge(ActionPresentationState.capture_v09_view(state, unit))
	return result

static func close(state: ItemSimulationState) -> void:
	for inventory in state.get_inventories(): inventory.close()
	for equipment in state.get_equipment_facades(): equipment.close()
	for owner in state.get_owners(): owner.close()
	state.get_board().resize(0, 0)
