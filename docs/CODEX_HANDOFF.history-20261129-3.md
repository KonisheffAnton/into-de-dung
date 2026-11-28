# Передача — 2026-11-29: баланс v0.9, одиночные активные атаки

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакетаaaf2819c. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

AttackCommand/ClassV09Kit: Crush/Throw/PoisonBlade/LongShot/PushShot,
main1/CD1, selected ownership/ownturn. CrushA−2/2I (crit4I), ThrowA−2/range3/I0,
LongA−2/range+3/I, PushA−2/I3 (crit6), PoisonA/I затем2FIFO силы1 по directHP.
Kit задаёт базу/дальность/воздействие до крита; impact attacks используют цепь.
ClassV09HitEffectCommand разделяет directHP яда и fireHP поджога; collision
не даёт права на яд. Saturation child FAULTED сохраняет завершённый hit/main/CD,
два стака атомарны. Production factory/profile V1, пользовательский save не тронут.

Import/class_attacks766/actual clone-worker83 PASS; critical6-file review APPROVE.
Fire500/MageSupport528/passives552/actions431/spatial192/chain636/poison48/
counter242/equipment175/core9428 PASS. stage15-reviewed/regression-validation.json
в test_reports/demo-70e508441424494bbbb426d1f22914e4, там SHA/логи.
Collision fixture исправлена на shield5/armor0; callback-prefix, saturation4095,
CrushinvalidI и Throw безControl покрыты. Full/GPU/F5, многозвенная цепь именно
новыми приёмами и sharedResource callback яда отдельно не проверены.

Незакоммиченный S16: NEW ClassV09Effects и test_class_v09_effects, чистая модель
Blind/Fortify layers; coder v09_recovery закончил, Godot ещё не запускался.
Root предстоит Unit DTO/guards/clone/expiry/reactivity/impact и две команды.
Далее RootShot/серии/щит, 15карт, профиль/миграция/экономика/UI, полный бой.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-2.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
