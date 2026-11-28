# Передача — 2026-11-29: баланс v0.9, Опутывающий выстрел

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета59192e2d. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

RootShot Лучницы: фиксированное main1/CD2, обычная дальность/видимость,
вражеская цель, entangle1 без HP/I/мана/armor gate. Optional ControlState
создаётся атомарно с контролем/D; guard наблюдает новую ссылку и дальность.
ClassV09SupportCommand использует общий writer; clone/worker/live совпадают.
Production factory/profile V1, пользовательский save не тронут.

Import/RootShot348/actual clone-worker138/critical96 PASS; 9-file review APPROVE.
MageSupport528/control_state18/ClassEffects448/control219/entangle42/status74/
return24/schema593/restore2112/core9428 PASS до локального guard fix;
затронутый путь повторён. Review выявил range-callback, regression воспроизведён
до fix. Legacy wall fixture B10→STRENGTH6 по U2026-10-25, baseline также падал.
Отчёты stage17-*-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. F5/full-battle не проверены.

Далее Sweep/Volley: main1/CD2, до2 различных целей, полный каскад каждого hit,
текущие статы/геометрия/crit, без погони, counter после серии. U29-11 разрешил
только выбранным целям Volley не блокировать друг другу LOS; прочие преграды
сохраняются. Scout combat_map указал AttackCommand/ActionAttackPolicy/Reach.
Затем настоящий щит/Bash, 15карт, профиль/миграция/экономика/UI, полный бой.
Pending async: распределение armor14 на щит6+доспех8 и порядок расхода;
ответ нужен для предметного щита, не мешает сериям. Вне S17 изменений не ожидается.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-4.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
