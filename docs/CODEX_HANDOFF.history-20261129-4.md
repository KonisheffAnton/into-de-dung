# Передача — 2026-11-29: баланс v0.9, Ослепление и Укрепление

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета88d6d183. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

Unit9.class_effects_v09 хранит независимые Blind/Fortify слои с caster/team/
expires_turn; точный DTO/clock/source, clone/guard. Выбранные активки main1/CD2:
Blind соседнийвраг блокирует Opportunity/counter/Cover; Fortify self+4союзника,
−2I/слой послеcrit/Guard и на receiver цепи, collisionraw не уменьшается.
Expiry идёт по следующему ходу casterteam до клеток во всех целях, включаяdead.
Writer сохраняет завершённые события до callback; ReturnEffects очищает слои.
Production factory/profile V1, пользовательский save не тронут.

Import/model51/effects448/actual clone-worker119 PASS; critical27-file review APPROVE.
reactions388/cover138/geometry171/protection152/spatial192/chain636/counter242/
return24/temp305/schema593/restore2112/live_snapshot41/core9428 PASS;
MageSupport528/Attacks766 PASS. stage16-initial/reviewed/regression-validation.json
в test_reports/demo-70e508441424494bbbb426d1f22914e4. Initial fixtures исправлены:
лишний сосед давалsurround, set_hp0не означаетсмерть. Full/GPU/F5, бой4096слоёв,
позднийFortify callback и удалениеисточника callback отдельно не проверены.

После коммита начать RootShot Лучницы: main1/CD2, normalrange, entangle1,
безHP/I/armor gate. Scout combat_map нашёл BalanceV09Control.write и
MageStatusEffect, но они требуют existing ControlState; продумать поддержку
валидной цели без optional control до реализации. Control_changed не содержит
actor; class_ability_used уже сохраняет автора. Далее серии/щит, 15карт,
профиль/миграция/экономика/UI, полный бой. Незакоммиченного вне S16 не ожидается.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-3.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
