extends SceneTree

var passed: int = 0
var failed: int = 0
var viewport: SubViewport
var screen: HeroHubScreen
var paths: Array[String] = []
var directories: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func check(value: bool, label: String) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		printerr("FAIL HUB V09 MIGRATION UI: " + label)


func _path(label: String) -> String:
	var result: String = "user://hub-v09-migration-ui-%d-%d-%s.save" % [OS.get_process_id(), Time.get_ticks_usec(), label]
	paths.append(result)
	return result


func _settle() -> void:
	for unused: int in 4: await process_frame


func _open(path: String, balance_v09: bool) -> void:
	if screen != null:
		screen.queue_free()
		screen = null
		await _settle()
	screen = (load("res://scenes/demo/hero_hub.tscn") as PackedScene).instantiate() as HeroHubScreen
	screen.save_path = path
	screen.skin_settings_path = path + ".skins"
	screen.balance_v09_mode = balance_v09
	viewport.add_child(screen)
	await _settle()


func _write(path: String, profile: HeroHubState) -> bool:
	var error: String = HeroHubStore.write_run(path, profile)
	check(error.is_empty(), "private fixture saves: " + error)
	return error.is_empty()


func _legacy(seed_value: int) -> HeroHubState:
	return HeroHubState.create(seed_value, 4)


func _directory(path: String) -> bool:
	var error: Error = DirAccess.make_dir_absolute(ProjectSettings.globalize_path(path))
	if error == OK: directories.append(path)
	return error == OK


func _fresh_modes() -> void:
	var path: String = _path("fresh9")
	await _open(path, true)
	check(screen.run != null and screen.run.rules_version == 9 and screen.expedition_mode and screen.mage_deck_mode,
		"explicit V9 mode creates and publishes a saved V9 profile")
	check(HeroHubStore.read_run(path).get("run") is HeroHubState
		and (HeroHubStore.read_run(path).run as HeroHubState).rules_version == 9,
		"fresh V9 profile is committed before UI publication")
	var legacy_path: String = _path("fresh-old")
	await _open(legacy_path, false)
	check(screen.run != null and screen.run.rules_version == 0,
		"explicit opt-out preserves legacy fresh profile")
	var blocked: String = _path("fresh-blocked")
	check(_directory(blocked + ".tmp"), "fresh V9 write obstruction created")
	await _open(blocked, true)
	check(screen.run == null and screen._pending_save != null and screen._pending_save.rules_version == 9
		and not FileAccess.file_exists(blocked), "failed fresh V9 write keeps candidate unpublished")
	var pending: Dictionary = screen._pending_save.to_dict() if screen._pending_save != null else {}
	DirAccess.remove_absolute(ProjectSettings.globalize_path(blocked + ".tmp"))
	directories.erase(blocked + ".tmp")
	screen._retry_save()
	await _settle()
	check(screen.run != null and screen.run.rules_version == 9 and screen.run.to_dict() == pending
		and screen._pending_save == null, "retry publishes the exact fresh candidate once")


func _eligible_migration_and_retry() -> void:
	var path: String = _path("eligible")
	var source: HeroHubState = _legacy(94401)
	var hero: HeroProgression = source.heroes[source.party[0]]
	check(hero.award_experience_tenths(3000), "legacy leveled hero prepared")
	if not _write(path, source): return
	var original_bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var backup: String = HeroHubStore.migration_backup_path(path, original_bytes)
	paths.append(backup)
	await _open(path, true)
	check(screen.run != null and screen.run.rules_version == 9 and screen.run.heroes[hero.id].available_points() == 2,
		"eligible leveled profile migrates with L minus one direct choices pending")
	check(FileAccess.get_file_as_bytes(backup) == original_bytes,
		"first V1 to V9 overwrite archives byte-exact source envelope")
	check(screen.run.migration_v09.source_profile == source.to_dict()
		and screen.run.to_dict() == (HeroHubStore.read_run(path).run as HeroHubState).to_dict(),
		"published migration records verified source and matches saved V9 DTO")
	await _open(path, false)
	check(screen.run != null and screen.run.rules_version == 9 and screen.expedition_mode and screen.mage_deck_mode and FileAccess.get_file_as_bytes(backup) == original_bytes,
		"existing V9 profile reloads unchanged even with V9 flag off")
	var obstructed: String = _path("eligible-blocked")
	check(_write(obstructed, source), "separate eligible source saved")
	var source_bytes: PackedByteArray = FileAccess.get_file_as_bytes(obstructed)
	var blocked_backup: String = HeroHubStore.migration_backup_path(obstructed, source_bytes)
	check(_directory(blocked_backup), "immutable backup obstruction created")
	await _open(obstructed, true)
	check(screen.run != null and screen.run.rules_version == 0 and screen._pending_save != null
		and screen._pending_save.rules_version == 9 and FileAccess.get_file_as_bytes(obstructed) == source_bytes,
		"failed migration leaves live and disk V1 while retaining exact V9 candidate")
	var pending: Dictionary = screen._pending_save.to_dict() if screen._pending_save != null else {}
	DirAccess.remove_absolute(ProjectSettings.globalize_path(blocked_backup))
	directories.erase(blocked_backup)
	paths.append(blocked_backup)
	screen._retry_save()
	await _settle()
	check(screen.run != null and screen.run.to_dict() == pending and screen._pending_save == null
		and FileAccess.get_file_as_bytes(blocked_backup) == source_bytes,
		"retry commits same migration candidate and exact immutable backup")


