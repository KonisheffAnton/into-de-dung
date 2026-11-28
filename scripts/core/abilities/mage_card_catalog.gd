extends RefCounted
class_name MageCardCatalog

const CATALOG_ID: String = "mage-neutral-v1"
const VERSION: int = 1
const IDS: Array[String] = ["card.binding_thread","card.bleeding","card.burning","card.fire","card.fire_imbue","card.freeze","card.heal","card.light_step","card.poison","card.raise","card.return_to_life","card.roots","card.shield","card.stun","card.summon","card.wet"]
const DEFAULT_TYPES: Array[String] = ["card.fire","card.fire","card.heal","card.heal","card.shield","card.shield","card.summon","card.summon","card.wet","card.wet"]
const CATALOG_V09_ID: String = "mage-neutral-v09"
const VERSION_V09: int = 9
const IDS_V09: Array[String] = ["card.binding_thread","card.bleeding","card.burning","card.fire","card.fire_imbue","card.freeze","card.heal","card.light_step","card.poison","card.raise","card.roots","card.shield","card.stun","card.summon","card.wet"]

const PRESENTATION: Dictionary = {
	"card.light_step": ["Лёгкий шаг", "+2 к остатку перемещения носителя до конца хода отряда. Один розыгрыш за ход. Не возвращает атаку и не снимает путы. Мана: 1."],
	"card.binding_thread": ["Связующая нить", "Связь носителя с другим бойцом отряда в 2–4 клетках по прямой или диагонали одной высоты. Врагам между ними — 4 огня без горения. Стена блокирует; нужен враг между концами. Мана: 2."],
	"card.fire": ["Огненный импульс", "Наносит 4 ед. огненного урона одной живой вражеской цели. Мана: 2."],
	"card.heal": ["Лечение", "Восстанавливает союзнику 4 HP, если он ранен. Мана: 1."],
	"card.shield": ["Щит", "Поглощает один положительный пакет урона объёмом до 6 HP. Мана: 1."],
	"card.summon": ["Призыв", "Призывает помощника на допустимую свободную клетку. Мана: 1."],
	"card.raise": ["Поднять мертвеца", "От носителя: свежий труп или кости в пределах 1 клетки, включая свою. Нежить: 16 HP, 0 брони, 6 урона, 4 перемещения. Действует со следующего хода команды; после боя погибает. Мана: 2."],
	"card.return_to_life": ["Возвращение к жизни", "От носителя: воскрешает свежий труп союзника в пределах 1 клетки, включая свою, с 12 HP. Эффекты снимаются; действует со следующего хода команды. Мана: 4."],
	"card.burning": ["Горение", "Накладывает горение и обновляет срок до 2 тиков по правилам состояний боя. Мана: 1."],
	"card.wet": ["Мокрота", "Снимает горение и обновляет мокроту до 3 тиков. Мана: 1."],
	"card.freeze": ["Заморозка", "Накладывает или продлевает заморозку по её обычным правилам. Мана: 1."],
	"card.stun": ["Оглушение", "Устанавливает или обновляет оглушение на 1 ход. Мана: 1."],
	"card.roots": ["Путы", "Устанавливает или обновляет путы на 1 ход. Мана: 1."],
	"card.bleeding": ["Кровотечение", "Добавляет стак кровотечения и обновляет срок до 3 тиков. Мана: 1."],
	"card.fire_imbue": ["Огненное усиление", "Обычные атаки наносят +2 огненного урона в этот ход и два следующих. Мана: 1."],
	"card.poison": ["Яд", "Наносит 4 ед. прямого физического урона. При положительном уроне HP накладывает яд: +1 урон и +1 тик. Тики наносят урон только HP, без брони. Мана: 1."],
}
const PRESENTATION_V09: Dictionary = {
	"card.light_step": ["Лёгкий шаг", "Даёт выбранному живому союзнику 2 временных очка перемещения до конца хода команды. Они расходуются первыми; карту можно сыграть один раз за ход команды. Мана: 1."],
	"card.binding_thread": ["Связующая нить", "Связь носителя с союзником в 2–4 клетках по прямой или диагонали одной высоты. Врагам между ними — 3 огненного урона без горения; стена блокирует. Мана: 2."],
	"card.fire": ["Огненный импульс", "Наносит 4 ед. огненного урона одной живой вражеской цели. Мана: 2."],
	"card.heal": ["Лечение", "Восстанавливает раненому союзнику 5 HP. Мана: 2."],
	"card.shield": ["Магический щит", "Даёт союзнику независимый слой защиты на 5 урона. Неизрасходованный слой исчезает перед началом второго следующего хода цели. Мана: 2."],
	"card.summon": ["Призыв", "Призывает помощника на свободную клетку: 6 HP, 3 атаки, 0 брони, 3 перемещения, 3 равновесия, 1 воздействия и 2 восстановления. Действует со следующего своего хода. Мана: 4."],
	"card.raise": ["Поднять мертвеца", "Из трупа или костей создаёт помощника с 5 HP, 2 атаки, 0 брони, 3 перемещения, 3 равновесия, 1 воздействия и 2 восстановления. Это не воскрешение наёмника; действует со следующего своего хода. Мана: 3."],
	"card.burning": ["Горение", "При броне ниже половины максимума или без брони добавляет стак горения. Каждый стак наносит 2 огненного урона в начале хода и действует 2 тика. Мана: 1."],
	"card.wet": ["Облить", "Снимает горение и обновляет мокроту до 3 тиков. Мана: 1."],
	"card.freeze": ["Заморозить", "Требует броню ниже половины максимума или её отсутствие. Мокрую цель замораживает на 1 ход, сухую сначала обливает. Мана: 3."],
	"card.stun": ["Оглушение", "Устанавливает или обновляет оглушение на 1 ход. Мана: 5."],
	"card.roots": ["Путы", "Устанавливает или обновляет путы на 1 ход, удваивая текущий запас равновесия при первом наложении. Мана: 4."],
	"card.bleeding": ["Кровотечение", "При броне ниже половины максимума или без брони добавляет стак на 3 тика: 1 HP за стак в начале хода и 2 HP за стак за каждую пройденную клетку. Мана: 3."],
	"card.fire_imbue": ["Огненное усиление", "Каждый розыгрыш даёт независимый слой: обычные атаки наносят дополнительно 2 огненного урона сейчас и в два следующих хода. Мана: 3."],
	"card.poison": ["Яд", "Наносит 3 физического урона. При положительном уроне HP добавляет 2 стака яда: они наносят 2, затем 1 HP в начале следующих ходов. Мана: 2."],
}

