# Хоб-гоблин

Обновлённый тёпло-серый облик `sick_hobgoblin`: still и три исходных атласа скопированы без перекраски, обрезки или нормализации PNG. Все клипы используют 33 кадра 256×256 и авторский anchor (128,200); итоговый масштаб 0.375 и facing влево дают размер тела 3/4 от Воина. `idle_secondary.png` — побайтная копия выбранного idle, чтобы редкий слот часов не вводил второй рисунок.

- `idle`: 2739 ms; loop `true`; per-frame durations are in manifest.
- `idle_secondary`: 2739 ms; loop `true`; per-frame durations are in manifest.
- `buff`: 3256 ms; loop `false`; per-frame durations are in manifest.
- `death`: 3420 ms; loop `false`; per-frame durations are in manifest.

Исходные длительности выше и в manifest не изменены. Воспроизведение идёт на скорости 0.85 от исходной; эффективная длительность каждого клипа равна source duration / 0.85. Пропорции длительностей кадров сохранены.

`buff` — косметическое копание с интервалом 18 секунд, не новая игровая способность. Смерть сохраняет чистую конечную позу и авторскую паузу. SHA-256 исходников и результатов записаны в `manifest.json`.

Запуск: `python tools/art/build_hobgoblin_skin.py`; проверка без записи: `python tools/art/build_hobgoblin_skin.py --check`.
