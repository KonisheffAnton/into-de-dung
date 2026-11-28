extends SceneTree

var passed: int = 0
var failed: int = 0
var _paths: Array[String] = []
var _directories: Array[String] = []
var _serial: int = 0


func _initialize() -> void:
	call_deferred("run")


func check(value: bool, label: String) -> void:
	if value: passed += 1
	else:
		failed += 1
		printerr("FAIL HERO HUB V09 STORE: " + label)


func _path(label: String) -> String:
	_serial += 1
	var path := "user://hero-v09-store-%d-%d-%s.save" % [Time.get_ticks_usec(), _serial, label]
	_paths.append(path)
	return path


func _track(path: String) -> String:
	if not _paths.has(path): _paths.append(path)
	return path


func _write_bytes(path: String, bytes: PackedByteArray) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null: return false
	file.store_buffer(bytes)
	file.flush()
	var result: bool = file.get_error() == OK
	file.close()
	return result


func _file_state(path: String) -> Dictionary:
	var exists: bool = FileAccess.file_exists(path)
	return {"exists": exists, "bytes": FileAccess.get_file_as_bytes(path) if exists else PackedByteArray()}


func _sha256(bytes: PackedByteArray) -> String:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(bytes)
	return hashing.finish().hex_encode()


func _envelope(format: String, profile: Dictionary, valid_hash: bool = true, extra: bool = false) -> PackedByteArray:
	var payload: PackedByteArray = var_to_bytes(profile)
	var value := {"format":format,"payload":payload,"sha256":_sha256(payload) if valid_hash else "wrong"}
	if extra: value["extra"] = true
	return var_to_bytes(value)


func _cleanup() -> void:
	for path: String in _paths:
		for suffix: String in ["", ".bak", ".tmp"]:
			var target: String = path + suffix
			if FileAccess.file_exists(target): DirAccess.remove_absolute(ProjectSettings.globalize_path(target))
	for path: String in _directories:
		var absolute: String = ProjectSettings.globalize_path(path)
		if DirAccess.dir_exists_absolute(absolute): DirAccess.remove_absolute(absolute)


func _fresh_and_read_only() -> void:
	var old_path: String = _path("fresh-old")
	var new_path: String = _path("fresh-new")
	var old_result: Dictionary = HeroHubStore.read_run(old_path)
	var new_result: Dictionary = HeroHubStore.read_run(new_path, false, true)
	var old_run: HeroHubState = old_result.get("run") as HeroHubState
	var new_run: HeroHubState = new_result.get("run") as HeroHubState
	check(old_run != null and old_run.rules_version == 0 and old_run.to_dict().schema == 7 and new_run != null and new_run.rules_version == 9 and new_run.to_dict().schema == 9, "missing save chooses legacy by default and V9 only by explicit flag")
	check(not FileAccess.file_exists(old_path) and not FileAccess.file_exists(new_path), "fresh reads do not write either profile")
	if new_run == null: return
	check(HeroHubStore.write_run(new_path, new_run).is_empty(), "fresh V9 envelope saves")
	var envelope: Variant = bytes_to_var(FileAccess.get_file_as_bytes(new_path))
	var loaded: Dictionary = HeroHubStore.read_run(new_path)
	var restored: HeroHubState = loaded.get("run") as HeroHubState
	check(envelope is Dictionary and envelope.get("format") == "hero-hub-v9" and restored != null and restored.to_dict() == new_run.to_dict() and not loaded.get("migrated", false), "saved V9 envelope loads unchanged without V9 read flag")
	if old_run != null:
		var before: PackedByteArray = FileAccess.get_file_as_bytes(new_path)
		check(not HeroHubStore.write_run(new_path, old_run).is_empty() and FileAccess.get_file_as_bytes(new_path) == before, "existing V9 save cannot be silently downgraded to V7")


