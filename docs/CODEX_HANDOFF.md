# Передача — 2026-11-25: глаза текущих обликов; новые анимации в работе

D:/Games/into-de-dung; main; base 71156783a0cdf9236ba10c705eba5ecb3e5fb765.
U: у нынешней лучницы и обоих защитников чёрные глаза без склеры.
[Результат](art/black-eyes-20261124/README.md): silver_ranger/watch_shield
получают точечные RGB-копии в памяти; grey_bastion уже без склеры,
серая бровь сохранена. [Владелец](CHARACTER_SKINS_V1.md), исходные PNG неизменны.
Проверки: isolated import+5 целевых наборов PASS, сборка43/PNG27/кадры693 PASS,
GPU-сравнение/маски просмотрены, независимое ревью APPROVE. Full/core,
ручные F5/Editor/DPI/performance и финальная арт-приёмка не выполнены.

Отдельный U: новые фигуры [нижнего V2](art/original-reference-characters-20261124/README.md)
показать на поле, затем PixelLab idle/death/ability по3 на5классов.
[Примерка](art/original-reference-field-20261124/README.md) — статичный
генеративный монтаж, не новый GPU и не точная проверка посадки.
[Серия45](art/original-reference-animation-20261124/README.md) выполняется;
точный статус manifest.json и внешняя batch-status.json. Продолжить текущую
очередь без повторного POST, дождаться45, экспортировать и проверить галерею.
Новые модели/анимации НЕ внедрять. Верхний ряд — крупный показ, хаб не решён.
Черновики этих двух пакетов пока вне commit глаз; status проверить.

Прежние вопросы/приёмки — в архиве и контрактах; H2–H5/прочие Q не начинать.
Сохранить core/preview/queue/RNG/save/frozen,5 классов, PLAYER вправо/ENEMY влево,
возврат после атаки, броню,2:1↔4:3. Инициативы нет; лимит команды Q.
Каталоги1–3 не мигрировать. Один isolated runner; без root import/служб/
драйверов/фокуса ОС/sidebar/расписаний. Чужие файлы не reset/stage/commit;
main_menu.tscn и battlefield-reference-03-20261017 не трогать.
D:/Games/trog-grounding-check-20261122 не удалять. Push не делать.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-11.md); [HISTORY](HISTORY.md).
Завершение: проверки, Conventional Commit своего, короткий HANDOFF; прежний
побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат и полный
промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки и это же
правило. Чат автоматически не создавать.
