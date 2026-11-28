# Передача — 2026-11-29: баланс v0.9, профиль хаба

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета2c26ca6d. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

S22: отдельный HeroHubV09Profile schema9, пока только hub без похода/отчёта.
Pure migration legacy hub без похода/открытого отчёта сохраняет ID/имя/уровень/
долю XP, даёт L−1 новых выборов; полный source_profile7 архивируется внутри9.
Canonical intrinsic gear: 4 вещи, у Щитоносца5, доспех8/щит6. Без снятия/склада.
Найм xp_total(L)/2, L1 бесплатно; резерв5, доп.места50/75/100/125/150.
Обновление кандидатов40 из saved RNG, пока прежний L1; respec1 shard сохраняет
первое новое предложение вместе с оплатой. Больший прежний резерв сохранён.
Production Store/factory/UI ещё V1; пользовательский save не тронут.

Import/profile93/gear90/operations79 PASS; legacy hub98/party80/migration444/
direct47 PASS; 6-file review APPROVE. stage22-*-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. F5 впереди.

Далее S23 Store: WIP scripts/demo/hero_hub_store.gd и тест у v09_recovery,
не входят в S22. Явный read_run(...,balance_v09=true) готовит9 без записи;
write проверяет source_profile, делает content-addressed exact backup до
замены7→9, лимиты1/2MiB. Ещё не проверено. Затем factory/UI/походный codec,
экономика/upkeep/награды/полный бой3policy. _commit пишет candidate прежде
публикации; retry сохраняет тот же candidate. Старый активный поход заканчивать
по V1, мигрировать только после закрытия отчёта. Сейчас start/finish9 запрещены
до нового codec. Не включать9 в production раньше связной интеграции.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Frozen/Q1–Q6 не трогать; protected main_menu сохранять. Сверить status, чужое
сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-9.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
