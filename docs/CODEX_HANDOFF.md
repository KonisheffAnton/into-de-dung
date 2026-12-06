# Передача — 2026-12-06: темп анимаций Трогов

D:/Games/into-de-dung; codex/balance-v09.
Base511c912c0be3031eb92d3bb7e24c1d7f67cc52b6.
Итоговый SHA — в ответе и test_reports/trog-animation-speed-20261206/completion.json.

По U скорость ожидания, копания и смерти всех четырёх форм снижена на15%
через SpriteFrames.speed. Исходные кадры/PNG, лица/глаза/геометрия прежние.
Смена формы ждёт полного копания; прочие бойцы и общий темп не изменены.
Все4 Трога остаются рядом в стартовом обзоре. Правила/темп —
[контракт](SICK_HOBGOBLIN_V1.md); прежние снимки поля —
[расстановка](art/trog-opening-placement-20261206/README.md).

PASS: оба builder (99+297 ячеек), import/startup,
character_skins2384/0, sick_hobgoblin69/0, tamed_troglodyte_visual42/0,
animation_timing18/0, trog_presentation73/0; 4:3→2:1→4:3, skip/cancel,
синхронизация конца копания; независимое ревью APPROVE.
Отчёт: test_reports/demo-b3e06ac58a104314b7809f920fc799bc;
сводка: test_reports/trog-animation-speed-20261206/validation.json.
Core/scripts/scenes не менялись; full/core повторно не запускались.
Ручной F5/DPI/плейтест и оценка нового темпа остаются за U.

После локального commit дерево чистое, push нет. Следующий шаг — отзыв U;
новый срез/генерации автоматически не начинать.
[Точная прежняя передача](CODEX_HANDOFF.history-20261206-12.md), ссылка в HISTORY.

Перед работой читать актуальный HANDOFF и нужные контракты через PROJECT_CONTEXT.
Чужое не сбрасывать; core/preview/queue/RNG/save/frozen сохранять.
Учитывать2:1/4:3 и переключение; isolated runner, без root import.
В конце этапа/при блокере предложить новый чат и полный промпт прямо в финале:
HEAD, результат, docs/artifacts, остаток, ограничения, проверки и это же правило.
Перед заменой HANDOFF — точный отдельный архив и HISTORY по CODEX_WORKFLOW;
после проверок локальный Conventional Commit, без push/sidebar/расписаний.
