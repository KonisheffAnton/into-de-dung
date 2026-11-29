# Передача — 2026-11-29: баланс v0.9, план похода

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета8574ad46. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

S24: Registry.DECK_V09, schema9/content9, награды из15 карт без ReturnLife.
Геометрия/модификаторы/боевые seeds прежние, RNG наград воспроизводим.
Default API V1 неизменны; Generator строго различает версии и content.
Store precheck понимает manifest9. Run5 по-прежнему не принимает DECK_V09;
profile9 пока hub-only, production factory/UI ещё V1. Save пользователя не тронут.
S22 profile9/операции и S23 безопасная запись готовы, см. владельцев.

Import/plan598/generator1055/Store56/deck expedition524 PASS; 4-file review
APPROVE. stage24-plan-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. F5 впереди.

Далее S25: v09_recovery пишет только ExpeditionV09Roster helper+test:
plan_upkeep(hub,ids)→paid_reserve rows(hero_id,level,cost)/upkeep_paid безмутаций;
valid_ledger(initial_party,paid,total,fallen_ids), без придуманного cap5.
Root проектирует run9/checkpoint9/profile admission/start переход с оплатой.
Начальный состав + оплаченные резервисты фиксируются; неоплаченные сохранены
дома без XP/подкрепления. Подкрепление только спецкомната; существующий camp
кандидат для подключения, не утверждённый новый тип. Далее итоги/escrow/shard,
factory/UI/полный бой3policy. Пока новых run/profile edits нет.
Старый поход завершать V1, миграция после закрытия отчёта. _commit пишет
candidate до публикации; retry тот же. Не включать9 в UI до связной интеграции.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Frozen/Q1–Q6 не трогать; protected main_menu сохранять. Сверить status, чужое
сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-11.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
