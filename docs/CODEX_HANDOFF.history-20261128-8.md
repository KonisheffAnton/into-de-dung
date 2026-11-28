# Передача — 2026-11-28: баланс v0.9, щиты

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакетаc4a9a34d. U поручил весь баланс; цель остаётся активной.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Особенности (одна при найме), школы/цены и улучшения вещей отложены.

Готово: прямые улучшения/XP/цены, recovery, целые попадания, срыв/Путы/цепь,
порядок состояний/яд. Новый пакет: слои магического щита5, общий бюджет
Поднять щиты6 на одно применение/серию, expiry до клетки/тиков. DTO, guards,
события и Thread сохраняют остатки/сроки. Активка принадлежит shieldbearer.
Production factory/profile ещё V1; пользовательские сохранения не тронуты.

Проверки: import; protection77/runtime152 — PASS; независимое ревью APPROVE.
Перед последней правкой class gate прошли legacy shields/armor/statuses,
schema593/restore2112/reactions424/workers/freshness/core9428. Gate отдельно
проверен финальным runtime. Хеши/область — контракт и stage06-*-validation.json
в test_reports/demo-70e508441424494bbbb426d1f22914e4. UI suite ошибочно запущен
headless: две проверки wheel не прошли; замена armor_integration263 PASS.
Full/GPU/F5 и игровая приёмка не выполнены.

Дальше: Прикрытие между Raise Shields и magic layers, затем реакции/движение,
классы/15карт, профиль/миграция/экономика/UI, интеграционные бои.
Для следующего пакета есть незакоммиченные BalanceV09Cover и test (pure32 PASS).
Их не считать подключённой механикой; остальное незакоммиченное сверить по status.
Карта Cover: GuardCommand, MeleeThreat, CombatPerksState, SpatialRules,
ArmorHitExecutor; старая реакция зависит от guard_stance и bonus, новая — от
отдельного срока и move2. Атака/движение не снимают выбранное Прикрытие.

Чужие арт/очистка сохранены. Один isolated runner; без root import/push/sidebar/
расписаний, арт не внедрять. Core/save разрешено менять для всей цели;
frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-7.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
