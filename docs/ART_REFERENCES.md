# Референсы персонажей для изображений

Восемь исходных PNG текущих обликов. Файлы уже входят в полный проект;
здесь они собраны для быстрого просмотра и скачивания.

[Скачать весь набор ZIP](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/docs/art/web-reference-pack-20261203/character-references.zip) · [Архив в репозитории](art/web-reference-pack-20261203/character-references.zip)

В архиве — восемь отдельных PNG без изменения пикселей/прозрачности,
общий лист персонажей, сравнение коррекции глаз и manifest с путями и SHA256.
Это 2D-модели/спрайты. Полные анимации и ресурсы каждого облика лежат рядом
с его `still.png` в `assets/art_presets/approved/character_skins_v1/`.

![Общий лист восьми исходных моделей](art/web-reference-pack-20261203/contact-sheet.png)

[Общий лист отдельным PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/docs/art/web-reference-pack-20261203/contact-sheet.png)

| Персонаж | Исходный PNG | Скачать |
|---|---|---|
| Щитоносец — Щит дозора (`watch_shield`) | <img src="../assets/art_presets/approved/character_skins_v1/watch_shield/still.png" width="128" alt="Щитоносец — Щит дозора"> | [PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/assets/art_presets/approved/character_skins_v1/watch_shield/still.png) |
| Щитоносец — Седой бастион (`grey_bastion`) | <img src="../assets/art_presets/approved/character_skins_v1/grey_bastion/still.png" width="128" alt="Щитоносец — Седой бастион"> | [PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/assets/art_presets/approved/character_skins_v1/grey_bastion/still.png) |
| Воин (`red_bastion`) | <img src="../assets/art_presets/approved/character_skins_v1/red_bastion/still.png" width="128" alt="Воин"> | [PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/assets/art_presets/approved/character_skins_v1/red_bastion/still.png) |
| Разбойник (`short_cape`) | <img src="../assets/art_presets/approved/character_skins_v1/short_cape/still.png" width="128" alt="Разбойник"> | [PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/assets/art_presets/approved/character_skins_v1/short_cape/still.png) |
| Маг (`star_hood`) | <img src="../assets/art_presets/approved/character_skins_v1/star_hood/still.png" width="128" alt="Маг"> | [PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/assets/art_presets/approved/character_skins_v1/star_hood/still.png) |
| Лучница (`silver_ranger`) | <img src="../assets/art_presets/approved/character_skins_v1/silver_ranger/still.png" width="128" alt="Лучница"> | [PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/assets/art_presets/approved/character_skins_v1/silver_ranger/still.png) |
| Нездоровый хоб-гоблин (`sick_hobgoblin`) | <img src="../assets/art_presets/approved/character_skins_v1/sick_hobgoblin/still.png" width="128" alt="Нездоровый хоб-гоблин"> | [PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/assets/art_presets/approved/character_skins_v1/sick_hobgoblin/still.png) |
| Прирученный троглодит (`tamed_troglodyte`) | <img src="../assets/art_presets/approved/character_skins_v1/tamed_troglodyte/still.png" width="128" alt="Прирученный троглодит"> | [PNG](https://raw.githubusercontent.com/KonisheffAnton/into-de-dung/refs/heads/codex/balance-v09/assets/art_presets/approved/character_skins_v1/tamed_troglodyte/still.png) |

## Соответствие игре

PNG — исходники выбранных моделей. У `watch_shield` и `silver_ranger` игра
затемняет отдельные пиксели глаз; это изменение выполняется при загрузке.
[Сравнение до/после](art/black-eyes-20261124/before-after.png) также есть в ZIP.
Для нового рисунка сохраняйте тёмные глаза. Палитры материалов и освещение
не запечены в исходные PNG.

Текущий состав выбирает [CharacterSkinCatalog](../scripts/demo/character_skin_catalog.gd).
Правила внешнего вида принадлежат [CHARACTER_SKINS_V1](CHARACTER_SKINS_V1.md)
и [ART_DIRECTION](ART_DIRECTION.md); эта страница только указывает файлы.

## Формулировка запроса с референсом

Выберите PNG нужного персонажа. Пример текста для запроса вместе с изображением:

> Возьми приложенную модель как эталон. Сохрани силуэт, пропорции, экипировку
> и стиль пикселей. Нарисуй [нужное действие или вариант]. Изменяй только
> [конкретные детали]; фон [прозрачный или нужная сцена].

Укажите нужный класс и облик, если используете несколько референсов.
Архив фиксирует исходники на `bfd09cd325a1f5c8f09705e3bd13bc4029dace70`; дата набора —2026-12-03.
