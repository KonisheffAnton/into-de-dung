# Передача — 2026-11-28: баланс v0.9, Огненная стрела

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета122aa9f5. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

ClassV09State хранит выбор активки и новые личные откаты с проверкой
класса/часов. Старые приёмы сохраняют свои CD.
FireArrow fixedMage: A−1fire/range3/I0/main1/CD1, critbase затемflats.
AttackCommand оплачивает main/CD, внутренний sealed ClassV09HitEffectCommand
пытается burn1/2ticks только после fireHP>0; wet→dry/frozen→wet/deadskip.
Прогноз исполняет тот же каскад. Каталог сам по себе не выдаёт ещё неготовые
приёмы. Production factory/profile V1, пользовательский save не тронут.

Import/FireArrow500/state82/passives552/actions431/core9428 PASS,
critical23-file review APPROVE. Regression statuses134/status_effects74/
schema593/restore2112/perks62/abilities32/counter242/equipment175/clone-worker65
PASS. SHA/логи: stage13-reviewed/regression-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. Initial отказы исправлены
в fixtures: naturalpiercing при armor5/100, legacy has_moved.
Отдельные callback новогоchild/artifacts/stacklimit и Full/GPU/F5 не выполнены.

Начат независимый S14, не проверен этим коммитом: coder v09_recovery вынес
запись ремонта в NEW ArmorRepairExecutor и изменил RestoreArmorCommand.
Root написал NEW ClassV09SupportCommand для Wet/Freeze/ArmorRestore; пока
нет нужных ClassV09Kit методов/регистрации/queue/event integration, не импортировать
частичный пакет без завершения. Support предполагает own main1, range3,
selectedrandom; WetCD0, Freeze/RepairCD2, repair5(+1Fighter), gatebeforecost.
Mage fixed FireArrow; эти три — random (исходник I§7). Следом остальные
классовые активки/серии, 15карт, профиль/миграция/экономика/UI, полный бой.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-14.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
