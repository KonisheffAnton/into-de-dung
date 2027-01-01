# Проверка проекта

Трог и четыре формы (2026-12-06): `python tools/demo/isolate.py --render-check
--only trog trog_presentation class_showcase class_showcase_ui
troglodyte_cannibalism_presentation tamed_troglodyte_visual --screen 0` одной строкой.
`trog` исполняет настоящую команду на зарегистрированных телах, сверяет
оплату/ступени/ремонт, HP, guard callbacks и полный preview/live/restore.
`trog_presentation` проверяет per-unit skin, старый buff до новой формы,
камень/смерти, skip/cancel и 4:3→2:1→4:3; сохраняет поле и сравнительный ряд.
Источники отдельно: `python tools/art/build_trog_skins.py --check`.
При изменении команды дополнительно `--check --only core action_event_validator`;
правила и округление — [контракт Трога](SICK_HOBGOBLIN_V1.md).
Ручной F5, баланс и художественная оценка интеграции остаются отдельными.

Замедление Трогов: оба art-builder с `--check`, затем
`python tools/demo/isolate.py --render-check --only character_skins animation_timing sick_hobgoblin
trog_presentation tamed_troglodyte_visual --screen 0` одной строкой.
Проверяются длительности всех четырёх форм, кадр16 копания, отсутствие ранней
смены формы и skip/cancel; общий темп и приручённый троглодит прежние.

Расстановка Трогов: `python tools/demo/isolate.py --render-check --only
class_showcase class_showcase_ui trog trog_presentation --screen 0` одной строкой.
`class_showcase_ui` проходит настоящее меню→хаб→первый бой и проверяет все
четыре формы в исходном окне до pan/zoom, затем4:3 и возврат2:1. PNG
`trogs-opening-*.png` сохраняются в `class-showcase-screenshots/` отчёта.

Каннибализм/темп анимаций (2026-11-29): `python tools/demo/isolate.py
--render-check --only troglodyte_cannibalism_presentation animation_timing
tamed_troglodyte presentation_contact presentation_ranged presentation_attack_styles
presentation_environment death_feedback battle_presentation_owned
hub_card_presentation host_glow acid_tile_animation tamed_troglodyte_visual
sick_hobgoblin archer_idle --screen 0` одной строкой. Прыжок проверяется
реальной командой/прогнозом, на своей/соседней/приподнятой клетке, с отказами
и callback-мутациями; GPU — рёв/прыжок/кровь/лечение, skip/cancel/final и resize.
Осмотреть PNG jump/contact на настоящих спрайтах. `animation_timing` проверяет
реальные входные секунды, старые покадровые пробы переводят авторское время
через общий коэффициент. При изменении команды дополнительно core и
action_event_validator; ручной F5 и художественная приёмка отдельно.

Баланс v0.9 (2026-11-28): `python tools/demo/isolate.py --check --only
balance_v09_rules hero_direct_progression balance_v09_recovery
balance_v09_hit_calculation balance_v09_armor_runtime balance_v09_attack
balance_v09_hit_integration balance_v09_equilibrium balance_v09_control_state
balance_v09_spatial balance_v09_poison balance_v09_statuses
balance_v09_protection balance_v09_protection_runtime
balance_v09_cover balance_v09_cover_runtime balance_v09_cover_geometry
balance_v09_reactions balance_v09_temporary_move balance_v09_movement_actions
balance_v09_fighter balance_v09_class_passives class_v09_state
balance_v09_fire_arrow balance_v09_mage_support balance_v09_class_attacks
class_v09_effects balance_v09_class_effects balance_v09_root_shot
class_v09_series_rules balance_v09_class_series balance_v09_series_edges
class_v09_equipment balance_v09_equipment balance_v09_equipment_edges` одной строкой.
Огненная стрела/классовые откаты: passives/fighter/movement_actions,
status_effects/statuses, schema/restore, combat_perks_state/ability_catalog,
counterattack/equipment_attacks и clone-worker; реальный полный бой отдельно.
Классовые пассивки дополнительно: spatial/movement_actions/temporary_move/reactions,
schema/restore/clone-worker, legacy move/ally_transit/push_chain и core.
Воин дополнительно: warrior_class/armor_recovery/armor_integration/healing_item,
expedition_artifacts, movement_actions/recovery/protection_runtime и прогнозы.
Пинок/отход дополнительно: warrior_class/safe_retreat_integration/ally_transit,
spatial/chain, реакции, temporary_move, schema/restore и прогнозы.
Временное движение дополнительно: host_cards/return_effects/mage_return,
schema/restore, cover/reactions, spatial_guard_stats и action_clone_worker.
Реакции дополнительно: core_reactions/counterattack/reaction_bonus,
safe_retreat_integration, cover_runtime и проверки прогнозов.
Прикрытие дополнительно: core_reactions/counterattack, spatial/statuses,
snapshot/restore и проверки прогнозов; графический набор отдельно от headless.
Защиты дополнительно проверяются legacy raised_shield_state/raise_shields/spell_shield,
armor_battle/armor_snapshot, schema/restore и workers/core.
Для состояний дополнительно status_models/status_snapshots/status_effects,
status_contributions, acid/poison/hazards/bleeding и worker/restore suites.
Для пространственного пакета дополнительно
`integer_balance control_package push_chain push_chain_reactions
current_schema_boundary forecast_restore_isolation spatial_guard_stats core`.
Один isolated runner; root project не импортировать. Эти проверки не включают
ручную игровую приёмку. Профили/миграция/начало похода и карты9 доступны
отдельными labels: `--list-checks` показывает все зарегистрированные наборы
`balance_v09_*`, `hero_hub_v09_*`, `hero_v09_*`, `expedition_v09_*`,
`battle_v09_*`. Для BT9: `--check --only battle_v09_ai battle
battle_execution_worker battle_v09_session` одной строкой. UI9 дополнительно
проверяется `--render-check --only battle_v09_ui` и осмотром двух PNG.
Итоги9: `--check --only expedition_v09_outcome expedition_v09_flow
expedition_v09_runtime hero_hub_v09_store hero_hub_v09_profile
expedition_transitions expedition_postbattle mage_deck_expedition`. Runtime
проверяет настоящий factory/death queue/outcome и запись/чтение отчёта в
изолированном профиле. Это не сравнительный бой политик ИИ.

Полный бой 3×6 в обычной комнате после старта — `--check --only balance_v09_full_battles`.
Два состава×три политики×два повтора; реальная очередь, карты и оба RNG.
JSON записывается в `user://balance-v09-full-battles.json` приватного профиля.
Подготовка комнаты синтетическая, измеряемый бой исполняется целиком.
Для12 боёв timeout600s;3–5 ходов — измерение, а не обязательный assert.

В `bleeding_ui` прокрутку проверяем на видимом подробном прогнозе
с переполнением. Колесо над целью должно сдвинуть текст, сохранив сам прогноз.
`forecast_clone_probe` и `item_graph_clone_probe` исполняют набор карт v1
со штатными условиями носителя, геометрии, трупа, каталога атаки и маны.
Ожидается применение, включая сравнение живой команды с прогнозом.

Осмотр9: `--check --only balance_v09_inspection hub_v09_ui` и
`--render-check --only balance_v09_inspection`. Второй маршрут сохраняет
live/published PNG в `user://v09-inspection-captures`; проверить читаемость
прямых параметров, состояний, сумм/сроков слоёв и отсутствие «доп. действия».
Тест также исполняет настоящие Attack/Move/Guard/Raise previews, проверяет
отсоединение опубликованных данных и прогноз изменения регенерации HP.
Регрессии форматирования: battle_inspection_text, battle_forecast_text,
battle_event_text, battle_character_card, status_ui, presentation_reactions;
оба forecast worker и core — при изменении опубликованных значений.

Толчок на контакте (2026-11-25): `--render-check --only presentation_push_slide
presentation_contact presentation_consequences presentation_environment
presentation_ranged presentation_attack_styles battle_presentation_owned death_feedback
--screen 0` через launcher ниже одной строкой. Проверяются одновременное начало
push и возврата атакующего, последовательность after/сигналов, границы группировки,
четыре направления, цепи/падения, скорость/очистка и неизменность боевого состояния.

Для интерфейса9: `--only hub_v09_ui expedition_v09_ui hub_v09_migration_ui` проверяет сохранение
трёх предложений/сброса, retry, резерв/найм/вещи и экраны отчёта/лагеря.
Миграция проверяет точные исходные байты и границу двух записей при закрытии
старого отчёта, отказ backup, новый неопубликованный профиль и активный V1.
`--render-check --only hub_v09_ui` сохраняет четыре PNG хаба в user://
изолированного профиля. Expedition UI использует валидные синтетические
receipt для навигации, не является полноценным боем3v3 или ручным F5.

Актуальный порядок 2026-10-11, сверенный с `tools/demo/isolate.py`.
Это инструкции проверки; прежние прогоны не считаются результатом нового изменения.

Попадание/неблокирующая смерть (2026-11-25):
`python tools/demo/isolate.py --render-check --only death_feedback unit_vital_bars
character_skins mage_archer_skins fresh_remains_visual presentation_contact
presentation_environment presentation_consequences defender_death_routes
rogue_death_routes battle_presentation battle_presentation_owned battle_execution_ui
presentation_ranged presentation_mage presentation_push_slide --screen 0`
(аргументы одной строкой). `death_feedback` проверяет настоящий H1 UI: HP/цифра
при контакте, доступное управление и Guard другого бойца при незаконченной смерти,
тот же renderer на каждой публикации, видимые GPU-пиксели тела и конечную позу.
Остальные наборы сохраняют fall/VOID, скорость/skip/cancel, порядок after,
контакт до отдельного лечения реакцией, full-HP без выбора и peer-маску.
В headless `unit_vital_bars` проверяет геометрию, HUD и порядок слоёв.
Пиксельные проверки перекрытий полос и маски шипов (`environment_visual_contract`)
требуют GPU. В headless они явно отмечены как пропущенные. Для проверки вывода
запускать обе через `--render-check` в изолированной копии.

Носитель и две карты (2026-11-22/23): `python tools/demo/isolate.py --check --full`;
адресно `--render-check --only host_card_geometry host_cards host_expedition
host_selection host_ui host_glow mage_deck_models mage_deck_battle mage_deck_expedition
mage_deck_ui hub_approved_ui hub_dashboard hub_scene_authoring class_showcase_ui
character_skins --screen 0`. Команды одной строкой, runner последовательно.
`tools/art/build_host_glow_anchors.py --check` и `tools/art/build_host_flame.py --check`
проверяют покадровые якоря и точную сборку PixelLab/косметических палитр.
Новые suites покрывают explicit selection/save/retry, once-per-turn/геометрию,
queue terminal priority, permanent-party defeat, preview/worker/live и callback guards.
GPU: диалог/бейдж/минимальное окно, все человеческие облики/позы и движение
верхушки пламени отдельно от пульсации яркости. Это не баланс или ручная F5/DPI
приёмка; [правила и границы](HOST_POSSESSION_V1.md).

Возврат носителя (2026-11-24): адресно `--check --only return_effects mage_return
host_card_geometry host_cards host_expedition host_reselection_ui mage_deck_models
mage_deck_battle mage_deck_expedition` и `--render-check --only host_anchor_view
host_corpse_input host_ui host_glow mage_deck_ui`. Одной строкой; один runner.
`mage_return` проверяет труп/кости/дух, два возврата, повтор/несколько helpers,
вражеское поднятие, pending/refill, очистку, callback FAULTED, factory→outcome→reload,
source29 и повреждённую точку духа. Для core/queue/snapshot изменений также core,
core_reactions, battle_execution_worker, action_forecast_worker, summon_checkpoint,
spatial_guard_stats, forecast_restore_isolation и current_schema_boundary.
После изменения фикстур повторять затронутые suite; прежние baseline отказы
полного набора не объявлять исправленными без повторного доказательства.

Троглодит/останки (2026-11-22): `--render-check --only unit_creature_identity
 tamed_troglodyte tamed_troglodyte_visual fresh_corpses current_schema_boundary
 class_showcase class_showcase_ui battle_character_card` (аргументы одной строкой).
Срез затрагивает snapshot/preview/очередь: также нужны core, armor_integration,
fractional_armor_hit, forecast_clone_probe, collapse_state/collapse_phase,
hazards, raise_forecast, summon_snapshot/summon_checkpoint, status_effects,
presentation_environment. [Правила](TAMED_TROGLODYTE_V1.md),
[итоги](art/tamed-troglodyte-integration-20261122/README.md).

<a id="v09-regressions"></a>

### Регрессии 28 сценариев v0.9 — 2026-12-13

Исходный список — `test_reports/v09-admission-20261212/regression.json`.
Это имена проверок, включая два тайм-аута. Они не обозначают сохранённые бои.
Для повтора использовать `tools/demo/isolate.py --check --full`. Для выборки
передать имена через `--only`, а для проверки вывода запускать
`--render-check --only … --screen 0` в отдельной копии.

| Проверки | Что важно при воспроизведении |
|---|---|
| `attack_d1`, `battle_action_descriptors` | [57 архивных трасс](ATTACK_DAMAGE_D1.md) и [324 описания](BATTLE_HUD_SCENES_V1.md). Не переснимать исходные эталоны |
| `d5_integration`, `summon_definition` | После обычной смерти поднятого проверять [его собственные кости](ENVIRONMENT_D5.md), включая прогноз и восстановление снимка |
| `expedition_v09_start`, `battle_soak_planner` | Маркер результата должен совпадать с runner. Сигнатура тестового наследника включает координату цели |
| `guard_forecast_ui`, `d4_ui`, `d5_ui`, `armor_ui`, `control_ui` | Открыть диагностику и прокрутить видимую полосу. В D4 отдельно проверить колесо над целью. В Guard провести мышь с кнопки на прозрачный текст и за его пределы без смены клетки в обоих ракурсах |
| `turn_forecast_ui`, `raise_forecast_ui` | После колеса отправить отпускание. Проверить следующий клик по реальной кнопке и очистку прогноза |
| `battle_pointer_pick`, `battle_view_reuse`, `presentation_foundation`, `presentation_status` | Наведение на останки при заблокированном ходе, первый видимый угол шва после шага колеса, попадание в движущуюся фигуру с учётом масштаба, классовая замена и позиция статуса относительно полос |
| `defender_idle`, `presentation_consequences`, `presentation_push_slide`, `presentation_support` | Контрольные точки клипов учитывают общий множитель скорости. Ускоренная помощь сохраняет отдельный проход для финальной публикации |
| `defender_death`, `defender_death_routes`, `rogue_death_routes` | Проверять контакт и независимые часы смерти без одновременного автоматического и ручного продвижения. Свежее тело сохраняет последний кадр |
| `character_skins`, `mage_archer_skins` | Сравнивать с отдельной копией изображения. Расставлять бойцов через доску на свободных клетках в границах текущей карты |
| `unit_vital_bars`, `environment_visual_contract` | Headless не ждёт кадр GPU. Пиксели полос, предупреждения, огня и шипов проверять с рендером |

<a id="v09-cannibalize-fault"></a>

