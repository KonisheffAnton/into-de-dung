# Передача — 2026-11-25: N08 + T04 в игре

D:/Games/into-de-dung; main; base b63242de24ef649013a9b8048e85a3caa7dc8b71.
По U пробно включена native дорожка N08 с гранёным ромбом T04.
Последнее уточнение U — чуть крупнее: ромб125%, точки прежние, зазор21.
[Кадры/проверки](art/movement-route-trial-20261125/README.md);
владелец поведения — [HUD](BATTLE_HUD_SCENES_V1.md).
BattleMovementPathStyle только рисует; dotted_movement_path=false возвращает
прежнюю линию. Pending пунктир, published prefix/clear, прогноз и бой прежние.
Каталог4 и пять утверждённых skin ID проверены; модели/масштаб не менялись.
Анимации не добавлялись. Проба разрешена; финальная арт-приёмка открыта.

Isolated import/startup PASS, camera127/0, move forecast80/0;
финальные geometry34/0 и GPU UI36/0, независимое ревью APPROVE.
Кадры75/100/140% и короткие пути2:1/4:3; новые fixtures исправлены,
первые ошибки/кадры сохранены в test_reports/movement-route-trial-20261125.
1373 runtime-файла совпали с isolated-копией. Full/core/F5/Editor/DPI/
performance не запускались; ручная оценка движения/ромба остаётся U.
Следующий шаг — отзыв U; другие срезы без поручения не начинать.
Выбор шрифтов и хаба открыт у параллельных владельцев, см. архив.
Чужие hub-user-reference-ten-pairs, combat_feedback.tres и
test_presentation_contact.gd не stage/reset/commit; status сверить.
Игра открыта isolated launcher; ручная оценка остаётся U.

Утверждённые модели сохранять. Original-reference модели, насыщенная палитра
и45 клипов ОТЛОЖЕНЫ. H2–H5 не начинать. Сохранить core/preview/queue/RNG/save/
frozen, 5 классов, PLAYER вправо/ENEMY влево, возврат атаки, броню, 2:1↔4:3.
Инициативы нет; лимит команды Q, каталоги1–3 не мигрировать.
Один isolated runner; без root import/служб/драйверов/фокуса ОС/sidebar/
расписаний/push. main_menu.tscn и battlefield-reference-03-20261017 не трогать;
D:/Games/trog-grounding-check-20261122 не удалять.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-11.md); [HISTORY](HISTORY.md).
Завершение: проверки, Conventional Commit своего, короткий HANDOFF; прежний
побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат и полный
промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки и это же
правило. Чат автоматически не создавать; следующий срез без U не начинать.
