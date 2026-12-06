extends SceneTree

const TrogFixture = preload("res://tests/helpers/trog_fixture.gd")

const UNIT_SCENE: PackedScene = preload("res://scenes/demo/visuals/art_trial_unit.tscn")
const TILE_SCENE: PackedScene = preload("res://scenes/demo/visuals/dungeon_comparison_tile.tscn")
const CAPTURE_SIZE := Vector2i(1280, 900)

var passed: int = 0
var failed: int = 0
var captures: String = "user://trog-presentation-captures"
var viewport: SubViewport
var board: BattleDemoBoard
var player: BattlePresentationPlayer
var row_root: Node2D

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--captures="): captures = argument.trim_prefix("--captures=")
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		printerr("FAIL TROG PRESENTATION: " + label)

func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = CAPTURE_SIZE
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var source: HeroHubState = HeroHubState.create_v09(73192026)
	if source != null and not source.party.is_empty(): source.mage_deck.host_hero_id = source.party[0]
	var started: ExpeditionTransitionResult = ExpeditionTransitions.apply(source, "start") if source != null else ExpeditionTransitionResult.new()
	var profile: HeroHubState = started.profile if started.is_ok() else null
	check(profile != null and profile.expedition != null and profile.expedition.phase == "battle",
		"v0.9 hub transition starts the real expedition battle")
	if profile == null or profile.expedition == null or profile.expedition.phase != "battle":
		await _finish()
		return
	var bundle := HeroHubBattleFactory.create(profile)
	check(not bundle.is_empty(), "real hero hub factory builds the showcase")
	if bundle.is_empty():
		await _finish()
		return
	var session := bundle.session as BattleCoreReactionsSession
	var deployment_ok := session.confirm_mage_deployment()
	var mulligan := session.confirm_mage_mulligan([])
	var combat_started := deployment_ok and mulligan.status == ActionReceipt.APPLIED and session.start_battle()
	check(combat_started, "real deployment and mulligan start combat")
	if not combat_started:
		session.close(); await _finish(); return
	var forms: Array[UnitState] = [null, null, null, null]
	var warrior: UnitState
	var tamed: UnitState
	for unit: UnitState in session.units:
		if TrogKit.owns(unit): forms[TrogKit.tier(unit)] = unit
		elif unit.archetype_id == &"fighter": warrior = unit
		elif TroglodyteKit.owns(unit): tamed = unit
	var forms_complete := true
	for unit: UnitState in forms: forms_complete = forms_complete and unit != null
	check(forms_complete, "factory includes all four Trog forms")
	check(warrior != null and tamed != null, "factory retains Warrior and tamed troglodyte fixtures")
	if not forms_complete or warrior == null or tamed == null:
		session.close()
		await _finish()
		return
	var trog_visuals_are_uniform := true
	for unit: UnitState in forms:
		trog_visuals_are_uniform = trog_visuals_are_uniform and session.unit_visual_classes.get(unit.id, &"") == TrogKit.ID
	check(trog_visuals_are_uniform, "all Trog entities share the sick_hobgoblin visual class")

	board = BattleDemoBoard.new()
	board.position = Vector2.ZERO
	board.size = Vector2(CAPTURE_SIZE)
	board.session = session
	board.unit_visual_scene = UNIT_SCENE
	board.tile_visual_scene = TILE_SCENE
	viewport.add_child(board)
	board.refresh()
	await process_frame
	for tier: int in range(4):
		var unit := forms[tier]
		var visual := board._presentation_visual(unit.id) as BattleCharacterSkinVisual
		check(visual != null and visual.skin_definition != null and visual.skin_definition.id == TrogKit.FORMS[tier],
			"factory form %d resolves its per-unit skin" % tier)
		if visual != null and visual.skin_definition != null:
			var source_seconds := {&"idle": 2.739, &"idle_secondary": 2.739, &"buff": 3.256, &"death": 3.420}
			for clip: StringName in source_seconds:
				check(is_equal_approx(visual.skin_definition.clip_duration(clip), float(source_seconds[clip]) / 0.85),
					"tier %d %s plays at 85 percent of the original speed" % [tier, clip])
		var snapshot := ActionPresentationState.capture(session.state)
		check(StringName(snapshot.units[unit.id].archetype_id) == TrogKit.skin_id(unit),
			"ActionPresentationState carries the matching form identity for tier %d" % tier)
	var inspection := BattleInspectionText.build_live(forms[0], session.state, BattleInspectionText.Options.new())
	check(inspection.contains("Копание в костях") and inspection.contains("Копание в трупах")
		and not inspection.contains("5.5"), "live inspection names both actions and reports integer HP")
	var hound_inspection := BattleInspectionText.build_live(forms[3], session.state, BattleInspectionText.Options.new())
	check(hound_inspection.contains("Костяной панцирь") and hound_inspection.contains("13 брони"),
		"hound inspection explains the shell and repair action")
	await _capture("trog-field-4x3.png")
	var tile_4x3 := board.grid_config.tile_size
	check(board.set_shallow_projection(true), "switch to the 2:1 projection")
	var tile_2x1 := board.grid_config.tile_size
	check(is_equal_approx(tile_4x3.x / tile_4x3.y, 4.0 / 3.0)
		and is_equal_approx(tile_2x1.x / tile_2x1.y, 2.0), "projection switch uses the expected 4:3 and 2:1 tile ratios")
	await process_frame
	for unit: UnitState in forms:
		var visual := board._presentation_visual(unit.id) as BattleCharacterSkinVisual
		check(visual != null and visual.skin_definition.id == TrogKit.FORMS[TrogKit.tier(unit)],
			"2:1 projection keeps Trog skin %s" % TrogKit.name_for_tier(TrogKit.tier(unit)))
	await _capture("trog-field-2x1.png")
	check(board.set_shallow_projection(false), "switch back to the 4:3 projection")
	await process_frame
	for unit: UnitState in forms:
		var visual := board._presentation_visual(unit.id) as BattleCharacterSkinVisual
		check(visual != null and visual.skin_definition.id == TrogKit.FORMS[TrogKit.tier(unit)],
			"4:3 return keeps Trog skin %s" % TrogKit.name_for_tier(TrogKit.tier(unit)))
	check(board.grid_config.tile_size == tile_4x3, "switching back restores the original 4:3 geometry")

	await _capture_comparison_row(forms, warrior, tamed)
	board.visible = true
	var base := forms[0]
	var target := forms[1]
	# Проверяем маршрутизацию снаряда по tier: у основы камень, у последующих форм ближний удар.
	board._capture_board_view(session.board)
	board.show_presentation_state(ActionPresentationState.capture(session.state))
	var stone_event := _synthetic_strike(base, target)
	var stone_tween := board.animate_presentation_frame([stone_event], {"kind": &"attack", "status": "APPLIED"})
	var stone_projectile := _find_projectile()
	check(stone_projectile != null and stone_projectile._stone_mode, "base Trog attack launches the dedicated stone visual")
	stone_tween.kill()
	board.clear_presentation_effects()
	var melee_event := _synthetic_strike(target, base)
	var melee_tween := board.animate_presentation_frame([melee_event], {"kind": &"attack", "status": "APPLIED"})
	check(_find_projectile() == null, "upgraded Trog attack remains a melee presentation")
	melee_tween.kill()
	board.clear_presentation_effects()

	# Свежая запись bones нужна только для реального командного среза; position не перемещается.
	var corpse := TrogFixture.remains(session, base.cell, true)
	check(not corpse.is_empty(), "same-cell bone remains fixture is valid")
	if corpse.is_empty():
		session.close(); await _finish(); return
	base.action_resources._set_for_refill(1, 0)
	var before := ActionPresentationState.capture(session.state)
	session._queue.capture_presentation = true
	var receipt := session._queue.submit(TrogScavengeCommand.new(base.id, TrogKit.DIG_BONES, session.context.get_revision()), session.context)
	var after := ActionPresentationState.capture(session.state)
	var rng_after_command := session.context.get_rng().to_dict().duplicate(true)
	var counters_after_command := session.context.simulation_counters()
	check(receipt.status == ActionReceipt.APPLIED and not receipt.get_presentation_frames().is_empty(),
		"real TrogScavengeCommand publishes its presentation frame")
	check(TrogKit.tier(base) == 1 and before.units[base.id].archetype_id == "sick_hobgoblin"
		and after.units[base.id].archetype_id == "trog_club", "before and after snapshots retain the transforming unit's form")
	var scavenge_frame: Dictionary = {}
	for frame: Dictionary in receipt.get_presentation_frames():
		if frame.get("step", {}).get("kind") == &"trog_scavenge": scavenge_frame = frame; break
	check(not scavenge_frame.is_empty() and not board._matching_trog_scavenge(scavenge_frame.get("events", []), scavenge_frame.get("step", {})).is_empty(),
		"matching applied event routes the old form's authored digging clip")
	player = BattlePresentationPlayer.new()
	board.add_child(player)
	player.play(board, before, receipt.get_presentation_frames(), after)
	if player._tween != null: player._tween.pause()
	var old_visual := board._presentation_visual(base.id) as BattleCharacterSkinVisual
	check(old_visual != null and old_visual.skin_definition.id == &"sick_hobgoblin" and old_visual._skin_buff_elapsed >= 0.0,
		"digging buff starts on the old form before after publication")
	if old_visual != null and player._tween != null:
		# Прежний конец клипа больше не должен публиковать новую форму раньше замедленного копания.
		var old_end := 3.256 + 0.002
		player._tween.custom_step(old_end / AnimationTiming.SPEED)
		check(player.active and old_visual.skin_definition.id == &"sick_hobgoblin" and old_visual._skin_buff_elapsed >= 0.0,
			"slower digging keeps its old form beyond the original clip duration")
		player._tween.custom_step((old_visual.buff_duration() - old_end + 0.002) / AnimationTiming.SPEED)
		if player.active: player._tween.pause()
	var new_visual := board._presentation_visual(base.id) as BattleCharacterSkinVisual
	check(new_visual != null and new_visual.skin_definition.id == &"trog_club" and new_visual._skin_buff_elapsed < 0.0,
		"after publication changes the same unit to its new skin")
	for abort_kind: String in ["skip", "cancel"]:
		player.play(board, before, receipt.get_presentation_frames(), after)
		if player._tween != null:
			player._tween.pause()
			player._tween.custom_step(0.1 / AnimationTiming.SPEED)
		var in_flight := board._presentation_visual(base.id) as BattleCharacterSkinVisual
		check(player.active and in_flight != null and in_flight._skin_buff_elapsed >= 0.0, "dig is in flight before " + abort_kind)
		if abort_kind == "skip": player.skip()
		else: player.cancel()
		var stopped := board._presentation_visual(base.id) as BattleCharacterSkinVisual
		check(not player.active and stopped != null and stopped._skin_buff_elapsed < 0.0 and stopped.action_offset == Vector2.ZERO, "mid-dig " + abort_kind + " clears the digging pose")
		board.show_presentation_state(after)
	check(board._impacts.get_children().all(func(item: Node) -> bool: return not item is BattleCannibalismBlood),
		"digging creates no blood effect")
	check(ActionPresentationState.capture(session.state) == after and session.context.get_rng().to_dict() == rng_after_command
		and session.context.simulation_counters() == counters_after_command, "render playback changes no live state, RNG or simulation counters")
	await _capture("trog-scavenge-after.png")
	if is_instance_valid(player): player.cancel()

	# Формы с уже подготовленным снаряжением остаются теми же после смерти.
	for tier: int in [1, 2, 3]:
		var unit := forms[tier]
		check(TrogKit.armor_ready(session.state.get_owner(unit.id)), "tier %d has valid equipped bones armor" % tier)
		var death := session._queue.submit(DeathCommand.new(unit.id, DamageSource.new(&"test", 0, unit.cell)), session.context)
		check(death.status == ActionReceipt.APPLIED, "tier %d receives a real death command" % tier)
	board.refresh()
	await process_frame
	for tier: int in [1, 2, 3]:
		var corpse_visual := board._presentation_visual(forms[tier].id) as BattleCharacterSkinVisual
		check(corpse_visual != null and corpse_visual.skin_definition.id == TrogKit.FORMS[tier]
			and corpse_visual._skin_dying, "death retains the equipped tier %d skin and death clip" % tier)
	await _capture("trog-deaths.png")
	session.close()
	await _finish()

