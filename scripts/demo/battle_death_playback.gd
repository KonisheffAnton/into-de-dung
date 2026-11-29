class_name BattleDeathPlayback
extends RefCounted

## Посмертный рисунок живёт отдельно от очереди кадров и не владеет runtime.
var records: Dictionary[int, Dictionary] = {}
var speed: float = 1.0

func start(board: BattleDemoBoard, id: int) -> void:
	if records.has(id): return
	var visual := board._presentation_visual(id)
	if visual == null: return
	records[id] = {"elapsed": 0.0, "duration": board._death_seconds(id),
		"visual": weakref(visual), "dead": visual.unit != null and not visual.unit.alive,
		"corpse": board._fresh_corpse_units.has(id), "settled": false}
	restore(board, id)

func clear() -> void:
	records.clear()

func finish_packet() -> void:
	for record: Dictionary in records.values(): record.settled = true

func _remove(board: BattleDemoBoard, id: int) -> void:
	records.erase(id)
	board._field_presentation.poses.erase(id)

func advance(board: BattleDemoBoard, delta: float) -> void:
	var completed := false
	for id: int in records.keys():
		var record: Dictionary = records[id]
		record.elapsed = minf(float(record.duration), float(record.elapsed) + delta * speed * AnimationTiming.SPEED)
		restore(board, id)
		# Короткая смерть может закончиться раньше восстановления стрелка.
		# До environment_death/final держим тот же последний кадр, без пустого промежутка.
		if float(record.elapsed) >= float(record.duration) and (bool(record.corpse) or bool(record.settled)):
			_remove(board, id)
			completed = true
	if completed: board._rebuild_visuals(true)

func reconcile(board: BattleDemoBoard) -> void:
	for id: int in records.keys():
		var record: Dictionary = records[id]
		var found := false
		for row: Dictionary in board._view_units:
			if int(row.unit.id) != id: continue
			found = true
			# Возвращение к жизни отменяет старую смерть даже при том же unit_id.
			if bool(record.dead) and row.unit.alive:
				_remove(board, id)
			elif not row.unit.alive:
				record.dead = true
			break
		if not found:
			_remove(board, id)
			continue
		if not records.has(id): continue
		var fresh := board._fresh_corpse_units.has(id)
		# Потребление/поднятие и переход в кости не оставляют анимированный призрак.
		if bool(record.corpse) and not fresh: _remove(board, id)
		elif fresh: record.corpse = true

func restore(board: BattleDemoBoard, id: int) -> void:
	if not records.has(id): return
	var record: Dictionary = records[id]
	var visual := board._presentation_visual(id)
	if visual == null: return
	if (record.visual as WeakRef).get_ref() != visual:
		_remove(board, id)
		return
	visual.set_corpse_pose(true)
	if visual is BattleManagedUnitVisual: (visual as BattleManagedUnitVisual).ambient_animation_paused = true
	var progress := clampf(float(record.elapsed) / maxf(0.001, float(record.duration)), 0.0, 1.0)
	board._field_presentation.sample_death(progress, board, id)
	visual.sync_scene_art()
