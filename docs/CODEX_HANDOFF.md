# Передача — 2026-11-29: баланс v0.9, серии атак

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета463a3e96. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

Sweep/Volley: 1–2 различные цели, main1/CD2, полный расчёт каждого hit,
второй после всего каскада первого; counters после всей серии. Volley выбранные
цели не блокируют друг другу LOS. Internal followup копирует выбор и уже
оплаченный clock; root policy переносит фактический group первого command_seq
на классовые/предметные продолжения9: Raise6 расходуется на всю серию.
Counters имеют отдельные group. Production factory/profile V1, save не тронут.

Import/rules22/series733/edges208/actual AttackForecastWorker77/attacks766/
equipment175/protection152/counter242 PASS. Reactions388/chain636/schema593/
restore2114/core9428 PASS до локального group fix; затронутые пути повторены.
Final core после group fix:9428/0 PASS; 11-file critical review APPROVE.
Артефакты stage18-*-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. F5/full-battle не проверены.
В тестах исправлены typed single getter, неверный тип worker и LOS fixture;
реальный Raise regression сначала воспроизведён, затем исправлен.

Далее intrinsic equipment/Bash: U подтвердил shield6+body8, shield-first drain,
helmet/boots пока0; набор по классу не skin, неснимаемый, улучшения потом.
Scout combat_map дал карту: EquipmentState append slots; ItemOwnerState placements;
ItemSimulationSnapshot enum/codec; ArmorRuntime actor view уже guard-captured.
HeroGearCatalog пока только старые weapon/armor, production factory позже.
Затем 15карт, профиль/миграция/экономика/UI, полный бой. Pending вопросов нет.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-5.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