func _open_report_two_write_boundary() -> void:
	var path: String = _path("open-report")
	var source: HeroHubState = _legacy(94402)
	check(source.start_battle(), "legacy battle fixture starts")
	var hp: Dictionary = {}
	var gear: Dictionary = {}
	for id: int in source.party: hp[id] = (source.heroes[id] as HeroProgression).max_hp()
	for id: int in source.battle_items(): gear[id] = source.items[id].remaining
	check(source.finish_battle(source.run_serial, true, hp, gear) and source.battle_report.open,
		"legacy terminal report remains open before migration")
	if not _write(path, source): return
	var open_bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var closed: HeroHubState = HeroHubState.from_dict(source.to_dict())
	check(closed != null and closed.dismiss_battle_report(), "independent closed V1 candidate prepared")
	var scratch: String = _path("closed-scratch")
	if not _write(scratch, closed): return
	var closed_bytes: PackedByteArray = FileAccess.get_file_as_bytes(scratch)
	var backup: String = HeroHubStore.migration_backup_path(path, closed_bytes)
	check(_directory(backup), "second-write backup obstruction created")
	await _open(path, true)
	check(screen.run != null and screen.run.rules_version == 0 and screen.run.battle_report.open
		and FileAccess.get_file_as_bytes(path) == open_bytes,
		"open V1 report is displayed without migrating before dismissal")
	var continue_button := screen.find_child("continue_battle_report", true, false) as Button
	check(continue_button != null and not continue_button.disabled, "legacy report dismissal control available")
	if continue_button == null: return
	continue_button.pressed.emit()
	await _settle()
	check(screen.run != null and screen.run.rules_version == 0 and not screen.run.battle_report.open
		and FileAccess.get_file_as_bytes(path) == closed_bytes,
		"failed second write preserves newly saved closed V1 report")
	check(screen._pending_save != null and screen._pending_save.rules_version == 9,
		"second-write failure holds one prepared V9 candidate")
	var pending: Dictionary = screen._pending_save.to_dict() if screen._pending_save != null else {}
	DirAccess.remove_absolute(ProjectSettings.globalize_path(backup))
	directories.erase(backup)
	paths.append(backup)
	screen._retry_save()
	await _settle()
	check(screen.run != null and screen.run.to_dict() == pending and screen.run.rules_version == 9
		and FileAccess.get_file_as_bytes(backup) == closed_bytes and closed_bytes != open_bytes,
		"retry archives byte-exact closed report, then publishes migrated V9 profile")


func _active_and_malformed_remain_legacy() -> void:
	var battle_path := _path("active-h1")
	var h1 := _legacy(94404)
	check(h1.start_battle() and _write(battle_path, h1), "active legacy H1 battle saved")
	var h1_bytes := FileAccess.get_file_as_bytes(battle_path)
	await _open(battle_path, true)
	check(screen.run != null and screen.run.rules_version == 0 and screen.run.phase == "battle" and screen.battle_view != null and FileAccess.get_file_as_bytes(battle_path) == h1_bytes,
		"active legacy H1 resumes actual battle without migration or file change")
	var path: String = _path("active-expedition")
	var source: HeroHubState = _legacy(94403)
	source.enable_mage_deck()
	source.mage_deck.host_hero_id = source.party[0]
	var started: ExpeditionTransitionResult = ExpeditionTransitions.apply(source, "start")
	check(started.is_ok(), "active V1 deck expedition fixture starts")
	if not started.is_ok(): return
	var run: HeroHubState = started.profile
	var hp: Dictionary = {}
	var gear: Dictionary = {}
	for id: int in run.party: hp[id] = (run.heroes[id] as HeroProgression).max_hp()
	for item: Dictionary in run.expedition.checkpoint.legacy_inputs.items: gear[item.id] = item.remaining
	var receipt := {"ruleset_id":ExpeditionRulesRegistry.DECK,"run_id":run.run_serial,
		"node_id":run.expedition.current_node().id,"serial":run.expedition.battle_serial,
		"victory":true,"hp":hp,"gear":gear,"host_has_died":false}
	var outcome: ExpeditionTransitionResult = ExpeditionTransitions.apply(run, "outcome", receipt)
	if not outcome.is_ok():
		check(false, "active V1 outcome fixture succeeds")
		return
	var reward: ExpeditionTransitionResult = ExpeditionTransitions.apply(outcome.profile, "reward", {"index":-1})
	if not reward.is_ok():
		check(false, "active V1 reward fixture succeeds")
		return
	run = reward.profile
	check(run.dismiss_battle_report() and run.expedition.phase == "route", "active V1 route fixture closes report")
	if not _write(path, run): return
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	await _open(path, true)
	check(screen.run != null and screen.run.rules_version == 0 and screen.run.expedition != null
		and FileAccess.get_file_as_bytes(path) == bytes and screen._pending_save == null,
		"active legacy expedition remains V1 under production V9 flag")
	var malformed: String = _path("malformed")
	var raw: PackedByteArray = var_to_bytes({"format":"unknown","payload":PackedByteArray(),"sha256":""})
	var file: FileAccess = FileAccess.open(malformed, FileAccess.WRITE)
	check(file != null, "unknown-format private envelope created")
	if file != null:
		file.store_buffer(raw)
		file.close()
	await _open(malformed, true)
	check(screen.run == null and screen._pending_save == null and not screen._storage_error.is_empty()
		and screen._page("ErrorPage").is_visible_in_tree() and FileAccess.get_file_as_bytes(malformed) == raw,
		"unknown-format envelope opens error page without replacement or conversion")


func _finish() -> void:
	if viewport != null:
		viewport.queue_free()
		await _settle()
	for path: String in paths:
		if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		for suffix: String in [".bak", ".tmp", ".skins"]:
			if FileAccess.file_exists(path + suffix): DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	for path: String in directories:
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("HUB V09 MIGRATION UI RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(1280, 850)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	await _fresh_modes()
	await _eligible_migration_and_retry()
	await _open_report_two_write_boundary()
	await _active_and_malformed_remain_legacy()
	await _finish()
