# Передача — 2026-11-28: баланс v0.9, классовые пассивки

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета8fea4c29. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

Новый пакет: Rogue+2 при другой ортогональной союзной угрозе по классу;
Archer+1 для ordinary ID до фактического смещения; Mage+2 один раз при
положительной огненной части и preexisting burn, включая extras при A0.
Crit не умножает добавки, реакции/Пинок их не получают. has_moved ставит
Board до position_changed, собственный refill очищает, расход move не ставит.
Snapshot/clone/Spatial Guard сохраняют; ReturnEffects сохраняет историю.
Production factory/profile ещё V1; пользовательские сохранения не тронуты.

Import/class_passives552/core9428 PASS, independent15-file review APPROVE.
Регрессия spatial192/temp305/reactions388/schema593/restore2112/guard15/
move547/transit36/chain636/clone-worker65 PASS. Хеши/логи:
 test_reports/demo-70e508441424494bbbb426d1f22914e4/stage12-reviewed-validation.json.
Initial отказы исправлены в фикстурах: legacy marker и mutation копии правил.
Не проверены callback position_changed, полный бой с защитами, Full/GPU/F5.

Следующий S13 уже поручен coder v09_recovery: только NEW class_v09_catalog.gd,
class_v09_state.gd и test_class_v09_state.gd — pure выбранная активка и личные
откаты. Эти WIP-файлы не входят в завершённый пакет. Root интегрирует реальную
Огненную стрелу; каталог сам по себе не означает доступную способность.
Mage fixed FireArrow, random Wet/Freeze/ArmorRestore (исходник I§7).
Counter сейчас поддерживает только root AttackCommand; actor cooldown
нельзя оплатить через mage ledger. Scout combat_map знает integrationpoints.
Остаток: остальные активки/серии, 15карт, профиль/миграция/экономика/UI,
полный бой/три политики. Сверить status; чужие изменения сохранять.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-13.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