func _migration_backup_and_retry() -> void:
	var path: String = _path("migration")
	var source := HeroHubState.create(92011, 4)
	source.enable_mage_deck()
	source.mage_deck.base_types[0] = "card.return_to_life"
	source.mage_deck.base_types.sort()
	source.mage_deck.crafted_types = ["card.return_to_life"]
	var hero_id: int = source.heroes.keys()[0]
	(source.heroes[hero_id] as HeroProgression).xp_tenths = 1250
	check(HeroHubState.from_dict(source.to_dict()) != null and HeroHubStore.write_run(path, source).is_empty(), "valid leveled legacy source saves before migration")
	var source_bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var backup: String = _track(HeroHubStore.migration_backup_path(path, source_bytes))
	var first: Dictionary = HeroHubStore.read_run(path, true, true)
	var retry: Dictionary = HeroHubStore.read_run(path, false, true)
	var candidate: HeroHubState = first.get("run") as HeroHubState
	var retry_run: HeroHubState = retry.get("run") as HeroHubState
	check(candidate != null and retry_run != null and first.get("migrated", false) and retry.get("migrated", false) and candidate.to_dict() == retry_run.to_dict(), "safe V7 hub migration preview is deterministic across retries")
	check(FileAccess.get_file_as_bytes(path) == source_bytes and not FileAccess.file_exists(backup) and not FileAccess.file_exists(path + ".tmp"), "migration read leaves main and backup untouched")
	if candidate == null: return
	check(candidate.migration_v09.source_profile == source.to_dict() and candidate.migration_v09.removed_types == ["card.return_to_life"], "candidate records exact verified source DTO and removed card")
	var committed: String = HeroHubStore.write_run(path, candidate)
	var main: Dictionary = HeroHubStore.read_run(path)
	var main_run: HeroHubState = main.get("run") as HeroHubState
	check(committed.is_empty() and main_run != null and main_run.to_dict() == candidate.to_dict() and not main.get("migrated", false), "first V7 to V9 write commits canonical new envelope")
	check(FileAccess.file_exists(backup) and FileAccess.get_file_as_bytes(backup) == source_bytes and backup.ends_with(".before-v09-" + _sha256(source_bytes) + ".bak"), "immutable migration backup contains exact original envelope bytes")
	if main_run == null: return
	main_run.memory_shards = 1
	var hero: HeroProgression = main_run.heroes[hero_id]
	var offer: Array[StringName] = hero.current_offer()
	check(offer.size() == 3 and main_run.choose_improvement(hero_id, offer[0], 0) and main_run.respec(hero_id) and main_run.memory_shards == 0, "migrated level-two hero can spend an offer then paid respec")
	var after_respec: Dictionary = main_run.to_dict()
	var respec_write: String = HeroHubStore.write_run(path, main_run)
	var reloaded: HeroHubState = HeroHubStore.read_run(path).get("run") as HeroHubState
	check(respec_write.is_empty() and reloaded != null and reloaded.to_dict() == after_respec, "later V9 paid-respec result survives save and reload")
	check(FileAccess.get_file_as_bytes(backup) == source_bytes, "later V9 writes preserve original migration backup byte-for-byte")
	check(_write_bytes(path, source_bytes) and HeroHubStore.write_run(path, candidate).is_empty() and FileAccess.get_file_as_bytes(backup) == source_bytes, "retry from identical legacy bytes reuses immutable migration backup")


func _stale_and_damaged_backup() -> void:
	var stale_path: String = _path("stale")
	var source_a := HeroHubState.create(601, 4)
	var source_b := HeroHubState.create(602, 4)
	check(HeroHubStore.write_run(stale_path, source_a).is_empty(), "first legacy source committed")
	var bytes_a: PackedByteArray = FileAccess.get_file_as_bytes(stale_path)
	var stale: HeroHubState = HeroHubStore.read_run(stale_path, false, true).get("run") as HeroHubState
	var backup_a: String = _track(HeroHubStore.migration_backup_path(stale_path, bytes_a))
	check(HeroHubStore.write_run(stale_path, source_b).is_empty(), "different verified legacy source replaces first")
	var bytes_b: PackedByteArray = FileAccess.get_file_as_bytes(stale_path)
	check(stale != null and not HeroHubStore.write_run(stale_path, stale).is_empty() and FileAccess.get_file_as_bytes(stale_path) == bytes_b and not FileAccess.file_exists(backup_a), "stale archived source cannot replace changed V7 save")
	var path: String = _path("bad-backup")
	check(HeroHubStore.write_run(path, source_a).is_empty(), "backup refusal fixture saves old main")
	var before: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var candidate: HeroHubState = HeroHubStore.read_run(path, false, true).get("run") as HeroHubState
	var backup: String = _track(HeroHubStore.migration_backup_path(path, before))
	var wrong: PackedByteArray = PackedByteArray([13, 8, 5, 3])
	check(_write_bytes(backup, wrong), "preexisting damaged immutable backup fixture written")
	var temp: PackedByteArray = PackedByteArray([2, 7, 1])
	check(_write_bytes(path + ".tmp", temp), "preexisting temp sentinel written")
	check(candidate != null and not HeroHubStore.write_run(path, candidate).is_empty() and FileAccess.get_file_as_bytes(path) == before and FileAccess.get_file_as_bytes(backup) == wrong and FileAccess.get_file_as_bytes(path + ".tmp") == temp, "damaged immutable backup refuses before touching main, backup or temp")


