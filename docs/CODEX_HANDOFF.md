# Передача — 2026-11-28: баланс v0.9, состояния

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета064dcc67. U поручил весь баланс; цель остаётся активной.
Решения/полный остаток — [BALANCE_V09](BALANCE_V09.md), там побайтный исходник.
Особенности (одна при найме), школы/цены и улучшения вещей отложены.

Готово: прямые улучшения/XP/цены4284b92e, recovery57106b0a,
целые попаданияcbf39ebe, срыв/Путы/цепь064dcc67. Новый пакет: очередь
состояний после клетки, яд FIFO3/2/1, burn2 и bleed1/2, acid3 только броня,
freeze gate/1ход. Snapshot/guard/Thread сохраняют порядок и силы стаков.
Burn и снятие bleed атомарны до сигнала; события переживают callback fault.
Legacy огненный ElementalCast в9 закрыт до новой классовой реализации.
Production factory/profile ещё V1; пользовательские сохранения не тронуты.

Проверки: import; poison40/statuses134/spatial192/hit51/recovery49/event7,
legacy status74/snapshots74 — PASS. Финальное независимое ревью APPROVE.
Core9428/schema593/restore2112 повторены после основных исправлений;
последний validator delta проверен целевым набором. Полная область/хеши —
контракт и test_reports/demo-70e508441424494bbbb426d1f22914e4/stage05-*-validation.json.
Full/GPU/F5 и игровая приёмка не выполнены.

Дальше: защиты/реакции/движение, классы и15карт, профиль/миграция/экономика/UI,
интеграционные бои. Карта защит у combat_map: ArmorHitExecutor, RaisedShield,
SpellShield/ArmorState, MeleeThreat, AbilityBoundaryCommand/BattleTurnRefill.
Нужен единый DTO→plan→guarded write путь, expiry до клетки; чистый solver
уже имеет raised_remaining/cover_ids/shield_layers, runtime ещё не подключён.
D — накопленное нарушение, резерв B−D. Незакоммиченное сверить по status;
чужое сохранить. Core/save разрешено менять для цели; frozen/Q1–Q6 не трогать.
Один isolated runner, без root import/push/sidebar/расписаний; арт не внедрять.

Параллельные артc21850b6/0b9100fd и очистка74e751eb сохранены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-6.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
