# Толчок в момент попадания — 2026-11-25

U: отталкивание должно начинаться при попадании, пока атакующий возвращается.
Base: `89fad1fee311b4ce21ed599c252fb188d5cc3f32`, main. Интеграция поверх
`e5874d13773a6107b33e8cd571e14da1e49a3221`: параллельный коммит маршрутов включил
также часть нашего Board-helper и HANDOFF/HISTORY. История сохранена; финальный
коммит завершает оставшийся diff толчка, проверенный целиком. Изменены только playback,
его регрессии и документы; механика урона/толчка, очередь, preview, RNG и save прежние.

`BattleChainTimeline.collect_from_hit` проверяет исполненный attack_hit и его
непосредственный обязательный balance/push-prefix. Контакт, HP/число и начало
сдвига используют общие часы с возвратом атакующего. Все after/сигналы сохранены
в прежнем порядке; клетка цели публикуется в конце движения. Прежняя обычная
отдача не перетирает сдвиг. Цепи, упор, падения и независимая смерть сохраняются.
Прикрытие переживает публикации prefix и очищается при завершении группы.
Условия/границы — [контракт](../../BATTLE_PRESENTATION_REWORK.md#скольжение-при-отталкивании).

## Проверки

Изолированная копия: `test_reports/demo-9fb18792d7e74253ac3c8fee0bcedc5f/project`.
Godot4.7.2, Mobile/D3D12, RTX3050Laptop. Import/startup PASS.
Финальные адресные результаты —10 GPU suites,6687 passed/0 failed:

| Suite | Passed | Прогон |
|---|---:|---|
| presentation_push_slide | 959 | gpu4 |
| presentation_contact | 722 | gpu3 |
| presentation_consequences | 2217 | gpu3 |
| presentation_environment | 364 | gpu2 |
| presentation_ranged | 238 | gpu2 |
| presentation_attack_styles | 601 | gpu3 |
| presentation_reactions | 1426 | gpu3 |
| battle_presentation_owned | 64 | gpu3 |
| death_feedback | 35 | gpu2 |
| battle_execution_ui | 61 | gpu2 |

Реальные receipts: обычный удар/наскок, контакт→push≤10мс, четыре направления,
клетка только на конце, resize, ×3, skip/cancel/replay, точный порядок каждого after,
cover+push и очистка cue, неизменность snapshot/RNG/counters/исходного пакета.
Негативные границы root/actor/target/seq/status/parent/direction/break/неизвестное
событие/недостающий spatial не соединяют кадры.

Все логи, source SHA, manifest и `final-results.json` —
`test_reports/push-contact-20261125/`. Перед каждым повтором runtime/tests
сверялись с текущим checkout в той же копии; запуск последовательный.
Первичные отказы сохранены:8 дублирующихся чисел при упоре устранены сохранением
метки заимствованного результата;2 границы hit уточнены;5 старых ожиданий HP разбойника
заменены точным hit.after по уже принятому контакту. Ошибка типизации нового cover
fixture исправлена; его положительный сценарий подтверждён959/0. Неудачные прогоны
не объявляются PASS. Независимое ревью: APPROVE; критическая проверка ведущего —
presentation не мутирует core и не меняет порядок публикации.

## Кадры и приёмка

[Обычный контакт](push-contact-warrior.png), [контакт наскока](push-contact-rogue.png),
[завершённый сдвиг](push-slide-after.png) — GPU fixtures на реальном поле;
класс задаёт подачу атаки, рисунок атакующего в обоих fixtures сохранён.
PNG просмотрены; временную связь доказывают проверки, не одиночная картинка.
Full/core, ручные F5/Editor/OS-DPI/performance и итоговое ощущение пользователем
не проверялись. Параллельные правки маршрута/прогноза сохранены вe5874d1; финальный коммит их не меняет.
