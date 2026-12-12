# Текущий формат боевых снимков

Срез 2026-10-10 по поручению U: единый формат вместо выбора версии по составу
компонентов. Это текущий контракт поверх исторических P02/P03 и последующих
пакетов; frozen-документы не редактируются.

## Формат и граница совместимости

- `UnitState.SNAPSHOT_SCHEMA_VERSION = 10`: базовые поля, `guard_stance`, `creature_kind` и `archetype_id` обязательны.
  С2026-11-22 `creature_kind` — living/undead, `archetype_id` — строка ≤64 UTF-8 байт;
  пустая означает обычного бойца. Clone/restore/guards сохраняют идентичность.
  `action_resources`, `armor`, `bleeding`, `control`, `combat_perks`, `elemental`
  присутствуют только при наличии компонента. Отсутствие не создаёт компонент.
- `ItemSimulationSnapshot.SCHEMA_VERSION = 11`, scope `battle_state_v11`:
  `board_snapshot`, `owners`, `summons` обязательны. Среда, способности, артефакты,
  колода и эффекты карт опциональны с прежними взаимными ограничениями.
  Определения предметов всегда содержат use/charges/armor/summon descriptor;
  записи предметов — charges и armor identity, включая нулевую броню.
  С 2026-10-18 descriptor может содержать `equipment_perks:["extra_attack"]`;
  пустое поле не записывается и отклоняется на входе, как и неизвестные/повторные
  перки или неверные типы. Каталог при restore должен совпадать с descriptor;
  deep copy переносит независимый массив. Счётчик выводится из размещения вещей,
  отдельного поля Unit/perks нет. [Правило и суммирование](EQUIPMENT_ATTACKS.md).
  Для Unit9 добавлены placements103/104/105 (щит/шлем/сапоги), прежние enum
  не изменены. Они требуют canonical intrinsic_v09 ID, соответствующий класс
  и слот; одинаковые intrinsic instances запрещены. Их определения используют
  прежний descriptor без новых полей. Unplaced допустим для сборки/teardown.
  [Баланс и неснимаемый набор](BALANCE_V09.md).
- Старые unit1–9 и item1–10 больше не читаются и не записываются runtime codec.
  Переписывание номера не является миграцией. Повреждённые данные отклоняются;
  корректная текущая форма с неподдержанным номером даёт UNSUPPORTED.
- Это **не формат сохранения профиля**: постоянный файл и граница отказа —
  [SAVE_FORMAT_CURRENT](SAVE_FORMAT_CURRENT.md). D4 остаётся отдельным форматом.
- Для миграции допуск/значения всех 128 составов компонентов сопоставлены
  с независимым эталоном предыдущего producer. После сравнения старый codec
  удалён и из тестов; его исходник и результаты остаются только в отчёте этапа.
  Текущая регрессия проверяет матрицу допуска, значения, связи и roundtrip.

### Вложенные формы с 2026-10-11

Каждый владелец пишет и читает одну версию. Старые формы не восстанавливаются;
внешний DTO проходит прежние строгие проверки. Режим задаётся значением,
а не номером схемы. Unit10 и Item11 остаются текущими оболочками.

| Владелец | Форма / признаки режима |
|---|---|
| BattleBoard | board2, `height_half_steps` обязателен, включая все нули и пустую доску; board1 отклоняется |
| ArmorState | armor4; `shield` / `raised_shield` опциональны; опциональный `fractional:true` включает дробный расчёт V1 |
| BleedingState | bleeding4; обязательны `stacked:bool` и `stacks:int`; опциональный `contributions:Array` включает авторский режим только при stacked |
| ElementalState | elemental4; обязательны `acid_ticks:int`, `poison_stacks:int`, `poison_ticks:int`, `poison_source:Dictionary`; авторский режим содержит оба массива `burning_contributions` и `poison_contributions` |
| CombatPerksState | perks7; все восемь флагов, `uses_bonus_actions:bool` и `reaction_left:int`; при оплате из bonus старый запас строго 0; опциональный `warrior:{ready_turn:int}` — capability и личный откат [Воина](WARRIOR_V1.md) |
| CombatEnvironmentState | environment6; `status_effects:bool`, опциональные collapse/hazards (hazards1; опциональный wall_mount=ledge); status требует collapse, hazards требует status |
| BattleCardEffectState | V1 card_effects3; колода9 использует schema4/rules_version9 с независимыми fire_imbues и пустым pending_revivals; общие ordinary_attacks/host/light_step/death fields сохранены. Schemas1/2 и смешанные режимы отклоняются; [V1](HOST_POSSESSION_V1.md), [v0.9](BALANCE_V09.md) |
| BattleAbilityState | abilities3; `ruleset_id` пустой для прежней маны либо `u14-deck-v1`, обязательный `first_team`; прежний режим требует first_team=1 |

