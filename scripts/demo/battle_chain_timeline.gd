extends RefCounted
class_name BattleChainTimeline

## Общие часы Tween для связанных контактов: after остаются последовательными,
## но возврат предыдущего тела уже не задерживает получение следующего импульса.
var _board: BattleDemoBoard
var _clips: Array[Dictionary] = []
var _cues: Array[Dictionary] = []
var _cue_index: int = 0
var _started: Callable
var _completed: Callable
var duration: float = 0.0
var _cancelled: bool = false
var _strike: Dictionary = {}
var _attack_started: bool = false
var _skin_contact: float = 0.0
var _skin_end: float = 0.0

func has_attack() -> bool:
	return not _strike.is_empty()

func cancel() -> void:
	_cancelled = true

static func _event(frame: Dictionary, single_push: bool = false) -> Dictionary:
	if frame.step.get("status") != &"APPLIED": return {}
	var found: Dictionary = {}
	for event: Dictionary in frame.events:
		if event.kind in [&"collision", &"push_blocked", &"moved", &"fell"]:
			if not found.is_empty(): return {}
			found = event
		elif event.kind not in [&"damaged", &"healed", &"armor_changed", &"hit_resolved", &"died", &"control_changed"]:
			return {}
	if found.is_empty(): return {}
	if found.kind == &"collision" and frame.step.kind != &"push_chain" and not (single_push and frame.step.kind == &"push"): return {}
	if found.kind != &"collision" and frame.step.kind != &"push": return {}
	for event: Dictionary in frame.events:
		if event.root_id != found.root_id or event.command_seq != found.command_seq: return {}
		if event == found: continue
		if found.kind == &"collision":
			if event.get("source", {}).get("kind") != &"collision" or event.target_unit_id not in [found.target_unit_id, found.blocker_unit_id]: return {}
	# Последний вылет за край завершает цепь, но не задерживается возвратом соседа.
	if found.kind == &"fell":
		for event: Dictionary in frame.events:
			if event.kind not in [&"fell", &"damaged", &"died"]: return {}
			if event.kind != &"fell" and (event.get("source", {}).get("kind") != &"fall" or event.target_unit_id != found.target_unit_id): return {}
	if found.kind == &"moved":
		if found.get("movement_kind") != &"push": return {}
		var vanished := _vanishes(frame, found)
		for event: Dictionary in frame.events:
			if event.kind in [&"moved", &"control_changed"]: continue
			if not vanished or event.kind not in [&"damaged", &"died"]: return {}
			if event.get("source", {}).get("kind") != &"fall" or event.target_unit_id != found.target_unit_id: return {}
	return found

static func _vanishes(frame: Dictionary, event: Dictionary) -> bool:
	if event.kind == &"fell": return true
	if event.kind != &"moved": return false
	# Внутри карты тот же PushCommand публикует moved+died, без отдельного fell.
	# Группируем лишь подтверждённую гибель в месте этого сдвига.
	for result: Dictionary in frame.events:
		if result.kind == &"died" and result.target_unit_id == event.target_unit_id:
			var source: Dictionary = result.get("source", {})
			if source.get("kind") == &"fall" and source.get("origin_cell") == event.to_cell: return true
	return false

static func collect(frames: Array[Dictionary], first: int) -> Array[Dictionary]:
	var group: Array[Dictionary] = []
	var previous := _event(frames[first])
	if previous.get("kind") != &"collision": return group
	group.append({"index": first, "frame": frames[first], "event": previous})
	var pending: Array[Dictionary] = []
	for index: int in range(first + 1, frames.size()):
		var frame: Dictionary = frames[index]
		var prior: Dictionary = frames[index - 1]
		if int(frame.step.command_seq) != int(prior.step.command_seq) + 1: break
		if frame.events.is_empty():
			if frame.step.kind != &"push_chain" or frame.step.status != &"APPLIED" or frame.after != prior.after: break
			pending.append({"index": index, "frame": frame, "event": {}})
			continue
		var event := _event(frame)
		if event.is_empty() or event.root_id != previous.root_id or event.actor_unit_id != previous.actor_unit_id: break
		if event.target_unit_id != previous.blocker_unit_id or event.from_cell != previous.attempted_cell: break
		var destination: Vector2i = event.get("to_cell", event.get("attempted_cell", event.from_cell))
		if destination - event.from_cell != previous.attempted_cell - previous.from_cell: break
		group.append_array(pending)
		pending.clear()
		group.append({"index": index, "frame": frame, "event": event})
		if event.kind != &"collision": break
		previous = event
	if group.size() <= 1: group.clear()
	return group

