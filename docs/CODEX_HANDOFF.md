# Передача — 2026-11-29: баланс v0.9, боевой UI

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакетаf4ca3f0d. Поручен весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

S27: BattleV09Actions — fixed+savedrandom, существующие команды.
Две классовые кнопки; флакон отдельно, main/заряд/лечение4 сохранены.
Пинок move2/раз за ход, отход move2+путь, без main. Support/Effect используют
forecast/live workers. Серия: первый клик выбирает без оплаты, другой —
пару, повторный первый — одну цель; Esc очищает. Подсказки/цены карт читают9,
эффекты видны в журнале/прогнозе. Legacy MageCast запрещён в deck9,
общий RestoreArmor — героям class_v09. Fixtures без класса сохранены.

Import/actions206/session137/UI55/render57 PASS; fighter348/protection152/
mageCD113/armorRecovery31/panels89/deckUI129/execution313/preparation33/
actionClone138 PASS. 17-file review APPROVE; перенос имён проверен GPU и
шириной текста. Два PNG осмотрены. stage27-* в
 test_reports/demo-70e508441424494bbbb426d1f22914e4; SHA/closeout в
 test_reports/balance-v09. Ручная F5-приёмка и полный бой впереди.

Далее S28: классовые действия в BT и intent→command; Kind дополнять,
команды исполняет очередь. Трёх selectable AI-policy нет; исходник требует
три тестовые политики. Баланс3–5ходов не доказан. Затем исходы run9/report9:
escrow/shard, XP выжившим/оплаченному резерву, смерти, сервисы/подкрепления/
возврат. Run9 пока start/choose/choose_improvement/upkeep/checkpoint.
Дальше UI хаба/улучшения/резерв/respec/миграция/полный3v3. Зарегистрировать
новые suites S20–27 в tools/demo/isolate.py (список у expedition_v09_map).
Production UI флаг9 выключен; пользовательский save не тронут. Старый поход
заканчивать V1; миграция после закрытия отчёта, запись до публикации.

Один isolated runner; без root import/push/sidebar/расписаний/нового арта.
Frozen/Q1–Q6 и protected main_menu сохранять, чужое не сбрасывать.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-14.md).
В финале/при блокере предложить новый чат и полный промпт: HEAD, результат,
docs/artifacts, остаток, ограничения, проверки и это же правило передачи.
После проверок свой локальный Conventional Commit, прежний HANDOFF побайтно
отдельно + HISTORY; чат автоматически не создавать, разрешённую цель продолжать.