func _directory_barriers_and_retry() -> void:
	var blocked_backup_path: String = _path("directory-backup")
	var source := HeroHubState.create(23017, 4)
	check(HeroHubStore.write_run(blocked_backup_path, source).is_empty(), "directory backup fixture saves legacy source")
	var source_bytes: PackedByteArray = FileAccess.get_file_as_bytes(blocked_backup_path)
	var candidate: HeroHubState = HeroHubStore.read_run(blocked_backup_path, false, true).get("run") as HeroHubState
	var immutable: String = HeroHubStore.migration_backup_path(blocked_backup_path, source_bytes)
	var immutable_absolute: String = ProjectSettings.globalize_path(immutable)
	check(DirAccess.make_dir_absolute(immutable_absolute) == OK, "immutable backup path occupied by empty directory")
	_directories.append(immutable)
	var sentinel: PackedByteArray = PackedByteArray([4, 2, 8])
	check(_write_bytes(blocked_backup_path + ".tmp", sentinel), "directory-backup fixture preserves preexisting main temp sentinel")
	var candidate_before: Dictionary = candidate.to_dict() if candidate != null else {}
	check(candidate != null and not HeroHubStore.write_run(blocked_backup_path, candidate).is_empty()
		and FileAccess.get_file_as_bytes(blocked_backup_path) == source_bytes
		and FileAccess.get_file_as_bytes(blocked_backup_path + ".tmp") == sentinel
		and DirAccess.dir_exists_absolute(immutable_absolute) and candidate.to_dict() == candidate_before,
		"directory at immutable backup path refuses before touching main, temp or candidate")

	var blocked_temp_path: String = _path("directory-temp")
	check(HeroHubStore.write_run(blocked_temp_path, source).is_empty(), "directory temp fixture saves legacy source")
	var old_bytes: PackedByteArray = FileAccess.get_file_as_bytes(blocked_temp_path)
	var pending: HeroHubState = HeroHubStore.read_run(blocked_temp_path, false, true).get("run") as HeroHubState
	var pending_before: Dictionary = pending.to_dict() if pending != null else {}
	var backup: String = _track(HeroHubStore.migration_backup_path(blocked_temp_path, old_bytes))
	var temp: String = blocked_temp_path + ".tmp"
	var temp_absolute: String = ProjectSettings.globalize_path(temp)
	check(DirAccess.make_dir_absolute(temp_absolute) == OK, "main temp path occupied by empty directory")
	_directories.append(temp)
	check(pending != null and not HeroHubStore.write_run(blocked_temp_path, pending).is_empty()
		and FileAccess.get_file_as_bytes(blocked_temp_path) == old_bytes
		and FileAccess.file_exists(backup) and FileAccess.get_file_as_bytes(backup) == old_bytes
		and DirAccess.dir_exists_absolute(temp_absolute) and pending.to_dict() == pending_before,
		"failed main temp open keeps old main and exact newly created migration backup")
	check(DirAccess.remove_absolute(temp_absolute) == OK, "test removes only empty blocking temp directory")
	var retried: String = HeroHubStore.write_run(blocked_temp_path, pending) if pending != null else "missing candidate"
	var restored: HeroHubState = HeroHubStore.read_run(blocked_temp_path).get("run") as HeroHubState
	check(retried.is_empty() and restored != null and restored.to_dict() == pending_before
		and FileAccess.get_file_as_bytes(backup) == old_bytes, "same candidate retries successfully with exact immutable backup reused")