## Только уже исполненное обязательное поддерево того же попадания. Пустые
## markers не доказывают связь сами по себе: нужны пробой и пространственный итог.
static func collect_from_hit(frames: Array[Dictionary], first: int, strike: Dictionary) -> Array[Dictionary]:
	var group: Array[Dictionary] = []
	if strike.is_empty() or first + 2 >= frames.size(): return group
	var hit: Dictionary = frames[first]
	if hit.step.get("kind") != &"attack_hit" or hit.step.get("status") != &"APPLIED": return group
	var root_id := int(strike.root_id)
	var actor_id := int(strike.actor_unit_id)
	var target_id := int(strike.target_unit_id)
	if hit.events.is_empty() or int(hit.step.command_seq) != int(strike.command_seq) + 1 or int(hit.step.get("parent_event_seq", 0)) != 0: return []
	for event: Dictionary in hit.events:
		if int(event.get("root_id", -1)) != root_id or int(event.get("command_seq", -1)) != int(hit.step.command_seq): return []
		if int(event.get("actor_unit_id", -1)) != actor_id or int(event.get("target_unit_id", -1)) != target_id: return []
		if event.get("kind") not in [&"damaged", &"healed", &"armor_changed", &"hit_resolved", &"shield_changed", &"raised_shield_used"]: return []
		if event.has("source") and event.source.get("kind") != &"attack": return []
	group.append({"index": first, "frame": hit, "event": {}, "strike": strike.duplicate(true)})
	var balance_target := target_id
	var chain_marked := false
	for index: int in range(first + 1, frames.size()):
		var frame: Dictionary = frames[index]
		var previous: Dictionary = frames[index - 1]
		if frame.step.get("status") != &"APPLIED" or int(frame.step.get("command_seq", -1)) != int(previous.step.command_seq) + 1 or int(frame.step.get("parent_event_seq", 0)) != 0: return []
		for event: Dictionary in frame.events:
			if int(event.get("root_id", -1)) != root_id or int(event.get("command_seq", -1)) != int(frame.step.command_seq) or int(event.get("actor_unit_id", -1)) != actor_id: return []
		if index == first + 1:
			if frame.step.get("kind") != &"balance" or not _balance_prefix(frame.events, target_id, false): return []
		elif frame.events.is_empty():
			if chain_marked or frame.step.get("kind") != &"push" or frame.after != previous.after: return []
			chain_marked = true
		elif frame.step.get("kind") == &"push_chain" and frame.events.any(func(e: Dictionary) -> bool: return e.get("kind") == &"chain_link"):
			if not chain_marked: return []
			var link: Dictionary = frame.events.back()
			if link.get("kind") != &"chain_link" or int(link.get("from_unit_id", -1)) != balance_target: return []
			balance_target = int(link.target_unit_id)
			if not _balance_prefix(frame.events, balance_target, true): return []
		else:
			var spatial := _event(frame, true)
			if spatial.is_empty() or int(spatial.target_unit_id) != target_id or spatial.from_cell != strike.target_cell: return []
			var destination: Vector2i = spatial.get("to_cell", spatial.get("attempted_cell", spatial.from_cell))
			if destination - spatial.from_cell != PushResolver.compute_push_direction(strike.actor_cell, strike.target_cell): return []
			var chain := collect(frames, index)
			if chain.is_empty(): group.append({"index": index, "frame": frame, "event": spatial})
			else: group.append_array(chain)
			return group
		group.append({"index": index, "frame": frame, "event": {}})
	return []

static func _balance_prefix(events: Array, target_id: int, link: bool) -> bool:
	var confirmed := false
	for event: Dictionary in events:
		if int(event.get("target_unit_id", -1)) != target_id: return false
		if event.get("kind") not in [&"balance_changed", &"balance_broken", &"chain_link"]: return false
		if event.kind == &"chain_link" and not link: return false
		if event.kind == (&"chain_link" if link else &"balance_broken"): confirmed = true
	return confirmed

func animate(board: BattleDemoBoard, group: Array[Dictionary], started: Callable, completed: Callable) -> Tween:
	_board = board
	_started = started
	_completed = completed
	var cursor := 0.0
	var incoming := Vector2.ZERO
	_strike = group[0].get("strike", {})
	if has_attack():
		var remaining := board._resume_skin_shot(_strike)
		_skin_contact = board._defender_buff_elapsed
		_skin_end = _skin_contact + remaining if remaining > 0.0 else 0.0
		duration = maxf(BattleDemoBoard.STRIKE_RECOVERY_SECONDS, remaining)
	for item: Dictionary in group:
		var event: Dictionary = item.event
		_cues.append({"time": cursor, "kind": &"start", "index": item.index})
		if item.has("strike"):
			_cues.append({"time": cursor, "kind": &"attack_contact", "events": item.frame.events})
		if not event.is_empty():
			var moving: bool = event.kind in [&"moved", &"fell"]
			var vanish := _vanishes(item.frame, event)
			var falling: bool = vanish or (moving and board._is_presentation_drop(event.from_cell, event.to_cell))
			var motion_seconds := BattleFieldPresentation.FALL_SECONDS + (0.0 if vanish else BattleFieldPresentation.LAND_SECONDS) if falling else BattleDemoBoard.FORCED_MOVE_SEGMENT_SECONDS
			var death_seconds := BattleDemoBoard.OBSTACLE_HOLD_SECONDS
			var end := cursor + (motion_seconds if moving else BattleDemoBoard.OBSTACLE_APPROACH_SECONDS + death_seconds)
			_clips.append({"event": event, "events": item.frame.events, "start": cursor, "end": end, "death_seconds": death_seconds, "incoming": incoming, "falling": falling, "vanish": vanish})
			if not moving:
				_cues.append({"time": cursor + BattleDemoBoard.OBSTACLE_APPROACH_SECONDS, "kind": &"contact", "event": event, "events": item.contact_events if not item.get("contact_events", []).is_empty() else item.frame.events})
				duration = maxf(duration, end + BattleDemoBoard.OBSTACLE_RECOVERY_SECONDS)
			incoming = board._obstacle_direction(event) * 10.0 if event.kind == &"collision" else Vector2.ZERO
			cursor = end
		_cues.append({"time": cursor, "kind": &"finish", "index": item.index})
	duration = maxf(duration, cursor)
	_advance(0.0)
	var tween := board.create_tween()
	tween.tween_method(_advance, 0.0, duration, duration)
	return tween

