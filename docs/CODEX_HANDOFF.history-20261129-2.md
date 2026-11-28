# Передача — 2026-11-29: баланс v0.9, умения Мага

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакетаd5134f44. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

ClassV09SupportCommand: выбранные Wet/Freeze/ArmorRestore, main1/range3,
CD0/2/2, own turn и class ownership. Wet3; Freeze1/+1, dry→wet,
строгий armor gate до оплаты. Repair5/Fighter6 до недостачи.
ArmorRepairExecutor общий с RestoreArmor; guards/seal сохраняют префикс
при callback fault. Каталог/queue/events/snapshot/clone/worker подключены.
Все legacy ElementalCast в9 отвергаются; V1 поведение сохранено.
Production factory/profile V1, пользовательский save не тронут.

Import/support528/statuses135/actual clone-worker83 PASS; critical17-file
review APPROVE. Fire500/Fighter348/repair31/fractional75/armor263/artifacts345/
abilities32/schema593/restore2112/core9428 PASS до двух локальных review fixes:
Wet/Freeze теперь допускают target без ControlState и сохраняют actor ID.
Обе правки покрыты последним прогоном. Логи/SHA stage14-reviewed/regression
в test_reports/demo-70e508441424494bbbb426d1f22914e4.
Full/GPU/F5, многопредметный repair callback, подмена Resource в status callback
отдельно не проверены. При factory/profile/UI интеграции нужен critical review.

Незакоммиченное: coder v09_recovery пишет NEW S15 class_attacks test;
он ещё не импортирован, constants/definitions runtime предстоит сделать.
Далее Crush/Throw/PoisonBlade/Long/PushShot, затем серии, Blind/Fortify/щит,
15карт, профиль/миграция/экономика/UI, полный бой/три политики.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