func _damaged_temp_commit_barrier() -> void:
	var path := _path("damaged-main-temp")
	var profile := HeroHubState.create_v09(5127)
	check(HeroHubStore.write_run(path, profile).is_empty(), "temp corruption fixture writes original")
	var original := FileAccess.get_file_as_bytes(path)
	profile.gold += 1
	var expected := _envelope("hero-hub-v9", profile.to_dict())
	var backup_sentinel := PackedByteArray([9, 2, 6])
	check(_write_bytes(path + ".bak", backup_sentinel), "temp corruption fixture preserves existing backup sentinel")
	var same_size := expected.duplicate()
	same_size[same_size.size() - 1] = same_size[same_size.size() - 1] ^ 1
	for damaged: PackedByteArray in [expected.slice(0, expected.size() - 1), same_size]:
		check(_write_bytes(path + ".tmp", damaged), "inject short or same-length corrupt bytes before commit boundary")
		check(not HeroHubStore._commit_temp(ProjectSettings.globalize_path(path), expected, true).is_empty()
			and FileAccess.get_file_as_bytes(path) == original
			and FileAccess.get_file_as_bytes(path + ".bak") == backup_sentinel
			and FileAccess.get_file_as_bytes(path + ".tmp") == damaged,
			"readback barrier refuses damaged temp without touching main or backup")
	check(HeroHubStore.write_run(path, profile).is_empty()
		and HeroHubStore.read_run(path).run.to_dict() == profile.to_dict(),
		"retry rewrites valid temp and commits same candidate")


func _invalid_envelopes_and_interruption() -> void:
	var path: String = _path("invalid")
	var old: Dictionary = HeroHubState.create(3192, 4).to_dict()
	var new: Dictionary = HeroHubState.create_v09(3192).to_dict()
	for bytes: PackedByteArray in [
		_envelope("hero-hub-v9", old), _envelope("hero-hub-v7", new),
		_envelope("hero-hub-v7", old, false), _envelope("hero-hub-v7", old, true, true),
		_envelope("unknown-format", old)]:
		check(_write_bytes(path, bytes), "malformed envelope fixture written")
		var before: Dictionary = _file_state(path)
		var rejected: Dictionary = HeroHubStore.read_run(path, false, true)
		check(rejected.get("run") == null and not String(rejected.get("error", "")).is_empty() and _file_state(path) == before and not FileAccess.file_exists(path + ".bak") and not FileAccess.file_exists(path + ".tmp"), "format, schema, checksum or shape mismatch refuses without disk writes")
	check(HeroHubStore.MAX_BYTES == 1048576 and HeroHubStore.MAX_V09_BYTES == 2097152, "legacy and V9 envelope limits remain separate")
	var oversized: PackedByteArray = PackedByteArray()
	oversized.resize(HeroHubStore.MAX_V09_BYTES + 1)
	check(_write_bytes(path, oversized), "oversized envelope fixture written")
	var oversized_before: Dictionary = _file_state(path)
	check(HeroHubStore.read_run(path, false, true).get("run") == null and _file_state(path) == oversized_before, "oversized V9 envelope refuses without replacing bytes")
	var active_path: String = _path("active-old")
	var active := HeroHubState.create(2901, 4)
	check(active.start_battle() and HeroHubStore.write_run(active_path, active).is_empty(), "active legacy battle saves in old envelope")
	var active_loaded: Dictionary = HeroHubStore.read_run(active_path, true, true)
	var active_run: HeroHubState = active_loaded.get("run") as HeroHubState
	check(active_run != null and active_run.rules_version == 0 and active_run.to_dict() == active.to_dict() and not active_loaded.get("migrated", false), "V9 read flag does not convert an active legacy battle")
	var interrupted: String = _path("interrupted")
	var sentinel: PackedByteArray = PackedByteArray([3, 1, 4])
	check(_write_bytes(interrupted + ".bak", sentinel), "interrupted backup fixture written")
	var result: Dictionary = HeroHubStore.read_run(interrupted, false, true)
	check(result.get("run") == null and not String(result.get("error", "")).is_empty() and not FileAccess.file_exists(interrupted) and FileAccess.get_file_as_bytes(interrupted + ".bak") == sentinel, "missing main with backup refuses fresh V9 creation")
	var fresh_v09 := HeroHubState.create_v09(14903)
	check(not HeroHubStore.write_run(interrupted, fresh_v09).is_empty() and not FileAccess.file_exists(interrupted)
		and FileAccess.get_file_as_bytes(interrupted + ".bak") == sentinel and not FileAccess.file_exists(interrupted + ".tmp"),
		"missing main with interrupted backup also refuses direct V9 write")


func run() -> void:
	_fresh_and_read_only()
	_migration_backup_and_retry()
	_stale_and_damaged_backup()
	_directory_barriers_and_retry()
	_damaged_temp_commit_barrier()
	_invalid_envelopes_and_interruption()
	_cleanup()
	print("HERO HUB V09 STORE RESULTS: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