func _advance(time: float) -> void:
	if _cancelled: return
	while _cue_index < _cues.size() and float(_cues[_cue_index].time) <= time + 0.000001:
		var cue: Dictionary = _cues[_cue_index]
		_pose(float(cue.time))
		_cue_index += 1
		match cue.kind:
			&"start": _started.call(int(cue.index))
			&"attack_contact":
				_attack_started = true
				_board._begin_strike_contact(cue.events, _strike)
			&"contact":
				_board._obstacle_impact(cue.event)
				_board._show_contact_result(cue.events)
			&"finish": _completed.call(int(cue.index))
		if _cancelled: return
	_pose(time)
	# Все нулевые after уже опубликованы: cue прикрытия должен пережить их очистку.
	if _attack_started and time < BattleDemoBoard.STRIKE_RECOVERY_SECONDS:
		_board._restore_strike_cues(_strike)

static func _decay(time: float, end: float) -> float:
	var p := clampf((time - end) / BattleDemoBoard.OBSTACLE_RECOVERY_SECONDS, 0.0, 1.0)
	return cos(p * TAU) * pow(1.0 - p, 2.0)

func _pose(time: float) -> void:
	if _attack_started:
		# Сдвиг/контакт владеет жертвой: обычная отдача не перетирает её путь.
		_board._strike_return(time / BattleDemoBoard.STRIKE_RECOVERY_SECONDS, _strike)
		_board._face_strike_target(_strike)
		if _skin_end > 0.0:
			_board._defender_buff_visual = _board._presentation_visual(int(_strike.actor_unit_id)) as BattleDefenderIdleVisual
			_board._sample_defender_buff(minf(_skin_contact + time, _skin_end))
	var offsets: Dictionary = {}
	for clip: Dictionary in _clips:
		if time < float(clip.start): break
		var event: Dictionary = clip.event
		var id := int(event.target_unit_id)
		if event.kind in [&"moved", &"fell"]:
			if clip.falling:
				var fall_progress := clampf((time - float(clip.start)) / BattleFieldPresentation.FALL_SECONDS, 0.0, 1.0)
				_board._field_presentation.sample_fall(fall_progress, _board, id, event.from_cell, event.get("to_cell", event.get("attempted_cell")), clip.vanish)
				if not clip.vanish and fall_progress >= 1.0:
					_board._field_presentation.sample_land(clampf((time - float(clip.start) - BattleFieldPresentation.FALL_SECONDS) / BattleFieldPresentation.LAND_SECONDS, 0.0, 1.0), _board, id)
				offsets[id] = (clip.incoming as Vector2) * (1.0 - fall_progress)
				continue
			var p := clampf((time - float(clip.start)) / BattleDemoBoard.FORCED_MOVE_SEGMENT_SECONDS, 0.0, 1.0)
			var eased := BattleDemoBoard.push_slide_distance(p)
			_board._presentation_slide(p, id, event.from_cell, event.to_cell)
			offsets[id] = (clip.incoming as Vector2) * (1.0 - eased)
			continue
		var direction := _board._obstacle_direction(event)
		var contact := float(clip.start) + BattleDemoBoard.OBSTACLE_APPROACH_SECONDS
		var approach := clampf((time - float(clip.start)) / BattleDemoBoard.OBSTACLE_APPROACH_SECONDS, 0.0, 1.0)
		var amount := _decay(time, contact + BattleDemoBoard.OBSTACLE_HOLD_SECONDS)
		# Более позднее звено владеет позой своего тела: хвост предыдущей пары
		# не перетирает новый разгон и не сбрасывает полученные 10 px в ноль.
		offsets[id] = (clip.incoming as Vector2).lerp(direction * 28.0, pow(approach, 3.0)) if time < contact else direction * 28.0 * amount
		if event.kind == &"collision" and time >= contact:
			offsets[int(event.blocker_unit_id)] = direction * 10.0 * amount
	for id: int in offsets:
		_board._set_action_offset(id, offsets[id] if _board._obstacle_participant_alive(id) else Vector2.ZERO)
