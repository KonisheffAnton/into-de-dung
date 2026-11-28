# Передача — 2026-11-29: баланс v0.9, безопасная запись профиля

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета3b39f570. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

S23: Store envelope7/9, лимиты1/2MiB. Явный read_run(...,balance_v09=true)
готовит9 без записи; активный legacy бой/поход остаётся V1. До первой замены
7→9 source_profile кандидата сверяется с текущим файлом; точные старые байты
сохраняются в отдельный content-addressed .before-v09-<sha>.bak. Копия не
заменяется последующими записями. Ошибка/занятый путь/изменившийся исходник
оставляют main прежним. Основной tmp тоже перечитывается до rename/bak.
Повтор сохраняет того же кандидата/предложение. Повреждённый файл не заменять;
missing main+.bak и downgrade9→7 запрещены. Production UI флаг ещё не включает.
Profile9 пока hub-only; пользовательский файл не тронут.

Import/Store56/legacy hub98/deck expedition524 PASS; 2-file review APPROVE
после readback fix. stage23-readback-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. Multi-process/F5 не проверены.

Далее S24: у v09_recovery WIP Registry/Generator и test_expedition_v09_plan;
явный DECK_V09/catalog9/schema9 с прежней геометрией и 15-карточными наградами.
Не входят в S23. Root затем обновляет Store content admission для9.
Далее run/checkpoint/report9, upkeep paid reserve/XP/escrow/подкрепления,
production factory/UI/полный бой3policy. Scout expedition_v09_map дал владельцев;
его фраза «до5 оплаченных» НЕ правило: 5 лишь начальная вместимость.
Старый поход завершать по V1, миграция после закрытия отчёта. _commit пишет
candidate до публикации; retry тот же. Не включать9 в UI до связной интеграции.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Frozen/Q1–Q6 не трогать; protected main_menu сохранять. Сверить status, чужое
сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-10.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
