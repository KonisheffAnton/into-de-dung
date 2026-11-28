extends RefCounted
class_name HeroHubStore

const MAX_BYTES: int = 1048576
const MAX_V09_BYTES: int = 2 * MAX_BYTES

## Файл содержит только значения; повреждённый профиль никогда не заменяется новым молча.
static func read_run(path: String, deck_mode: bool = false, balance_v09: bool = false) -> Dictionary:
	if not FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"): return {"run":null, "error":"Сохранение прервано. Сохранена резервная копия: " + path + ".bak"}
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		# Режим колоды выбирает только каталог и правила нового профиля.
		var fresh := HeroHubState.create_v09(rng.seed) if balance_v09 else HeroHubState.create(rng.seed, 4 if deck_mode else 1)
		if deck_mode and not balance_v09: fresh.enable_mage_deck()
		return {"run":fresh, "error":"", "migrated":false}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return {"run":null, "error":"Не удалось открыть сохранение."}
	if file.get_length() > MAX_V09_BYTES or file.get_length() < 1: return {"run":null, "error":"Неверный размер сохранения."}
	var bytes := file.get_buffer(file.get_length())
	file.close()
	var result := _decode(bytes)
	var source := result.get("run") as HeroHubState
	if source == null or not balance_v09 or not HeroHubV09Profile.eligible(source): return result
	var converted := HeroHubV09Profile.migrate(source)
	return {"run":converted,"error":"" if converted != null else "Не удалось подготовить переход на новый баланс. Исходное сохранение не изменено.","migrated":converted != null}

static func _decode(bytes: PackedByteArray) -> Dictionary:
	if bytes.is_empty() or bytes.size() > MAX_V09_BYTES: return {"run":null,"error":"Неверный размер сохранения."}
	var envelope: Variant = bytes_to_var(bytes)
	if not envelope is Dictionary or envelope.keys().size() != 3 or envelope.get("format") not in ["hero-hub-v7","hero-hub-v9"] or not envelope.get("payload") is PackedByteArray or not envelope.get("sha256") is String:
		return {"run":null, "error":"Неизвестный формат сохранения. Файл сохранён без изменений."}
	var version: int = 9 if envelope.format == "hero-hub-v9" else 7
	if version == 7 and bytes.size() > MAX_BYTES: return {"run":null,"error":"Неверный размер сохранения."}
	var payload: PackedByteArray = envelope.payload
	if _digest(payload) != envelope.sha256: return {"run":null, "error":"Сохранение повреждено; контрольная сумма не совпала."}
	var decoded: Variant = bytes_to_var(payload)
	if not decoded is Dictionary or typeof(decoded.get("schema")) != TYPE_INT or decoded.schema != version: return {"run":null,"error":"Версия профиля не совпадает с форматом файла. Файл сохранён без изменений."}
	var expedition: Variant = decoded.get("expedition")
	if expedition is Dictionary:
		var plan: Variant = expedition.get("plan")
		if plan is Dictionary and typeof(expedition.get("ruleset_id")) == TYPE_STRING and typeof(plan.get("opening")) == TYPE_BOOL:
			var deck: bool = expedition.ruleset_id in [ExpeditionRulesRegistry.DECK, ExpeditionRulesRegistry.DECK_V09]
			var catalog_version: int = 9 if expedition.ruleset_id == ExpeditionRulesRegistry.DECK_V09 else 1
			if not ExpeditionRulesRegistry.matches_content(plan.get("content"),deck,plan.opening,catalog_version):
				return {"run":null,"error":"Сохранённый поход использует другую версию или параметры каталога. Файл сохранён без изменений."}
	var run := HeroHubState.from_dict(decoded)
	return {"run":run, "error":"" if run != null else "Сохранение не соответствует правилам хаба. Файл сохранён без изменений.","migrated":false}

