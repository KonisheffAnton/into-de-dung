# Передача — 2026-11-29: баланс v0.9, сборка боя

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета15bbef37. Поручен весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

S26: factory принимает checkpoint9; все участники rules9, deck9/effects9.
Герои: прямые параметры/улучшения, сохранённая активка, intrinsic-наборы;
классовые враги: новые базы, отдельный RNG выбора активки от seed боя.
Main1/bonus0/RECOVERY; 14 брони Щитоносца = щит6+доспех8; mapping вещей.
Убраны старые role-перки/иммунитет, проценты сопротивления хоб-гоблина,
entangle/stun определения; Cleave использует physical_hp. Неавторские DOT.
Монстры сохраняют прежние базы, RECOVERY2 — рабочая настройка адаптера,
не утверждённая новая таблица. Старый флакон4 без POWER. Арт сохранён.

Import/runtime99/factory336/helper87/start57/deckExpedition524,
legacy hubPlaythrough40/classShowcase295/Warrior67/hobgoblin63/troglodyte57
PASS; 6-file review APPROVE после четырёх воспроизведённых исправлений.
stage26-final/reviewed-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. F5 впереди.

Далее S27: помощник v09_recovery пишет BattleV09Actions+test (отдельный WIP)
для двух классовых действий и построения команд; root подключает UI/worker,
выбор 1–2 целей и legacy-entry fences. ИИ затем использует те же команды.
Run9 уже поддерживает start/choose/choose_improvement/upkeep/checkpoint;
outcome/service/reward/подкрепления/report9 ещё не готовы. Затем escrow,
shard, XP живым/оплаченному резерву, UI хаба/выбор улучшений/полный бой3policy.
Production UI флаг9 выключен, пользовательский save не тронут. Старый поход
заканчивать V1; миграция после закрытия отчёта, запись до публикации.

Один isolated runner; без root import/push/sidebar/расписаний. Frozen/Q1–Q6
не трогать; protected main_menu сохранять. Сверить status, чужое сохранять.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-13.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
