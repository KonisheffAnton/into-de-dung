# Боевые подписи: Рунный читаемый №12

По U 2026-11-25 выбран №12 из [примерки на поле](../../../docs/art/font-selected-field-20261125/README.md).
Общий Label в `result_number.tscn` получает `combat_feedback.tres` с единой
гарнитурой `runic_readable.ttf` / `Combat Runic Readable`. Кегль24/20, outline4,
строки, цвета, размещение и lifecycle сохранены. Другие UI-шрифты не заменены.

Это настоящий TTF, построенный из контуров выбранного
[листа PixelLab](../../../docs/art/font-twenty-pixellab-20261125/pixellab/12.png).
Цифры — верхняя строка, буквы — строки алфавитов того же листа; не новый API-запрос.
Все148 codepoint:52 латинские буквы,66 русских с Ёё,10 цифр,19 знаков и пробел.
Знаки: `+-−%.,:;/=!?()[]·×—`. Дефис повторяет минус, длинное тире растянуто
из него, средняя точка поднята из обычной точки. Это дополнения для прежних строк.
Стрелки и остальные знаки вне набора не обещаны.

Em1000/cap583: высота цифр около14px при кегле24 и11,7px при20.
Контуризация с порогом155 и допуском0,55 исходного пикселя убирает мелкую
лестницу на диагоналях. Соприкасающиеся г/д и Щ/Ъ разделены явными границами;
отдельная правая часть Ы включена в тот же glyph. Пропорции строчных сохранены.
Системный fallback и синтетическая жирность не используются для проверенного набора.
Точность формы видна в [парах источник/TTF](../../../docs/art/font-runic-integration-20261125/glyph-proof.png).
Метрики, привязка всех Unicode и SHA — [provenance](../../../docs/art/font-runic-integration-20261125/provenance.json).

Пересборка из корня (зависимости нужны только инструменту, не игре):

```powershell
python -m pip install fonttools==4.60.1 opencv-python-headless==5.1.0.95 numpy==2.5.4 pillow==13.0.0
python tools/art/build_runic_font.py
```

Сборщик сверяет SHA выбранного PNG с сохранённой квитанцией, проверяет cmap,
фиксирует timestamp и пишет TTF, происхождение и два листа проверки. При двух
запусках SHA TTF одинаков. Самостоятельная лицензия OFL от прежних шрифтов к
новому PixelLab-рисунку не приписывается; источник/запрос сохранён в арт-пакете.

`test_presentation_contact.gd` проверяет реальное семейство каждого glyph при24/20,
смешанные строки, кириллицу/HP, крит, щит и многострочные последствия. Изменение
метрик дополнительно проверяется адресными тестами размещения, камеры и lifetime.
[Кадры и ограничения приёмки](../../../docs/art/font-runic-integration-20261125/README.md).
Контракт — [BATTLE_PRESENTATION_REWORK](../../../docs/BATTLE_PRESENTATION_REWORK.md).

## Сохранённые прежние ресурсы

`jersey20_numbers.ttf` и `combat_letters.ttf` остаются побайтно прежними.
Play (`Combat Lettering`) нужен частным кэшам HUD/status/vitals, вне боевого Label.
Прежнюю пару можно вернуть через `combat_feedback.tres`: base Jersey, fallback Play.
Исходники/SHA — [provenance](../../../docs/art/jersey20-letters-preview-20261027/provenance.json).
Их отдельный сборщик `tools/art/build_combat_fonts.py` и лицензии
[Jersey20 OFL](jersey20-OFL.txt), [Play OFL](play-OFL.txt) сохранены.
