# Передача — 2026-11-29: баланс v0.9, миграция

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета8a8afd2a. Поручен весь баланс; цель активна.
Правила/исходник/остаток — [BALANCE_V09](BALANCE_V09.md).
Особенности, школы/цены и улучшения вещей отложены.

S31: MainMenu включает9 для новых профилей и безопасной миграции7.
Временный режим меню сохранён; пользовательский save не открывался.
Screen публикует9 после Store.write: при ошибке fresh run=null,
миграция оставляет7 и тот же pending9 для retry без нового RNG.
Открытый отчёт/активный бой/поход остаются V1. Закрытие отчёта сначала
записывает7, затем migrate/write9 архивирует именно закрытый файл.
Отказ второй записи сохраняет закрытый7 и тот же9 для повтора.
Уже9 продолжает поход/колоду даже с выключенным флагом миграции.
Backup — [SAVE_FORMAT_CURRENT](SAVE_FORMAT_CURRENT.md).

Import/migrationUI37/productionMenu62/sceneAuthoring305/legacyExpUI50/
hub9 249/Store9 56 PASS; 11-file review APPROVE. Private user:// проверяет
backup, две записи отчёта, отказы/retry, активный H1 с battle view,
legacyroute и неизвестный envelope. Ручной F5 не выполнялся.
S30 GL253 PASS, четыре PNG осмотрены; full core последний S20:9428PASS.
stage31-* и stage30-* в test_reports/demo-70e508441424494bbbb426d1f22914e4;
SHA/closeout в test_reports/balance-v09. Старые ограничения — HISTORY.

Далее S32: фиксированный полный3v3 с действиями/картами, одинаковой
колодой/рукой/добором, три политики ИИ и разные составы. 3–5своих ходов —
цель измерения, не таймер. BattleV09BT.Policy есть, step_enemy пока всегда
Balanced. Non-opening factory даёт3 врага: дополнение классов party
и Hobgoblin; opening добавляет Troglodyte, это не3v3.
Затем сводные/core проверки и актуализация старых пометок контракта.

Один isolated runner; без root import/push/sidebar/расписаний/нового арта.
Frozen/Q1–Q6/protected main_menu сохранять, чужое не сбрасывать.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-18.md).
В финале/при блокере предложить новый чат и полный промпт: HEAD, результат,
docs/artifacts, остаток, ограничения, проверки и это же правило передачи.
После проверок локальный Conventional Commit + точный архив/HISTORY;
чат автоматически не создавать, разрешённую цель продолжать.