Остановка боя v0.9 после прыжка (2026-12-12). На первом поле экспедиции
со свежим телом на E3 провести троглодита с 9/24 HP с D2 через шипы D3.
При 1 HP и кровотечении дать ИИ съесть тело на E3. Сверить прогноз и
исполнение, включая шаги и события. Раньше после лечения до 12,5 HP шаг
`bleeding_movement` давал `armor/invalid_hit` до `hazard_contact`.
Теперь требуется 1 → 13 → 11 HP, затем контакт с плитой без остановки.
Контроль с 10/24 HP после шипов даёт 2 → 13 → 11 HP.
`--check --only tamed_troglodyte balance_v09_inspection battle_character_card`
проверяет исходный сценарий, последнюю единицу лечения, чётный дефицит,
отказ до оплаты, прежние дроби и текст карточки. В обоих ракурсах
с переключением проверить прыжок через `step_enemy` и продолжение боя.
При независимом FAULTED искать одну запись
`BATTLE_FAULT` в логе и подсказку повтора на экране. Целевые проверки
`--check --only battle_execution_ui hero_hub_ui` включают независимую
аварийную остановку и повтор с неизменённой контрольной точки.

Только замена С2/посадка троглодита: `python tools/art/build_troglodyte_skin.py --check`
и `--render-check --only tamed_troglodyte_visual unit_visual_contract character_skins class_showcase_ui`.
Проверяются исходные кадры, тень/лапки на плитке, обе стороны, ракурсы и общий visual lifecycle;
core повторно нужен при изменении боевой логики, а не этих параметров изображения.

## Среда

