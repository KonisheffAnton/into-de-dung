extends RefCounted
class_name BattleAIIntent

## Неизменяемое по смыслу решение: исполнитель повторно проверяет его на свежем контексте.
## Намерение не хранит UnitState, чтобы решение не удерживало устаревший runtime-объект.

enum Kind {
	WAIT,
	MOVE,
	ATTACK,
	SUMMON,
	GUARD,
	RAISE_SHIELDS,
	CANNIBALIZE,
	CLASS_ACTION,
	TROG_SCAVENGE,
}

var kind: Kind = Kind.WAIT
var actor_id: int = UnitId.NONE
var target_id: int = UnitId.NONE
var attack_definition_id: StringName = &"demo_strike"
var item_id: int = 0
var corpse_id: int = 0
var cell: Vector2i = Vector2i.ZERO
var path: Array[Vector2i] = []
var reaction_mode: int = CombatPerksState.Mode.NONE
var ability_id: StringName = &""
var target_ids: Array[int] = []


static func from_utility(actor: UnitState, action: AIAction, utility_path: Array[Vector2i] = []) -> BattleAIIntent:
	var result := BattleAIIntent.new()
	if actor == null or action == null:
		return result
	result.actor_id = actor.id
	match action.action_type:
		AIAction.Type.MOVE:
			if utility_path.size() >= 2 and utility_path[0] == actor.cell and utility_path[utility_path.size() - 1] == action.final_cell:
				result.kind = Kind.MOVE
				result.path = utility_path.duplicate()
		AIAction.Type.MOVE_AND_ATTACK:
			if action.target == null or not action.target.is_alive():
				return result
			if actor.cell == action.final_cell:
				result.kind = Kind.ATTACK
				result.target_id = action.target.id
			elif utility_path.size() >= 2 and utility_path[0] == actor.cell and utility_path[utility_path.size() - 1] == action.final_cell:
				result.kind = Kind.MOVE
				result.path = utility_path.duplicate()
	return result

func get_ability_definition(context: ActionContext) -> AbilityDefinition:
	if context == null: return null
	if kind == Kind.CLASS_ACTION:
		var command: Command = BattleV09Actions.command(context, actor_id, ability_id, target_ids, path)
		return command.get_ability_definition(context) if command != null else null
	if kind == Kind.ATTACK:
		var rules := context.get_attack_rules()
		var definition := rules.get_definition(attack_definition_id) if rules != null else null
		return definition.get_ability_definition() if definition != null else null
	if kind == Kind.MOVE: return MoveCommand.new().get_ability_definition(context)
	if kind == Kind.GUARD: return GuardCommand.new(actor_id, context.get_revision(), reaction_mode, target_id).get_ability_definition(context)
	if kind == Kind.RAISE_SHIELDS: return RaiseShieldsCommand.definition()
	if kind == Kind.CANNIBALIZE: return CannibalizeCommand.new(actor_id, corpse_id, context.get_revision()).get_ability_definition(context)
	if kind == Kind.TROG_SCAVENGE: return TrogScavengeCommand.new(actor_id, ability_id, context.get_revision()).get_ability_definition(context)
	if kind == Kind.SUMMON: return UseSummoningItemCommand.new(actor_id, item_id, cell, context.get_revision()).get_ability_definition(context)
	return null
