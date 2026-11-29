# Передача — 2026-11-29: прыжок троглодита и темп анимаций

D:/Games/into-de-dung; ветка codex/balance-v09.
Base b3908a4d13315a183a744d68604b792042f184a0.
Ускорение отдельным коммитом39dd48dc; следующий коммит — каннибализм.

По U: полный рёв → прыжок к трупу → поедание с кровью; троглодит
ОСТАЁТСЯ на клетке съеденного трупа. Core переносит через BattleBoard,
сохраняет occupancy/высоту, проверяет callbacks; прогноз совпадает с боем.
[Правила/показ](TAMED_TROGLODYTE_V1.md). Все анимации ускорены на10%,
включая ожидание, смерть, эффекты и хаб; [общий темп](BATTLE_PRESENTATION_V1.md).

Import/startup PASS. Core9428; troglodyte99 (включая v0.9), event7 PASS.
GPU cannibalism150 (своя/соседняя,2:1/4:3,контакт/resize/skip/cancel/fault),
tempo18, contact722/ranged238/attackstyles601/environment364/death35,
owned64/hub46/glow1036/acid248/skin42/hob66/archer68/card122 PASS.
Независимое review APPROVE после исправления lifecycle и глубины прыжка.
PNG jump/contact осмотрены: тело над плиткой, труп исчез, кровь/лечение видны.
Это техническая проверка; ручные F5/DPI/ощущение темпа и арт-приёмка открыты.
Полный исторический launcher не запускался; прежняя приёмка баланса открыта.

Отчёт/manifest: test_reports/troglodyte-cannibalism-20261129/REPORT.md.
Логи — test_reports/demo-fac4982c391846419e6ad5d2406fcd63;
8 PNG — projection-troglodyte_cannibalism_presentation-captures там же.
После финального коммита незакоммиченных файлов задачи нет; push не делался.
Реальный save, очередь, схема снимков/enum/frozen и main_menu сохранены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-21.md).

Следующий шаг по отдельному поручению: ручная проверка нового каннибализма
и темпа в бою. Новый механизм автоматически не начинать. Один isolated runner,
без root import/push/sidebar/расписаний; чужое не сбрасывать. В финале/при
блокере предложить новый чат и полный промпт: HEAD, результат, docs/artifacts,
остаток, ограничения, проверки и это же правило передачи. Перед заменой
HANDOFF точный архив и HISTORY; после проверок локальный Conventional Commit.
