# Трог пёс войны

Утверждённый облик `trog_warhound`. Still и атласы скопированы побайтно из утверждённых источников; кадры проверены по отдельным PNG. Все клипы содержат 33 кадра 256×256, anchor (128,200), масштаб 0.375 и facing влево. `idle_secondary` побайтно повторяет `idle`.

Источники клипов:
- `idle`: `docs/art/troglodyte-bones-whole-nine-20261206/clips/C1-idle/spritesheet.png`
- `buff`: `docs/art/troglodyte-bones-whole-nine-20261206/clips/C1-dig/spritesheet.png`
- `death`: `docs/art/troglodyte-ab-refine-c1-death-20261206/clips/C1-death/spritesheet.png`

A1/B3 и смерть C1 взяты из `troglodyte-ab-refine-c1-death-20261206`; только idle/dig C1 остаются из `troglodyte-bones-whole-nine-20261206`. Still PNG в двух пакетах побайтно совпадают.

- `idle`: 2739 ms; loop `true`.
- `buff`: 3256 ms; loop `false`.
- `death`: 3420 ms; loop `false`.

Source durations и метаданные клипов выше и в manifest не изменены. Воспроизведение идёт на скорости 0.85 от исходной; эффективная длительность каждого клипа равна source duration / 0.85. Пропорции длительностей кадров сохранены.

`buff` использует утверждённое копание и запускается способностями игры. Манифест содержит SHA-256 исходников и результатов.

Сборка: `python tools/art/build_trog_skins.py`; проверка: `python tools/art/build_trog_skins.py --check`.
