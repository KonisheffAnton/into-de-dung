# Передача — 2026-11-25: стрелки08 на утверждённых моделях

D:/Games/into-de-dung; main; base b26a467c13f52dd0afe6800351c1d4ed6ded9d12.
U понравились обе стрелки с точками N08/PL08; окончательный вариант,
анимация и внедрение не выбраны. [Пара08](art/movement-arrow-styles-20261125/dots-08-approved.png).
Ошибочная примерка с новыми персонажами исправлена во всей20-вариантной
[галерее](art/movement-arrow-styles-20261125/README.md): штатные игровые облики,
масштабы/направления/чёрные глаза из текущего CharacterSkinCatalog/сцены.
По уточнению U original-reference модели, насыщенная палитра и45 клипов
ОТЛОЖЕНЫ; без нового поручения не брать их за основу UI/полевых сравнений.
Решение — [ART_DIRECTION](ART_DIRECTION.md); текущий набор — [скины](CHARACTER_SKINS_V1.md).
Следующее — обсудить N08/PL08. Новых API-запросов0.

GPU capture в существующей изолированной копии PASS;1367 runtime-файлов exact.
Фон exact, вне холстов фигур неизменно; штатные5 IDs/scales/facing PASS.
41 исходный PNG стрелок/PixelLab SHA сохранён; SVG/links/compositions/Python PASS.
Независимое ревью исправленной галереи — APPROVE; выбор/приёмка U открыты.
Свидетельства: capture-approved.json, validation.json, correction-checks.json
у пакета; capture.log/checked-runtime.json в test_reports/movement-arrow-approved-20261125/.
HUD/тени скрыты только в витрине. Runtime/сцены/ассеты задачи не менялись.
Browser/full/core/F5/Editor/DPI/performance и финальная арт-приёмка не выполнены.
Другие результаты/приёмки шрифтов, хаба и боевого feedback — у владельцев/в архиве.

Status проверить, чужое не reset/stage/commit, push нет. H2–H5 не начинать.
Сохранить core/preview/queue/RNG/save/frozen,5 классов, PLAYER вправо/ENEMY влево,
возврат атаки, броню,2:1↔4:3. Инициативы нет; лимит команды Q.
Каталоги1–3 не мигрировать. Один isolated runner; без root import/служб/
драйверов/фокуса ОС/sidebar/расписаний. main_menu.tscn и battlefield-reference-03-20261017
не трогать; D:/Games/trog-grounding-check-20261122 не удалять.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-8.md); [HISTORY](HISTORY.md).
Завершение: проверки, Conventional Commit своего, короткий HANDOFF; прежний
побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат и полный
промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки и это же
правило. Чат автоматически не создавать; следующий срез без U не начинать.