С2026-11-05 terrain в board2 допускает ID0–4: прежние FLOOR/WALL/HAZARD/VOID
сохраняют0–3, DEEP_ACID добавлен как4. Неизвестные значения отклоняются всеми
board/item/board-only validators. Форма board2 и остальные номера схем прежние;
каталоги1–3 не мигрируют. [Поведение глубокой кислоты](ENVIRONMENT_HAZARDS_V1.md#глубокая-кислота--2026-11-05).

Вложенные старые номера armor1–3/bleeding1–3/elemental1–2/perks1–6/
environment1–5/abilities1–2 отклоняются. Game modes и их числовые правила
сохранены. Валидаторы событий, guards, UI и колода читают явные признаки режима.
В runtime нет прежних readers и выбора минимальной версии по содержимому.
Неизвестный номер текущей корректной board-формы даёт UNSUPPORTED;
повреждённые типы/массивы не маскируются этим номером. Старые вложенные компоненты
дают отказ валидации, без создания частичного runtime.

## Проверки и владение

### Маркер баланса v0.9 — 2026-11-28

Unit10 допускает опциональное строго целое `rules_version:9`. Отсутствие поля
сохраняет прежний режим; ноль, дробь и неизвестный номер не каноничны.
В режиме9 обязательны конечные неотрицательные целые effective HP_MAX,
BALANCE_MAX и новая дописанная характеристика RECOVERY. Полные board/item
снимки, instantiate и spatial guards сохраняют и проверяют маркер.
Plain Unit codec этот режим отклоняет. Чтение снимка не прогревает live-кэши.
Это допуск нового восстановления в очереди; production factory ещё не
переключена. Правила перехода и оставшийся объём — [BALANCE_V09](BALANCE_V09.md).

Optional `temporary_move_left:float` в Unit10 — положительное подмножество
общего move_points_left, не больше2 и самого общего остатка. Допустимо только
при rules_version9; отсутствие означает0, явный0/NaN/отрицательное отвергается.
Full item snapshot требует часы своей команды в active/closing; terminal
сохраняет исторический остаток завершённого боя. End снимает остаток у всех
бойцов команды, включая погибших и прежнего носителя; refill и ReturnEffects
очищают его. Guard проверяет total и subset, положительный debit тратит subset
первым. Checked clone и restore сохраняют оба значения.

Optional `has_moved:true` в Unit10 хранит фактическое смещение после последнего
своего refill. Поле разрешено только в rules9, отсутствие означает false;
явный false, int и legacy-маркер отклоняются. Board ставит его после успешного
смещения, включая push; не ставит при отказе, той же клетке или расходе move
без перемещения. Refill очищает, ReturnEffects сохраняет историю хода.
Snapshot/checked clone и Spatial Guard переносят значение; moved-фаза ожидает
новое true до сигнала доски. Для бонуса Лучницы используется именно этот факт.

Optional CombatPerks7.kick_v09 хранит ровно `used_serial:int` (0 — ещё не
использован); непустой DTO выдаёт случайный Пинок. Нужны Unit rules9,
archetype fighter и фракция player/enemy. Полный снимок требует часы и serial
не из будущего. Метка не использует legacy warrior.ready_turn Рассекающего удара,
копируется отдельно и сохраняется при refill; новый serial хода разрешает приём.

Optional CombatPerks7.class_v09 содержит `random_active:String` и
`ready_turns:Dictionary`: ровно выбранный случайный ID из пула своего класса
и целые serial0..<MAX_ID по точному набору управляемых откатов. Каталог и
набор ключей задают ClassV09Catalog/State; Unit9 связывает его с archetype_id
и player/enemy. Пустое/неполное/чужое состояние отклоняется. При выборе Cover
или Kick соответствующий прежний capability должен присутствовать, и наоборот;
Fighter сохраняет Warrior DTO фиксированного Cleave. Других случайных активок
этот выбор не выдаёт. Full snapshot требует ability clock: ready не может
опережать текущий serial более чем на CD+1, при serial0 все ready0.
Snapshot/clone/Spatial Guard сохраняют независимый DTO; refill его не сбрасывает.
Каталог дополнительно допускает только точные определения unit.wet/freeze/
armor_restore из ClassV09Kit. Их личные откаты остаются в class_v09,
а внешняя мана и ledger не изменяются. Новых обязательных полей снимка нет.

Optional Unit9.class_effects_v09 — непустой Array[Dictionary], максимум4096.
Каждая запись имеет точные kind:String (blind/fortify), caster_id:int1..<MAX_ID,
team:int0/1, expires_turn:int2..<MAX_ID. Повторы допустимы. Пустое явное поле,
legacy Unit и посторонние ключи/типы отклоняются. Полный envelope требует
ability clock и expires_turn=serials[team]+1, источник rules9/той же стороны
с классом rogue для blind или shieldbearer для fortify; погибший допустим.
Отсутствие поля остаётся прежним состоянием. Clone/guard копируют массив
глубоко; expiry удаляет нужные записи до увеличения serial и клеток.

В режиме9 optional `status_order:Array[String]` хранит уникальные активные
burning/bleeding/acid/poison в порядке последнего наложения. Пустое поле не
пишется и отклоняется; отсутствие допустимо только без активных состояний.
Elemental4 содержит optional непустую `poison_queue` с целочисленными записями
`source/numerator/denominator=1`; сила положительна, сумма ≤MAX_EXACT_HP,
не более4096 записей. `poison_stacks` и `poison_ticks` равны длине очереди,
`poison_source` — источнику последней записи. Эти поля запрещены без режима9.
Старые authored contributions запрещены в9; burn/bleed stacks ограничены
MAX_EXACT_HP/2 для безопасного удвоения. Порядок/очередь копируются независимо,
Spatial Guard закрепляет оба; status events несут rules_version и order before/after.

В режиме9 Armor4 допускает optional `protection_v09` с вложенной схемой1:
`next_layer_id`, `shield_layers`, `raised`. Пустое поле, legacy shield/raised_shield
вместе с ним, либо защита вне in_battle отклоняются. Поле запрещено без Unit9.
Каждый слой имеет id/order, остаток1–5 и expires_turn; нулевые слои удаляются.
ID возрастают и меньше next_layer_id. Raised хранит active, remaining0–6,
ready_turn и пару blocked_root/blocked_group; нулевой ready допускается только
до первого применения, иначе минимум3. Все поля целые в точных границах модели.
Guard закрепляет общий armor DTO; новые protection events проверяются по своему
самодостаточному переходу, независимо от последующих мутаций live-состояния.
Полный item snapshot с protection_v09 требует abilities с командным календарём.
Для poison_queue проверяются card-capability всех записей, включая старые;
исторический автор attack может уже отсутствовать на доске, как у прежних
authored contributions. Последний poison_source не заменяет обход всей очереди.

### Общие проверки

Точные runtime-типы, stats/vitals ownership, action owner, диапазоны и связи
компонентов проверяются при каждом capture. Unit validator не копирует DTO и
не спускается рекурсивно через предыдущие схемы. Без fractional броня требует
целые HP и effective HP_MAX; с fractional допускает конечные дроби;
наличие elemental требует stacked bleeding4,
а одновременно активные burning/bleeding недопустимы.

### Режим V1 с 2026-10-15

Отсутствие новых полей сохраняет legacy-режим, а `fractional:false` не является
канонической формой. При fractional HP/щит/остатки grants/items и их дельты
принимают конечные int/float от 0 до `2^53−1`; числа переносятся без усечения.
Пять ID характеристик дописаны в StatTypes, прежние ID не изменены.

Запись вклада — `{source:Dictionary,numerator:int,denominator:int}`; дробь
положительна, сокращена, источник имеет прежнюю форму attack/mage/cell.
Порядок записей — порядок ещё действующих наложений, число равно stacks,
максимум 4096. Даже пустой массив сохраняет authored capability.
Авторский режим требует fractional armor; последний source не заменяет
массив. Источники прошлых наложений не требуют живого/присутствующего автора.
`status_snapshot` в результате тика переносит выбранный credit ID после
проверки вкладов; текущие источники атак продолжают требовать ссылку на юнита.
Семантика суммы/срока/кредита — [V1](CHARACTER_ATTRIBUTES_V1.md).

Unit10/Item11 и вложенные номера сохраняются: это явные режимы действующей
формы, а постоянный профиль отдельно переходит на save v7. Все полные копии,
clone/restore, foreground/worker и presentation DTO несут одинаковые значения.

Item capture сохраняет свежий аудит live-графа, полный обход raw-значений с
лимитами и проверки owner/item/effect/source/deck связей. Только созданный внутри
того же вызова и уже проверенный board DTO повторно не проходит проверку формы
доски. Он не выдаётся наружу до завершения capture. Внешние `from_dict` и
`instantiate` проходят полную проверку; никакой проверки «только в debug» нет.

При instantiate после проверки envelope доска восстанавливается непосредственно
через `BattleBoard.from_snapshot_dict`, который проверяет свой DTO. Промежуточный
`SimulationSnapshot.from_dict` с дополнительным копированием и нормализацией
больше не нужен. Каталог определения строится один раз на владельца.

Копии runtime, DTO, RNG и счётчиков остаются независимыми. Порядок команд,
события/steps, FAULTED-префикс, summon checkpoint и worker lifecycle не меняются.

### Яд — 2026-10-17

Elemental4 принимает только текущую точную форму; elemental3 отклоняется.
Нулевые poison_stacks/ticks требуют пустой source; активные — положительных
обоих счётчиков и проверенного source. В authored-режиме число записей равно
силе, оба массива обязательны даже пустыми. Copy/restore/guard включают весь
DTO; старые Unit10/Item11/envelope и постоянный save v7 не меняются.
Исторические авторы разрешены только у authored-вкладов; обычный attack-source
требует существующего юнита. Карточный mage source25 требует deck, legacy26 — нет.
Старые source ID сохраняются. Правила — [K17](STATUS_EFFECTS_NEXT.md).

### HP и экипировка при восстановлении

Решение §7.7: существующие `from_snapshot_dict`/`instantiate` — явная граница
восстановления состояния; дополнительный setter или повторный equip не нужны.
`UnitState.from_snapshot_dict` сначала восстанавливает весь `StatsBag`, включая
модификаторы экипировки, затем `Vitals.from_dict` присваивает HP/balance/is_alive.
Это не лечение/урон/воскрешение и не испускает соответствующие сигналы.
По U2026-11-15 `vitals.balance` допускает только целое значение в прежнем
`TYPE_FLOAT`; дробный runtime/DTO отклоняется без молчаливой нормализации.
Правило и события — [BALANCE_INTEGER_V1](BALANCE_INTEGER_V1.md).
После восстановления доски item builder связывает ledger и зарегистрированные
фасады через `_restore_registered`; эффекты экипировки повторно не активируются.
HP выше базового максимума сохраняется относительно эффективного максимума.

Этот порядок отличается от живого equip/unequip и правил лечения хаба.
Не менять их под видом загрузки. Схемы, внешний validation и prepare-изоляция
сохранены; `test_restore_vitals.gd` проверяет полный/раненый/нулевой HP с
активным HP_MAX-предметом, canonical roundtrip и две независимые ветки.

## Изоляция каталога штатного прогноза

`ForecastSimulation.prepare` (Attack/Move/Action, restore и opt-in clone) и
`TurnForecast.prepare` после успешного свежего capture используют общий
`ForecastDefinitionCopy.copy_catalog`. Все определения копируются через
`duplicate_deep(Resource.DEEP_DUPLICATE_ALL)`: внешние `.tres` эффектов и
шаблонов призыва больше не остаются ссылками на live. Класс `Item` поддержан
наравне с `ItemDef`; порядок обхода и выбор последнего определения одного ID прежние.

Перед любым дублированием проверяется metadata каждого исходного ItemDef,
его эффектов и ненулевого SummonDefinition, включая повторяющиеся ID владельцев.
Допустимы значения и вложенные контейнеры с такими значениями. Object (также
Resource/RefCounted/Node/Script), Callable, Signal и RID запрещены и в ключах,
и в значениях. Циклы, глубина более 32 и более 50000 посещений metadata всего
каталога дают `preview/unsupported_definition_metadata`; Prepared не содержит
каталога/context/clone и не запускает Thread. Предшествующие guards сохраняют
приоритет отказа, в частности `turn/unsupported_runtime` у TurnForecast.
Value-only metadata сохраняется в независимых контейнерах; live не меняется.
Capture/сверка каталога строят summon descriptor прямо из уже проверенных значений,
без промежуточного `Resource.duplicate`: metadata не входит в DTO и до gate не копируется.

Это граница копирования определений, а не повторный аудит всей доски или кэш.
`instantiate(definitions)` по-прежнему полностью проверяет внешний DTO/каталог,
а builder использует переданные определения. Он сам не обещает копию произвольного
живого каталога: независимость от live обеспечивает prepare. Прямой потребитель
Prepared (`battle_click_attack`) получает тот же отделённый каталог. Правила,
очередь, RNG, worker lifecycle и live execution этим срезом не изменены.
Свидетельства: `test_reports/restore-isolation-20261010/REPORT.md`; команды — TESTING.

## Общий runtime validator

`BoardSnapshotValidator` владеет preflight и порядком code/reason/unsupported IDs
для `SimulationSnapshot.capture_board` и opt-in audit. Проверки формы доски
принадлежат `BattleBoard`, бойца/компонентов — `UnitState`, характеристик —
`StatsBag`/`Stat`; эти же методы используют их snapshot producer. В harness
больше нет отдельной ручной реализации допуска. Проверка статусных источников
общая для runtime и внешнего DTO; preflight по-прежнему предшествует stale-cache.

Аудит свежий и синхронный: не строит board/unit/stats/modifier DTO, сохраняет
малые DTO компонентов и не прогревает кэш. `OK` с null snapshot означает только
проверку текущего графа. Внутренние unchecked builders вызываются сразу после
проверки в том же вызове; reusable token, кэш или worker-разрешение не создаются.
Расчёт HP_MAX runtime чистый, в прежнем порядке операций.

При захвате доски preflight требует точный класс BattleBoard. Производитель
`to_snapshot_dict` проверяет весь полученный DTO. До копирования и нормализации
`SimulationSnapshot.capture_board` проверяет неподдерживаемые данные и источники
статусов, не повторяя проверку формы той же доски. Для внешнего `from_dict`
остаются все проверки envelope и доски. Восстановление по-прежнему проверяет DTO.

При проверке DTO бойца Stat считает итог по `evaluation_order`. StatsBag хранит
его вместо флага встреченного ID в локальном словаре. Любая ошибка формы или
неконечный итог отклоняют весь набор. Только после успеха UnitState использует
значения для ограничений брони и трёх обязательных целых характеристик v0.9.
Отсутствующий HP_MAX по старым правилам брони по-прежнему означает ноль.
Загрузка объектов через Stat и StatsBag остаётся отдельной операцией.

Admission и canonical fingerprint сверяются с 236 результатами исходного HEAD
`84cb7b4830f59dafd78569d1895cd4df1f9e0483`, записанными до изменения production:
`tools/demo/board_validator_baseline.json`. Это независимый эталон, поскольку
сравнение capture и audit теперь использует общие правила. Полная матрица и
clone lifecycle остаются opt-in; команды — TESTING, свидетельства —
`test_reports/shared-validator-20261010/`. Clone в игру не подключён.

## Гипотезы производительности

`revision` учитывает команды, `board_version` — изменения доски. Они не покрывают
прямые мутации HP/stats/item/definition/lifecycle и потому не образуют полный ключ
кэша. Полная проверка fingerprint требует свежего capture и сама имеет стоимость.
Долгоживущий кэш этим срезом не вводится. Для него нужен общий механизм инвалидации
всего графа либо действительно неизменяемый опубликованный снимок.

`tools/demo/profile_snapshot_strategies.gd` сравнивает capture/instantiate,
fingerprint guard и прямое копирование доски на 6/24/96 бойцах. Время допуска
включено в audited direct clone. Это эксперимент только с доской: предметы,
колода, реакции и передача полного графа worker ещё не реализованы в clone API.
Он не вызывается из игры. Первый замер с проигрышем на 96 не воспроизведён:
три повтора неизменённого benchmark и четыре парных прогона с прямым/обратным
порядком размеров показали выигрыш и на 96. В парных прогонах медианы audited
clone 62.648–68.294мс, capture/restore 89.665–97.121мс; рост clone 24→96 —
3.98–4.28 раза. Это наблюдение данного fixture, не доказательство асимптотики.
Причина прежних 145.369мс неизвестна: старый лог не сохранял сырые samples/фазы.

Режим `--clone-breakdown` сохраняет сырые парные samples, чередует стратегии,
отдельно измеряет capture/build/cleanup; `--reverse` меняет порядок размеров.
Проверки DTO, независимости stats/vitals и очистки death callbacks вне тайминга.
Отдельная инструментированная проба показывает стоимость direct_unit/add_unit.
На 96 capture-аудит занимает около 81% времени audited clone; это полный capture
с DTO, а не минимальный валидатор. `add_unit` не объясняет прежний скачок.
Свидетельства — `test_reports/clone-growth-20261010/`.

## Эксперимент свежего runtime-аудита

`tools/demo/board_audit_probe.gd` и `profile_board_audit.gd` — отдельный opt-in
эксперимент, не production API. Аудит не строит board/unit/stats/modifier DTO,
не копирует и не нормализует большой снимок. DTO компонентов и их существующие
валидаторы сохраняются; это не отсутствие всех аллокаций. Успешный результат
содержит только допуск (`OK`, `snapshot = null`), не публикует снимок и не может
переиспользоваться после мутации графа или передачи владения.

Сохраняются свежий обход, точные runtime-типы, порядок отказов, stale-cache,
vitals/stats и action ownership, диапазоны, формула в исходном порядке,
зависимости компонентов и ссылки источников. Production capture/restore,
внешние DTO и проверки item/deck/worker не меняются. Ручные дубли исходного
эксперимента заменены общими runtime-проверками по разделу выше; проверки
существующих вложенных форматов не сокращались.

В 224 сценариях (включая 128 сочетаний компонентов) совпали code/reason/IDs;
проверены повторный свежий аудит, отсутствие live/cache/signal мутаций, DTO и
вложенная изоляция клона на совместимых fixture. Четыре парных прогона 6/24/96
сохранили live ItemSnapshot/RNG/counters/UnitId и cleanup. На96 медианы clone
с runtime-аудитом 19.828–20.093мс, с capture-аудитом 63.474–65.235мс,
capture/restore 89.871–92.703мс. Это board-only CPU, не FPS/hover/полный clone.
Сырые samples, методика и проверки — `test_reports/board-audit-20261010/`.

Архитектурная граница: нынешний capture допускает неполную occupancy, совпадающие
cell без occupancy и unit.height, отличный от клетки. Старый `direct_board`
через `add_unit` не сохраняет все эти состояния, поэтому остаётся fixture-only;
допуск нового аудитора не ужесточён ради него. Точный экспериментальный clone
описан ниже; старый fixture остаётся эталоном прежнего benchmark.

## Эксперимент точного board clone

`tools/demo/board_clone_probe.gd` — opt-in harness, не production API.
`clone_board` в одном синхронном вызове заново проверяет текущий граф через
экспериментальный runtime-аудит и при OK создаёт отдельную доску. При отказе
сохраняет code/reason/unsupported IDs, не публикует board или DTO. Допуск нельзя
хранить для следующего вызова либо передавать worker; unchecked builder служит
только фазовым замерам сразу после проверки на принадлежащем harness графе.

Копирование повторяет семантику snapshot restore: сохраняет геометрию, явную
occupancy, регистрацию живых/мёртвых, cell и независимый unit.height, version,
скаляры, состав компонентов и порядок вычисления/локальные slots модификаторов.
`add_unit` не вызывается. Неполная occupancy, несколько бойцов в одной клетке,
полувысоты и нулевая площадь не нормализуются. Stats/vitals/компоненты принадлежат
клону; общие runtime-ссылки исходных бойцов разрываются как при restore. Кэш
характеристик создаётся холодным, внешние подписчики не копируются; каждая
регистрация получает собственный death callback, отключаемый при remove/resize.
Board/unit/stats/modifier DTO не строятся; малые DTO компонентов сохранены.

`profile_board_clone.gd` сравнивает допуск с production capture на всей матрице
эксперимента и каждый успешный случай — с capture/restore, включая пограничную
occupancy/height. Проверяются изоляция, source purity/cache/signals, свежесть после
мутации без изменения version, UnitId, локальные события move/death/remove,
повторная смерть и cleanup. Фазовые замеры 6/24/96 сравнивают capture/restore
с точным клоном под capture-аудитом и runtime-аудитом; проверки вне тайминга.
Результаты — `test_reports/board-clone-20261010/`; команды — TESTING.

Допуск и результат production capture/restore сохранены общим validator.
Локальный board clone не разрешает перенос всего графа/порядка команд в worker.
Полный item-граф и отключаемый потребитель описаны ниже; кэша нет;
локальная parity доски не доказывает очередь, preview/live/worker или ускорение FPS.

## Эксперимент clone полного item-графа после capture

`tools/demo/item_graph_clone_probe.gd` — opt-in эксперимент, без вызовов из игры.
Каждый `clone_state` синхронно выполняет полный `ItemSimulationSnapshot.capture`:
его свежий аудит, DTO, raw-лимиты и проверки межветвевых ссылок сохраняются.
Отказ возвращает исходные code/reason/IDs, без state/snapshot. При успехе точный
board clone читается сразу из того же live-графа, а owners/items/effects/facades,
summons и опциональные ветви собираются по локальному проверенному DTO.
Внешние DTO или каталоги этот вход не принимает; сохранённого допуска нет.
Успешный результат содержит отдельный runtime state и `OK` с null snapshot.

Каталог определений отделяется как при `ForecastSimulation.prepare`; определения
призыва дополнительно разделяются по владельцам, как при instantiate. Новые
владельцы ссылаются на новую доску, facades — на своих владельцев. Опциональные
abilities/environment/artifacts/deck/card_effects используют действующие codecs.
Это гибрид с полным capture, а не runtime-аудит всего графа без DTO. Item-ветвь
собирает один внутренний `ItemSimulationSnapshot._build_checked_state`: тот же
builder вызывает `instantiate` после прежней полной проверки внешнего DTO,
каталога и восстановления доски. Builder не проверяет произвольный вход и не
выдаёт допуск: его вызывают сразу после проверки с соответствующими DTO/board/
definitions. Ручная вторая реализация сборки в harness удалена.

`profile_item_graph_clone.gd` сравнивает полный DTO/canonical bytes, вложенную
изоляцию, свежесть без revision/version, lifecycle и cleanup с capture/restore.
Исполнение команд на восстановленном и клонированном графах сравнивает before/after,
receipt/events/steps/publications/RNG/counters/admission, включая отказ и FAULTED.
Обычный preview/live служит дополнительным контролем. Opt-in
`item_clone_transfer_probe.gd` переносит каждый restore/clone fixture в настоящий
Thread с отдельными context/RNG/rules/queue/command/sink. До передачи проверяются
runtime/Resource/container identity относительно исходника, metadata и сигналы;
разрешены только перечисленные fixture-типы и death callbacks собственной доски.
Это диагностический ownership gate известного графа, не production-разрешение
произвольных объектов. После передачи пакет не читается до join; повторный запуск
отклоняется. Проверены отказ запуска, discard/join, мутация исходника после
передачи и cleanup; FAULTED использует sink, принадлежащий только копии.
Сам harness не меняет входы штатных worker. Отдельный потребитель clone описан
ниже; BattleExecutionWorker по-прежнему получает целую session.
CPU сравнивает две стратегии с одинаковым fresh capture и detached catalogue,
включает cleanup, сохраняет сырые samples; фазы вложены в total. Не FPS/hover.
Единый builder и потоковая parity ограниченных fixtures подготовлены. Этот
harness не включает clone в игре. Команды — TESTING; исходные CPU-свидетельства —
`test_reports/item-graph-clone-20261010/`, сборка/ownership/Thread —
`test_reports/item-clone-worker-20261010/`.

## Отключаемый clone в штатном ActionForecastWorker

Обычный запуск использует capture/restore. Аргумент `--forecast-clone` после
`--` включает эксперимент в `BattleDemoSession.prepare_action_forecast`;
локальный переключатель session — `forecast_clone_enabled`. Он не сохраняется
в profile или snapshot. Атака, движение, TurnForecast и live execution сохраняют
прежние входы. Общий BattleDemo/HeroHubBattleView используют прежний путь
запроса/подготовки/публикации ActionForecastWorker.

`ForecastSimulation.prepare(..., use_clone=true)` выполняет прежние guards,
полный свежий capture и отделение каталога/context/RNG/queue/command. В
opt-in пакете каталог использует `duplicate_deep(DEEP_DUPLICATE_ALL)`, чтобы
отделить также внешние вложенные `.tres` эффектов и SummonDefinition. В том же
синхронном вызове `CheckedBoardClone` копирует проверенную доску, а общий
`ItemSimulationSnapshot._build_checked_state` собирает остальной граф. Board
probe делегирует этому же builder. Capture DTO сохраняется для snapshot_before
и fallback; успешный допуск не переиспользуется, кеша между запросами нет.
Сборка клона оплачивается главным потоком; это отдельная граница замера.
Для режима9 ручной copier сохраняет rules_version и копирует status_order
без общей ссылки. Они не заменяются legacy defaults в opt-in пути.

`ActionForecastWorker.start` синхронно переносит Prepared в собственный пакет,
помечая исходный consumed и забирая ссылки. Повторный start/run отвергается до
доступа к графу. Вызывающий не сохраняет и не читает внутренние ссылки во время
исполнения. Непереданный пакет закрывается через `discard_prepared`; отказ
команды/RNG/ОС тоже закрывает готовый клон. Успешное исполнение закрывает граф
в конце run_prepared, а take/close всегда присоединяют Thread.

Для clone-пакета `ForecastCloneGuard` проверяет известные runtime-типы,
script-поля, metadata, сигналы и точный состав реестра death callbacks.
Metadata допускает только значения и их контейнеры: Object любого типа,
Callable, Signal и RID запрещены также во вложенных значениях и ключах.
`Resource.duplicate(true)` сохраняет некоторые RefCounted в metadata по ссылке,
поэтому известного типа здесь недостаточно для доказательства изоляции.
Допускаются только собственные death callbacks доски.
Неизвестные объекты, Node, Script, Callable/Signal и превышение бюджета
отклоняются. Это проверка переносимого пакета, не новый snapshot admission.
При отказе клон закрывается, пакет без него проверяется заново и использует
штатный restore. Если и этот пакет небезопасен, возвращается
`preview/unsupported_worker_graph` без запуска. Отказ ОС остаётся
`preview/worker_unavailable`; синхронного исполнения на main не добавлено.

UI сохраняет generation, проверку текущей session/actor/revision/цели и прежние
проверки свежести. Отмена не прерывает команду: результат отбрасывается после
join; новый запрос готовится только после освобождения worker. Fallback не
перечитывает live и проходит ту же проверку актуальности перед публикацией.

Opt-in `profile_forecast_clone.gd` проверяет целого потребителя, все семейства
его команд, before/after/events/steps/publications/RNG/counters/admission,
FAULTED, ownership, свежесть, refusal/fallback/discard/join. Подписчик для записи
публикаций и внесения fault создаётся только внутри тестового потока после gate.
Парные CPU-замеры включают prepare, admission/launch и execute/join/cleanup;
проверки результата выполняются вне замера. Это CPU fixtures, не FPS/GPU/F5.
Команды — TESTING; результаты — `test_reports/forecast-clone-20261010/REPORT.md`.
Эксперимент выключен по умолчанию; измерения не разрешают включить его автоматически.
Обычный restore не проходит этот полный clone gate. Оба пути используют общую
границу копирования каталога, описанную в разделе «Изоляция каталога штатного прогноза».

Команды — [TESTING](TESTING.md). Свидетельства и измерения с границами сравнения —
`test_reports/snapshot-current-20261010/`. Производственная сцена с `_process`
включённым проверяется отдельно; синтетический рост не является прогнозом FPS,
а технический прогон не закрывает ручной F5/Editor/DPI/GPU.

С2026-11-22 записи трупов environment6 содержат `remains`, `fresh_turns_left`
и `fresh_round_pending`; строгие формы и срок принадлежат [D5](ENVIRONMENT_D5.md#свежие-трупы-и-кости--2026-11-22).
Unit9/environment5 отклоняются без миграции; формат постоянного профиля прежний.

В control1 опциональный `broken_while_entangled:true` хранит срыв во время Пут.
Поле отсутствует при false; явный false, не-bool, неизвестные ключи и true без
`entangled_turns:1` отклоняются. Unit10 допускает этот флаг только вместе с
`rules_version:9`. Clone/restore и spatial guards сохраняют его независимо;
снятие Пут удаляет поле. Числовой переход — [баланс v0.9](BALANCE_V09.md).

CombatPerks7 допускает опциональный непустой `cover_v09` с точными полями
`schema_version:1`, `target_id`, `expires_turn`, `ready_turn` (все int).
Неактивное состояние имеет target/expiry0; ready0 либо>=3. Активное требует
target>0, expiry>=2, ready=expiry+1. Сроки ограничены MAX_EXACT_HP, target —
обычной границей UnitId. Unit10 разрешает его только rules9/shieldbearer,
без legacy mode=COVER и без ссылки на самого себя. Полный envelope требует
abilities clock; выбранная цель может уже погибнуть, геометрия проверяется
при срабатывании. Отсутствие DTO означает отсутствие случайной активки.
Копирование сохраняет выбор и cooldown независимо от guard_stance; возврат
очищает target/expiry, сохраняя cooldown. Профиль сохранений этим не меняется.