Нужны Python 3 и Godot; путь к Godot передаётся в GODOT_BIN либо `--godot`.
Запуск проекта — [REPOSITORY_STATE](REPOSITORY_STATE.md). Команды выполняются из корня.
В режимах `--check`/`--render-check` launcher создаёт отдельную чистую копию текущих исходников и профиль, исключая
корневые `test_reports/`, `.godot/` и `docs/`. В новом `test_reports/demo-<id>/`
сохраняются manifest скопированных файлов, логи и при render — PNG.
Для проверки с документацией явно добавьте `--include-docs`, например
`python tools/demo/isolate.py --check --only battle_hud_authoring --include-docs`.
Даже в этом режиме `docs/.gdignore` исключает арт-пробы из импорта ресурсов.
Старые отчёты не импортируются и не перезаписываются.
Рабочие PNG/атласы находятся в `assets/`. Архивные animated WebP не импортируются Godot.
Интерактивный кэш из [REPOSITORY_STATE](REPOSITORY_STATE.md) в проверках не используется.
По умолчанию сохраняются три последние завершённые тестовые копии; логи/PNG
не удаляются. `--keep-project` закрепляет копию для отладки. Границы и исключения
автоочистки — [REPOSITORY_STATE](REPOSITORY_STATE.md#автоочистка-тестовых-копий).

## Изменение игрового кода

Видимость брони без штатной ёмкости (2026-11-22):
`python tools/demo/isolate.py --render-check --only unit_vital_bars presentation_status unit_visual_contract visual_scene_contract --screen 0`.
GPU lifecycle проверяет отсутствие/выдачу/дробный остаток/исчерпание/повторную выдачу,
пустую штатную броню, обе стороны и неизменность HP/равновесия; прогноз видимость не меняет.
Новый сценарий требует capture-mode. [Свидетельства](art/armor-bar-visibility-20261122/README.md).

Переключаемая проекция2:1/4:3 (2026-11-22):
`python tools/demo/isolate.py --render-check --only battle_camera_ui
dungeon_room_comparison visual_scene_contract environment_visual_contract
acid_tile_animation fire29_animation fire29_overlap current_art_zoom
battle_view_reuse battle_hud_input presentation_environment presentation_contact
presentation_ranged unit_visual_contract --screen 0` (одна команда).
Camera suite проверяет реальный клик2:1→4:3→2:1, запрет во время исполнения,
picking/resize и неизменность snapshot/RNG/ресурсов фигур. Dungeon suite
проверяет совпадение рисуемого верха с picking, UV/текстуры, глубину боковин,
стеновые шипы, кислоту и кадр огня; сохраняет `projection-4x3.png` и
`projection-2x1.png` с настоящей первой комнатой. Ручная приёмка отдельно.

Целые очки равновесия и Guard−2 (2026-11-15):
`python tools/demo/isolate.py --render-check --only core integer_balance
balance_recovery push_chain guard warrior_class unit_vital_bars current_schema_boundary
restore_vitals forecast_restore_isolation spatial_guard_stats character_attributes_v1
sick_hobgoblin action_event_validator battle_inspection_text --screen 0`.
Проверяются итоговое округление после множителей, фиксированная защита, кик/цепь,
целые DTO и события, отказ без мутаций, preview/live/RNG/IDs, граница командного хода.
GPU проверяет каждое деление при5/7 очках и zoom50–125%, ноль/плотный порог,
сохранность дробных HP/брони. [Отчёт](art/integer-balance-20261115/README.md).

Удаление букв на телах персонажей (2026-11-15):
`python tools/demo/isolate.py --render-check --only unit_visual_contract
class_showcase_ui --screen 0`. Существующие проверки lifecycle/фигур и реального
меню→хаб→поход дают GPU-кадр без букв; имена карточек и полосы остаются прежними.
[Отчёт](art/unit-letter-removal-20261115/README.md).

Замена модели хоб-гоблина (2026-12-05):
Для выбранного заново копания:
`python tools/art/build_hobgoblin_skin.py --check`, изолированные import/startup,
GPU `character_skins`/`sick_hobgoblin` и `capture_hobgoblin_motion.gd` ниже.
[Текущий отчёт](art/hobgoblin-dig-integration-20261205/README.md) проверяет точный
перенос кандидата, неизменность прочих ресурсов и оба ракурса с переключением.
Для воспроизведения исторической очистки прежнего клипа сначала
`python docs/art/hobgoblin-dig-cleanup-20261205/prepare_repairs.py --check`.
Затем подготовка источников/builder ниже, изолированные import/startup,
`character_skins`/`sick_hobgoblin` и полный capture обоих ракурсов.
[Повторный аудит](art/hobgoblin-dig-cleanup-20261205/README.md) фиксирует
проверки защитных масок лица, исходных фрагментов и всего33-кадрового цикла.

`python docs/art/hobgoblin-warm-integration-20261205/prepare_sources.py --check`
сверяет подготовленные атласы с сохранёнными внешними PixelLab-кадрами;
runtime-сборка `python tools/art/build_hobgoblin_skin.py --check` автономна.
`python tools/demo/isolate.py --render-check --only sick_hobgoblin character_skins
class_showcase_ui unit_visual_contract fresh_remains_visual animation_timing
battle_camera_ui --screen 0 --keep-project` проверяет импорт, запуск,
новые клипы/масштаб/стороны, отмену жеста и реальный маршрут смерти.
В той же изолированной копии `tools/demo/capture_hobgoblin_motion.gd` сохраняет
все кадры трёх клипов на настоящем поле в2:1 и4:3, проверяет возврат проекции
попиксельно и неизменность state/RNG. Это выборка визуальных поз, не запись боя.
[Свидетельства и ограничения](art/hobgoblin-warm-integration-20261205/README.md).

Первоначальный состав хоб-гоблина (2026-11-15):
`python tools/art/build_hobgoblin_skin.py --check`,
`python tools/art/build_character_skins.py --check`,
`python tools/demo/test_isolate.py`, затем
`python tools/demo/isolate.py --render-check --only sick_hobgoblin class_showcase
class_showcase_ui character_skins character_skins_hub mage_archer_skins hero_hub
expedition_transitions mage_deck_expedition current_schema_boundary --screen 0`.
Проверяются обычный персональный удар без эффектов, BT/preview/live, пять классов
плюс один враг, восстановление колоды/checkpoint и старые каталоги, отсутствие
монстра среди героев/косметики. GPU: выбранные клипы/масштаб, редкий idle,
refresh/resize без сброса рыка и повтор через18с, прерывание/смерть/retire.
Кадры лежат в `character-skins-screenshots/` и `class-showcase-screenshots/`.
[Отчёт](art/sick-hobgoblin-integration-20261115/README.md); это не full/core,
ручная F5/DPI/баланс/60FPS-приёмка.

Равновесие5 и читаемость полос (2026-11-15):
`python tools/demo/isolate.py --render-check --only core hero_progression
character_attributes_v1 class_showcase hero_hub current_schema_boundary
expedition_transitions mage_deck_expedition balance_recovery push_chain
unit_vital_bars presentation_status presentation_consequences battle_character_card
hub_development --screen 0`.
После уточнения U проверяются база5 при Выносливости10–14,6 при15–19,7 при20–24,
нижние/дробные границы, отдельный перк+2, allocation/reset/roundtrip, старые enemy-пороги
каталогов1–3, snapshot/RNG и реальные preview/live последствия; отсутствие всплывающих
подписей равновесия при ударе/пробое/восстановлении. GPU сверяет секции5/7,
дробь/ноль/иммунитет/слишком плотный порог, числа и зазор до рамки при50–125%.
`class_showcase_ui` дополнительно даёт кадр пяти текущих классов на игровом поле.
Full и ручная F5/zoom/OS-DPI/usability/performance приёмка остаются отдельными.

Для отдельного уточнения шага Выносливости в том же пакете:
`--render-check --only hero_progression character_attributes_v1 class_showcase
hero_hub current_schema_boundary expedition_transitions mage_deck_expedition
hub_development battle_character_card --screen 0`.
Графика полос и механика команд не меняются; прежний core/GPU набор не считается повторённым.

Кузнец и восстановление брони в хабе (2026-11-15):
`python tools/demo/isolate.py --check --only hero_hub expedition_transitions
expedition_postbattle mage_deck_expedition warrior_recovery`, затем
`--render-check --only hub_smith hero_hub_ui hub_approved_ui hub_sections
hub_scene_authoring hub_dashboard expedition_ui --screen 0`.
Нативный ввод проверяет надевание/замену/снятие, включая drop поверх карточки
и фильтра склада, Escape/outside, stale/owner/class/slot, сохранение/retry/reload;
GPU — три размера. Возврат проверяется для H1 и обоих походов, включая ранний
выход/поражение; старый hub save — с ошибкой записи и повтором. Износ и ремонт
в походе сохраняются. Это не full/core, ручной F5/DPI или performance gate.

Принятые силуэты/подложка№4 (2026-11-08):
`python tools/art/build_status_silhouette_icons.py --check`, затем
`--render-check --only status_counter_layout battle_condition_icons presentation_status
unit_vital_bars battle_character_card battle_hud_input battle_camera_ui battle_execution_ui
visual_scene_contract --screen 0`. `status_counter_layout` дополнительно проверяет
после U2026-11-11 рост горизонтальной панели1–3, нахлёст0/2/4px, отдельный overflow,
SVG96/alpha, порядок иконки→числа и торцы100/75%;
каталог проверяет точное2× и RGBA импорта/композиции. Headless дополняет структурные проверки.
Текущий набор не повторяет старые builders A/framed или full/core/performance.

Значки A (2026-11-08): `python tools/art/build_status_icons_a.py --check`,
затем `--render-check --only battle_condition_icons presentation_status
battle_character_card battle_hud_input battle_camera_ui battle_execution_ui --screen 0`.
Новый gate проверяет каталог16/32, alpha-поля, неизвестные ID, опубликованные
состояния клеток и карточки, изоляцию и неподвижность HUD; GPU-снимки —
`condition-icon-screenshots/`. Статусы в обзорных кадрах заданы тестовым DTO
в текущем H1-бою; это проверка показа, не сыгранный сценарий или баланс.
Full/core, ручные F5/движение/zoom/DPI/performance и отзыв U остаются отдельными.

Подложка дерева/железа и числа без плашек: дополнительно
`python tools/art/build_status_icon_frames.py --check`; адресный набор
`--render-check --only status_counter_layout battle_condition_icons presentation_status unit_vital_bars --screen 0`.
Каталог сравнивает GPU RGBA с независимой композицией исходного A и панели;
`status_counter_layout` проверяет стаки/срок непосредственно на разных углах значка,
нулевые стаки, 99+, переполнение, отсутствие старых плашек, bounds при100% и глифы при100/75% с дробным сдвигом.
Native PNG — `status-counter-screenshots/`; headless пропускает пиксельные проверки.
Для подложки при наведении те же gates проверяют hover on/off, пустой ряд,
подбор фигуры по краю строки, дочернюю перерисовку и неподвижность геометрии;
`battle_condition_icons` сохраняет пары status-idle/status-card при100/75%.
При изменении области попадания дополнить `battle_hud_input visual_scene_contract`.
Для последнего компактного ряда также `presentation_reactions unit_visual_contract`.
[Проба читаемости](art/status-readability-20261111/README.md) сверяет30 RGBA треков
при camera75/canvas113 и непрозрачные маски четырёх соседей при100/75.
Idle фиксируется через `ambient_animation_paused` до `sync_scene_art`:
одного `set_process(false)` недостаточно, sync включает процесс скина обратно.
AA-край смешивается с фоном; точное RGBA проверяется только на непрозрачной маске.

Выбранные шипы (2026-11-07): `python tools/art/build_selected_spike_animations.py --check`;
`--render-check --only hazards_ui trap_feedback acid_tile_animation environment_visual_contract
presentation_environment presentation_contact battle_view_reuse --screen 0`.
Проверяются резкие40мс, три готовые позы, независимые hold/retract после after,
возврат управления/следующий пакет при поднятых шипах, resize/skip/cancel/speed,
цикл кальтропов15,6с и точный стык. `trap_feedback` проходит настоящий UI-путь
с независимыми часами доски; также проверяет настоящий холостой turn-receipt
после ухода с взведённой плиты и полный увеличенный интервал удержания.
Для локальной подгонки плиты достаточно
`--render-check --only hazards_ui environment_visual_contract --screen 0`:
GPU проверяет три позы, проекцию четырёх вершин и девяти гнёзд, заполнение
внутренности тайла и alpha по обратной проекции исходника/маски. Прежний внешний
ромб служит отрицательным контролем лишних пикселей торца. Положительное число кончиков вне
ромба не требуется: после подгонки они могут целиком помещаться внутри.
battle_view_reuse расширяет набор согласно launcher.
Это не full/core или ручной F5/zoom/DPI/performance.

Внедрение принятого огня29 (2026-11-07): `python tools/art/build_fire29_natural.py --check`;
`--render-check --only fire29_animation fire29_overlap visual_scene_contract
dungeon_room_comparison --screen 0`. Runner проверяет12 кадров/120мс,
реальный loop11→0, pause/retire/reuse,
подгонку к тайлу на разных высотах/масштабах, VOID/deep acid и прежний picking.
GPU сравнивает выход пламени за ромб с отрицательным контролем обрезания;
проверяет глубину фигуры, неподвижность основания, точный возврат к frame0,
pause/resize/reuse/retire на текущем Hub и сохранность live state/RNG.
PNG — `fire29-overlap-screenshots/`. Сборщик сверяет неизменённые PNG и порядок поз.
Дополнительно [capture_runtime.py](art/fire29-natural-integration-20261107/capture_runtime.py)
запускается с `--project <свежий isolated project> --godot <exe>`:
24 GPU кадра реального terrain при128/384 сравниваются по RGBA с принятой пробой,
WebP — по всем кадрам и120мс. Один runner, без импорта корня и фокуса.
Это не full/core, ручной плейтест или performance gate; стабильные60FPS не заявляются.

Кислотная плёнка, глубокая кислота и кальтропы (2026-11-05):
`python tools/art/build_hazard_surface_animations.py --check` и
`python tools/art/build_acid_pool_animation.py --check`, затем
`--check --only hazards move_forecast push_chain core_reactions core`;
GPU: `--render-check --only acid_tile_animation environment_visual_contract
visual_scene_contract presentation_environment hazards_ui dungeon_room_comparison --screen 0`.
Проверяются вход/толчок/отсутствие нового тела, snapshot/worker/live и безопасные
маршруты BT; ресурсы33 кадров/10FPS, pause/resume/retire, повторная публикация,
шесть материалов/высота, прозрачность каждого кадра и отрицательный контроль,
утопленная жидкость на всём ромбе без рамки, пиксельная видимость по краям,
повторный sync/восстановление боковин и неизменность picking, текущий хаб и неизменность snapshot/RNG. PNG — в
`acid-tile-animation-screenshots/`. Это не ручная приёмка стыка/zoom/DPI/performance.

Маг02/Лучница14-04 (2026-11-03): `--check --only mage_archer_skins
character_skins character_skins_hub class_showcase class_showcase_ui`;
затем `--render-check --only mage_archer_skins character_skins character_skins_hub
class_showcase_ui character_coverage current_art_zoom presentation_attack_styles
presentation_contact presentation_ranged presentation_mage presentation_status`.
Новый runner проверяет настоящие заводские loadouts, preview/live parity,
обычный/опутывающий выстрел, огненную атаку и три elemental_cast,
выбранный atlas, release/flight/contact/after, resize, speed3, skip/cancel,
сохранность state/RNG/counters. character_skins проверяет оба idle/смерти,
обе стороны, fallback и GPU-зеркальность; hub — портреты и настройки.
Legacy archer_idle/cloth явно отключают новый ресурс только в тестовой фикстуре.
Проверка сборки: `python tools/art/build_character_skins.py --check`.
Пробы/приёмка швов, исходная стрела у края и ручной F5 остаются отдельными.

Покрытие полного кадра персонажей (2026-11-02): `--render-check --only
character_coverage character_skins warrior_visuals shieldbearer_palette
defender_cloth_palette rogue_cloth_palette archer_cloth_palette
class_showcase_ui presentation_attack_styles unit_visual_contract visual_scene_contract`.
character_coverage проверяет все19 текстурных слоёв и независимый CPU-эталон
площади исходных текселей: 1:1, уменьшение/увеличение, дробные координаты,
footprint16, отражение, AtlasTexture/region_rect, границы кадра, alpha и fade.
Headless проверяет только маршруты материалов; GPU-часть обязательна.
Смежные проверки: current_art_zoom и presentation_foundation; full/core и
ручные F5/движение/DPI/художественная приёмка отдельно, не следуют из этих gates.

Разбойник02 idle3/death2/ability3 (2026-11-01): `--check --only character_skins
character_skins_hub current_art_zoom class_showcase class_showcase_ui
rogue_animations rogue_buff rogue_death_routes rogue_cloth_palette presentation_attack_styles`;
затем `--render-check --only character_skins character_skins_hub current_art_zoom
class_showcase_ui presentation_attack_styles presentation_contact presentation_ranged
presentation_mage presentation_environment unit_visual_contract visual_scene_contract`.
character_skins проверяет новый skin, обе стороны/поворот, Guard receipts,
тайминг/resize/skip/cancel/×3, обычную смерть и сохранность состояния/RNG.
rogue_animations/buff/death_routes/cloth сохраняют проверки старого fallback:
в этих отдельных runners явно моделируется отсутствие short_cape в каталоге.
Сборка: `python tools/art/build_character_skins.py --check`, PNG побайтно;
проверка atlas alpha/видимого RGB, полных доступных наборов и таймингов.

Облики и состав классов (2026-11-01): `--check --only class_showcase class_showcase_ui
character_skins_hub character_skins`; затем `--render-check --only
character_skins character_skins_hub class_showcase_ui`. Проверяются оба скина Щитоносца/Воин,
вторичный idle без игрового RNG, выбранные кадры/тайминги, lifecycle,
реальные события способности, хаб/сохранение косметики/отказ записи/backup.
Состав проверяет каталоги1–4, одинаковые герои/RNG, все классы на поле,
настоящие возможности врагов, размещение и повтор checkpoint. UI проходит меню/
хаб/поход до поля ровно с5 классами без лишних NPC; Маг у врага не заимствует
EnemyPreset. Направление PLAYER-вправо/ENEMY-влево проверяется через исходник,
смену фракции, временную атаку и GPU-пиксели зеркальной пары (RGBA1/255:
покрытие по производным UV допускает один уровень округления при отражении).
Смежные: hero_hub, hub_mercenaries, mage_deck_expedition, expedition_generator,
turn_forecast_ui, shieldbearer_ui, defender_death_routes, presentation_contact,
unit_visual_contract, visual_scene_contract, warrior_class, core.
Технические проверки не заменяют оценку шва idle и художественную приёмку.

Подготовка интерактивного прогноза (2026-11-01): `--check --only
battle_forecast_preparation_worker battle_forecast_preparation_ui battle_pointer_pick`.
Проверяются lease/join, полная move/attack parity и неизменность live/RNG,
callback/thread-start fallback, latest hover/панель/уход, клетка клика после движения
камеры, ограниченный буфер, reset/exit. Pointer runner сравнивает объединённый
поиск с прежними API и считает обходы, включая перекрытие рельефом.
Смежные: `attack_async_ui move_forecast_ui action_async_ui turn_forecast_ui
battle_execution_ui battle_execution_worker battle_camera_ui current_art_zoom`.
`tests/fixtures/forecast_preparation_wait.gd` возвращает владельца перед прямыми
мутациями legacy-тестов detached-симуляции; ввод во время lease покрыт отдельным UI runner.
Headless время обработчиков не означает 60 FPS на экране; автономный soak не
покрывает интерактивное наведение. [Результаты](performance/battle-interactive-forecast-20261101.md).

Свежесть магии/карт: `--check --only battle_forecast_freshness
battle_magic_freshness_ui battle_magic_mode_refresh mage_ui mage_deck_ui battle_forecast_preparation_worker
battle_forecast_preparation_ui action_forecast_async_ui`. Свидетель проверяется
на прямых изменениях без revision, identity/типах/RNG, неизвестных значениях и
границах отложенной публикации; click остаётся новой командой.
Длительный интерактивный контроль включается явно: `--render-check --only
battle_interactive_soak --screen 0`. Пять раундов, 32 бойца, DOT/огонь,
синтетическая мышь через Demo и HUD, готовые прогнозы магии/карт и быстрая смена
целей. Отчёт `user://battle-interactive-soak.json` сохраняет полную trace,
фокус и стоимость input; настройка/планировщик помечены отдельно, не удалены.
Это не аппаратная мышь и не свидетельство стабильного display FPS.

### Первый кадр действия v0.9

Из корня при заданном GODOT_BIN запустить
`python tools/demo/profile_v09_first_frame.py --screen 0 --request-focus`.
Для контроля повторить с `--control`. На Windows указывать исполняемый файл
движка. Каждый запуск создаёт новую копию в `test_reports/first-frame-<id>/`,
выполняет import/startup, затем два оконных прогона 10/32 с переключением
4:3 → 2:1 → 4:3 и выбором ракурса перед Залпом и концом хода. Контроль
использует тот же сценарий без временных меток в игровых скриптах.
Сопоставить `outcome` в двух `summary.json` для каждой строки. Хэш включает
канонические значения снимка, фазу, выбор, раунд, курсор и порядок ИИ, RNG,
счётчики и показанные шаги с событиями. Проверить `focused` и экран.
В `first-frame.json` хранятся исходные границы. В сводке `elapsed_us` даёт
разбиение целого интервала, `nested_us` содержит вложенные измерения.
Windows PresentMon подключается отдельно. [Исходные измерения](performance/v09-first-frame-20261212.md)
и [разбор допуска команд](performance/v09-admission-20261212.md).

### Плавность v0.9

Профиль плавности v0.9 запускается отдельно одной строкой
`python tools/demo/isolate.py --render-check --only battle_v09_pacing --screen 0`.
Отчёт `user://battle-v09-pacing.json` содержит данные первой сцены, операций
панели, поля, подготовки обычной атаки, BT, покоя, колеса, наведения карты,
серии, конца хода и первого шага противника. Сценарий проходит 4:3 → 2:1 → 4:3
на 10 и 32 бойцах. Проверяются live-снимок, RNG и счётчики до первого действия.
С 12 декабря отдельно измеряются общий план и плавное колесо от 100%.
В окне после каждой смены проекции проверяются число и пересечения
видимых групп полос на 10 и 32 бойцах, выноски у сдвинутых групп и возврат
на штатные опоры при 100%. Отдельно подставляется результат смертельного
удара только в HUD для проверки обеих строк прогноза и их снятия.
Вручную сверить принадлежность полос фигурам.
Каждая серия содержит 144 интервала с импульсом раз в шесть кадров.
В `trace` время дано в микросекундах. Сопоставлять process_frame,
frame_pre_draw/post_draw и показ в Windows только с учётом фокуса.
В изолированной копии после `--script tests/test_battle_v09_pacing.gd --`
можно передать `--trace-only` для пропуска синхронных микрозамеров
или `--camera-only` для покоя и колеса без действий. В оконном режиме
последний вариант после замеров проверяет плотное построение 8×4 при смене
4:3 → 2:1 → 4:3. На общем плане и при 34, 42, 50, 62, 75, 90, 94, 97% сверяются
пересечения, привязка линий и пиксели HP. Дополнительные пробы включают прогноз
гибели на общем плане и семь прогнозов сразу при 62, 94 и 97%. Проверяются экранные
отрезки Line2D от своей фигуры до центра своих полос, включая касания
и наложения на одной прямой. Участки каждой линии проверяются против всех
чужих групп с прогнозом и запасом в половину ширины линии, в том числе
у неподвижных полос. В `unit_vital_bars` две группы с общей опорой под
панелью проверяются и без окна. При 100% проверяется возврат к штатным опорам.
[Видимость линий](performance/v09-vitals-clear-20261215.md) проверена отдельно
в обычной и плотной расстановках.
[Сравнение выносок](performance/v09-vitals-links-20261215.md) включает проход
с шагом в один процентный пункт.
Также проверяются дробное растяжение окна в обоих ракурсах и расположение
полос при открытой диагностике.
[Замеры зума и полос](performance/v09-zoom-bars-20261213.md) охватывают окна
1280×850 и 1366×768. Необязательный `--request-focus` однократно запрашивает
фокус у оконной системы при старте.
Колесо поступает через `root.push_input` в центре доски. Для каждого импульса
записываются время подачи, возврата обработчика и масштаб до ввода, после
обработки и перед отрисовкой. В оконном режиме отсутствие отклика в этом
кадре проваливает сценарий. Сверять также экран и размер в начале и конце
серий. Для залпа, конца хода и ИИ `request_draw_ms` измеряет время до
frame_post_draw видимого заголовка принятого запроса. В оконном режиме
этот кадр должен предшествовать `first_draw_ms` самого действия. Оба
значения относятся к движку, физическая задержка монитора в них не входит.
В обоих контрольных боях проверяются `end_turn.plan_started` и `enemy.planned`.
Ускоренный тест обнуляет паузу после конца хода до вызова первого шага ИИ.
[Результаты на 10 и 32 бойцах](performance/v09-response-20261212.md).
[Сравнение экранов и ограничения](performance/v09-display-20261212.md),
[сопоставление с PresentMon](performance/v09-foreground-20261212.md),
[прошлая методика](performance/v09-smoothness-20261211.md).
`battle_camera_ui` проверяет первый шаг через viewport. В оконном режиме
сигналы draw проверяют переиспользование рисунка тела и наземных меток
при сдвиге и зуме, обновление экранного HUD и повторное рисование при прогнозе.
`remains_hover_badge` сверяет пиксели счётчика под курсором. `battle_view_reuse`
проверяет вход края ромба в окно на дробном canvas и отмену за краем.
Набор `battle_v09_ai` сверяет порядок с полным перебором и результаты отдельных
симуляций с групповой подготовкой. Он также проверяет одноразовое решение ИИ,
отказ после прямой правки высоты и совпадение шагов, событий, снимка, RNG,
счётчиков и ID с обычным выбором. `battle_mage_presenter` проверяет также
временную порчу бойца и откат без смены revision.
В `mage_deck_ui` API сверяется с кодом отказа, видимая рука — с локализованной
причиной, блокировкой и восстановлением кнопок. В `battle` колесо подробного
прогноза проверяется над целью, списков и осмотра — на полосах прокрутки.

Длительный бой и стоимость показа (2026-10-31): `--render-check --only
battle_soak_performance battle_polygon_batch battle_presentation_owned battle_motion_pose --screen 0`.
Soak запускается только явно: 32 бойца, 24 опасные клетки (fire records с шипами), начальные DOT,
три полных цикла ходов с настоящими worker/ИИ/playback без skip и 60 с покоя.
JSON `battle-soak-performance.json` содержит startup/steady/combat, покадровый
trace, события/цели DOT, команды и минимум живых. Аппаратный ввод блокируется
и считается; начальные/финальные viewport и camera сохранены.
Данные display записывают фактические экран/Hz/позицию/размер окна, adapter и
max_fps; запросы идут только до/после замера. Индекс экрана не означает primary:
в текущей двухмониторной конфигурации контроль 60 Гц использует `--screen 1`.
Soak также записывает `window_focused`/`window_focus_available` в каждом кадре
и `window_focus_coverage` по существующим timing buckets. Для проверки активного
окна весь измеренный боевой участок должен иметь доступный фокус; headless и
потеря фокуса не считаются такой проверкой. Raw кадры при потере фокуса сохраняются.
Display metadata содержит `window_focused` только в GUI. См.
[системную трассу и ограничения замера](performance/battle-system-trace-20261031.md).
Выбор кандидатов test-planner имеет отдельный bucket и остаётся в общей трассе.
Он проверяет дешёвые пространственные/маршрутные условия; строгий допуск команды
исполняется обычным live-worker. Предварительные синхронные `validate()` в planner
удалены, поскольку сами создавали паузы. Повтор кандидата допустим только после
свежего завершённого REJECTED при доступной сессии на ходу игрока; fault/pending
прерывают сценарий. Перед итоговыми чтениями тест возвращает владение через join.
`--check --only battle_soak_planner` проверяет настоящий управляющий цикл теста
с подставными исходами worker, включая старые receipts и потерю владельца;
это не замена естественному soak с реальным admission. [Измерения](performance/battle-foreground-soak-20261031.md).
Прямой script поддерживает
`-- --units=32 --rounds=5 --idle-frames=3600` и `--uncapped`. Фикстура усиливает
HP/баланс до старта; боевые последствия меняют настоящие команды, актёра выбирает тест. Это нагрузочный
сценарий существующих эффектов, а не баланс или реализация нового AoE.
Polygon runner проверяет GPU pixels/draw calls, fallback и teardown; owned
runner — receipt/live изоляцию, порядок 120 кадров, skip/cancel и final,
числа и вложенный skip на пустом marker. Motion runner сравнивает авторские
трансформации после объединённого/прежнего sync и default/direct-setter fallback.
Дополнительно выбирать worker/capture/core и presentation/contact/push-slide/
environment/consequences/UI/visual gates по риску. [Метрики](performance/battle-soak-20261031.md).

Плавность действий с24 бойцами (2026-10-31): `--render-check --only
battle_action_performance visual_scene_contract battle_execution_ui battle_presentation
presentation_contact presentation_consequences presentation_environment --screen 0`.
Отдельно `--check --only battle_execution_worker presentation_capture core`.
Нагрузочный runner использует настоящий HeroHubBattleView, комнату24×16,
колоду/экипировку и24 живых бойца; проверяет движение/атаку через worker,
preview/live snapshots/events/steps и сохранение visual ID. JSON лежит в
изолированном `profile/Godot/app_userdata/intoDeDung/battle-action-performance.json`.
Время операций, кадров и dispatch диагностическое, без универсального FPS gate.
Runner отдельно сохраняет холодные `startup_frames` и 120 `steady_idle_frames`,
номера кадров и пороги 17.5/20/25/50 мс. Первый live action не отбрасывается.
Для запаса CPU/GPU тот же script в изолированном проекте принимает Godot user-arg
`-- --uncapped` (VSync off); обычный прогон сохраняет настройки VSync проекта.
Сравнивать baseline/current с одинаковым runner; исключать одновременные GPU-тесты.
Deferred before/after, отказ запуска и FAULTED покрыты worker-runner; snapshot
статов сравнивается с прежним clone-oracle без изменения live-кэша.
Render-регрессии смерти/реакций/камеры выбирать дополнительно при изменениях поз.
Технический A/B не заменяет ручную приёмку и проверку будущих артов/массовых AoE.

Нижний край руки и удаление общей подсказки H1 (2026-11-07):
`python tools/demo/isolate.py --render-check --only mage_deck_ui
battle_hud_authoring battle_hud_input hero_hub_ui --screen 0`.
Проверяются реальный ввод карт/mulligan, сохранность authored bindings,
нижний край при1280×850/720, пустая активная инструкция и видимые
terminal/faulted сообщения выше руки после завершения layout.

Прозрачный HUD и ввод за прежними границами Board (2026-10-31):
`python tools/demo/isolate.py --render-check --only battle_hud_input
battle_hud_authoring battle_camera_ui turn_forecast_ui mage_deck_ui hero_hub_ui --screen 0`
(одна команда). Новый runner использует реальные viewport-события для кликов,
наведения и камеры в освобождённых областях, проверяет границы кнопок и resize.
Остальные runners защищают authored overrides, прогноз, карты и камеру.
Снимки — `battle-hud-input-screenshots/` внутри отчёта launcher.
Full/core и ручная F5/DPI-приёмка этим набором не заменяются.

Исправление обрезки большой карты после обратной связи U (2026-10-31):
`--render-check --only battle_hud_input battle_camera_ui battle_hud_authoring
dungeon_room_comparison --screen 0`. В `battle_hud_input` отдельно проверяются
пиксели тайлов за прежними границами Board на реальной карте24×16 при104%,
повторный refresh/resize и ввод в тех же местах. Headless явно пропускает GPU;
один успешный click-test не доказывает, что клетка видна.

Шесть биомов, поле24×16 и настоящие отверстия (2026-10-28):
~~~powershell
python tools/demo/isolate.py --render-check --only biome_showcase_layout
dungeon_room_comparison hazards hazards_ui mage_deck_expedition
visual_scene_contract environment_visual_contract presentation_environment
collapse_phase battle_board_camera battle_camera_ui art_trial_battle --screen 0
~~~
(одна команда; переносы соединить пробелами). biome_showcase_layout проверяет
размер384, геометрию шести участков, snapshot copy/restore, движения через обе
границы8×8 с preview/live parity, обрушение дальней клетки, restart/profile/RNG
и прежний размер следующих/legacy боёв. Исторический dungeon_room_comparison
теперь проверяет шесть материалов/спрайтов, постоянную плотность вертикальных UV,
пустой VOID на alpha-кадре с соседними торцами, обзор/pan/picking всех участков,
reuse384 клеток и неизменность runtime. Он сохраняет overview, шесть деталей,
hole-transparent и время десяти refresh; это адресная метрика, не FPS/GPU-бенчмарк.
Прочие gates проверяют прежние ловушки, collapse playback, камеру и обычный арт.
Проверка launcher: python tools/demo/test_isolate.py.
[Исходники и кадры](art/biomes-showcase-20261028/README.md). Full/core и ручная
F5/движение/zoom/DPI-приёмка имеют отдельный статус.

Боевой «Рунный читаемый» №12 (2026-11-25): `--render-check --only
presentation_contact presentation_consequences battle_presentation battle_camera_ui
--screen 0` (одна команда). При изменении генерации событий/подписей дополнительно
выбирать presentation_ranged, presentation_mage и presentation_reactions.
`presentation_contact` проверяет действительные шрифты glyph в смешанных строках
урона/крита/лечения/щита, латинском HP, кириллических статусах и многострочных
последствиях; сохраняет `combat-font-pair.png`. Отдельно при24/20 проверяет
52 латинские буквы,66 русских,10 цифр и20 знаков/пробел: каждый glyph требует
`Combat Runic Readable`, ненулевой индекс; системная подмена отвергается.
Прежние проверки покрывают
размещение, задержку контакта, lifetime/fade, ×3, zoom/resize, skip/cancel и RNG;
`presentation_consequences` также проверяет пиксели верхнего видимого лечения
в плотной цепочке chain-wall: подпись присутствует в верхней полосе 64 px,
а первые 3 строки пикселей свободны от её glyph — отступ от края сохранён.
Ручная F5/DPI-приёмка читаемости в движении остаётся отдельной.

Разворот всех живых атакующих к цели (2026-10-26): `--render-check --only
unit_visual_contract visual_scene_contract presentation_attack_styles presentation_contact
presentation_ranged presentation_reactions defender_idle defender_death_routes
rogue_death_routes --screen 0` (одна команда).
Проверяются обе стороны экрана/фракции, текущие и неизвестные классы, native/fallback,
вертикальная цель, authored flip/scale, замах/попадание/возврат, resize/zoom/pan,
реакции, ×3/skip/cancel/replay/FAULTED и неизменность runtime/пакета показа.
Снимки разворота — attack-style-screenshots/facing-*.png; ручная F5-приёмка отдельно.

Одиночный упор без урона оружия (2026-10-25): `--check --only push_chain
push_chain_reactions armor_integration fractional_armor_hit character_attributes_v1
spatial_guard_stats attack_forecast_worker battle_execution_worker`.
Проверяются стена/высокий уступ, дробная и нулевая база, независимость collision
от оружия при сохранении прямого удара, защита и прежняя сила конца цепочки.
Прогноз/live и workers проверяются адресно; full/core и ручная приёмка отдельно.

Утверждённый хаб (2026-11-14): `python tools/demo/isolate.py --render-check --only
hub_party_order hub_approved_ui hub_dashboard hub_mercenaries hub_sections hub_development
hub_scene_authoring hub_smith hub_deck hero_hub hero_hub_playthrough hero_hub_ui
expedition_ui mage_deck_ui --screen 0`.
Новые проверки покрывают перестановку/замену/обмен и stale snapshot четырёх каталогов,
нативный drag/отмену/автопрокрутку в обе стороны, picker/focus, отказ записи/retry,
матрицу3/5/6×3размера, предупреждения/блокер и постоянную позицию запуска,
иконки/подсказки, остановку анимации и500 смен вкладок. Launcher gates:
`python tools/demo/test_isolate.py`.
Длительная отдельная GPU-проба: в подготовленной isolated-копии запустить
`--script tests/test_hub_diorama_soak.gd -- --seconds=300 --output=<absolute JSON>`.
По5мин static/animated, process-frame p50/p95/p99/max, стоимость вызова диорамы,
RenderingServer CPU/GPU, память/число узлов. Это не OS present-time и не ручной
плейтест; протокол и ограничения — пакет `docs/art/hub-approved-implementation-20261114/`.

Книга заклинаний (2026-11-23): `--render-check --only hub_deck hub_dashboard
hub_scene_authoring hub_approved_ui hero_hub_ui mage_deck_ui --screen 0`.
`hub_deck` также проверяет клик/нативный drag, один add на drop, отмену вне колоды,
устаревшие payload, общий черновик, барьеры записи и три размера книги.
GPU-снимки — hub-deck-screenshots; ручная художественная приёмка отдельно.

Отдельная Колода (2026-10-24): `--render-check --only hub_deck hub_development
hub_mercenaries hub_smith hub_sections hub_dashboard hub_scene_authoring hero_hub_ui
expedition_ui mage_deck_ui hero_hub mage_deck_models mage_deck_expedition --screen 0`.
Проверяются общий черновик двух UI, лимиты, запись/retry/reload, legacy,
запуск с выбранной базой и metadata/геометрия; снимки `hub-deck-screenshots/`.
Отдельно `python tools/demo/test_isolate.py`; full/core и ручная приёмка отдельно.

Развитие в Наёмниках (2026-10-24): `--render-check --only hub_development hub_mercenaries
hub_smith hub_sections hub_dashboard hub_scene_authoring hero_hub_ui expedition_ui mage_deck_ui
hero_hub hero_progression --screen 0`. Проверяются черновик/пороги/HP, повторное
подтверждение и устаревший снимок, запись/retry/reload, старое управление и оба
каталога, независимость элементов и три размера; снимки `hub-development-screenshots/`.
Отдельно `python tools/demo/test_isolate.py`; full/core и ручная приёмка отдельно.

Экипировка Кузнеца (2026-10-24): `--render-check --only hub_smith hub_mercenaries
hub_sections hub_dashboard hub_scene_authoring hero_hub_ui expedition_ui mage_deck_ui hero_hub --screen 0`.
Проверяются совместимость, замена без потери вещи/прочности, оба направления
записи/retry/reload, устаревший владелец, все 12 героев, пустой склад/состав,
черновик колоды и независимые controls. Снимки — `hub-smith-screenshots/`.
Отдельно `python tools/demo/test_isolate.py`; full/core и ручная приёмка отдельно.

Действия Наёмников (2026-10-24): `--render-check --only hub_mercenaries hub_sections
hub_dashboard hub_scene_authoring hero_hub_ui expedition_ui mage_deck_ui hero_hub --screen 0`.
Новый runner проверяет реальные клики найма/состава, полный/пустой отряд, лимиты
героев/склада/ID, сохранение/retry/reload, старые сигналы, черновик колоды и
metadata-редактирование. Снимки трёх размеров — `hub-mercenaries-screenshots/`.
Отдельно `python tools/demo/test_isolate.py` проверяет gate нового runner.
Full/core и ручная приёмка остаются отдельными проверками.

Суммарный урон без задержек (2026-11-07): `--render-check --only
battle_damage_feedback presentation_contact presentation_ranged presentation_attack_styles
presentation_mage presentation_reactions presentation_consequences presentation_environment
battle_presentation_owned hazards_ui --screen 0`. Pure runner проверяет точную сумму
HP/броня/щит, healing/zero, независимые hits/sources/commands и неизменность входа.
GPU: цифра на контакте без35мс hit-stop/50мс ожидания; реальная ловушка показывает
одно число над получателем после40мс выдвижения и не ждёт смерти; после after
только100мс втягивания без700мс hold. Сохраняются возврат, after/HUD, ×3,
skip/cancel/replay, resize, ресурсы/RNG. Ручная оценка темпа остаётся отдельной.

Полосы HP/брони с числами и урон над получателем (2026-11-07): к набору выше
добавить `presentation_status unit_visual_contract visual_scene_contract`.
GPU проверяет зелёное HP/металлическую броню, дробные/нулевые значения,
обе команды, прогноз и прежние статусные значки/равновесие;
снимки — `presentation-status-screenshots/`. Это не ручная F5/DPI-приёмка.
Для локальной толщины/цвета цифр/рамки достаточно `--render-check --only
presentation_status presentation_contact unit_visual_contract --screen 0`.
Пиксельные проверки различают чёрные цифры внутри и чёрную рамку с четырёх сторон.
Для цельной проработки трёх ресурсов: `--render-check --only unit_vital_bars
presentation_status presentation_contact unit_visual_contract visual_scene_contract
current_art_zoom --screen 0`. Отдельный `unit_vital_bars` использует production
сцены классов, обе команды и масштабы50/75/100/113/125%; проверяет реальные пиксели
полного/дробного/нулевого запаса, числа и рамки, прогноз, изоляцию входа и смерть.
PNG — `unit-vital-bars-screenshots/`; `current_art_zoom` дополнительно проверяет
текущий бой, камеру/resize/picking и неизменность state/RNG. Это автоматические
сценарии, не ручная F5/DPI-приёмка. После U2026-11-09 `unit_vital_bars` проверяет
фиксированные экранные48×9/48×4 и точное RGBA-совпадение после zoom/дробного pan
без ручного redraw. Числа Play Bold содержат чёрный штрих и промежуточные AA-пиксели
поверх известной палитры; рамка остаётся чёрной с четырёх сторон. Дроби/нулевые
значения, дробный максимум и редкое длинное число проверяются отдельно.
После U2026-11-11 внутренние верхний/нижний ряды треков должны содержать только
палитру, без чернил цифр: это проверяет свободный1px до рамки при всех масштабах.
Для экранного слоя дополнить `status_counter_layout battle_camera_ui battle_hud_input
battle_character_card`. [Runtime-проба](art/vitals-smooth-integration-20261109/README.md)
сверяет15 треков с принятой пробой и ещё30 при75%/canvas113%, без явного redraw,
с проверкой state/RNG. Она не заменяет ручную оценку DPI/плотных групп.
`presentation_contact` также проверяет тёплый белый обычного урона, компактный
нахлёст повторных попаданий, возраст старой цифры, resize/исчезновение соседа,
разделение лечения/целей/клеток и переполнение сверху. PNG — `damage-burst*`.

Перки экипировки/ножи (2026-10-18): `--check --only equipment_attacks hero_hub
hero_hub_playthrough counterattack action_event_validator forecast_definition_copy
forecast_restore_isolation attack_forecast_worker battle_execution_worker
current_schema_boundary core`. Метки передавать одной командой. Отдельно
`--render-check --only hero_hub_ui presentation_attack_styles presentation_contact rogue_animations --screen 0`.
Серия/цена/цель/сумма по слотам проверяются runtime-тестом, ручная F5/балансная
приёмка остаётся отдельной.

Скольжение при толчке (2026-10-18): `--render-check --only presentation_push_slide
presentation_contact presentation_consequences presentation_environment
presentation_attack_styles unit_visual_contract visual_scene_contract
defender_death_routes rogue_death_routes --screen 0` (одна команда).
Проверяются реальные receipts, четыре направления, native/fallback, наклон вокруг
стоп, торможение, resize/zoom, ×3/skip/cancel/replay и изоляция runtime/RNG.
Цепной сдвиг, упор и нижняя опора покрываются соседними presentation-метками;
маршруты смерти и visual-контракты защищают общую трансформацию тела.
PNG нового runner — `push-slide-screenshots/`; ощущение в ручном бою оценивает U.

Затухание импульса (2026-10-21): `--render-check --only presentation_push_slide
presentation_consequences presentation_environment presentation_contact --screen 0`.
Runner скольжения проверяет монотонный путь и падение скорости до нуля,
быстрый старт/мягкий конец, спад наклона и реальный путь на четверти/половине
сегмента. Прежние native/fallback/resize/zoom/прерывания и изоляция сохранены.

Глубина настенной ловушки: `--render-check --only hazards_ui environment_visual_contract
presentation_foundation --screen 0` (одна команда). `hazards_ui` сравнивает пиксели
стоящего нативного enemy-warrior до/после панели во всех четырёх направлениях,
проверяет видимость панели и активных шипов. Headless эту пиксельную часть пропускает.
`presentation_foundation` сохраняет порядок настоящей стены переднего плана;
при проверке слоя отдельно подтвердить, что старая ошибка ломает image assertion.

Поджог/яд (2026-10-17): `--check --only poison status_effects status_models
status_snapshots mage_deck_battle current_schema_boundary`. `poison` проверяет
обновление поджога до двух тиков, HP-gate яда/щит/лечебную реакцию, накопление,
HP-only тик/истечение/смерть, точные дроби, source/deck, FAULTED и оба worker.
Из-за Elemental4 дополнительно полный headless набор; UI/render:
`--render-check --only battle_hud_authoring battle_mage_presenter mage_deck_ui
presentation_status --screen 0`. Ручная F5/балансная приёмка отдельно.

Характеристики V1: `--check --only hero_progression fractional_armor_hit
status_contributions character_attributes_v1 hero_hub_ui expedition_postbattle
current_schema_boundary`. Многострочный список меток передавать одной командой.
Новые runners проверяют генерацию, точность дробей, авторские тики, snapshot и
preview/live; полный набор отдельно покрывает worker, очередь и frozen fixtures.
Сквозное прохождение техническим ботом не подтверждает игровой баланс.

До запуска выбрать проверки по затронутому поведению и ближайшим зависимостям.
Размер diff не определяет риск: одна строка codec/queue может требовать широкой
регрессии, а изменение подписи — только осмотра/diff. Полные прогоны не обязательны
для каждой правки; выбранный набор и непроверенные области указать в отчёте.

```powershell
python tools/demo/isolate.py --list-checks
python tools/demo/isolate.py --check --only battle_camera_ui
python tools/demo/isolate.py --render-check --only battle_camera_ui --screen 0
python -m unittest discover -s tools/demo -p "test_*.py"
```

`--only` принимает несколько меток через пробел и повторяется. Неизвестная метка,
отсутствие режима или сочетание с `--full` — ошибка до копирования. Import/startup
всегда выполняются; пропуск не считается PASS. `core` можно выбрать явно через
`--only core`. Итог подтверждает исполнение всех заказанных меток. `timing.json`
содержит время копирования, каждого выполненного runner, статус и общее время;
Независимые suites продолжаются после ошибки/timeout; итоговая сводка в stdout
и `timing.json.summary` перечисляет FAIL/TIMEOUT и невыполненные выбранные метки,
итоговый exit ненулевой при любом провале. Ошибка import/startup или повреждение
class cache блокирует зависимые проверки с явной причиной. Таймаут runner — 120 с,
core — 600 с. Это предел ожидания, не разрешение обрезать проверки до PASS.

Core подчиняется тем же ERROR/ObjectDB gates. Единственное подтверждённое
исключение — ровно одна строка `ERROR: BattleBoard.add_unit: клетка (2, 2) уже занята`
в negative core test; иная строка/повтор/другая suite не исключаются. Leaks,
shader ошибки и ненулевые failed counts не маскируются success marker.

Выбор `current_art_zoom`, `art_trial_battle` или `battle_view_reuse` автоматически
добавляет `visual_scene_contract`, `environment_visual_contract`, `unit_visual_contract`,
`defender_idle_clock`, `defender_idle`, `defender_buff`, `defender_death`, `defender_death_routes`,
`defender_cloth_palette`, `rogue_cloth_palette`, `archer_cloth_palette`, `rogue_animations`, `rogue_buff`, `rogue_death_routes`, `archer_idle`,
`presentation_consequences`, `presentation_environment`, `battle_camera_ui`, `battle_execution_ui`:
защита от пересоздания поля и сбоев поз, ловушек, камеры и worker/ИИ при смене пресета.
Прямой запуск только lifecycle:
`python tools/demo/isolate.py --render-check --only visual_scene_contract environment_visual_contract unit_visual_contract --screen 0`.
Лучница: `python tools/demo/isolate.py --render-check --only archer_idle --screen 0` —
12 кадров/2.6s, паузы/фаза/повторное использование, отражение/пикинг/fallback.
`current_art_zoom` проверяет её в текущем походном бою и сохраняет render-кадры;
PNG/resource/manifest: `python tools/art/build_archer_idle.py --check`.

Idle отдельно: `python tools/demo/isolate.py --render-check --only defender_idle_clock defender_idle --screen 0`.
Проверяются редкая петля/возврат/локальные часы без RNG, допуск, непрерывность idle
во время реального worker/движения ИИ и технических кадров, адресная пауза цели удара,
skip/cancel/finish, refresh/resize/retire, опора/якоря и state/RNG/counters настоящего похода.
`presentation_consequences` также проверяет паузу участников общей цепочки до конца Tween.
Жест усиления: `python tools/demo/isolate.py --render-check --only defender_buff shieldbearer_ui defender_idle --screen 0`.
`defender_buff` проверяет реальные успешные команды, 33 кадра/ритм, однократный
показ до after, возврат idle, speed/skip/cancel/resize и отказы чужих событий/классов.
`shieldbearer_ui` проверяет настоящий hover и click→worker→жест в HeroHub.
Смерть/отражение: `python tools/demo/isolate.py --render-check --only defender_death defender_death_routes defender_idle defender_buff --screen 0`.
`defender_death` проверяет ресурс и все 33 кадра, настоящий melee receipt/Tween,
resize и публикацию after. `defender_death_routes` проверяет ranged/mage и
одно-/многозвенные столкновения, before/тело, speed/skip/cancel/retire, fallback,
исключения падения/обвала и неизменность state/RNG/counters/пакета показа.
В той же проверке отдельный production enemy-warrior путь покрывает выбранную
death-2:17 кадров/2,55с, зеркальную опору, lifecycle и невалидный ресурс/fallback;
legacy-смерть союзного Защитника сохраняет своё покрытие.
Смежные пути смерти проверяются `presentation_contact`, `presentation_ranged`,
`presentation_mage`, `presentation_consequences`, `presentation_environment`;
общий lifecycle — `visual_scene_contract` и `unit_visual_contract`.
Счётчики/identity — hard gate, frame median/p95/max/>25ms — диагностика без
машинозависимого порога PASS. [Контракт и границы](BATTLE_VISUAL_SCENE_CONTRACT.md).

Одежда: `python tools/demo/isolate.py --render-check --only defender_cloth_palette rogue_cloth_palette archer_cloth_palette battle_hud_authoring --screen 0`.
Проверяет селектор/изоляцию материалов, все90 кадров и статичную позу,
отсутствие изменений вне маски/альфы, точный возврат исходных пикселей,
refresh/resize/reset, смену во время жеста/смерти и при отделённой сессии.
Маски сверяются с исходниками через `python tools/art/build_defender_cloth_masks.py --check`
(Pillow). PNG всех пар и семи гамм — техническое свидетельство, не F5-приёмка.
`rogue_cloth_palette` проверяет общий селектор и отдельные32 исторические маски
разбойника (idle/B1/D3, границы RGB/alpha, возврат исходной гаммы), изоляцию
материалов/классов/врага. Новый rogue_selected_v1 не получает старые маски:
сохраняются выбранный индекс, исходные цвета и Death3 fade при смене гаммы.
Маски: `python tools/art/build_rogue_cloth_masks.py --check` (Pillow).
`archer_cloth_palette` проверяет тот же HUD, изоляцию экземпляров/фракций,
12 кадров, still/fallback, сохранение фазы и state/RNG/counters. Render проверяет
все12×6 гамм с текущей brighter-коррекцией: RGB только внутри маски, alpha прежняя,
возврат0 побайтный. Маски: `python tools/art/build_archer_cloth_masks.py --check` (Pillow).

Разбойник: `python tools/demo/isolate.py --render-check --only rogue_animations rogue_buff rogue_death_routes --screen 0`.
Первый runner проверяет новую статичную позу, все17 кадров смерти, опору/отражение,
hold/fade, смену класса, reset/retire и повреждённые ресурсы. `rogue_buff` использует общий
`test_defender_buff.gd --rogue`: настоящая «Защита» фабричного разбойника,
общий cue без старой B1, границы matcher, публикации, resize/speed/skip/cancel
и неизменность core/RNG; fixture удерживает production execution_pending.
`rogue_death_routes` использует `test_defender_death_routes.gd --rogue`:
melee/ranged/mage, столкновения, after/тело, fall/VOID/обвал и cleanup.
Все три входят в автоматические visual gates для art/zoom/reuse и full/render.
`python tools/art/build_rogue_animation_assets.py --check` (Pillow) сверяет
историческую сборку и12 кадров прежнего idle. Текущие PNG/SHA и отдельный
render audit — [пакет интеграции](art/rogue-model-death3-20261023/README.md).
Новый idle не выбран. F5-приёмка отдельно.

| Изменение | Достаточная начальная область |
|---|---|
| Только документы/процесс, подписи без поведения | Diff и ссылки; Godot не нужен для чистого текста. Для Python launcher — его unittest/CLI |
| Сцена, геометрия, авторские настройки | Соответствующий authoring runner и один render затронутого экрана; механические suites не повторять |
| Пробное поле/два Защитника | `--render-check --only art_trial_battle presentation_foundation --screen 0`: сцены, варианты/опоры, стороны/отражение, worker движения, показ и PNG. Ручная арт-приёмка отдельно. |
| Пробный арт в текущем походе/zoom | `--render-check --only current_art_zoom art_trial_battle battle_camera_ui --screen 0`: настоящий HeroHubBattleView с сессией фабрики, PNG/A-B75/100/125%, resize, стыки, picking, HUD и изоляция state/RNG. Это fixture, не ручной F5 и не GPU benchmark. |
| Ввод, камера, последовательность показа | Адресный UI runner + затронутый worker/forecast; render только этих сценариев |
| Поход, каталог/профиль, сохранение | Генератор/переходы/codec и соответствующий сквозной поход; UI при изменении маршрута; legacy-совместимость адресно |
| Core queue/board/RNG/общая сериализация/неясный радиус воздействия | Адресные проверки плюс `--check --full`; render затронутых видов, весь render при общем изменении представления |

Обычная локальная правка: начать с 1–3 связанных runner (плюс import/startup).

### UI по обязанностям

Команда для строки таблицы: `python tools/demo/isolate.py --render-check --only <метки> --screen 0`.
Общий набор HUD — `battle_hud_authoring battle_execution_ui`; добавляйте его к
меткам затронутой обязанности. Он проверяет authored/legacy/H1, binding/refresh,
сигналы, worker/after-кадры и изоляцию snapshot/RNG. Программные `.new()`, overrides,
сохранность узлов/стилей и одиночные обработчики входят в authoring.

| Обязанность | Дополнительные метки | Особые границы |
|---|---|---|
| Список бойцов | `battle_panels control_ui entangle_ui` | Порядок/identity строк live/DTO, detached clicks, реальный осмотр врага |
| Тексты событий | `battle_event_text battle attack_async_ui status_ui mage_deck_ui` | Journal/forecast, предметы, статусы, карты; эталон прежнего producer |
| Подробный осмотр | `battle_inspection_text presentation_status battle control_ui entangle_ui` | Main/H1 hover, live-предметы, guard во время worker/показа |
| Стабильный блок подсказок/цвета статусов | `presentation_status battle_character_card battle_hud_input battle_hud_authoring battle_camera_ui battle_execution_ui` | `--render-check`: пять GPU-цветов, 850/720px без сдвига поля/камеры/руки; overlay сообщений без пустого слота над картами, полный tooltip, BBCode escaping, скрытые обычная инструкция и DeckSummary |
| Правая карточка персонажа | `battle_character_card battle_hud_input battle_hud_authoring battle_inspection_text battle_camera_ui battle_execution_ui click_attack` | `--render-check`: main/H1, 1440×1000 и1280×720, открытие только коротким ПКМ, pending/drag/empty cancel, обычный ЛКМ-удар; неизменность поля/камеры/руки, ввод внутри, цель/закрытие, detached DTO и полный state/RNG; PNG в battle-character-card-screenshots |
| Authored binding | `battle_panels mage_deck_ui` | Main/H1/.new/legacy, повторное связывание, карты/страницы |
| DTO-кадр | `mage_deck_ui presentation_status` | Точные строки/порядок статусов, мана/карты без live-сессии |
| Legacy HUD | `demo battle d4_ui battle_panels` | Настоящий ввод, восемь слотов, guards, отказ на чужом ходе |
| Подробный прогноз/пути компонентов | `battle_forecast_text battle_event_text battle_inspection_text battle move_forecast_ui guard_forecast_ui item_forecast_ui raise_forecast_ui turn_forecast_ui armor_ui mage_ui mage_deck_ui core_reactions_ui entangle_ui d5_ui` | Golden280: строки/видимость/pending/отказы/fresh names/неверная мана, полный state/RNG |
| Динамические действия | `battle_action_descriptors four_slot_bar battle_panels shieldbearer_ui core_reactions_ui entangle_ui item_forecast_ui guard_forecast_ui` | Golden324: descriptors/fixed slots/compact filter, formatter override, свежесть и worker guard |
| Live-панель мага | `battle_mage_presenter mage_ui mage_deck_ui presentation_status` | Golden26: кнопки/страницы/callbacks, бесплатная замена/муллиган, pending guard |

Golden получен исходной реализацией; обычный тест не пересоздаёт его новым
formatter. При изменении границы сопоставить base/current и PNG, разобрать каждое
различие; seed/фаза анимации должны быть одинаковыми. При сохранении правил ядра,
команд, guards и мест вызовов full/core не назначаются только из-за UI-выноса.
Fixtures не подтверждают F5/Editor/DPI/GPU/FPS. Изменение launcher дополнительно
проверяется `python tools/demo/test_isolate.py` и `python tools/demo/test_interactive_cache.py`.
Автоочистка: `python tools/demo/test_project_retention.py` — лимит/закрепление,
сохранность артефактов, неизвестные/активные копии, ошибки удаления, блокировка
и защита от ссылок/junction; интеграция с исходами проверок — в `test_isolate.py`.
Для изменения интерактивного кэша дополнительно проверить реальный cold/warm запуск,
обновление импортированного ресурса при прежнем размере/mtime и чистый targeted check.
Cached import `SKIPPED` не является PASS проверки проекта.
Обычный cached-запуск исключает `docs/`: изменения отчётов не должны вызывать
импорт; игровые исходники по-прежнему сверяются по содержимому. Регрессии launcher
проверяют также удаление документов из старой копии и их наличие в чистом check.
`--fresh`/`--check`/`--render-check` сохраняют документацию для проверочных fixtures.

Для восстановления HP и экипировки: `python tools/demo/isolate.py --check --only restore_vitals armor_snapshot unit_snapshot_performance --screen 0`.
`restore_vitals` входит в обычный/full/render набор: equipped HP_MAX, точный
полный/раненый/нулевой HP, alive, ledger, canonical parity, две независимые ветки
и отсутствие событий на source. Порядок restore — [BATTLE_SNAPSHOT_CURRENT](BATTLE_SNAPSHOT_CURRENT.md#hp-и-экипировка-при-восстановлении).

Для границы старых форматов: `python tools/demo/isolate.py --check --only current_schema_boundary hero_hub expedition_transitions mage_deck_expedition --screen 0`.
`current_schema_boundary` входит в обычный/full набор: отказ старых/будущих
номеров и неверных типов, режимы компонентов, 512 сочетаний флагов/оплаты,
изоляция и приоритет повреждённых половин высоты перед неизвестной версией.
HeroHub проверяет неизменность файла и .bak/.tmp при отказах envelope/checksum.
Далее codecs затронутых компонентов, переходы/оба сквозных похода и full —
по риску общей сериализации. Render: hero_hub_ui, expedition_ui, mage_deck_ui,
shieldbearer_ui, bleeding_ui и status_ui: оба режима статусов должны сохранить
прогноз/журнал/описание после появления обязательных полей. Старые файлы
не мигрируются — SAVE_FORMAT_CURRENT.
Сравнение base/current после смены формы использует отдельный наблюдатель
только в копиях отчёта: добавляет явные значения прежних режимов и текущие
номера, затем сравнивает полные before/after/events/steps/frames/publications/
RNG/counters/admission. Код игры и его validators не заменяются; обычные
регрессии исполняются без наблюдателя. Методика и исходник — отчёт этапа.

Для разделения ActionQueue: `python tools/demo/isolate.py --check --only action_event_validator guard counterattack --screen 0`,
затем `--check --full` по риску общей очереди. Новый `action_event_validator` входит
в обычный/full набор и проверяет helper без экземпляра очереди. Прежние core,
bleeding/control/reaction/safe-retreat тесты обращаются к новому владельцу схем;
их проверки типов, арифметики и отказов сохранены. Core проверяет admission,
BUSY/reentrancy, malformed steps/events, limits/sequence и FAULTED-префикс.
В импортированных отдельных копиях base/current выполнить
`<Godot> --headless --path <project> --screen 0 --script tests/test_counterattack.gd -- --emit-parity`.
На base переносится только этот тест-наблюдатель, runtime остаётся исходным.
Сравнить все строки `ACTION QUEUE PARITY` по порядку, включая повторяющиеся labels:
before/after, полный preview, receipt, публикации, кадры, admission, RNG/counters;
матрица содержит нормальные ответы, отказ ответа, INTERRUPTED и FAULTED по лимитам.
Worker/clone fingerprints — команды ниже. UI render по риску: `presentation_reactions`,
`action_async_ui`, `attack_async_ui`, `move_forecast_ui`, `turn_forecast_ui`.
Если нужны больше — записать конкретные затронутые границы; это ориентир, не
лимит покрытия. После сбоя повторять исправленный runner и зависимые проверки.
Не запускать повторно уже зелёный широкий набор без новой правки или нового риска.
Глобальное число «всего PASS» не цель, тайминги не заменяют корректность.

Полная регрессия по указанным выше основаниям или отдельному поручению:

```powershell
python tools/demo/isolate.py --check --full
python tools/demo/isolate.py --render-check
```

Оконные прогоны можно направить на нужный монитор:
`python tools/demo/isolate.py --render-check --screen 0`.
Индекс Godot можно также передать через `GODOT_TEST_SCREEN`; headless его игнорирует.
На рабочем месте пользователя 2026-10-01 экран слева, не основной, имеет индекс 0;
после изменения конфигурации экранов индекс следует перепроверить.

Исследование текущих снимков: `python tools/demo/isolate.py --check --only snapshot_strategies --screen 0`.
Этот opt-in benchmark не входит в full/render. Сравнивать последовательные прогоны
одного fixture без других Godot-нагрузок; первые три вызова — прогрев, затем 21 sample.
Рост 6/24/96 относится к доске, не ко всему походу. Производственный кадр измеряет
`tools/demo/profile_snapshot_preflight.py --godot <exe> --output <new-dir> --screen 0`;
вложенные времена не складывать. Контракт — [BATTLE_SNAPSHOT_CURRENT](BATTLE_SNAPSHOT_CURRENT.md).

После успешных import/startup в новой изолированной копии доступен парный режим:
`<Godot> --headless --path <изолированный-project> --screen 0 --script tools/demo/profile_snapshot_strategies.gd -- --clone-breakdown`.
Для второго порядка добавить `--reverse` после `--clone-breakdown`. Каждый процесс
запускать последовательно с отдельным APPDATA внутри нового отчёта; основной
checkout/профиль не использовать. Сохранять весь stdout, exit code и diagnostics,
проверять маркер `SNAPSHOT CLONE BREAKDOWN DONE`. Режим выводит 21 сырой sample
после трёх прогревов на каждую стратегию/размер, total/capture/build/cleanup в мкс,
summary в мс. `direct_parts` — отдельная инструментированная проба без аудита,
не самостоятельная безопасная альтернатива capture. Её времена не складывать
с вложенным build. Тайминги не имеют машинозависимого порога PASS; допуск,
DTO/изоляция, live/RNG/counters/UnitId и снятие death callbacks проверяются assert.

Свежий аудит без board/unit/stats/modifier DTO проверяется отдельно:
`python tools/demo/isolate.py --check --only board_audit_probe --screen 0`.
Runner opt-in, вне full/render; включает import/startup и `--verify-only`:
матрицу допуска/причин/IDs, purity live/cache/signals и изоляцию вложенных копий.
После успешного импорта в этой изолированной копии запустить
`<Godot> --headless --path <изолированный-project> --screen 0 --script tools/demo/profile_board_audit.gd`.
Для обратного порядка размеров добавить `-- --reverse`. Каждый процесс —
последовательно, отдельный APPDATA внутри нового отчёта, весь stdout/exit code.
Требовать `BOARD AUDIT PROBE DONE`, `BOARD AUDIT PROBE RESULTS: ... 0 failed`,
exit0 и отсутствие ERROR/SCRIPT ERROR/ObjectDB diagnostics. Три стратегии:
capture/restore, clone с capture-аудитом, clone с runtime-аудитом; 3 прогрева,
21 sample, шесть перестановок порядка. Сырые total/capture либо audit/build/cleanup
выводятся после серии; медианы/p95/max — в мс. Фазы вложены в total, не складывать
их медианы. Малые DTO компонентов сохранены; допуск не является снимком или кэшем.
Fixture-only clone не покрывает весь допустимый capture-граф: границы —
[контракт снимков](BATTLE_SNAPSHOT_CURRENT.md#эксперимент-свежего-runtime-аудита).

Точный экспериментальный board clone:
`python tools/demo/isolate.py --check --only board_clone_probe --screen 0`.
Runner opt-in, вне full/render, с import/startup и `--verify-only`.
Он прогоняет также матрицу допуска старого аудитора, но проверяет clone для
каждого OK, включая неполную occupancy/дубли cell/различный height.
После импорта парный режим:
`<Godot> --headless --path <изолированный-project> --screen 0 --script tools/demo/profile_board_clone.gd`.
Обратный порядок — `-- --reverse`. Методика, APPDATA, сырые samples/фазы и
критерии diagnostics — как выше; маркеры `BOARD CLONE PROBE RESULTS: ... 0 failed`
и `BOARD CLONE PROBE DONE`, exit0. Обе clone-стратегии здесь точные; старый
`profile_snapshot_strategies.gd` сохраняет fixture-only `direct_board`.
Это board-only CPU и локальные board events, не полный worker/queue/FPS.

Для общего runtime validator заказать оба `--only board_audit_probe board_clone_probe`:
они дополнительно проверяют admission/reason/IDs и canonical fingerprint по
`tools/demo/board_validator_baseline.json` (236 capture-результатов HEAD `84cb7b48`,
снятых до рефакторинга). Эталон не генерировать заново из проверяемого validator.
Clone runner требует полный состав эталонной матрицы; audit использует её подмножество.
У успешного захвата проверяется полный отпечаток в формате эталона. Только
внутри теста отделённая копия приводится к виду `84cb7b48`. До удаления полей
проверяются типы и точные значения добавленных признаков Unit10, полувысот
и компонентов. Неизвестные ключи остаются в отпечатке. В исходной проверке
недопустимой поверхности берётся первый ID за глубокой кислотой. Для проверки
дробного HP без брони задаётся целое равновесие 17, а исторические 17,25
возвращаются только в копию для сравнения. Отдельно проверяются нынешний
допуск поверхности 4 и отказ при равновесии 17,25. Этот код не загружает
старые DTO в игру. Сравнение двух текущих сборок ведётся по исходным снимкам.
Изменение общего production producer требует также core/full по таблице риска выше.

Эксперимент полного item-графа после capture:
`python tools/demo/isolate.py --check --only item_graph_clone_probe --screen 0`.
Opt-in вне default/full/render, с обязательными import/startup; success требует
`ITEM GRAPH CLONE RESULTS: ... 0 failed`, `ITEM GRAPH CLONE DONE`, exit0 и чистых
diagnostics. Полный capture сохранён; это не runtime-аудит всего графа без DTO.
После импорта в изолированной копии:
`<Godot> --headless --path <изолированный-project> --screen 0 --script tools/demo/profile_item_graph_clone.gd`.
`-- --reverse` обращает первый порядок стратегий. По 3 прогрева и 21 sample на
стратегию/fixture, чередование; `ITEM_GRAPH_SAMPLE` хранит capture/catalogue/build/
cleanup/total в мкс. Отдельные APPDATA и последовательные процессы, как выше.
Это tactical/artifacts/deck CPU fixtures, не рост 6/24/96 или FPS.
В verify-only также выполняется передача отделённых restore/clone пакетов в
реальный Thread: ownership всего известного графа, before/after/receipt/events/
steps/publications/RNG/counters/admission, FAULTED, one-shot, отказ запуска,
discard/join и изменение исходника после передачи. Потоковый harness не является
новым входом production forecast worker. `--emit-parity` сохраняет отпечатки
полных graph/command результатов для сравнения с отдельной копией исходного HEAD;
одного сравнения двух путей с общим builder недостаточно для независимого эталона.

Отключаемый clone штатного потребителя:
`python tools/demo/isolate.py --check --only forecast_clone_probe action_clone_worker action_clone_ui --screen 0`.
Все три метки opt-in, вне default/full/render. Последние две запускают обычные
worker/UI тесты с `--forecast-clone`; отдельно заказать исходные
`action_forecast_worker action_async_ui`. UI render —
`python tools/demo/isolate.py --render-check --only action_clone_ui --screen 0`.
Probe требует `FORECAST CLONE RESULTS: ... 0 failed`, `FORECAST CLONE DONE`,
exit0 и чистые diagnostics. Он проверяет реальные команды/Thread, перенос,
unsafe graph fallback/refusal, отказ ОС, discard/join, live isolation и FAULTED.
Отдельные границы: metadata с живым RefCounted и внешние `.tres` эффектов/призыва;
проверяются identity исходника/пакета, clone и fallback, отказ до Thread и cleanup.
Полная регрессия нужна при изменении общего ForecastSimulation по таблице выше.

Изоляция каталога default restore:
`python tools/demo/isolate.py --check --only forecast_definition_copy forecast_restore_isolation --screen 0`.
Обе метки входят в обычный/full набор; требуют своего `... RESULTS: ... 0 failed`,
exit0 и отсутствия warnings/errors. Первая проверяет metadata на всех Resource roots,
ключи/значения, циклы/лимиты и повтор ID. Вторая проходит реальный default prepare,
прямой instantiate и Action/Attack/Move/Turn worker с внешними `.tres`: после
изменения live пакет сохраняет захваченное поведение; unsafe metadata не запускает
поток. Полный command/publication/FAULTED parity и fallback остаются в clone probe.
Для изменения общего копировщика также запускать штатные worker/Turn, click_attack,
snapshot_value_copy/live_snapshot_capture, mage_deck_battle, full и затронутые UI render.
CPU до/после сравнивать в отдельных копиях base/current приведённым ниже profiler;
сохранять исходные samples и отдельно время prepare и admission/launch.

CPU в уже импортированной изолированной копии:
`<Godot> --headless --path <изолированный-project> --screen 0 --script tools/demo/profile_forecast_clone.gd`.
Повтор с `-- --reverse`; последовательные процессы и отдельные APPDATA.
Три прогрева, 21 чередующийся sample на каждую стратегию/fixture;
`FORECAST_CLONE_SAMPLE` сохраняет prepare/admission_launch/execute_join_cleanup/total
в мкс. Измеряются и полный путь, и оплачиваемая main подготовка, без UI frame/GPU.
`-- --verify-only --emit-parity` выдаёт command fingerprints. Сравнение с base:
обычный `tests/test_action_forecast_worker.gd -- --emit-parity` в отдельных
копиях base/current, затем current с `-- --forecast-clone --emit-parity`.
Изменённый тест на base переносит только наблюдение результатов, не runtime код.
При изменениях только harness достаточно его runner; board clone и штатные
`action_forecast_worker mage_deck_battle` проверяют соседние затронутые границы.
Изменение общего item builder требует также codec/checkpoint, live worker и
core/full по таблице риска. Diagnostics и известные baseline FAIL не скрывать.

Оба режима включают новые D2 runner (расчёт, snapshot, integration, recovery, UI).
Первая команда включает import/startup, attack_calculation/attack_d1, forecast, guard, summon_snapshot,
summon, healing, core и headless demo/battle. Вторая повторяет import/startup
и отдельные механические runner, затем запускает demo/battle с рендерингом и PNG;
core без `--full` или явного `--only core` в неё не входит. Повторять более широкие прогоны после успешных
проверок только при новых изменениях, сбоях или конкретном непроверенном риске.

| Область | Адресный runner в `tests/` |
|---|---|
| Обычная атака кликом | `test_click_attack.gd` (`--only click_attack`): подход, отказ без расхода, изоляция планирования, порядок move/attack, worker/sync и маршрутизация UI. Камера/отмена — `test_battle_camera_ui.gd`. |
| U02: намерение атаки под целью | `--render-check --only attack_target_marker_ui attack_target_marker_scale click_attack movement_route_latency_ui movement_path_style_ui unit_vital_bars battle_camera_ui move_forecast_ui battle_forecast_preparation_ui --screen 0`: реальный hover/первый GPU-кадр, detached lease, main/контроль/режим/очистка, реальный клик в безопасной фикстуре, возвышение, 50/75/100/140% и 4:3. Пиксели полос не меняются; значок не пересекает их границы. 32-юнитная карта намерения <50ms, input p95<16ms/max<32ms; hardware-specific, не гарантия60FPS. Карта проверяет геометрию/угрозу, последствия среды принадлежат реальному клику. |
| Общий бонус окружения | `test_surround_damage_calculation.gd`, `test_surround_damage.gd` (`--only surround_damage_calculation surround_damage`): 0–3 других союзника, обе команды, геометрия/контроль, скрытая атака, огонь/высота/пробивание/округление, неизменные periodic ticks, реакции, строгие события и preview/live/workers. Смежные: `core_reactions counterattack status_effects attack_forecast_worker battle_execution_worker battle_forecast_text battle_event_text`; после изменения общего расчёта — core/full. |
| Редактируемые сцены боя | `test_battle_hud_authoring.gd` (full/render): main/H1 до _ready, overrides и identity после binding/refresh/after-кадров, один обработчик, сохранность runtime/RNG, legacy/.new(), PNG; карта — [BATTLE_HUD_SCENES_V1](BATTLE_HUD_SCENES_V1.md). |
| Редактируемые сцены хаба | `test_hub_scene_authoring.gd` (full/render): узлы до _ready, сохранность настроек и экземпляров после refresh/ошибки, один обработчик на кнопку, профиль неизменен при редактировании/отмене; `test_hub_dashboard.gd`: ввод/навигация, черновик, данные профиля, сохранность файла/RNG и размеры 1024×720, 1280×850, 1920×1080. `test_hub_sections.gd`: независимые move/hide/delete/rename/reparent модулей/карточек/полей/линий, выбор/пагинация, изменённый/пустой состав и склад, неизменность профиля/сохранения, три размера. Адресно: `python tools/demo/isolate.py --render-check --only hub_sections hub_dashboard hub_scene_authoring hero_hub_ui expedition_ui mage_deck_ui --screen 0`. Карта сцен — [HUB_SCENES_V1](HUB_SCENES_V1.md). |
| Колода мага V1 | `test_mage_deck_models.gd`, `test_deck_ability_state.gd`, `test_mage_deck_expedition.gd`, `test_mage_deck_battle.gd`, `test_expedition_playthrough.gd -- --deck`, `test_mage_deck_ui.gd` (full/render): codecs/legacy/барьеры записи, рука/мана, все12 эффектов, sync/preview/workers, FAULTED prefix, реальный поход и UI до сохранённого итога; UI PNG через `-- --captures=<dir>` |
| Поддержка верховного мага R14 | `test_mage_r14.gd`, `test_battle_mage_bar.gd`, `test_mage_ui.gd` (full/render): лечение/командный призыв/поднятие/щит, полный preview/live и worker, отказы, pending/тело/зона помощников, schema9/legacy, H1 с артефактами, обе страницы 8+4 и межкадровые клики. PNG — mage-r14-screenshots/. |
| Щит R14 | `test_spell_shield.gd`, `test_push_chain.gd` (full/render): armor4 с/без щита и отказ старых форм, mage preview/live, обновление/замена, ноль/смешанный урон/overflow/несколько ударов, броня/горение/кровотечение/шипы, callback FAULTED prefix, летальный тик и 11 событий парного столкновения. |
| Предметы и появление R14 | `test_presentation_support.gd` (full/render): реальные флакон/печать/поднятие и верховный маг, before/after, привязка к root/шагу, промежуточный контакт/поднятие/щит/pending, камера/×3/skip. PNG — support-presentation-screenshots/. |
| Показ V1 | `test_presentation_capture.gd`, `test_battle_presentation.gd` (full/render): value-only кадры, независимость геометрии и сверка при raw-изменениях без версии, preview/live parity, пустые события/refill, FAULTED prefix, настоящий UI/HP/порядок, пропуск/скорость/resize, multi-root ход/маг, цепное падение, задержка исхода H1, reset/exit и PNG |
| Повторное использование поля | `test_battle_view_reuse.gd` (full/render): identity штатных и trial-опор/стен/накладок, свежие высоты/VOID/огонь/подсветка/тела/ловушки, сброс и resize поз, удаление истёкших накладок/стен, новая доска/размер, переключение сцен, custom/procedural fallback; trial-трава/стык при zoom/fractional canvas; неизменность live/RNG/counters. Порядок показа и ввод проверяют прежние presentation/UI runners. |
| Варианты ближней атаки R02 | `test_presentation_attack_styles.gd` (full/render): реальный разбойник H1, четыре направления/сцена и fallback, отделённый класс без session при playback, нижняя подготовка/дуга/контакт, прежний дальний выстрел и базовый выпад, класс атакующего реакции, камера/resize/×3/skip/cancel/FAULTED, полная preview/live parity и порядок after. PNG — attack-style-screenshots/. |
| Падение, тела и окружение R12/R13 | `test_presentation_environment.gd` (full/render): реальные цепи на нижний пол/в VOID/за край, moved+died в одном кадре, смерть/тело/несколько тел, вход в шипы/огонь, обвал с жертвой и реальный FAULTED без смерти; полный preview/live и порядок after, изоляция показа, камера/resize/×3/skip/cancel. Промежуточные PNG — environment-presentation-screenshots/. Main/H1 worker/reset/exit дополнительно покрыты прежними presentation runners. |
| Внешний маг R07 | `test_presentation_mage.gd` (full/render): огонь/лечение main/H1, подготовка/доставка/контакт, HP/мана/откат по after, броня/ноль/смерть/capped heal, полные preview/live snapshots/events/steps/RNG/counters, камера/resize/×3/skip/reset/exit, отказ и реальный FAULTED prefix; cast-only — отделённая фикстура. PNG — mage-presentation-screenshots/ |
| Стойки и реакции R10 | `test_presentation_reactions.gd` (full/render): guard/режимы/доп. действие/refill, Прикрытие без переноса урона, Оппортунист и Контратака, допустимость/контроль/смерть, полный preview/live parity, порядок всех after, камера/resize/×3/skip/cancel, FAULTED и main/H1 worker/reset. PNG — reaction-presentation-screenshots/ |
| Состояния у фигур R06/R08/R09/R15 | `test_presentation_status.gd` (full/render): лёд/оглушение/корни вместе и в движении, стаки/сроки, смерть/fallback, синтетическое переполнение, настоящий конец хода/×3/skip, preview/live наложения, осмотр main/H1 во время worker/показа и PNG |
| Причины R06/R11 | `test_presentation_consequences.gd` (full/render): реальные receipts/preview parity, истощение/частичный расход/проникновение брони, удержание/пробой/сдвиг/стена/уступ/падение, контакт/отдача от стены/уступа/бойца в четырёх направлениях, цепь/иммунитет, 18/24→18/12 без толчка, FAULTED, отдельные блоки причин, последовательные roots без cancel, ×3/skip/cancel/resize и PNG |
| Дальний показ R03 | `test_presentation_ranged.gd` (full/render): штатный receipt и оба UI, соседний выстрел/обе оси/отказ диагонали, фазы/броня/ноль/крит/смерть, камера/resize, ×3/skip/cancel/FAULTED и parity; ближний контакт/цифры — `test_presentation_contact.gd` |
| Полный цикл U14 | `test_expedition_generator`, `test_expedition_transitions`, `test_battle_artifact_snapshot`, `test_expedition_artifacts`, `test_expedition_playthrough`, `test_expedition_ui` (`.gd`, full/render): граф/seed, фазы/потери/merge/отказ старых форм, текущие snapshot/guards, триггеры/preview/workers, настоящий поход и ввод/PNG. Полная победа — допустимый профиль ветеранов уровня 10; ранний выход и поражение — новички. Баланс новичков runner не утверждает. UI использует terminal fixture; playthrough исполняет обычные действия/ИИ. |
| Хаб H1 | `test_hero_progression.gd`, `test_hero_hub.gd`, `test_hero_hub_ui.gd`, `test_hero_hub_playthrough.gd`: найм/XP/сброс, codecs/изоляция/отказ записи, бой/прогноз, полные бои, ввод/автосохранение/PNG |
| Итоги боя V1 | `test_expedition_postbattle.gd` (full/render): восстановление/потери/резерв, ремонт/цена/ledger, достижения/однократность, profile6/run4/report3, отказ старых форм и roundtrip checkpoint/RNG, отказ записи, финал/поражение/H1; ввод и PNG — `test_expedition_ui.gd`, `test_hero_hub_ui.gd`. Контракт — POST_BATTLE_V1. |
| Маг и откаты K18 | `test_ability_catalog.gd`, `test_mage_cooldowns.gd`, `test_mage_boundaries_guards.gd`, `test_mage_ui.gd` (full/render): реестр, schema7/часы/skip, цена/FAULTED/guards, полные snapshots/events/steps/RNG/counters, оба worker/TurnForecast, ввод/refresh/PNG. UI оставляет `_process` включённым, разделяет mouse down/up двумя кадрами и проверяет выбор заклинаний и стрелки обеих страниц. |
| Четыре слота, маг и зоны | `test_four_slot_bar.gd`, `test_battle_panels.gd` (full/render): четыре кнопки/нет страниц, legacy, макет 1280×850, шесть эффектов через preview/live worker, snapshots/events/steps/RNG/counters, K18-цены/иммунитеты/опциональный каталог, callback prefix, зоны готовности/источник/копия кадра и реальные клики/PNG |
| Завершающая сверка K10–K17 | `test_core_readiness_status.gd` (full/render): совместные границы команд/раунда, настоящие пространственные пути добивания, restore/preview/live и FAULTED; `test_push_chain_reactions.gd::_death_spikes_and_collapse`: смерть среднего помощника, реакции, кровотечение/шипы и следующий обвал. Карта покрытия — CORE_READINESS. |
| Эффекты K17 | `test_status_state_models.gd`, `test_elemental_snapshots.gd`, `test_status_effects.gd`, `test_status_effects_ui.gd` (full/render): codec/изоляция, источники/armor-gates/сроки, движение/цепи/добивание, guards/FAULTED, workers/preview/live и UI |
| Цепное отталкивание K16 | `test_push_chain.gd`, `test_push_chain_reactions.gd`, `test_push_chain_ui.gd` (full/render): затухание/смерти/геометрия, помощники/вещи/реакции, preflight/guards/FAULTED, полный parity/worker, ввод и PNG |
| Противник первым в K15 | `test_enemy_first.gd` (full/render): старт/расстановка/reset без refill, раунд/контроль, полный круг предупреждения, K13/live worker parity, terminal/FAULTED prefix; настоящий ввод — `test_collapse_ui.gd` |
| Обрушение K15 | `test_collapse_state.gd`, `test_collapse_phase.gd`, `test_collapse_ui.gd` (full/render): environment5 и отказ старых форм, фаза после обеих команд, RNG/задержка/пропасть/тела/помощники, preview/live/worker/FAULTED, BT, ввод/refresh/pending/PNG |
| Безопасный отход K14 | `test_safe_retreat.gd`, `test_safe_retreat_integration.gd`, `test_safe_retreat_ui.gd` (full/render): оплата/перехват/транзит/среда/отказы/FAULTED, helpers, preview/live/worker, настоящий ввод и инвалидация, PNG |
| Прогноз конца командного хода K13 | `test_turn_forecast.gd`, `test_turn_forecast_ui.gd` (full/render): настоящий переход до первого решения ИИ, изоляция/preview/live/worker, terminal/FAULTED, runtime-отказы, реальный hover/click/Enter, refresh без revision, очистка/exit и PNG |
| Восстановление равновесия | `test_balance_recovery.gd` (full/render): -1 на своём командном ходе, clamp, союзники/враги/помощники, мёртвые/выбор, реальный preview/live, без пробоя/RNG, preflight и повреждающие callbacks; `test_presentation_consequences.gd`: eventless refill, шкала/подпись и PNG |
| Компактный прогноз R15 | `test_compact_forecast.gd`: числа/запас равновесия, смена порога, пробой со сбросом, отказ/pending/префикс, цепь/упор/падение, новые участники/переполнение/изоляция; `test_attack_forecast_async_ui.gd`: живой hover, одинаковый запас в карточке/диагностике, stale/clear, закрытая диагностика, 75–250%, выбор/наведение/действующий без runtime; прочие forecast UI runners покрывают адаптеры |
| Исполнение общего боя вне render | `test_battle_execution_worker.gd`, `test_battle_execution_ui.gd` (full/render): владение session, sync parity всех действий/хода, callbacks fallback, pending/resize/публикация/reset/exit/FAULTED и PNG |
| Оптимизация снимков | `test_snapshot_walk_performance.gd`, `test_unit_snapshot_performance.gd` (full/render) проверяют raw graph, диагностику, лимиты, HP_MAX, полный и короткий DTO, 128 сочетаний компонентов, повреждённый runtime и изоляцию. Для внешнего DTO v0.9 проверяются обязательные характеристики, повтор и неизвестный ID, переполнение и порядок модификаторов. `test_mage_deck_ui.gd` проверяет покадровый отказ и восстановление binding без revision и worker admission |
| Live snapshot/checkpoint | `test_snapshot_value_copy.gd`, `test_live_snapshot_capture.gd`, `test_summon_checkpoint.gd` (full/render): типы/изоляция копий, fresh capture без revision, владение вложенными ветвями доски/определений и порядок отказов, строгий raw/restore, parity checkpoint призыва/поднятия с полным clone и callback FAULTED prefix |
| Плавность вспомогательных прогнозов | `test_action_forecast_worker.gd`, `test_action_forecast_async_ui.gd`: все семь вариантов, sync/worker/live parity, hints против строгого отказа, pending/latest/refresh/exit/phase/close; прежние пять UI runner ожидают готовый результат |
| Немедленный маршрут K4 и время отклика | `python tools/demo/isolate.py --render-check --only reachable_paths movement_route_map movement_route_latency_ui movement_path_style_ui move_forecast_ui core_reactions_ui safe_retreat_ui battle_forecast_preparation_ui`: один Dijkstra с parity всех путей, чистая проекция угроз/LOS/транзит/retreat, изоляция и same-revision rebuild. Реальный hover публикует split до worker, 60 быстрых hover при session=null, отсутствие мигания в discard/recovery, очистка без запроса. GPU benchmark: первый кадр ≤1 frame ожидания, весь input p95<16ms/max<32ms; цифры hardware-specific, не обещание стабильных60FPS. [Замер до/после](art/movement-route-immediate-20261125/README.md). |
| Точки N08, наземное кольцо и остановка угрозой | `python tools/demo/isolate.py --render-check --only movement_path_style movement_path_style_ui move_forecast_ui core_reactions_ui safe_retreat_ui battle_camera_ui battle_forecast_text --screen 0`: накопленный шаг, пустой/короткий путь, ellipse2:1/4:3, точный/нулевой/несовпавший префикс; APPLIED через опасность, летальный stop, живой stop Оппортунистом до/после шагов, clear/refusal, реальные hover и preview/live parity. Каталог4/пять скинов, PNG75/100/140%, state/RNG неизменны. Текстовый baseline и результаты конкретного этапа — [пакет](art/movement-route-threats-20261125/README.md). |
| Единый боевой пакет K9 | `test_core_batch.gd`, `test_summon_composition.gd`, `test_core_batch_ui.gd` (full/render): расстановка, все восемь слотов, прогноз брони, печать/поднятие/оба хода, два боя до исхода, snapshot/FAULTED и четыре PNG |
| Перки и реакции K10 | `test_combat_perks_state.gd`, `test_core_reactions.gd`, `test_core_reactions_ui.gd` (full/render): владельцы, ближние участники скрытой атаки против дальнего оружия (включая носителя перка), геометрия/помощники, доп. действие/legacy-заряд/защита/перехват, preview/live/restore, смертельный и принудительный сдвиг, транзит/FAULTED, реальный ввод и PNG |
| Ядро | `run_tests.gd` |
| Совместная атака C1/M4/D3/D5 (K1) | `test_core_combinations.gd`, `test_core_combination_turns.gd` (full/render); тестовая композиция — `tests/fixtures/core_combination_session.gd` |
| Игровая сессия C1/D3/D5 (K2) | `test_core_combination_session.gd`, `test_core_combination_battle.gd` (full/render); production-сессия, обе границы хода/AI, helper, terminal/FAULTED, два preview/live, restore, ввод/reset/PNG |
| Клинок M4 в общем бою (K7) | Те же K2 runner: штатная экипировка Бора/источник stats, reset и restore без накопления, изоляция определений, пробивание с C1/D3/D5, отказы/FAULTED; настоящий ввод, осмотр, прогноз и атаки Щита/Дозорного |
| Опутывающий удар K8 | `test_entangle_attack.gd`, `test_entangle_ui.gd` (full/render): наложение/gate/повтор/истечение, порядок push/смертей, preview/live/restore/FAULTED, ввод/прогноз/PNG; осмотр пут/срока реальным кликом по кнопке врага в списке без мутации боя |
| Выделенный расчёт / эквивалентность до D1 | `test_attack_damage_calculation.gd`, `test_attack_damage_d1.gd` |
| Спина, крит и состояния контроля C1 | `test_attack_modifiers.gd`, `test_critical_control.gd`, `test_control_battle.gd` (full/render, ввод/scroll/PNG); осмотр оглушения/тыла кнопкой врага в списке без мутации боя, обновление осмотра после истечения оглушения/пут |
| Броня D2 | `test_armor_hit_calculation.gd`, `test_armor_snapshot.gd`, `test_armor_integration.gd`, `test_armor_recovery.gd`, `test_armor_battle.gd` |
| Пробивание оружием M4 | `test_armor_piercing_calculation.gd`, `test_armor_piercing.gd`; ввод/осмотр/прогноз — `test_d4_ui.gd` (full/render) |
| Кровотечение D3 | `test_bleeding_snapshot.gd`, `test_bleeding.gd`, `test_bleeding_battle.gd` (full/render, шесть PNG): накопление срока, fixed tick, bleeding4 без смены версии, overflow/prefix, прогноз и ввод; production K2 — `test_core_combination_session.gd` |
| Забег D4 | `test_d4_run.gd`, `test_d4_integration.gd`, `test_d4_ui.gd` (full/render, восемь PNG) |
| Hover-счётчик останков | --render-check --only remains_hover_badge fresh_remains_visual battle_camera_ui environment_visual_contract --screen 0: реальные3 смерти на клетке, скрытие/показ через motion/exit, attack/pending detached, точные пиксели16×16 иконки, камера75/100/125%, ракурсы/resize, старение/поглощение/публикация; одна модель костей при1/3/12 записях и после трёх fresh; отсутствие мутации state/RNG. PNG в character-skins-screenshots/. |
| Свежий кадр смерти и PL51 | `fresh_remains_visual fresh_corpses tamed_troglodyte_visual` (`--render-check --only ... --screen 0`): все выбранные skins/обе стороны, конец C2 на поле, холодная пересборка/resize, удаление, три полных раунда при обеих первых командах, неизменность state/RNG/counters и native-пиксели PL51. Кадры — character-skins-screenshots/. |
| Среда и трупы D5 | `test_d5_state.gd`, `test_d5_integration.gd`, `test_d5_ui.gd` (full/render; ввод, прогноз, поднятие, PNG) |
| Выдвижные ловушки/кислота | `test_hazards.gd`, `test_acid.gd`, `test_hazards_ui.gd` (`--only hazards acid hazards_ui`): срок команды/выход/повтор, push/wall/fall≥2 halfsteps, lethal/guard/corpse/collapse, прямой armor10 и срок, codec/preview/worker/live/production opening; detached показ/HP/пауза укола/resize/skip/cancel/speed/PNG. UI также проверяет авторские пресеты, 16 шипов, полную грань стены во всех четырёх направлениях и сохранность редактируемых силуэтов при анимации. Правила — [контракт](ENVIRONMENT_HAZARDS_V1.md). |
| Проход союзников | `test_ally_transit.gd` (full/render; два PNG в render) |
| Прогноз атаки | `test_attack_forecast.gd` |
| Контратака K12 | `test_counterattack.gd`, `test_counterattack_ui.gd` (full/render), codec в `test_combat_perks_state.gd`: доп. действие/legacy-заряд, tail после контроля/spatial/items, eligibility/смерть/FAULTED, sync/forecast worker/live worker parity, сохранения, ввод и PNG |
| Контроль K11 | `test_control_perks_codec.gd`, `test_control_package.gd`, `test_control_package_ui.gd` (full/render): единая perks7, stun/иммунитеты/истечение/реакции/BT, worker/live/restore, HP-gate/FAULTED; ввод и два PNG |
| Фоновый прогноз атаки | `test_attack_forecast_worker.gd`, `test_attack_forecast_async_ui.gd` (full/render): parity обычного удара/руны/K8, изоляция, pending/готовый PNG, замена цели/режима/фазы/сцены, refresh без revision и свежий клик; `test_spatial_guard_stats.gd` проверяет fast path и прежний fallback guards |
| Прогноз двух предметов K3 | `test_item_use_forecast.gd`, `test_item_forecast_ui.gd` (full/render): две копии/live, полные snapshots/events/steps/RNG/counters/admission, новый helper, отказы/FAULTED/cleanup; ввод и PNG |
| Прогноз движения K4 | `test_move_forecast.gd`, `test_move_forecast_ui.gd` (full/render): полная preview/live и worker parity, транзит/падение/шипы, INTERRUPTED/FAULTED, helper/admission, изоляция/restore/cleanup; ввод и инвалидация во время расчёта, scrolling, shutdown и четыре PNG |
| Прогноз поднятия K5 | `test_raise_corpse_forecast.gd`, `test_raise_forecast_ui.gd` (full/render): изоляция/preview/live D5/K2, потребление тела и новый pending helper, отказы/DTO/restore; ввод, cache/refresh, свежий клик, сбросы/scroll и четыре PNG |
| Стойка | `test_guard_stance.gd` |
| Прогноз стойки K6 | `test_guard_forecast.gd`, `test_guard_forecast_ui.gd` (full/render): изоляция/preview/live tactical/K2, ресурсы/guard, отказы/FAULTED/restore; hover слота 2, свежие клик/клавиша, cache/refresh, сбросы/scroll и четыре PNG |
| Флакон | `test_healing_item.gd` |
| Общее описание применения M3 | `test_item_use_action.gd` (full/render); UI и фактическое лечение — `test_tactical_battle.gd` |
| Призыв / снимки призыва | `test_summoning_item.gd`, `test_summon_snapshot.gd` |
| Определение помощника M1 / legacy v3–v5 / v6 | `test_summon_definition.gd` (включён в full/render) |
| Полигон / нынешний бой | `test_battle_demo.gd`, `test_tactical_battle.gd` |

Пример адресного headless-запуска после импорта новых class_name:

```powershell
& $env:GODOT_BIN --path . --headless --editor --quit-after 5
& $env:GODOT_BIN --path . --headless --script tests/test_attack_forecast.gd
```

## Что считать приёмкой

`test_reaction_bonus.gd` входит в full/render: единый bonus, два ответа при bonus2
и отказ при bonus0, perks7 и точный roundtrip/оплата обоих режимов, строгие события,
callback-guard и полный preview/live parity, настоящий H1 воин/Оппортунист/refill
и опубликованный боковой HUD. Режимы/косвенная оплата Прикрытия/FAULTED/worker
дополнительно покрываются прежними K10/K12/R10 runner на новом источнике.

`test_battle_board_camera.gd` (full/render) проверяет границы масштаба, якорь под курсором,
обратимость координат, reset/resize и нефинитные входы. `test_battle_camera_ui.gd` (full/render)
проверяет реальный ввод, picking после преобразования, неизменность раскладки,
камеру во время worker/движения, сохранение узлов/Tween/чисел, reset и вход H1.
ПКМ сдвигает поле без отмены выбранного действия/осмотра, Esc отменяет;
якорь колеса проверяется после сдвига при приближении и отдалении.
Проверяются также промежуточный picking, накопление делений, смена направления
и отмена незавершённого масштабирования, включая переключение проекции.
Общий план проверяется при достижении 75% и обратном переходе через порог.
`battle_board_camera` и `battle_camera_ui` проверяют разворот после серии
делений, сохранность якоря и применение последней ширины стыков до показа.
`battle_view_reuse` сравнивает ширину QuietSeam с фактическим экранным
преобразованием в промежуточных кадрах обеих проекций при дробном canvas.
Проверяет базовую геометрию main/H1 при resize, границу 75%, выбор увеличенной
головы, согласование льда и прежнюю подгонку сцен без камеры. Render сохраняет
PNG базового и отдалённого поля. Прежние forecast UI runner проверяют
сохранение прокрутки; камера и прогноз не меняют боевые команды.

`test_presentation_foundation.gd` входит в full/render: сцены с изображениями,
промежуточные позиции/пикинг четырёх направлений, подъём и передняя стена,
накладки огня/льда и их снятие, осмотр во время worker/показа, неподвижная
раскладка при диагностике, запрет новых команд и skip parity. Render сохраняет
PNG стыков/накладок/обычного UI. Точные фазы коротких клипов в presentation runner
фиксируются pause после join и явно возобновляются для естественного завершения;
это исключает зависимость утверждения о начальном кадре от старта GPU.
Тот же runner проверяет спрайты воинов на настоящей стартовой комнате U14:
выбранный воин обеих сторон/остальные классы, стабильные пресеты невоинов,
точная посадка78×73 и верх4:3, классовый приоритет,
отделение от session, движение/лёд/смерть, fallback без группы/при null-текстуре,
обновление класса после playback и неизменность snapshot/RNG; PNG `warrior-*`.

`test_presentation_contact.gd` входит в full/render: реальная пара attack/attack_hit,
подготовка/выпад/отдача, HP и броня без повторного счёта, нулевой/критический/
смертельный удар, лечение предметом и контратака, неизменные snapshot/RNG/counters.
Фаза выпада проверяется до и после короткой границы контакта.
Проверяет независимую жизнь цифр через after/новую команду/×3, размещение нескольких
результатов, resize, пропуск в контакте, отмену и FAULTED без выдуманных эффектов.
Render сохраняет фазы и варианты результата в contact-screenshots/.
Показ над получателем и суммарный урон проверяются набором «Суммарный урон без
задержек» выше: одна цифра HP+броня+щит у target, включая ловушки/внешнего мага,
погибшего автора и self; отдельное лечение, контратака/несколько целей,
skip/cancel и неизменность state/RNG. Отсутствующая цель не заменяется автором.
Это не full/core или ручная приёмка F5/zoom/DPI/performance.

`tools/demo/profile_smoothness.gd` запускается в изолированном проекте с рендером.
Он измеряет CPU обработчиков и реальные интервалы кадров для одного сценария
общего боя (refresh, наведение, действие, ход ИИ), записывает fingerprint/RNG/counters.
Для A/B нужны одинаковый runner, машины/режимы и чередование base/current.
CPU и интервалы кадров — разные величины; максимум в окне не равен FPS.
Численные результаты принадлежат отчёту этапа, а не переносимому CI-порогу.

`tools/demo/profile_production_smoothness.gd` — отдельный production fixture
HeroHubBattleView/catalog2/deck с обычным `_process` (кроме явно названного
диагностического окна). Запускать в изолированной копии с render/`--screen 0`.
Окна idle/hover/shield содержат 180 кадров; end-turn/AI продолжается до возврата
игроку. Для A/B использовать один runner и чередовать base/current. Сравнивать
как первые 180 кадров, так и полный ход; JSON `parity` содержит полные начальный/
конечный снимки, RNG/counters/admission и публикации events/steps/after.
Runner проверяет отсутствие live-мутации от hover, но не заменяет F5/редактор.

Разбивка main-thread стоимости снимка/подготовки/аудита worker:
`python tools/demo/profile_snapshot_preflight.py --godot <Godot> --output test_reports/<новый-каталог> --screen 0`.
Инструмент сохраняет исходные и преобразованные hashes, создаёт отдельные
control/probe проекты и APPDATA, последовательно выполняет import/render
и сравнивает полные before/after/publications. `--prepare-only` позволяет
осмотреть копии; `--run-existing` запускает их после проверки hashes один раз.
Таймеры внедряются только в probe-копию, runtime checkout не меняется.
Длительности включают вложенные вызовы: складывать их нельзя. Instrumented
кадры не служат A/B доказательством ускорения; отсутствие вызова в fixture
не означает нулевую стоимость в других сценариях. GPU этим способом не измеряется.

Раздельные UI-расстановки D2/D3/D5/C1 находятся в `tests/fixtures/demo/`.
Они используют общий BattleDemo и прежние сессии, но отсутствуют в игровом меню.
K2 UI runner проверяет основной вход F5 и отсутствие старых кнопок; удаление
демонстраций не удаляет механическую регрессию или их проверки ввода.

Проверять exit code, summary и отсутствие ошибок/неожиданных leaks. Launcher
проверяет маркеры результатов, `0 failed`, Parse/SCRIPT ERROR и ERROR/ObjectDB
для всех runner, включая core. Единственное точное исключение для core описано
выше в разделе «Изменение игрового кода». Результаты записывать с commit/составом исходников.
Preview сравнивать с настоящим исполнением, включая события, последствия,
предметы, resources, RNG и counters; отдельно проверять неизменность live.
UI проверять настоящими событиями ввода/кликами/scrolling в отдельном SubViewport
и осмотром PNG. Headless и PNG не заменяют пользовательский плейтест удобства/баланса.
Armor UI runner отдельно проходит исходную карту: прогноз/удар у пропасти,
восстановление, переключение, ответ ИИ и reset во время его хода. Полные партии
с бронёй до победы/поражения выполняются через session API; это отдельная проверка,
а не ручное управление всем боем. Проверяются завершение временной брони и исход в UI.
После тестов содержательного кода — независимое ревью фиксированного результата
по [AGENTS](../AGENTS.md). Frozen acceptance расширять новым контрактом, не переписывать задним числом.

## Документация и история проверок

CPU-замеры общего боя: `Godot --headless --path . --script tools/demo/profile_core_battle.gd`.
Для K10 добавить `-- --reactions`; без аргумента сохраняется прежний сценарий K9.
Runner измеряет обновление UI, снимки, прогнозы, реальную атаку и три хода ИИ;
выводит JSON с временами и fingerprint/RNG/counters итоговых состояний.
Сравнивать несколько чередующихся прогонов на одном компьютере без других
Godot runner. Это время синхронных операций, не FPS и не приёмка плавности;
жёстких временных порогов в функциональных тестах нет.

`Godot --headless --path . --script tools/demo/profile_attack_forecast.gd`
раздельно измеряет синхронный прогноз и UI-наведение Бор → Щит: input, подготовку,
полное ожидание результата и кадры во время ожидания. Runner можно копировать
в прежний checkout; JSON содержит parity, события/шаги/RNG/counters. Это сценарий
исходной партии с шестью бойцами, а не оценка всех последующих размеров боя.

Для текста/процесса достаточно проверки diff; при реорганизации дополнительно
проверять ссылки, сохранность архива/frozen и отсутствие изменений кода/ассетов.
Godot ради таких изменений не нужен. Исторические логи и counts вынесены в
[TESTING history](TESTING.history-20260920.md) и [историю передач](CODEX_HANDOFF.history-20260920.md).
Последняя игровая приёмка и её ограничения собраны в [HISTORY](HISTORY.md).

## Воин и выбранные модели — 2026-10-30

`python tools/demo/isolate.py --check --only warrior_class warrior_recovery warrior_visuals shieldbearer_profile`
проверяет права на активки, основной/дополнительный ресурс, CD1, дробные формулы,
preview/live/worker, recovery/caps/repair/save и отсутствие старых клипов.
`--render-check --only warrior_visuals` проверяет загрузку shader с renderer.
Целевой срез также требует проверки общих recovery, snapshot, hub/expedition и core.
Технический render не заменяет ручной F5, движение/зум/DPI и оценку баланса.