func _synthetic_strike(actor: UnitState, target: UnitState) -> Dictionary:
	return {"kind": &"attacked", "actor_unit_id": actor.id, "target_unit_id": target.id,
		"actor_cell": actor.cell, "target_cell": actor.cell + Vector2i.RIGHT, "command_seq": actor.id,
		"root_id": actor.id, "event_seq": actor.id, "attack_range": actor.get_stat(StatTypes.StatType.ATTACK_RANGE)}

func _find_projectile() -> BattlePresentationProjectile:
	for node: Node in board._ghosts.get_children():
		if node is BattlePresentationProjectile: return node as BattlePresentationProjectile
	return null

func _capture_comparison_row(forms: Array[UnitState], warrior: UnitState, tamed: UnitState) -> void:
	board.visible = false
	var field_size := viewport.size
	viewport.size = Vector2i(1280, 320)
	row_root = Node2D.new()
	viewport.add_child(row_root)
	var entries: Array[Dictionary] = []
	for tier: int in range(4):
		entries.append({"unit": forms[tier], "label": TrogKit.name_for_tier(TrogKit.tier(forms[tier])), "class_id": TrogKit.ID, "skin_id": TrogKit.skin_id(forms[tier])})
	entries.append({"unit": warrior, "label": "Воин", "class_id": &"fighter", "skin_id": CharacterSkinCatalog.resolve_id(&"fighter")})
	entries.append({"unit": tamed, "label": tamed.debug_name, "class_id": TroglodyteKit.ID, "skin_id": CharacterSkinCatalog.resolve_id(TroglodyteKit.ID)})
	var captured := ActionPresentationState.capture(board.session.state)
	var config := IsoGridConfig.new()
	config.tile_size = Vector2(128, 64)
	for index: int in entries.size():
		var center := Vector2(110.0 + index * 205.0, 165.0)
		var tile := TILE_SCENE.instantiate() as BattleTerrainVisual
		row_root.add_child(tile)
		tile.apply_view({"cell": Vector2i.ZERO, "role": BattleDemoIsoVisual.Role.FLOOR,
			"half_steps": 0, "is_void": false, "reachable": false, "enemy_range": false, "burning": false}, config)
		tile.position = center
		tile.scale = Vector2.ONE * 1.5
		var visual := UNIT_SCENE.instantiate() as BattleCharacterSkinVisual
		visual.role = BattleDemoIsoVisual.Role.UNIT
		visual.show_ground_shadow = true
		row_root.add_child(visual)
		var item: Dictionary = entries[index]
		var unit: UnitState = item.unit
		var unit_view := BattleUnitView.capture(unit)
		var statuses: Array[Dictionary] = []
		var values := {"cell": Vector2i(index, 0), "half_steps": 0,
			"unit": {"id": unit.id, "faction": int(unit.faction), "name": item.label,
				"alive": unit_view.alive, "hp": unit_view.hp, "hp_max": unit_view.hp_max, "balance": unit_view.balance, "balance_max": unit_view.balance_max},
			"visual_class_id": item.class_id, "visual_skin_id": item.skin_id,
			"selected": false, "inspected": false, "hovered": false, "acting": false,
			"forecast_entry": {}, "show_rear": false, "summon_pending": false,
			"armor_values": captured.units[unit.id].armor, "shield_view": {}, "raised_shield_view": {}, "reaction_view": {},
			"action_resources_view": {}, "status_entries": statuses}
		visual.apply_view(values, config)
		visual.position = center
		visual.scale = Vector2.ONE * 1.5
		visual.set_process(false)
		var label := Label.new()
		label.text = item.label
		label.position = center + Vector2(-95, 72)
		label.size = Vector2(190, 36)
		label.add_theme_font_size_override("font_size", 18)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row_root.add_child(label)
	await process_frame
	await _capture("trog-skin-row.png")
	for child: Node in row_root.get_children():
		if child is BattleCharacterSkinVisual: (child as BattleCharacterSkinVisual).retire_view()
	row_root.queue_free()
	await process_frame
	viewport.size = field_size
	board.visible = true
	board.refresh()

func _capture(name: String) -> void:
	if captures.is_empty() or DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	var directory := captures
	if directory.begins_with("user://"): directory = ProjectSettings.globalize_path(directory)
	DirAccess.make_dir_recursive_absolute(directory)
	var image := viewport.get_texture().get_image()
	check(not image.is_empty() and image.save_png(directory.path_join(name)) == OK, "capture writes " + name)

func _finish() -> void:
	if is_instance_valid(player): player.cancel()
	if is_instance_valid(board): board.queue_free()
	viewport.queue_free()
	await process_frame
	print("TROG PRESENTATION RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
