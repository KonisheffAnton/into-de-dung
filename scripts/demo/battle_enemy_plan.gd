extends RefCounted

## Одноразовая подсказка для узла v0.9. Только владелец боя создаёт и сверяет
## свидетель. В фоновую функцию уходят лишь отдельная сессия и ID.
var _freshness: BattleForecastFreshness
var _actor_id: int = UnitId.NONE
var _copy: BattleCoreReactionsSession
var _thread: Thread
var _cancel: Semaphore

func prepare(session: BattleCoreReactionsSession) -> bool:
	if session.phase != BattleTacticalSession.Phase.ENEMY_TURN or not session._available(): return false
	if session._enemy_index < 0 or session._enemy_index >= session._enemy_ids.size(): return false
	if session.board != session.state.get_board() or session.context.get_state() != session.state: return false
	var actor := session.board.get_unit_by_id(session._enemy_ids[session._enemy_index])
	if actor == null or not actor.is_alive() or actor.rules_version != 9 or BattleV09Actions.ids(actor).is_empty(): return false
	if actor.action_resources == null or actor.action_resources.get_main_left() == 0: return false
	if session.state.environment != null and session.state.environment.collapse.get("marked", []).has(actor.cell): return false
	var loadout: Variant = session.actor_loadouts.get(actor.id, {})
	if not loadout is Dictionary or typeof(loadout.get("attack_id", &"demo_strike")) != TYPE_STRING_NAME: return false
	var rng := session.context.get_rng()
	if rng == null or rng.get_script() != CombatRng: return false
	var rng_copy := rng.clone()
	if rng_copy == null or rng_copy == rng or rng_copy.to_dict() != rng.to_dict(): return false
	_freshness = BattleForecastFreshness.capture_for_enemy(session)
	if _freshness == null: return false
	var snapshot := ItemSimulationSnapshot.capture(session.state, session.context.get_unsupported_runtime_ids())
	if snapshot.code != ItemSnapshotResult.Code.OK: return false
	var catalogue := ForecastDefinitionCopy.copy_catalog(session.state)
	if catalogue.reason != &"": return false
	var context := session.context.copy_for_simulation(ItemSimulationState.new(null, [], [], []), rng_copy)
	var queue := session._queue.copy_for_simulation()
	if context == null or queue == null: return false
	# Тот же проверенный клон, что в ForecastSimulation. Новые игровые ID не выделяются.
	var board := CheckedBoardClone.copy_board_unchecked(session.board)
	var state := ItemSimulationSnapshot._build_checked_state(snapshot.snapshot._data, catalogue.definitions, board)
	if state == null: return false
	_actor_id = actor.id
	_copy = BattleCoreReactionsSession.new(false)
	_copy.state = state
	_copy.board = board
	_copy.units = board.get_all_units()
	_copy.context = context
	_copy.context._state = state
	_copy._queue = queue
	_copy.phase = session.phase
	_copy.round_number = session.round_number
	# Варианты классового BT читают у сессии только обычную атаку этого бойца и раунд.
	_copy.actor_loadouts[actor.id] = {"attack_id": loadout.get("attack_id", &"demo_strike")}
	return true

static func _choose(simulation: BattleCoreReactionsSession, actor_id: int, cancel: Semaphore) -> BattleAIIntent:
	var intent := BattleV09BT.choose(simulation, simulation.board.get_unit_by_id(actor_id),
		BattleV09BT.Policy.BALANCED, cancel)
	simulation.close()
	return intent

func start() -> bool:
	if _copy == null: return false
	_thread = Thread.new()
	_cancel = Semaphore.new()
	if _thread.start(_choose.bind(_copy, _actor_id, _cancel)) != OK:
		_thread = null
		discard()
		return false
	_copy = null
	return true

func take(session: BattleCoreReactionsSession) -> BattleAIIntent:
	if _thread == null: return null
	# При ускорении или skip расчёт может ещё идти. Его ждёт исполнитель, а не UI.
	var intent := _thread.wait_to_finish() as BattleAIIntent
	_thread = null
	if intent == null or intent.actor_id != _actor_id or not _freshness.matches(session): return null
	return intent

func discard() -> void:
	if _thread != null:
		# При выходе можно отменить оставшиеся варианты без разрыва текущего submit.
		_cancel.post()
		_thread.wait_to_finish()
		_thread = null
	if _copy != null:
		_copy.close()
		_copy = null
	_freshness = null
