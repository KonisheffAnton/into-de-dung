extends Command
class_name RestoreArmorCommand

var _target_id: int
var _volume: Variant
var _expected_revision: int
var _source: DamageSource

func _init(target_id: int = 0, volume: Variant = 20, expected_revision: int = 0, source: DamageSource = null) -> void:
	_target_id = target_id; _volume = volume; _expected_revision = expected_revision
	_source = source.copy() if source != null else DamageSource.new(&"item", 0, Vector2i.ZERO, target_id, target_id)

func get_kind() -> StringName: return &"restore_armor"
func copy_for_queue() -> Command: return RestoreArmorCommand.new(_target_id, _volume, _expected_revision, _source)
func validate(context: ActionContext) -> StringName: return _prepare(context).get("reason", &"")

func _prepare(context: ActionContext) -> Dictionary:
	if context == null or context.get_state() == null or _source == null or _source.validate(context) != &"": return {"reason": &"armor/invalid_restore"}
	if context.get_revision() != _expected_revision: return {"reason": &"armor/stale_revision"}
	var unit := context.get_state().get_board().get_unit_by_id(_target_id)
	if unit == null or not unit.is_alive() or unit.armor == null or unit.action_resources == null: return {"reason": &"armor/capability_required"}
	# Классовый ремонт проверяет выбранный приём и его откат отдельной командой.
	if unit.rules_version == 9 and unit.combat_perks != null and not unit.combat_perks.class_v09.is_empty(): return {"reason": &"balance/legacy_ability"}
	var control_reason := ControlRules.action_reason(unit)
	if control_reason != &"": return {"reason": control_reason}
	var rules := context.get_move_rules()
	if rules == null or rules.validate() != &"" or not rules.allows(unit.id): return {"reason": &"armor/not_admitted"}
	# Цена этой способности фиксирована: частичное восстановление не даёт скидку.
	var cost := 1
	if unit.action_resources.get_main_left() < cost: return {"reason": &"attack/insufficient_main"}
	var guard := SpatialRules.capture_guard(context, [unit], [unit.cell], {})
	if guard == null: return {"reason": &"armor/invalid_restore"}
	var persistent := false
	for perk: Dictionary in unit.armor.perks:
		if perk.get("kind") == "persistent_armor" and perk.get("source") in ["*", String(_source.kind)]: persistent = true
	var recovery_volume: Variant = _volume
	if CombatAmount.valid(_volume): recovery_volume = WarriorKit.recovery_amount(unit, float(_volume))
	var repair_view: Dictionary = guard.values["participants"][unit.id]["armor"].duplicate(true)
	var plan := BalanceV09ArmorRuntime.repair(repair_view, recovery_volume, String(_source.kind)) if unit.rules_version == 9 else ArmorRecovery.restore(repair_view, recovery_volume, String(_source.kind), persistent)
	if plan.get("reason", &"") != &"": return plan
	return {"reason": &"", "guard": guard, "plan": plan, "unit": unit, "cost": cost}

func execute(context: ActionContext) -> CommandStepResult:
	var prepared := _prepare(context)
	if prepared["reason"] != &"": return CommandStepResult.faulted(prepared["reason"])
	var unit: UnitState = prepared["unit"]
	var guard: SpatialRules.Guard = prepared["guard"]
	var plan: Dictionary = prepared["plan"]
	var step := CommandStepResult.faulted(&"armor/invalid_restore")
	if prepared["cost"] > 0 and not unit.action_resources.try_spend_main(prepared["cost"]): return step
	guard = guard.debit(unit.id, prepared["cost"], 0.0)
	step = ArmorRepairExecutor.apply(context, unit, plan, guard, _source)
	step.state_changed = step.state_changed or prepared["cost"] > 0
	return step