static func ids_for_version(version: int) -> Array[String]:
	if version == VERSION: return IDS.duplicate()
	if version == VERSION_V09: return IDS_V09.duplicate()
	return []

static func catalog_id_for_version(version: int) -> String:
	if version == VERSION: return CATALOG_ID
	if version == VERSION_V09: return CATALOG_V09_ID
	return ""

static func valid_catalog(id: String, version: int) -> bool:
	return not id.is_empty() and id == catalog_id_for_version(version)

static func all(version: int = VERSION) -> Array[MageCardDefinition]:
	var result: Array[MageCardDefinition] = []
	for type_id: String in ids_for_version(version): result.append(_definition(type_id, version))
	return result

static func get_card(type_id: String, version: int = VERSION) -> MageCardDefinition:
	return _definition(type_id, version) if ids_for_version(version).has(type_id) else null

static func default_base_types() -> Array[String]:
	return DEFAULT_TYPES.duplicate()

static func valid_base(types: Variant, version: int = VERSION) -> bool:
	if typeof(types) != TYPE_ARRAY or types.size() != 10: return false
	var allowed := ids_for_version(version)
	if allowed.is_empty(): return false
	var counts: Dictionary = {}
	for type_value: Variant in types:
		if typeof(type_value) != TYPE_STRING or not allowed.has(type_value): return false
		counts[type_value] = int(counts.get(type_value, 0)) + 1
		if counts[type_value] > 2: return false
	return true

static func _definition(type_id: String, version: int) -> MageCardDefinition:
	var mechanics: Dictionary = MageCardDefinition.MECHANICS if version == VERSION else MageCardDefinition.MECHANICS_V09
	var presentation: Dictionary = PRESENTATION if version == VERSION else PRESENTATION_V09
	var values: Array = mechanics[type_id]
	var result := MageCardDefinition.new()
	var display: Array = presentation[type_id]
	result.version=version
	result.id=type_id; result.name=display[0]
	result.description=display[1]; result.image_key=type_id
	result.mana_cost=values[3]; result.effect=values[0]; result.parameters=values[1].duplicate(true)
	result.target_policy=values[2]
	return result
