# Передача — 2026-11-29: баланс v0.9, экипировка и Удар щитом

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета19ac87c6. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

ClassV09Equipment/Runtime: canonical intrinsic ID по классу, постоянный набор;
новые slots SHIELD3/HELMET4/BOOTS5 без изменения старых. Owner/codec/armor guard
проверяют определения, класс, placement и дубликаты; снять/заменить/clear нельзя,
close освобождает. Щитоносец shield6+body8, остальные body по классу,
helmet/boots0; обычная броня расходует щит первой без RNG. Bash main1/CD1,
base=MAXshield6/I3/crit, broken0 отказ до оплаты; repair возвращает доступность.
Whole float6.0 с historical fractional marker допустим; malformed Variant reject.
Production factory/profile V1, пользовательский save не тронут.

Import/catalog113/equipment451/edges179 PASS, включая actual AttackWorker,
snapshot/checked clone/live и damage→broken→MageRepair5→Bash6.
13-file critical review APPROVE. Armor263/snapshot33/repair31/fractional75/
equipment175/schema593/restore2114/hub98/core9428 PASS до локального shield-reader
fix; затронутые пути повторены. stage19-*-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. F5/production UI не проверены.

Далее 15карт внешнего мага: новые числа/состояния, независимые fire imbue слои,
helper stats/next-own-turn, удалить ReturnLife; школы/цены не придумывать.
Scout combat_map изучает владельцев карт/эффектов/expiry/helper и V9 mode.
Затем production factory/profile/миграция/экономика/respec/UI, полный бой/3policy.
Все классовые приёмы уже имеют runtime9; выдача/выбор/UI ещё не переключены.
Pending вопросов нет. Вне S19 незакоммиченного не ожидается.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-6.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