static func write_run(path: String, run: HeroHubState) -> String:
	if run == null or HeroHubState.from_dict(run.to_dict()) == null: return "Состояние хаба не прошло проверку."
	var absolute := ProjectSettings.globalize_path(path)
	var payload := var_to_bytes(run.to_dict())
	var version: int = 9 if run.rules_version == 9 else 7
	var bytes := var_to_bytes({"format":"hero-hub-v%d" % version, "payload":payload, "sha256":_digest(payload)})
	if bytes.size() > (MAX_V09_BYTES if version == 9 else MAX_BYTES): return "Превышен размер сохранения."
	var existed := FileAccess.file_exists(absolute)
	if not existed and FileAccess.file_exists(absolute + ".bak"): return "Сохранение прервано. Сначала восстановите резервную копию."
	if existed:
		var source_file := FileAccess.open(absolute, FileAccess.READ)
		if source_file == null or source_file.get_length() < 1 or source_file.get_length() > MAX_V09_BYTES: return "Не удалось проверить прежнее сохранение."
		var source_bytes := source_file.get_buffer(source_file.get_length())
		source_file.close()
		var loaded := _decode(source_bytes)
		var source := loaded.get("run") as HeroHubState
		if source == null: return "Прежнее сохранение не прошло проверку и не будет заменено."
		if source.rules_version == 9 and version != 9: return "Возврат профиля к прежнему балансу запрещён."
		if source.rules_version != 9 and version == 9:
			if not HeroHubV09Profile.eligible(source) or run.migration_v09.get("source_profile") != source.to_dict(): return "Исходный профиль изменился после подготовки перехода. Сохранение не заменено."
			var backup_error := _ensure_migration_backup(absolute, source_bytes)
			if not backup_error.is_empty(): return backup_error
	if DirAccess.make_dir_recursive_absolute(absolute.get_base_dir()) != OK: return "Не удалось создать папку сохранения."
	var temp := absolute + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null: return "Не удалось записать временный файл сохранения."
	file.store_buffer(bytes)
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK: return "Запись сохранения не завершена."
	return _commit_temp(absolute, bytes, existed)

static func _commit_temp(absolute: String, expected: PackedByteArray, existed: bool) -> String:
	var temp := absolute + ".tmp"
	# Flush недостаточно: повреждённый новый файл не должен вытеснить прежний.
	if not _file_has_bytes(temp, expected): return "Временный файл сохранения не прошёл проверку."
	var backup := absolute + ".bak"
	if existed:
		if FileAccess.file_exists(backup) and DirAccess.remove_absolute(backup) != OK: return "Не удалось обновить резервную копию."
		if DirAccess.rename_absolute(absolute, backup) != OK: return "Не удалось подготовить замену сохранения."
	if DirAccess.rename_absolute(temp, absolute) != OK:
		if existed: DirAccess.rename_absolute(backup, absolute)
		return "Не удалось заменить сохранение."
	if existed: DirAccess.remove_absolute(backup)
	return ""

static func migration_backup_path(path: String, source_bytes: PackedByteArray) -> String:
	return path + ".before-v09-" + _digest(source_bytes) + ".bak"

## Долговременная копия отдельна от заменяемой .bak атомарной записи.
static func _ensure_migration_backup(path: String, source_bytes: PackedByteArray) -> String:
	var backup := migration_backup_path(path, source_bytes)
	if FileAccess.file_exists(backup):
		return "" if _file_has_bytes(backup, source_bytes) else "Резервная копия перед переходом повреждена. Сохранение не заменено."
	if DirAccess.dir_exists_absolute(backup): return "Не удалось создать резервную копию перед переходом."
	var temp := backup + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null: return "Не удалось записать резервную копию перед переходом."
	file.store_buffer(source_bytes)
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK or not _file_has_bytes(temp, source_bytes): return "Резервная копия перед переходом не прошла проверку."
	if FileAccess.file_exists(backup) or DirAccess.dir_exists_absolute(backup): return "Путь резервной копии изменился во время записи."
	if DirAccess.rename_absolute(temp, backup) != OK: return "Не удалось закрепить резервную копию перед переходом."
	return "" if _file_has_bytes(backup, source_bytes) else "Резервная копия перед переходом не прошла проверку."

static func _file_has_bytes(path: String, expected: PackedByteArray) -> bool:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() != expected.size(): return false
	var actual := file.get_buffer(expected.size())
	file.close()
	return actual == expected

static func _digest(bytes: PackedByteArray) -> String:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(bytes)
	return hashing.finish().hex_encode()
