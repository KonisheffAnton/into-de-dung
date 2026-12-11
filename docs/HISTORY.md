# История и свидетельства проверок

## Воин — Горец и Дозорный — 2026-12-12

Base 4779f227, codex/balance-v09. [Два новых силуэта](art/warrior-poses-20261212/README.md).
Сверены PNG, крупные планы, обе ориентации и соседство с K1 в браузерных
макетах 2:1 → 4:3 → 2:1. Без Godot, внедрения и приёмки.
[Архив передачи о плавности боя](CODEX_HANDOFF.history-20261212.md).

## Плавность боя v0.9 — 2026-12-11

Base 8cd311dc, codex/balance-v09. [Измерения и проверки](performance/v09-smoothness-20261211.md).
Плавное колесо и стыки, панель карт, подготовка поля, маски полос и выбор BT.
Core 9428/0, целевые проверки Godot и независимое ревью. Три устаревшие
проверки ввода и расстановки исправлены с повторным render. Стабильные
60 Гц и ручная приёмка остаются открыты. U попросил остановиться после этапа.
[Предыдущая передача про Воина](CODEX_HANDOFF.history-20261211-7.md).

## Воин в палитре K1 — 2026-12-11

Base 70f87d30, codex/balance-v09. [Два эскиза Воина и крупные планы](art/warrior-k1-20261211/README.md).
Сверены исходники и PNG, обе ориентации на тайлах и пары с K1 на камне,
возврат 2:1 → 4:3 → 2:1 в браузере. Без запуска Godot, внедрения и приёмки.
[Архив прежней передачи](CODEX_HANDOFF.history-20261211-6.md).

## Проба стиля приручённого троглодита — 2026-12-11

Base e7392602, codex/balance-v09. [Два рисунка и палитра K1](art/tamed-style-20261211/README.md).
Сверены исходник троглодита, шесть образцов цвета, PNG и макеты на камне
с возвратом 2:1 → 4:3 → 2:1. Без Godot, внедрения и приёмки.
[Архив прежней передачи](CODEX_HANDOFF.history-20261211-5.md).

## Отличительные детали пяти героев — 2026-12-11

Base 0f62581e, codex/balance-v09. [Вторая пиксельная проба](art/hero-signatures-20261211/README.md)
различает классы по экипировке. Сверены пять PNG, две пары сравнений,
макеты на камне 2:1 и 4:3 с возвратом в браузере. Без запуска Godot,
внедрения и приёмки. [Точная прежняя передача](CODEX_HANDOFF.history-20261211-4.md).

## Доводка игровых спрайтов — 2026-12-11

Base a2e51330, codex/balance-v09. U отклонил прошлую стилизацию.
[Пять новых проб](art/sprite-refinement-20261211/README.md) по действующим still.
Проверены файлы, крупное сравнение и обе проекции с возвратом в браузере.
Без внедрения, запуска Godot и художественной приёмки.
[Архив передачи перед уточнением](CODEX_HANDOFF.history-20261211-3.md).

## Пять характеров для подземелья — 2026-12-11

Base fc40737f, codex/balance-v09. [Статичные предложения](art/ink-roster-20261211/README.md)
для Воина, Лучницы, Мага, Вора и Защитника. Сверены каталог, целостность
пяти PNG, сравнения на камне и возврат 2:1 → 4:3 → 2:1 в макете браузера.
Художественная приёмка открыта. Без внедрения, анимаций и запуска Godot.
[Точная прошлая передача](CODEX_HANDOFF.history-20261211-2.md) сохраняет аудит плавности.

## Аудит структуры и плавности — 2026-12-11

Base 63625f7e, codex/balance-v09. По запросу U проведён статический аудит
ядра/структуры/представления. [Выводы и предложения](performance/smoothness-audit-20261211.md).
Проверены владельцы команды/прогноза, per-frame обновление карт, BT9,
публикация, камера/таймер ИИ и legacy-фикстура performance runners.
Оптимизация не реализовывалась; продолжение прежнего DESIGN_DIRECTION §7 предложено.
Два scout исследовали отдельные области; независимое ревью отчёта APPROVE.
PASS: diff check, локальные ссылки отчёта/HANDOFF, SHA точного архива, объём
изменённого HANDOFF, отсутствие runtime diff. PROJECT_CONTEXT выше ориентира
ещё на базе и не изменён. Новых Godot/import/full/core/F5/GPU/FPS/DPI проверок
нет; исторические времена не выдаются за текущие.
[Точная прежняя передача](CODEX_HANDOFF.history-20261211.md) сохраняет открытые
арт-вопросы. Локальные свидетельства: test_reports/smoothness-audit-20261211/.
Без push, новых задач/sidebar/расписаний и изменения игрового кода.

## Четыре комплекта: проба и расход PixelLab — 2026-12-07

Base 8a29a6ad, codex/balance-v09. После оценки полного переноса U выбрал
ограниченную пробу: меч, двуручник и лук, 24 одетых клипа. Арбалет U оставил
без правки. [Пакет](art/mannequin-equipped-idle-attacks-20261207/README.md),
[проверки](art/mannequin-equipped-idle-attacks-20261207/review.md),
[запрошенный анализ расхода](art/mannequin-equipped-idle-attacks-20261207/cost-analysis.md).
У лука исправлены тетива и передний план стрелы; два v2 отклонены.
PASS: 792 композиции, 264 прежних мечевых кадра точны, 4916 защищённых SHA;
6 GIF/6 WebP, 132 состояния ×12 карточек, 240 PNG, 48 увеличений/возвратов;
2:1/4:3 и переключение, управление, исходник, фильтры, узкие окна.
Независимые арт/code ревью APPROVE; окончательная приёмка U открыта.
433 generations, баланс 774→341, все принятые задачи терминальны.
Ходьбы/внедрения нет; Godot/import/full/core/F5/GPU/DPI не запускались.
[Точная прежняя передача](CODEX_HANDOFF.history-20261207-3.md).

## Ожидание и атаки шестнадцати хватов — 2026-12-07

Base 84464dbb, codex/balance-v09. По U готовы 32 клипа в отдельной
[галерее](art/mannequin-idle-attacks-20261207/README.md): 30 новых и 2 точных прежних
мечевых удара. Навершие булавы исправлено в двух кадрах через PixelLab inpaint;
вне маски RGBA прежние, остальные 31 PNG атаки точны. Ходьбы/внедрения нет.
PASS: 1056 RGBA кадров; 2 GIF/2 lossless WebP по 33×100 мс;
132 состояния по 16 карточек, 320 PNG, 64 увеличения/возврата;
по 4 возврата кадра 0/проекции/исходной стойки, 6 фильтров, 6 узких окон,
управление/пауза/скорость. Python/JS syntax; независимые ревью арта/UI APPROVE.
3711 защищённых SHA прежние; 168 generations, баланс 942→774.
HTTP429/422 не создавали платных задач; все принятые задачи завершены.
Godot/import/full/core/F5/GPU/DPI не запускались; темп и арт-приёмка за U.
[Точная прежняя передача](CODEX_HANDOFF.history-20261207-2.md).

## Слоты экипировки и статичные хваты — 2026-12-07

Base fc255ba2, codex/balance-v09. По U подготовлены 16 стоек: 2 прежних меча,
10 новых хватов и 4 сочетания щита. [Пакет](art/mannequin-loadouts-20261207/README.md).
Логические слоты и запрет ходьбы — [ART_DIRECTION](ART_DIRECTION.md#mannequin-loadouts-20261207).
Без новых атак и внедрения; оружие пока в цельном рисунке, runtime-слоты не менялись.
PASS: 16 PNG, 32 увеличения/возврата, 5 фильтров, 2 возврата проекций,
статичные пиксели после 500 мс, 900/760/440 и сохранение пропорций модалки.
Python/JS syntax; независимые ревью арта/UI/code APPROVE; 3636 защищённых SHA прежние.
PixelLab 20 completed edit jobs/20 generations, 14 новых выбранных поз, 6 отклонённых;
анимационных задач 0. Godot/import/full/core/F5/GPU/DPI не запускались.
Финальная арт-приёмка за U. Прежняя ходьба сохранена без изменений как эксперимент.
[Точная прежняя передача](CODEX_HANDOFF.history-20261207.md).

## Четыре комплекта в ходьбе по карте — 2026-12-06

Base ea68938b, codex/balance-v09. По U те же четыре сочетания идут с мечом
по общей карте; [пакет и ограничения](art/mannequin-walk-map-20261206/README.md).
Один цельный PixelLab-цикл из8 поз, четыре дорожки, Воин-ориентир,
2:1/4:3, шаг на месте, скрытие вещей, кадры и пауза. Внедрения нет.
PASS:17 основ/68 item PNG/68 композиций,322 снимка маршрута,
64 точных сравнения фаз между циклами,8 возвратов проекции,
2 стыка шага,8 проверок узкого окна, управление/остановка/повтор.
Два GIF и два lossless WebP по161 экспозиции/7200 мс проверены по пикселям.
Python/JS syntax и независимые ревью APPROVE;3506 защищённых SHA прежние.
Расход54 generations; предыдущие карты и клипы не менялись.
Godot/full/core/F5/GPU/DPI не запускались; темп и арт-приёмка за U.
[Точная прежняя передача](CODEX_HANDOFF.history-20261206-15.md).

## Нейтральная свободная рука на карте — 2026-12-06

Base9483e238, codex/balance-v09. По U рука при удержании одноручного меча
опущена у бедра; новый PixelLab-удар возвращается в эту стойку.
[Четыре комплекта на общей карте и сравнение до/после](art/mannequin-neutral-hand-map-20261206/README.md).
Прежние четыре item ID, Воин-ориентир,2:1/4:3 и переключение; внедрения нет.
Первая атака отклонена по положению руки; вторая прошла отдельный gate.
PASS:33 основы/132 слоя/132 композиции,132 browser-состояния,
72 точных сравнения пауз,8 возвратов проекции, управление/playback,
2GIF+2losslessWebP с проверкой каждой экспозиции; Python/JS и ревью APPROVE.
Нормализованы38 повторов брони,14 уникальных поз. Расход111 generations.
3147 защищённых SHA прежние; Godot/full/core/F5/GPU/DPI не запускались.
Показ автономный, художественная оценка и темп за U; двуручный клип не менялся.
[Точная прежняя передача](CODEX_HANDOFF.history-20261206-14.md).

## Пять направлений исцеления — 2026-12-06

Base f4a51315, codex/balance-v09. По U подготовлены5 ImageGen +5 PixelLab:
аура/плюсики, спираль, луч, листья, светлячки.
[Статичный пакет, оригиналы, промпты и сравнение](art/healing-directions-five-pairs-20261206/README.md).
Десять уникальных прозрачных PNG; Python syntax/build, сохранность оригиналов,
browser startup/controls и визуальное сравнение PASS. Независимое ревью — в пакете.
Пять PL jobs completed, расход50 generations; PL01 без PNG-референса,
PL02–PL05 и все G — с утверждённым style reference. G03 исправлен ImageGen.
Игровые assets/scripts/scenes не менялись (1867 SHA совпали).
Godot/full/core/F5/DPI и примерка VFX в обеих проекциях не выполнялись.
Выбор/арт-приёмка открыты; анимация и внедрение не поручены.
[Точная прежняя передача](CODEX_HANDOFF.history-20261206-13.md).

## Анимации четырёх Трогов медленнее — 2026-12-06

Base511c912c, codex/balance-v09. По U скорость idle/secondary/buff/death
четырёх форм снижена до0.85; [темп и границы](SICK_HOBGOBLIN_V1.md#выбранный-образ).
PNG/кадры, геометрия, общий темп, прочие классы и механика прежние.
Оба builder PASS (99+297 ячеек), import/startup и5 suites PASS:
character_skins2384/0, sick_hobgoblin69/0, tamed_troglodyte_visual42/0,
animation_timing18/0, trog_presentation73/0; независимое ревью APPROVE.
Проверены полный конец копания до смены формы, skip/cancel и обе проекции.
Отчёт: test_reports/demo-b3e06ac58a104314b7809f920fc799bc;
сводка: test_reports/trog-animation-speed-20261206/validation.json.
Ручная оценка темпа за U; full/core не повторялись.
[Точная прежняя передача](CODEX_HANDOFF.history-20261206-12.md).

## Троги рядом в стартовом обзоре — 2026-12-06

Base35162cf, codex/balance-v09. Исправлен дальний спавн трёх форм:
все4 видны при входе в бой, прочие акторы/арт/механика прежние.
[Снимки настоящего UI и проверки](art/trog-opening-placement-20261206/README.md).
Import/startup и4 targeted suites PASS; видимость до pan/zoom в2:1/4:3/возврате,
три состава отряда, сохранность клеток/RNG/профиля; независимое ревью APPROVE.
Ручной плейтест отдельно. [Точная прежняя передача](CODEX_HANDOFF.history-20261206-11.md).

## Трог: четыре формы, кости и внедрение — 2026-12-06

Base e55f4fc, codex/balance-v09. По U внедрены принятые A1/B3/C1 и9 клипов,
четыре формы размещены врагами. Одна куча за ступень; HP основы6; механика,
округление, AI и ограничения — [контракт](SICK_HOBGOBLIN_V1.md).
[Игровые снимки/сводка](art/trog-integration-20261206/README.md).
Core9428/0, trog110/0, GPU56/0 и целевые регрессии PASS; независимые ревью.
297 кадров/9 атласов/800 прежних файлов сохранены. Ручная приёмка и full labels
не выполнялись; два первых import FAIL и успешный повтор раздельно в сводке.
[Точная прежняя передача](CODEX_HANDOFF.history-20261206-10.md).

## Доработанные A1/B3 и закрытые глаза C1 — 2026-12-06

Task base a1bc20c3, commit base a8d8db5, codex/balance-v09. По U переделаны
6 цельных клипов A1/B3; принятые C1 idle/dig сохранены, в смерти C1 глаза
закрыты с 01. [Все 9 клипов на плитках](art/troglodyte-ab-refine-c1-death-20261206/README.md), без внедрения.
Убраны земля/кровь и отделённый alpha-мусор; после независимого ревью
точечно очищены ещё 29 alpha-точек, RGB/остальное сохранены.
PASS: 297 ячеек,198 адресов 2:1/4:3, возврат/управление/медиа,
7 исходников / 370 прежних файлов / 74 C1 / 24 runtime SHA, маски и независимое ревью.
8 завершённых jobs / 80 generations; активных нет. Арт-приёмка за U;
Godot/import/F5/GPU/full не запускались. Соседний этап манекенов сохранён.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261206-9.md).

## Устойчивая экипировка и свободная рука — 2026-12-06

Task base0c6ad55d, commit base a1bc20c3, codex/balance-v09. По U исправлены
клинок перед шлемом, мерцание брони на паузах и скрытая свободная рука:
[8 обновлённых сочетаний, галерея2:1/4:3, GIF/WebP и сравнения](art/mannequin-attacks-refined-20261206/README.md).
66 кадров основы,264 исходных слоя;58 производных PNG стабилизированы по
строго одинаковой позе, исходный двуручный клинок восстановлен в кадре003.
660 отображений,290 точных сравнений пауз браузера, покадровое управление,
media/663 protected SHA — PASS; повторы адресуют одну ячейку атласа.
Независимое ревью APPROVE для показа. Runtime прежний; Godot/F5 не запускались,
арт-приёмка открыта.114 generations,3 завершённых jobs, активных нет.
Соседние этапы сохранены. [Прежняя передача побайтно](CODEX_HANDOFF.history-20261206-8.md).

## Все девять клипов с исправленным A1 — 2026-12-06

Base bac52de1, codex/balance-v09. U принял правку рта A1 и поручил
[общий показ A1/B3/C1 × idle/death/dig](art/troglodyte-bones-nine-fixed-20261206/README.md).
Выбран исправленный A1-dig; остальные8 клипов, кадры/тайминг и runtime прежние.
PASS:9 выборов/297 ячеек/15 копий,370 clip files,24 runtime SHA,
198 адресов2:1/4:3, возврат/управление/медиа и независимое ревью показа.
Генераций/внедрения/Godot/F5 нет; общий арт-отзыв открыт.
Чужая работа mannequin-attacks-refined сохранена, не включена.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261206-7.md).

## Закрытый рот A1 при копании — 2026-12-06

Base0c6ad55d, codex/balance-v09. По U исправлен только рот A1-dig:
[исходные пиксели рта + PixelLab стык, сравнение до/после](art/troglodyte-a1-mouth-fix-20261206/README.md).
33 кадра, точная alpha/глаза/внешние RGBA/время; остальные8 клипов неизменны.
PASS:296 protected clip files,24 runtime SHA,66 адресов2:1/4:3, возврат/медиа,
независимое ревью показа. Арт-приёмка открыта, внедрения/Godot/F5 нет.
2 jobs/50 generations, активных нет; первая проба отклонена и сохранена внешне.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261206-6.md).

## Цельные костяные анимации, диагностический показ — 2026-12-06

Task base b7b6ce01, commit base60e15a75, codex/balance-v09. После отказа U
от скачущего покадрового переноса выполнены [9 цельных PixelLab-клипов](art/troglodyte-bones-whole-nine-20261206/README.md).
A1/B3/C1 × idle/death/dig,297 кадров; плитки ordinary/Воин в2:1/4:3.
PASS:198 адресов, возврат/тайминг/медиа,24 runtime SHA, диагностическое ревью.
A1-dig меняет рот — REQUEST_CHANGES, явно отмечен; арт-приёмка открыта.
B3-death очищен от413 отделённых alpha-точек без изменений остальных RGBA.
13 jobs/85 generations; активных нет. Runtime/Godot/F5 не затронуты.
Параллельная работа манекенов сохранена; новых генераций/внедрения автоматически нет.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261206-5.md).

## Экипировка на атаках двумя мечами — 2026-12-06

Task base ef0a51cc; commit base b7b6ce01, codex/balance-v09. По U прежние
2 шлема ×2 доспеха перенесены на атаки одноручным и двуручным мечом:
[8 сочетаний, галерея2:1/4:3, GIF/WebP и диагностика](art/mannequin-attacks-20261206/README.md).
66 кадров основы,264 слоя,264 композиции,660 отображений,251 protected SHA.
Технические проверки PASS, ревью APPROVE для показа. Обнаружен P2-дефект:
в greatsword003 оба шлема перекрывают клинок; сохранён и явно показан.
Оружие входит в основу; арт-приёмка открыта, внедрения/Godot/F5 нет.
Соседняя работа с троглодитами сохранена. [Прежняя передача побайтно](CODEX_HANDOFF.history-20261206-4.md).

## Девять костяных клипов по движениям ordinary — 2026-12-06

Task base cd7bf457, commit base ef0a51cc, codex/balance-v09. По U вместо27
проб выполнено9 клипов A1/B3/C1 × idle/death/dig: PixelLab transfer-outfit
по реальным кадрам ordinary, исходный тайминг; A1-dig скопирован точно.
[Атласы, синхронные плитки2:1/4:3, GIF/WebP и проверки](art/troglodyte-bones-motion-match-20261206/README.md).
297 кадров,198 адресов показа,24 runtime SHA, переключение и медиа PASS;
независимое ревью APPROVE для показа. Игра не изменена, F5/Godot не запускались,
арт-приёмка открыта.79 завершённых jobs/1945 generations; активных нет.
Параллельные работы с манекеном сохранены, чужое не включено.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261206-3.md).

## Четыре сочетания экипировки болванчика — 2026-12-06

Base ba14c2fc, codex/balance-v09. По U2 шлема ×2 доспеха показаны на прежних
17 кадрах тела. [Слои, галерея2:1/4:3, GIF/WebP и проверки](art/mannequin-equipment-20261206/README.md).
68 PNG предметов,68 композиций,170 отображений,114 protected SHA и ревью APPROVE.
Runtime не менялся; Godot/F5 не запускались. Стык/арт-приёмка открыты;
расхождение учёта расхода описано в пакете. [Прежняя передача](CODEX_HANDOFF.history-20261206-2.md).

## Безликий болванчик — 2026-12-06

Base cd7bf457, codex/balance-v09. По U выбранные пропорции подготовительной основы
сохранены в пробе без лица/волос и с простым бельём. PixelLab:8 ракурсов,17 кадров
idle3/4; [галерея2:1/4:3, GIF/WebP и проверки](art/mannequin-base-20261206/README.md).
Прежняя экипировка отложена; внедрения нет. Проверки пикселей/браузера/медиа
и независимое ревью APPROVE; Godot/F5 не запускались. Стык/арт-приёмка открыты.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261206.md).

## Все 27 анимаций на плитках — 2026-12-05

Base113aa679, codex/balance-v09. По U все27 итоговых проб A1/B3/C1 показаны
рядом с ordinary и статичным Воином на игровых плитках2:1/4:3, без внедрения.
[Девять интерактивных рядов,18 GIF/WebP и проверки](art/troglodyte-bones-animation-tiles-20261205/README.md).
Проверены33 точные копии,891 RGBA-ячейка,594 адреса кадров, возврат проекции,
фильтры и проигрывание,18 lossless последовательностей,24 runtime SHA.
Независимое ревью APPROVE; Godot/F5/GPU не запускались, арт-выбор остаётся за U.
Новых генераций и ретуши нет. [Прежняя передача побайтно](CODEX_HANDOFF.history-20261205-8.md).

## Анимационные пробы костяных комплектов — 2026-12-05

Base07c46031, codex/balance-v09. По U принятые A1/B3/C1 с обмотками получили
через PixelLab по3 idle/death/dig:27 кандидатных клипов. Копание пустыми руками,
без земли/брызг; лица/жёлтые глаза просмотрены. Отбор целых кадров и масочный
патч пустого угла убрали артефакты; raw и все неудачные попытки сохранены.
Проверены891 raw PNG, итоговые атласы/WebP/GIF,9 групп галереи и24 runtime SHA.
Независимое покадровое ревью27/27 APPROVE для показа. Расход315 generations,
43 завершённых jobs;11 неудачных анимационных попыток не вошли в итог.
Игра неизменна; Godot/import/F5/GPU и новые клипы на плитках не проверены.
Арт-выбор и внедрение открыты; новых генераций автоматически не начинать.
[Галерея и отчёт](art/troglodyte-bones-animation-27-20261205/README.md),
[прежняя передача побайтно](CODEX_HANDOFF.history-20261205-7.md). Push нет.

## Костяные комплекты на плитках — 2026-12-05

Base7f92b703, codex/balance-v09. По U финальные A1/B3/C1 с ремешками показаны
рядом с обычным sick_hobgoblin с камнем и Воином red_bastion на каменных плитках.
Семь точных источников, полные холсты256², прежние опоры и общий масштаб.
Проверены2:1/4:3 и возврат кнопками: геометрия и PNG побайтно совпадают.
Русские подписи и посадка просмотрены, независимое ревью APPROVE для показа.
Это Canvas-макет, не Godot runtime; игра неизменна, генераций0, арт-приёмка открыта.
[Показ и доказательства](art/troglodyte-bones-tiles-20261205/README.md),
[прежняя передача побайтно](CODEX_HANDOFF.history-20261205-6.md). Push нет.

## Выбранные костяные комплекты — 2026-12-05

Base c317828e, codex/balance-v09. U выбрал A1, броню B3, броню/шлем C1;
оружие B3/C1 — по форме B2. Уточнил сохранить руки и позы, затем добавить
обвесы на кости. PixelLab изменил формы B3/C1 и добавил кожаные обмотки всем
трём оружиям. Итог — equipped/, промежуточный results/ сохранён. Изменения
ограничены масками оружия; защищённые области совпадают с источниками.
Независимое ревью APPROVE для показа; арт-приёмка открыта. Два jobs, 50generations,
без внедрения/анимаций. Игра прежняя.
[Отчёт, до/после и детали](art/troglodyte-bones-selected-20261205/README.md),
[прежняя передача побайтно](CODEX_HANDOFF.history-20261205-5.md). Push нет.

## Внедрение выбранного нового копания — 2026-12-05

Base6e0ed8d2, codex/balance-v09. U выбрал новый цельный PixelLab-клип и поручил
заменить только копание. Кандидат скопирован побайтно в buff; прочие анимации,
параметры, лицо и игровой код не правились. Новых генераций нет.
Builder/import/startup PASS,2450 целевых GPU-проверок,203 capture в2:1/4:3
и точный возврат проекции.137 кадров вне копания попиксельно прежние;
2473 production/test-файла и7 других файлов скина неизменны. Full/core и F5/DPI
не запускались. Показанный клип выбран U; runtime-плейтест отдельно.
[Отчёт и сравнение](art/hobgoblin-dig-integration-20261205/README.md),
[прежняя передача побайтно](CODEX_HANDOFF.history-20261205-4.md). Push нет.

## Копание заново через PixelLab — 2026-12-05

Base febae22c, codex/balance-v09. По U получен один новый цельный клип от
исходной пусторукой модели:33 кадра, глубокий присед и жадное загребание.
Расход5generations, job завершён. Raw сохранён; только8 отдельных alpha-точек
очищены, без локальной правки поз/лица/цветов. Сравнение с текущей версией
проверено по PNG и декодированным длительностям GIF/WebP. Runtime не заменён;
GPU2:1/4:3, F5/DPI и художественная приёмка остаются открытыми. Ревью одобрило
показ с оговоркой: в кадрах12–14/19–21 глаза закрываются вопреки промпту.
[Кандидат, raw и сравнение](art/hobgoblin-dig-regenerate-20261205/README.md),
[прежняя передача побайтно](CODEX_HANDOFF.history-20261205-3.md). Push нет.

## Покадровая очистка копания хоб-гоблина — 2026-12-05

Base827451f0, codex/balance-v09. По жалобе U повторный аудит выявил пропущенные
частицы, вспышку кожи, дефект кисти и рваную ткань. После явного разрешения U
выбраны масочные PixelLab-правки; лицо/глаза, посадка и темп сохранены.
Import/startup PASS,2450 целевых проверок,203 GPU кадра в обоих ракурсах;
возврат проекции попиксельно точен.2473 protected-файла неизменны, ревью APPROVE.
Ручные F5/DPI и художественная приёмка открыты; full/core не повторялся.
[Отчёт, воспроизведение и до/после](art/hobgoblin-dig-cleanup-20261205/README.md),
[прежняя передача побайтно](CODEX_HANDOFF.history-20261205-2.md). Push нет.

## Хоб-гоблин: выбранный серый образ и три анимации — 2026-12-05

Base93054a6, codex/balance-v09. По U заменён только `sick_hobgoblin`: ожидание3,
низкое копание2 и смерть1 без лужи. Рост3/4 Воина; лицо/глаза выбранного копания
сохранены. Убраны вспышки точек и мерцание уже упавшего тела. Копание занимает
прежний косметический слот, игровой механики поиска костей не добавлено.
Import/startup PASS; семь целевых групп2883/0, GPU203 кадров в обоих ракурсах,
возврат проекции попиксельно точен.503 protected-файла неизменны; ревью APPROVE.
Full/core, ручные F5/DPI, баланс и художественная приёмка не заявляются.
[Контракт](SICK_HOBGOBLIN_V1.md),
[источники и игровой показ](art/hobgoblin-warm-integration-20261205/README.md),
[прежняя передача побайтно](CODEX_HANDOFF.history-20261205.md). Push не выполнялся.

## Очистка проекта и правило двух проекций — 2026-12-03

Base637afad2, codex/balance-v09. В [AGENTS](../AGENTS.md) закреплена проверка
4:3/2:1 и переключения при любом затрагивающем их изменении; commit85f740c2.
Удалены неиспользуемая обёртка preview_reaction_guard и два алиаса времени шипов;
реальные прогноз Guard и независимое удержание шипов не менялись.
По разрешению U удалены девять старых изолированных project-копий:17.53 ГиБ.
Три последние копии оставлены;766 соседних файлов отчётов/снимков/профилей
сохранены побайтно.8532 изменённых/добавленных файла сохранены в девяти ZIP
(6.17 МБ), CRC/SHA проверены. Арт, модели и опубликованные референсы сохранены.
Import/startup PASS; guard55/reactions57/camera127/rooms2145/hazards128/trap41
PASS, включая обе проекции и переключение. Ревью кода и правила APPROVE;
удаление проверено ведущим,491 protected-файл неизменён. Full/core не повторялся,
ручные F5/DPI/арт/баланс-приёмки открыты. Нового push нет.
Отчёт/инвентарь/архивы: `test_reports/project-cleanup-20261203/REPORT.md`.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261203-2.md).

## Публикация проекта и PNG-референсов — 2026-12-03

По U: существующий GitHub KonisheffAnton/into-de-dung, ветка codex/balance-v09;
base bfd09cd3.84 накопленных коммита отправляются последовательными fast-forward
частями; новый [индекс референсов](ART_REFERENCES.md) и ZIP добавлены отдельно.
Полные исходники/анимации входят в историю; набор содержит8 выбранных PNG,
общий лист и сравнение runtime-коррекции глаз. Source PNG в ZIP побайтно точны.
CRC/SHA/ссылки/diff проверены;8 raw PNG доступны без входа с совпадающими SHA.
Runtime не менялся, Godot/full/core не запускались; прежняя ручная приёмка открыта.
SHA каждого push и итоговый remote/local — `test_reports/github-reference-publish-20261203/REPORT.md`.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261203.md).

## Холостой укол и удвоенное удержание — 2026-11-30

Base d2d1af0d. По уточнению U [шипы](ENVIRONMENT_HAZARDS_V1.md) удерживаются
0.90с вместо0.45с; контакт и независимое втягивание не изменены.
Наступание и уход с плиты → настоящий пустой turn-receipt → полное выдвижение
и удержание без урона подтверждены новым GPU-сценарием. Runtime уже принимал
этот event; проверка заменяет прежнюю уверенность только по synthetic frame.
Import/startup, hazards_ui128/trap_feedback41 PASS; empty PNG осмотрен.
Ручные F5/DPI/оценка нового интервала открыты; core/full не повторялся.
Отчёт: `test_reports/empty-spike-hold-20261130/REPORT.md`.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261130-2.md).

## Более заметная кровь и неблокирующее удержание шипов — 2026-11-30

Base225298d1, ветка codex/balance-v09. [Кровь](TAMED_TROGLODYTE_V1.md)
усилена с12 до16 капель; [шипы](ENVIRONMENT_HAZARDS_V1.md) держатся0.45с
и втягиваются0.10с независимо от очереди. Контакт/урон на прежнем выдвижении;
управление и следующий пакет не ждут хвоста. Core/queue/RNG/save не менялись.

Import/startup PASS. OpenGL hazards128/trap-feedback24/cannibalism150/tempo18,
environment364/death35/owned64/contact722/battle-presentation68 PASS.
Проверен настоящий UI: следующий союзник выполняет Guard при поднятых шипах;
refresh/resize/retrigger/skip/cancel/удаление ловушки и естественные часы.
Независимое review APPROVE. PNG крови/шипов осмотрены; ручные F5/DPI и новая
художественная приёмка открыты. Full/core не повторялся;491 protected-файл
не изменился. Отчёт/manifest/логи/PNG: `test_reports/combat-effects-readability-20261130/REPORT.md`.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261130.md).

## Каннибализм с прыжком и общий темп анимаций — 2026-11-29

Base b3908a4d, ветка codex/balance-v09. Ускорение всех visual clocks на10%
выделено в39dd48dc. [Темп](BATTLE_PRESENTATION_V1.md),
[каннибализм](TAMED_TROGLODYTE_V1.md): полный рёв → прыжок → кровь/лечение,
без возврата; действительная клетка и occupancy совпадают с посадкой.
Guard/full snapshot защищают movement callback; landing сохраняет последствия
среды. Save/queue/enum/frozen и main_menu не менялись.

Import/startup, core9428/troglodyte99/event7 PASS. OpenGL cannibalism150,
tempo18/contact722/ranged238/attackstyles601/environment364/death35,
owned64/hub46/glow1036/acid248/skin42/hob66/archer68/card122 PASS.
Ревью APPROVE после исправлений съеденного тела на skip/final и depth прыжка.
Осмотрены GPU PNG jump/contact в обеих проекциях; ручной F5/DPI и приёмка
темпа/арта открыты. Полный исторический launcher не заявляется зелёным.
Отчёт `test_reports/troglodyte-cannibalism-20261129/REPORT.md`; snapshots,
логи и PNG — `test_reports/demo-fac4982c391846419e6ad5d2406fcd63`.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261129-21.md).

## Баланс v0.9: завершение согласованного объёма и UI — 2026-11-29

[Контракт](BALANCE_V09.md), [архитектура](ARCHITECTURE.md): S1–33 подключены;
отложенные определения и ручная приёмка не объявлены реализованными.
S33 (base d06b41fa): отсоединённые прямые параметры, слои/часы защит и огня,
актуальная доступность Прикрытия, реальные hit-события в прогнозе, реакции
за движение, общий расчёт потенциальной регенерации в бою/улучшениях B/R.
Отказы объясняют порог брони, ресурс и геометрию; неизвестный код остаётся
в диагностике. Legacy-ветки сохранены, пользовательский save не изменялся.

Import/inspection63/legacy forecast367 PASS на финальном коде. Core9428 и
AI176 PASS перед последней правкой только reason_text и теста. Hub252,
recovery49, event842/reactions1394, workers77/138 PASS; ранние regression
inspection126/status33/card114 PASS. Hidden OpenGL62 PASS до добавления
пяти проверок текста отказов: четыре PNG live/published/attributes/statuses
осмотрены на читаемость и числа. Независимое review25SHA APPROVE; аудит
полноты не нашёл неоговорённого остатка реализации. Ручной F5/DPI, общий
баланс и разнообразие политик на широком наборе боёв не подтверждены.
Сохраняется воспроизведённое на base ограничение трёх tactical scroll-input
проверок из S28; это не зелёный полный launcher. Сводный S32 — 65 запусков,
а не весь исторический набор репозитория.

Исправлен null deck в старом экране прогноза; в golden изменены только
6 названий карты в forecast и4 в event, плюс8 строк причин отказа.
Доказательства stage33-*-validation.json, логи и4 PNG находятся в
`test_reports/demo-70e508441424494bbbb426d1f22914e4`; manifest/closeout —
`test_reports/balance-v09`. Обновлены устаревшие статусы интеграции в
контракте; frozen/Q1–Q6 не менялись, protected main_menu не staged.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-20.md).

## Баланс v0.9: полный бой3v3 и сводная проверка — 2026-11-29

[Контракт](BALANCE_V09.md): два состава×три политики×два повтора;
подготовка мета-комнаты синтетическая,12 измеряемых боёв — настоящие.
Сравниваются полные события/шаги очереди, оба RNG и состояние профиля.
Import/80 PASS, независимое review APPROVE. Составы дали3 и4 своих хода,
соответственно0 и2 погибших; все политики в этих случаях совпали.
Общий баланс/различимость политик/ручной F5 не подтверждены.
Сводный прогон65 запусков PASS: core9428,61 набор9/direct, workers77/138.
Он предшествует незавершённым UI-правкам S33. stage32-* в retained report;
JSON боя в его private profile, SHA/closeout — test_reports/balance-v09.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-19.md).

## Баланс v0.9: включение меню и миграция профиля — 2026-11-29

[Контракт](BALANCE_V09.md), [формат](SAVE_FORMAT_CURRENT.md): меню включает9;
Screen публикует профиль после записи, сохраняет7/тот же кандидат при ошибке.
Старый отчёт сначала записывается закрытым7, затем мигрирует9 с точным backup.
Активный бой/поход продолжает V1; существующий9 не откатывается.
Import/migrationUI37/productionMenu62/sceneAuthoring305/legacyExpUI50/hub9 249/
Store9 56 PASS; 11-file review APPROVE. Private user:// fixtures, реальный
пользовательский файл и ручной F5 не тронуты. Полный3v3 ещё впереди.
stage31-* в retained report, SHA/closeout в test_reports/balance-v09.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-18.md).

## Баланс v0.9: хаб, развитие и походный интерфейс — 2026-11-29

[Контракт](BALANCE_V09.md): шесть параметров/три предложения/сброс, цены,
резерв и содержание, intrinsic gear, каталог9, отчёт/услуги/подкрепление.
Import/hub9 249/expeditionUI9 43/magePresenter164/smith2125 PASS;
legacy development2600/dashboard90/mercenaries224/deck7108/mageDeckUI129/
expeditionUI50 PASS. Review25SHA APPROVE; hiddenGL253 PASS, четыре PNG
осмотрены на читаемость/цены/щит. Не ручной F5 и не полный3v3. Исправлен
повторный выбор содержания после записанного старта; fail/retry сохраняет draft.
14 устаревших golden-tooltip воспроизведены на baseceecfd59 и обновлены
по текущему presenter; все остальные поля совпали. Production flag9 и
автомиграция ещё выключены. stage30-* в retained report; SHA/closeout —
test_reports/balance-v09. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-17.md).

## Баланс v0.9: постоянные итоги похода — 2026-11-29

[Контракт](BALANCE_V09.md): receipt/потери/XP оплаченного резерва, escrow,
report9, награда/извлечение карт, возврат/поражение, camp-подкрепление.
Import/outcome64/flow267/runtime55/start57/profile93/store56 PASS;
legacy transitions191/postbattle164/deckExp524 PASS; 12-file review APPROVE.
Runtime включает настоящую фабрику/очередь смерти, живого helper при гибели
отряда, запись и чтение отчёта. Открытое участие сверяется с текущим отрядом.
Production UI/миграция и сравнительный полный3v3 впереди. stage29-* в retained
report; SHA/closeout — test_reports/balance-v09.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-16.md).

## Баланс v0.9: выбор классовых действий ИИ — 2026-11-29

[Контракт](BALANCE_V09.md): допустимые команды, прогноз на checked clone,
CLASS_ACTION intent, продолжение хода по ресурсам9; legacy BT сохранён.
Устранён пропуск удара по конечному щиту: red10/1 до правки, AI176 PASS после.
Import/execution313/session137 PASS; 9-file review APPROVE. Tactical274 PASS,
3 проверки scroll FAIL headless/hiddenGL; тот же результат воспроизведён
на basea4404e29. Full3v3, нагрузка большого поля и целевые3–5ходов впереди.
Launcher дополнен20 наборами. stage28-*-validation.json в retained report;
SHA/closeout — test_reports/balance-v09. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-15.md).

## Баланс v0.9: классовые действия на экране боя — 2026-11-29

[Контракт](BALANCE_V09.md): canonical mapper, два классовых слота, серия1–2,
Support/Effect forecast/live, отдельный общий флакон, закрытые legacy-входы.
Import/actions206/session137/UI55/render57 PASS; fighter348/protection152/
mageCD113/armorRecovery31/panels89/deckUI129/execution313/preparation33/
actionClone138 PASS; 17-file review APPROVE. Два PNG осмотрены, длинные
названия исправлены после первого render. F5/ИИ/исходы/хаб9 впереди.
stage27-*-validation.json. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-14.md).

## Баланс v0.9: сборка настоящего боя — 2026-11-29

[Контракт](BALANCE_V09.md): direct stats, intrinsic-наборы, сохранённые активки,
class RNG, deck9/effects9. Исправлены четыре переноса старых правил во factory.
Import/runtime99/factory336/helper87/start57/deckExpedition524, legacy
hubPlaythrough40/classShowcase295/Warrior67/hobgoblin63/troglodyte57 PASS;
6-file review APPROVE. UI/ИИ/исходы9 и F5 ещё впереди.
stage26-final/reviewed-validation.json. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-13.md).

## Баланс v0.9: оплаченный старт похода — 2026-11-29

[Контракт](BALANCE_V09.md): run9/checkpoint9, выбранный резерв/upkeep, стартовый
состав, полное восстановление перед боем, строгая связь checkpoint с ledger.
Import/roster37/start57/legacyTransitions191/deckExpedition524/profile93/Store56
PASS; 8-file review APPROVE. Battle builder/исходы/итоги/UI9 ещё впереди.
stage25-*-validation.json. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-12.md).

## Баланс v0.9: versioned план похода — 2026-11-29

[Контракт](BALANCE_V09.md): plan9/content9/DECK_V09, пятнадцать карт наград,
прежняя геометрия и боевые seeds; V1 по умолчанию сохранён.
Import/plan598/generator1055/Store56/deck expedition524 PASS; 4-file review
APPROVE. Run/profile/production-подключение ещё впереди.
stage24-plan-validation.json. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-11.md).

## Баланс v0.9: запись профиля и исходный backup — 2026-11-29

[Формат](SAVE_FORMAT_CURRENT.md): envelope9, явная подготовка миграции,
проверка исходника, неизменяемая точная копия и readback перед заменой main.
Import/Store56/legacy hub98/deck expedition524 PASS; 2-file review APPROVE.
Production UI ещё не включает9; пользовательский save не тронут.
stage23-readback-validation.json. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-10.md).

## Баланс v0.9: отдельный профиль хаба — 2026-11-29

[Контракт](BALANCE_V09.md): schema9 hub-only, чистая миграция с полным
source_profile, постоянные классовые наборы, найм/резерв/обновление/respec.
Import/profile93/gear90/operations79 и legacy hub98/party80/migration444/direct47
PASS; 6-file review APPROVE. Store/factory/UI ещё не подключены.
stage22-*-validation.json. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-9.md).

## Баланс v0.9: модели миграции героя и колоды — 2026-11-29

[Контракт](BALANCE_V09.md): сохранённый random_active, чистый reset,
перенос уровня/доли XP и архив старой записи, конверсия колоды без ReturnLife.
Import/hero444/deck27/direct47/rules310/legacyprogression287/hub98/deck7108
PASS; 6-file review APPROVE. Profile/Store/factory/UI ещё прежние.
stage21-*-validation.json. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-8.md).

## Баланс v0.9: 15 карт внешнего мага — 2026-11-29

[Контракт](BALANCE_V09.md): versioned каталог9, independent imbue, выбранный
LightStep, новые helpers, строгий режим графа и optional control admission.
Import/catalog75/cards542/edges290/optional372 PASS; 17-file review APPROVE.
Legacy models36/cards314/host114/return421/temp305/core9428 PASS; после
локальных admission fixes затронутые пути повторены. stage20-*-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-7.md).

## Баланс v0.9: неотъемлемые предметы и Удар щитом — 2026-11-29

[Контракт](BALANCE_V09.md): class gear, append-only slots, locks/codec,
shield-first, Bash от максимума настоящего щита. Import/catalog113/gear451/
edges179 PASS; 13-file review APPROVE. Core9428 и регрессии до локального
shield-reader fix PASS; затронутые пути повторены. stage19-*-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-6.md).

## Баланс v0.9: Размашистый удар и Залп — 2026-11-29

[Контракт](BALANCE_V09.md): две самостоятельные атаки с main1/CD2,
выбранные цели Volley не блокируют LOS, counter после серии. Исправлено
общее применение Raise6 на продолжениях обычных предметных серий9.
Import/rules22/series733/edges208/worker77/final core9428 и регрессии PASS;
11-file critical review APPROVE.
stage18-*-validation.json. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-5.md).

## Баланс v0.9: фиксированный Опутывающий выстрел — 2026-11-29

[Контракт](BALANCE_V09.md): RootShot main1/CD2, корни без armor gate,
создание optional control, guard дальности. Import/RootShot348/worker138/
critical96 PASS; 9-file review APPROVE. Core9428 и регрессии до локального
guard fix PASS; исправленный путь повторён. stage17-*-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-4.md).

## Баланс v0.9: Ослепление и Укрепление позиции — 2026-11-29

[Контракт](BALANCE_V09.md): class target layers, три gate реакций, снижение
воздействия и expiry до клеток. Import/model51/effects448/worker119/core9428
и регрессии PASS; critical27-file review APPROVE. stage16-*-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-3.md).

## Баланс v0.9: пять одиночных атакующих активок — 2026-11-29

[Контракт](BALANCE_V09.md): Crush/Throw/PoisonBlade/Long/PushShot, main/CD,
цепь и direct-HP яд. Import/attacks766/worker83/core9428 и регрессии PASS;
critical6-file review APPROVE. stage15-reviewed/regression-validation.json.
Архив передачи защищён от нормализации переводов строк Git отдельным правилом.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-2.md).

## Баланс v0.9: выбранные умения Мага — 2026-11-29

[Контракт](BALANCE_V09.md): Wet/Freeze/ArmorRestore, main/CD, guarded repair,
истинный snapshot/clone/worker. Import/support528/status135/worker83 PASS;
critical17-file review APPROVE. Регрессии/core9428 — до локальных review fixes,
исправленный путь повторён. stage14-reviewed/regression-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129.md).

## Баланс v0.9: личные классовые откаты и Огненная стрела — 2026-11-28

[Контракт](BALANCE_V09.md): один random, actor-owned CD и настоящий FireArrow
с HP-условием поджога. Import/FireArrow500/state82/core9428 и адресные регрессии
PASS; critical23-file review APPROVE. stage13-*-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-14.md).

## Баланс v0.9: классовые добавки и перемещение — 2026-11-28

[Контракт](BALANCE_V09.md): Rogue/Archer/Mage, actual movement history,
снимки/guards/clone. Import/passives552/core9428 и адресные регрессии PASS;
independent15-file review APPROVE. stage12-reviewed-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-13.md).

## Баланс v0.9: Выносливость и Рассекающий удар — 2026-11-28

[Контракт](BALANCE_V09.md): плоское +1 обычного восстановления, целый ремонт
без излишка, Cleave с HP-условием кровотечения. Import/fighter348/core9428,
адресная регрессия PASS; revised11-file review APPROVE.
Свидетельства stage11-*-validation.json в прежнем isolated report.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-12.md).

## Баланс v0.9: Пинок и Безопасный отход — 2026-11-28

[Контракт](BALANCE_V09.md): Пинок move2/once own serial, raw1/I3; отход
Разбойника — путь+2 один раз без main. Import/actions431 и адресная регрессия
PASS, независимое ревью APPROVE; stage10-reviewed-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-11.md).

## Баланс v0.9: временное движение — 2026-11-28

[Контракт](BALANCE_V09.md): отдельный временный остаток внутри общего,
расход первым и удаление только неиспользованной части на собственном end.
Import/temporary305/core9428 PASS, независимое ревью APPROVE. Реальные карты,
маршруты и snapshot/clone/live; regression и SHA — stage09-*-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-10.md).

## Баланс v0.9: атакующие реакции — 2026-11-28

[Контракт](BALANCE_V09.md): move2 за реакцию, физический A без дополнительных
эффектов, соседняя зона перехвата, общий бюджет с Прикрытием. Checked clone
сохраняет marker/order. Import/reactions388 PASS; независимое ревью APPROVE.
Legacy/worker область и хеши — stage08-*-validation.json в прежнем отчёте.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-9.md).

## Баланс v0.9: Прикрытие и контрольная фаза — 2026-11-28

[Контракт](BALANCE_V09.md): собственный срок/CD, move2 за поглощение3,
все защитники по ID перед щитом, проверка соседства на каждом попадании.
Модель32/runtime138/геометрия171 PASS: трассы IV дают HP0/2/5 и точные позиции.
Критическое ревью APPROVE; observers guard отделены от участников столкновения.
Область core/legacy и хеши — stage07-*-validation.json в прежнем отчёте.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-8.md).

## Баланс v0.9: слои магического щита и Поднять щиты — 2026-11-28

[Контракт](BALANCE_V09.md): отдельные слои5, бюджет6 на применение/серию,
expiry до клетки, guarded-prefix и полный snapshot/Thread. Production V1.
Новые suites77/152 PASS; независимое ревью APPROVE. Legacy/core область и
хеши — stage06-*-validation.json в test_reports/demo-70e508441424494bbbb426d1f22914e4.
UI headless mismatch не считается GPU-проверкой; ограничения в контракте.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-7.md).

## Баланс v0.9: порядок состояний и яд — 2026-11-28

[Контракт](BALANCE_V09.md): FIFO стаков, очередь тиков, целые burn/bleed/acid,
freeze preflight, snapshot/guard и сериализуемый callback prefix. Production V1.
Новые poison40/statuses134 и пространственная/HP регрессия PASS; финальное
ревью APPROVE. Core и legacy область/хеши — stage05-*-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4; границы описаны в контракте.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-6.md).

## Баланс v0.9: срыв, история Пут и цепь — 2026-11-28

[Контракт](BALANCE_V09.md): половина обычного резерва после срыва, guarded
наложение/снятие Пут, целая цепь−1, wall impact. Production остаётся V1.
Итоговые suites32/18/192/51/49 PASS, независимое исправленное ревью APPROVE.
Область core/legacy проверок и ранние отказы — в контракте и отчётах
 test_reports/demo-70e508441424494bbbb426d1f22914e4/stage04-*-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-5.md).

## Баланс v0.9: целочисленное попадание — 2026-11-28

[Контракт и границы](BALANCE_V09.md): planner подключён к штатному
исполнителю брони/HP; воздействие и новые защиты ещё не включены.
Новые suites27/21/19/51 PASS, legacy armor/fractional/reactions/events/workers
и core9428 PASS. Независимое ревью APPROVE для ограниченного пакета.
Свидетельства: test_reports/demo-70e508441424494bbbb426d1f22914e4/stage03-*-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-4.md).

## Очистка закреплённых тестовых копий — 2026-11-28

По явному разрешению U удалены52 старые закреплённые `demo-*/project`:
100798789939байт (93,88ГиБ),970443файла. Все5021соседних файла отчётов
сверены SHA256;25прочих project и interactive-cache сохранены.
[Локальный аудит](../test_reports/cleanup-20261128/README.md): inventory, plan,
result, hashes. До уборки папки проекта154,61ГиБ, расчёт остатка60,73ГиБ.
Причина роста —52keep=true; политика автоочистки не менялась.
Работа баланса продолжалась параллельно; её коммиты/dirty сохранены.
Для уборки Godot/full/core/F5 не запускались; проверены границы/ссылки/diff.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-3.md).

## Баланс v0.9: модель и восстановление — 2026-11-28

[Контракт](BALANCE_V09.md): принятые уточнения, прямые параметры/XP и
opt-in восстановление через очередь/снимки. Миграция и production-переход впереди.
Import/startup, recovery49, legacy balance32, schema593, isolation2112,
core9428 и piercing79 PASS; независимое ревью APPROVE.
Свидетельства: test_reports/demo-70e508441424494bbbb426d1f22914e4/final-validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-2.md).

## Исцеление: зелёная пелена — 2026-11-28

U перешёл к эффектам по одному, увеличил запрос до5 вариантов каждого провайдера.
[Статичный пакет](art/heal-veil-five-pairs-20261128/README.md): 5ImageGen готовы,
0/5PixelLab — GET balance подтвердил0; POST не отправлялись, задания сохранены.
Пелена с плюсиками, текущий Красный бастион как style reference, монтаж на снимке.
Выбор/арт-приёмка открыты, анимация и внедрение не выполнялись.
Base87d2a199; [прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128.md).

## Статичные боевые эффекты — 2026-11-27

По U подготовлены [72 концепта](art/battle-effects-static-20261127/README.md):
12 семейств, по3 ImageGen и PixelLab. Без анимаций и внедрения; показ на снимке2:1.
PNG/alpha/ID/побайтность, Python/JS и13 сравнений проверены; ограничения PL
отмечены в галерее. Три уточнения получили402 Remaining:0; повторов нет.
BrowserQA не выполнено из-за запрета file://; Godot/full/core/F5 не запускались.
Арт-приёмка и выбор открыты. Base02523729; отдельный пакет карт мага сохранён.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261127-2.md).

## Иллюстрации четырёх карт мага — 2026-11-27

По U подготовлены задания на20ImageGen+20PixelLab: щит, поднятие нежити,
заморозка, исцеление — по5 вариантов каждому провайдеру.
[Готово39/40](art/mage-card-art-five-pairs-20261127/README.md): ImageGen20,
PixelLab19; последнийH05 отказал402 `Insufficient resources. Remaining: 0`.
Расход PixelLab475 generations, ошибочный POST не повторялся. Сохранены raw,
промпты/receipts, HTML-галерея и4 сравнительных листа; H05 явно обозначен.
PNG/размеры/opaque/уникальность/побайтность копий проверены; листы осмотрены;
автономные скрипты прошли parse/сборку и независимое ревью. Игровой код
не изменён, Godot/full/core/F5 не запускались; выбор и внедрение не выполнены.
Base aeea510e84df; локальный commit, без push. Чужой battle-effects-static сохранён.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261127.md).

## Раскалённая выбранная вкладка хаба — 2026-11-26

По отзыву U убраны мечи в подписи «Поход»; выбор обозначает
[раскалённая металлическая пластина](art/hub-heated-tabs-20261126/README.md).
Отдельные selected/hover-selected ресурсы сохраняют жар после наведения;
холодные кнопки, контуры, шрифты и продавливание прежние. Import/startup PASS,
R04 100/0, dashboard 103/0; реальные кадры 1080p/1440p/4K и переключения осмотрены.
Первый прогон выявил ошибку нового теста hover после hide/show; исправлено
повторное движение курсора, финальный прогон и независимое review APPROVE.
Full/core, ручные F5/Editor/DPI и арт-приёмка U открыты. Base34009b7f, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126-7.md).

## Кованая фактура кнопок — 2026-11-26

По отзыву U [усилены материал и края металлических кнопок](art/hub-forged-metal-20261126/README.md).
После визуального саморевью равномерные процедурные отметки заменены ImageGen-
фактурой с фиксированной плотностью исходных пикселей. Контур/фаски рисуются
геометрией; hover/pressed, шрифты и размеры сохранены. Import/startup и адресные
states100/dashboard96 PASS; 1080p/1440p/4K и полные экраны осмотрены;
независимое review APPROVE. Full/core/F5/Editor/DPI и арт-приёмка открыты.
Base2ace0c25; локальный Conventional Commit, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126-6.md).

## Матовый металл и шрифты хаба — 2026-11-26

По отзыву U [кнопки R04 заменены геометрическим металлом](art/hub-metal-buttons-20261126/README.md),
сохранив hover/продавливание и hit area. №12 применён к кнопкам/заголовкам,
Play — к мелкому тексту. Карта/бой/карточные арты прежние. Добавлена реальная
проверка дробного canvas-scale1080p/1440p/4K. Import/startup и адресные hub
проверки PASS, независимое review APPROVE; выявленные заголовки BasePage/колоды
исправлены и перепроверены. Ручная F5/Editor/DPI и арт-приёмка открыты.
Base e6589ed7; локальный Conventional Commit без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126-5.md).

## R04 «Бордовая кожа» в хабе — 2026-11-26

По U [внедрены отдельные матовые кнопки/рамки](art/hub-r04-implementation-20261126/README.md),
hover/pressed и карточки с рисунком над текстом, уроном слева и текущим HP справа.
Штатный idle утверждённых обликов, тонкая рамка native drag; payload/операции прежние.
Тема изолирована от маршрута/боя: dashboard, BasePage и хабовая кнопка возврата.
Три цикла ревью с исправлениями размеров/подписей/состояний. Import/startup и
адресные hub suites PASS, runner37/37, independent code review APPROVE.
Кадры1024/1280/1920 и manifests сохранены в пакете. Full/core/F5/Editor/DPI и
окончательная арт-приёмка открыты; UI не меняет баланс или лимит команды.
Base d89d0e4; [прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126-4.md).
Локальный Conventional Commit, без push. Детальные результаты — у пакета.

## U02 в игре, полосы на прежнем месте — 2026-11-26

По U [внедрена обратимая проба U02](art/attack-target-marker-u02-20261126/README.md):
красноватое наземное кольцо, два меча справа от неизменных полос, N08 до врага.
Это мгновенное геометрическое намерение, точные последствия остаются у прежнего
click_attack с полным изолированным исполнением. Предварительный дорогой расчёт
всех атак и отдельная проекция движения удалены до итогового результата.
UI135/135, scale12/12, click152/152, movement latency93/93 и смежные camera/forecast/
HUD/style PASS; import/startup PASS, независимое review APPROVE. Hoverp95=2.65ms;
32бойца: capture20.3ms. Full/core/F5/Editor/DPI/арт-приёмка открыты.
Base568cf19; core/preview/queue/RNG/save/frozen и защищённые ассеты неизменны.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126-3.md); push нет.

## Уточнение: маркер атаки под врагом — 2026-11-26

Последнее U относится к концу дорожки движения под целью, не мышиному курсору.
[U01–U10](art/target-underfoot-attack-ten-20261126/README.md): два меча/кольца
в плоскости тайла, N08 до клетки врага.43PNG/1:1/цель×2/отдельный знак×3.
Штатный HUD закрывает эмблемы: только для сравнения полоски подняты на95px.
Эта проба UI не утверждена; выбор U и решение о совместимости остаются открытыми.
GPU render/PNG/alpha/границы/силуэты/ссылки PASS; independent review APPROVE
для концептов, без доказательства штатной читаемости. U05/U09 слабее.
Runtime/сцены/ассеты прежние; API0, full/core/F5/DPI/performance/hover/click не проверялись.
Base0f4cb82; [прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126-2.md); push нет.

## Два меча прямо на стрелке — 2026-11-26

По U [T01–T10](art/twin-swords-cursor-ten-20261126/README.md) показывают два
меча поверх обычного указателя в той же светлой заливке/тёмном контуре.
Нативные44PNG/1:1/×3/×4,10 прозрачных курсоров64×64; N08 до врага и утверждённые
модели сохранены. GPU render/alpha/границы/палитра/силуэты/ссылки PASS;
независимое visual review APPROVE. T05 похож на полосы, T04/T09 менее ясны,
T07/T08 близки к T01. Выбор U открыт, внедрения нет; API0.
Игровой код/сцены/ассеты прежние; full/core/F5/Editor/DPI/performance/hover/click
не проверялись. Начальныйbase8e447be, closeoutbase584d75 после параллельного хаба.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126-1.md); push нет.

## Все экраны хаба в стиле Б01 — 2026-11-26

По U [Б01–Б13](art/hub-all-screens-b01-20261126/README.md): исходный Б01 и12
новых экранов/состояний. 22 Imagegen PNG (12+10 правок), запросы/источники/SHA,
финалы и галерея сохранены. Внедрения нет, художественная приёмка U открыта.
PNG/референсы/превью/ссылки PASS; все финалы просмотрены ведущим,
независимое visual review APPROVE. HTML проверен статически; browser/Godot
не запускались. [Проверки](../test_reports/hub-all-screens-b01-20261126/validation.json).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126.md); push нет.

## Меч слева от обычного курсора: десять пар — 2026-11-25

По U [N01–N10 и PL01–PL10](art/sword-left-cursor-pairs-20261125/README.md)
сравнивают десять моих мечей и десять реальных PixelLab по тем же заданиям.
Стрелка одинакова во всех20; меч слева, N08 до врага, утверждённые модели.
104PNG/сырые provider SHA/alpha/границы/стрелка/ссылки PASS; isolated GPU render PASS.
Курсор на броне плохо читался: положение исправлено, повторное visual review APPROVE.
N03/N05 слабее; PL04/05 расходятся с брифами. Выбор U и интеграция открыты.
PixelLab10 generations,10 успешных запросов без повторов; исходники не ретушированы.
Runtime/сцены/игровые ассеты прежние; full/core/F5/DPI/performance/hover/click не проверялись.
Base12aea9b0; чужой hub-all-screens-b01-20261126 не включён, push нет.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-25.md).

## Десять форм атакующего курсора — 2026-11-25

По U меняется сам [мышиный курсор: C01–C10](art/attack-cursor-ten-20261125/README.md).
N08 до врага, утверждённые модели/масштаб и кольцо сохранены. Native GPU-макеты
в1:1/×3 и10 прозрачных PNG с точками наведения;43PNG/alpha/границы/ссылки PASS.
Независимое visual review APPROVE; слабая читаемость C03 и неоднозначность
оружейных/прицельных форм отмечены. Выбор остаётся U, внедрения нет.
Код/сцены/игровые ассеты не менялись; full/core/F5/DPI/performance/hover/click
не проверялись. Base685c2c10; новую серию не начинать автоматически.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-24.md).

## Уточнение: атака на курсоре мыши — 2026-11-25

U явно подтвердил: [линия до врага, иконка атаки у курсора](art/movement-attack-cursor-20261125/README.md).
Прежние10 вариантов размещали значок у остановки и не соответствовали намерению.
Исправлен один статичный native-пример на утверждённых моделях, без внедрения.
GPU/3PNG/ссылки и независимое визуальное ревью PASS. Игровой код/сцены/ассеты
не менялись; full/core/F5/DPI/performance/условие автоатаки не проверялись.
Base920cb055. Следующий шаг — отзыв U; runtime без поручения не начинать.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-23.md).

## Десять значков «подход → атака» — 2026-11-25

По U сначала нарисованы [A01–A10](art/movement-attack-marker-ten-20261125/README.md)
у конца текущего N08. Утверждённые модели, игровое кольцо, поле1:1 и детали×3.
Ровный демонстрационный DTO не заявляет исполнение подхода. Native GPU render,
33PNG/10 уникальных деталей/ссылки PASS; независимое visual review APPROVE
для сравнения. У некоторых вариантов отмечена слабая читаемость/неоднозначность.
Runtime/ассеты/механики не менялись; API0, full/core/F5/DPI/performance не запускались.
Выбор пользователя, проверка actual click-attack intent и интеграция открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-22.md).

## Дополнительная компоновка Похода Б01 — 2026-11-25

По U [Б01](art/hub-e01-alternate-20261125/README.md) показывает вертикальный
отряд, более узкие боковые панели и открытый центр с массивными рамками E01.
Один Imagegen вызов; PNG/source SHA/входы/размеры/превью/ссылки PASS.
Ведущий и независимый визуальный reviewer — APPROVE для концепта;
HTML проверен статически, browser/Godot не запускались. Внедрения нет,
новый вариант не принят. [Проверки](../test_reports/hub-e01-alternate-20261125/validation.json).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-21.md), без push.

## Все экраны хаба в стиле прежнего E01 — 2026-11-25

U отклонил thin-рамки и поручил нарисовать все экраны. [Серия H01–H13](art/hub-all-screens-e01-20261125/README.md)
показывает четыре текущих раздела хаба, найм/развитие/выбор героя, походные
маршрут/привал/возврат, награды и ошибку сохранения. Школы не возвращены.
23 Imagegen PNG (13+10 правок),13 выбранных финалов/превью,4 inline-подборки
и галерея. PNG/source SHA/входы/размеры/ссылки PASS; все13 просмотрены ведущим.
Независимая повторная проверка9 исправленных PNG — APPROVE по замечаниям.
HTML проверен статически; browser/Godot не запускались. Макеты/цифры/модели
иллюстративные, не runtime или финальная приёмка; код/игровые ассеты не менялись.
[Проверки](../test_reports/hub-all-screens-e01-20261125/validation.json).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-20.md), push нет.

## Немедленный маршрут с ограничением угрозой — 2026-11-25

По U устранено ожидание полного preview: [маршрут](art/movement-route-immediate-20261125/README.md)
делится в input из detached-карты текущего refresh, включая preparation lease.
Общие чистые core helpers сохраняют исполнение/перехват/транзит; полный прогноз
позже уточняет HP/смерть/предметы. Invalidation/discard не оставляют старый путь.
Import/startup, пути21/0, карта30/0, GPU latency93/0, move91/0, reactions57/0,
retreat105/0, preparation61/0, style59/0 и core9428/0 PASS; review APPROVE.
Медиана первого рисунка244,79→24,23мс; cold439,96→61,31мс; busy input p95=6,22мс.
Все6 разделений готовы в input,60 быстрых hover и кадры recovery проверены.
Аппаратный замер не заменяет стабильные60FPS, остальные suites/F5/Editor/DPI/приёмку U.
Text golden не повторялся; известные6 ошибок имён карт остаются историей base.
Base ca5b8ce6; поверх параллельного art-only aada2289. Чужой hub-all-screens не включён.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-19.md).

## E01: тонкие рамки и крупный текст — 2026-11-25

По U [E01-thin-v1](art/hub-e01-thin-frames-20261125/README.md) переносит лёгкую
отделку исходного референса на E01, сохраняя крупную типографику и интервалы.
Один Imagegen edit, два фактических входа; исходники/receipt/SHA/размеры и шесть
точных вырезок проверены. Ведущий и независимый визуальный reviewer — PASS
для концепта; фон/персонажи не объявляются попиксельно сохранёнными.
Сравнения проверены статически, browser/Godot не запускались. Код/сцены/игровые
ассеты не менялись; выбор U и внедрение открыты, push нет.
[Проверки](../test_reports/hub-e01-thin-frames-20261125/validation.json).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-18.md).

## Маршрут разделён с первого показа — 2026-11-25

По U [убран промежуточный золотой маршрут](art/movement-route-first-frame-20261125/README.md).
Первый рисунок берётся из точного DTO; pending/fallback скрыты, задержка60 мс
убрана. Worker/live-клик/core/RNG прежние. Import/startup PASS; GPU move91/0,
reactions57/0, retreat105/0, preparation61/0, current scene59/0; review APPROVE.
Text golden361/6: те же6 ошибки названий карт на base;10 movement совпадают.
Full/core/manual F5/Editor/DPI/performance и приёмка открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-17.md).

## Толчок на контакте атаки — 2026-11-25

U: цель начинает отталкивание при попадании, параллельно возврату атакующего.
Общие часы hit/balance/spatial сохраняют каждый after/сигнал и точный момент
публикации клетки; прикрытие сохраняется и очищается. Core/queue/preview/RNG/save
не изменены. [Пакет](art/push-contact-20261125/README.md): isolated import/startup,
10 GPU suites6687/0, независимое ревью APPROVE. Ручная F5/ощущение остаются у U;
full/core не запускались. Параллельные изменения маршрута не включены.
[Входной HANDOFF побайтно](CODEX_HANDOFF.history-20261125-15.md).
Параллельныйe5874d1 включил часть Board-helper и эту запись/HANDOFF; завершение
толчка отдельным коммитом поверх него, без переписывания истории.
[Промежуточный HANDOFF побайтно](CODEX_HANDOFF.history-20261125-16.md).

## Маршрут с остановкой и кольцом в плоскости тайла — 2026-11-25

По U [убрана смена пунктира и ромб](art/movement-route-threats-20261125/README.md).
Один стиль точек/кольца, точный INTERRUPTED split: префикс/остаток, стоп/цель,
обе клетки и причина в тексте. Preview, core, RNG, модели и live-клик прежние.
Import/startup, geometry50/0, move85/0, reactions57/0, retreat105/0,
camera127/0, GPU UI54/0 PASS; review APPROVE. Text golden361/6 имеет те же6
ошибок переименованных карт на base;10 movement-образцов совпадают.
1597 файлов сверены как base+патч; чужая незавершённая презентация исключена.
Full/core/manual F5/Editor/DPI/performance и арт-приёмка открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-14.md).

## Рунный читаемый №12 в боевых подписях — 2026-11-25

По U выбранный рисунок переведён в TTF:148 Unicode, единые цифры/русские/латинские
буквы и боевые знаки. Кегль24/20 и lifecycle/цвета/контакт прежние; HUD-шрифты
сохранены. [Пакет, происхождение и кадры](art/font-runic-integration-20261125/README.md).
Isolated import/startup +4 targeted PASS:722/2217/68/127 проверок без ошибок;
2163 runtime-файла совпали с проверенной копией. GPU75/100/140% просмотрены,
независимое ревью APPROVE. Full/core/F5/Editor/DPI и арт-приёмка движения открыты.
Новый API-запрос не делался, причина прежней нечёткости не объявлена устранённой.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-13.md).

## Любимый референс хаба: вариации и развитие — 2026-11-25

U назвал свой старый4-экранный лист предпочтительным и поручил по10 вариантов
обоим провайдерам плюс отдельное развитие. [Пакет](art/hub-user-reference-ten-pairs-20261125/README.md):
20 парных R-концептов и4 Imagegen E-экрана. Финальные R09/E04 используют V2,
первые сохранены;26 raw PNG,24 обзора/24 lossless-кропа. PixelLab10jobs/250generations.
Референс передан фактически; source SHA/decoded reference/промпты/jobs/usage/
crops/ссылки PASS. Все24 просмотрены ведущим, оговорки записаны у пакета.
HTML проверен статически; browser/Godot не запускались. Выбор новых вариантов
и приёмка открыты; исторические Школы/4 героя не утверждают механики.
Runtime/игровые ассеты не менялись, без push. [Проверки](../test_reports/hub-user-reference-ten-pairs-20261125/validation.json).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-12.md).

## Проба N08 + увеличенный ромб T04 — 2026-11-25

По U [включены точки N08 и T04](art/movement-route-trial-20261125/README.md),
по следующему уточнению ромб увеличен до125%. Presentation-only helper и
переключатель возврата; pending/forecast/prefix/clear и утверждённые модели прежние.
Isolated import/startup PASS, camera127/0, move80/0, final geometry34/0, GPU UI36/0;
ревью APPROVE. Новый UI-fixture исправлен; ошибки/кадры сохранены в отчётах.
1373 runtime-файла идентичны isolated-копии; проверены пять approved skin ID.
Full/core/F5/Editor/DPI/performance и художественная приёмка открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-11.md).

## Семь шрифтов на утверждённом поле — 2026-11-25

По U [примерены 04,05,06,19,13,11,12](art/font-selected-field-20261125/README.md)
на сохранённом GPU-снимке утверждённых моделей. 14 PNG при высоте14/20px,
два обзора и HTML с переключением/всплытием. Цифры — из верхнего ряда листов.
7 SHA PASS; вне текста RGBA точны, перекрытие9710 пикселей фигур равно0;
Python/JS syntax/ссылки PASS; независимое ревью APPROVE для статичных макетов.
Статичные макеты, без новых API/Godot/runtime/TTF; browser/F5/DPI/движение/
performance и финальная арт-приёмка не проверены. Выбор начертания/размера открыт.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-10.md).

## Маленькие наконечники N08 — 2026-11-25

U предпочёл native N08, поручив10 вариантов менее заметного и менее плоского
наконечника. [Пакет T01–T10](art/movement-arrow-tips-20261125/README.md)
сохраняет точки/маршрут/утверждённые модели; меняется только конец.
SHA/10 unique/SVG/34 links/Python/outside-RGBA PASS; независимое ревью APPROVE.
T02/T07 почти сливаются с полом; выбор открыт. Новых API-запросов0,
runtime не менялся. Godot/full/core/F5/DPI/performance не запускались.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-9.md).

## Стрелки08 и утверждённые модели — 2026-11-25

По замечанию U [галерея стрелок](art/movement-arrow-styles-20261125/README.md)
пересобрана с текущими игровыми моделями; N08/PL08 вынесены парой.
Оба варианта понравились U; внедрение/анимация не разрешены этим отзывом.
Original-reference персонажи/палитра/45 клипов отложены в ART_DIRECTION.
Изолированный GPU capture PASS,1367 runtime-файлов exact, штатные5 IDs/scales/facing,
фон/PNG composition/SVG/links/Python PASS;41 исходный PNG стрелок неизменен.
Новых генераций0; runtime не менялся. Full/core/F5/DPI/performance не проверялись.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-8.md).

## Двадцать начертаний PixelLab — 2026-11-25

По U [20 рисованных вариантов цифр/букв](art/font-twenty-pixellab-20261125/README.md)
сравниваются в HTML и при высоте14/20/24px. 22 исходных PNG, включая две
доработки07r/15r; первые07/15 сохранены. 22 jobs/550 generations по receipts.
PNG/размеры/SHA/задания/уникальность/usage и33 защищённых SHA PASS.
Python/JS syntax и mock429-resume/uncertain-no-retry PASS; визуальные замечания
встроены в карточки. Независимое финальное ревью — APPROVE для концептов;
отчёт в validation.md пакета.
Это концепты, не TTF; выбор/арт-приёмка и runtime-проба открыты.
Browser/Godot/full/core/F5/Editor/DPI/движение/performance не заявлены.
Игровые код/сцены/шрифты не менялись; локальный этап, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-7.md).

## Десять новых стилей хаба — 2026-11-25

По U [20 новых экранов](art/hub-ui-ten-new-styles-20261125/README.md):
10 Imagegen +10 PixelLab, разные материалы/типографика/композиция,
UI задуман независимо от сменяемой диорамы. Без старых image references.
20 PNG,20 обзоров,20 lossless-вырезок кнопок; PixelLab10jobs/250generations.
SHA/размеры/промпты/jobs/usage/crops/ссылки PASS, все20 просмотрены.
Независимое ревью Imagegen APPROVE как концептов; оговорки у пакета.
HTML проверен статически; browser/Godot не запускались. Runtime не менялся,
выбор/приёмка U и внедрение открыты. Локальный этап, без push.
[Проверки](../test_reports/hub-ui-ten-new-styles-20261125/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-6.md).

## Попадание и независимая анимация смерти — 2026-11-25

По U [исправлены задержки HP/цифр, блокировка на смерти и переход к телу](art/death-feedback-20261125/README.md).
Ранние vitals принадлежат подтверждённому попаданию, ordered after/журнал прежние;
смерть доигрывается отдельными часами на том же renderer. Полный HP Защитника
не вырезается собственной моделью. Исходный арт/core/preview/queue/RNG/save/frozen
не менялись.16 адресных GPU-наборов10983/0, Godot import/startup и Python37/37 PASS.
Настоящий H1/следующая команда/обычный _process, пиксели тела, lifecycle и
skip/cancel/x3 проверены; независимое ревью APPROVE. Full/core/ручная приёмка
не заявлены. Локальный commit, без push; параллельные арт-работы сохранены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-5.md).

## Десять стилей стрелки перемещения — 2026-11-25

По U [пакет сравнения](art/movement-arrow-styles-20261125/README.md):10 native
UI-макетов и10 выбранных PixelLab-правок на одном GPU-поле; отдельное исследование
Into the Breach по игровому GIF. Анимация описана как возможность, показ статичный.
PixelLab21 генерация с промежуточными пробами; исходники/receipts сохранены.
PNG composition/alpha/SVG/hash/links/Python PASS; два независимых визуальных
ревью APPROVE. Browser/Godot/full/core/F5/DPI/performance не запускались.
Выбор U открыт, runtime/игровые ассеты не менялись; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-4.md).

## Движение насыщенных персонажей на поле — 2026-11-25

По U [9 полевых анимационных сцен](art/original-reference-motion-field-20261125/README.md)
показывают5 фигур вместе: все45 клипов, по3 варианта ожидания/смерти/способности.
297 реальных GPU кадров,9 lossless WebP/9 GIF и HTML. Исходные1485 PNG,
тайминги/масштаб/опоры сохранены; вне фигур поле не меняется.
273715200 RGBA пикселей exact,1366 runtime-файлов копии совпали,
state/RNG/counters/revision прежние. WebP RGB/timing и GIF timing PASS.
Временный z_index1 сохраняет видимость длинных эффектов поверх пола.
Все9 filmstrip просмотрены; независимое ревью GPU APPROVE.
HTML syntax/Node VM PASS, независимое ревью APPROVE. Browser QA не выполнен:
file:// запрещён политикой, обхода нет. Full/core/F5/Editor/DPI/performance
не заявлены.13 прежних арт-замечаний остаются, выбор/приёмка открыты.
Генераций/внедрения нет. Локальный этап, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-3.md).

## Насыщенная палитра нижнего ряда и анимаций — 2026-11-25

По U [пять моделей и45 клипов](art/original-reference-saturated-20261125/README.md)
получили выбранное насыщенное направление цвета с сохранением деталей.
Единый RGB LUT38 967→38 967 без слияния цветов;1490 PNG проверены по каждому
пикселю, alpha/геометрия/nearblack/кадры/тайминги/источники сохранены.
Верхний ряд и фон листа точны вне пяти масок. Повтор LUT+12PNG byte-exact.
GPU: прежние поле/посадка/масштаб0.6,22 500 RGB точны, state/RNG неизменны.
Галерея сравнивает обе палитры в одной фазе движения;45 GIF/тайминги PASS.
Конвертер/скрипты и Node VM проверки PASS; реальный browser QA не выполнен,
full/core/F5/Editor/DPI/performance и окончательная арт-приёмка не закрыты.
Независимое ревью конвертации и галереи — APPROVE.
Новых генераций/внедрения нет;13 прежних замечаний PixelLab сохранены.
Локальный этап, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-2.md).

## Нижний ряд на поле и 45 анимаций — 2026-11-25

[Настоящий GPU-кадр](art/original-reference-field-20261124/README.md):
пять исходных фигур, камера100%, масштаб0.6 как проба; 1366 runtime-файлов
копии совпали, state/RNG/counters/revision неизменны,22500 RGB пикселей точны,
изменений вне холстов нет. Ранний Imagegen-монтаж сохранён отдельно.
[PixelLab](art/original-reference-animation-20261124/README.md):45/45 jobs,
1485 raw PNG побайтно,45 GIF/тайминги; JS/VM/status cases PASS,
независимое ревью APPROVE. 13 заметок отмечают реальные отклонения рисунка.
Browser file:// был запрещён политикой, обход не использован; full/core/F5/
Editor/DPI/performance не проверялись. Новые модели/анимации не внедрены.
U отметил пастельность; отдельная насыщенная цветовая проба ещё не принята,
анимации используют прежнюю палитру. Следующее — отзыв U, не автоинтеграция.
Локальный этап, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125.md).

## Чёрные глаза текущих обликов — 2026-11-25

По U убрана склера у Серебряной лучницы и «Щита дозора» во всех выбранных
кадрах; «Седой бастион» проверен, тёмные глаза/серая бровь сохранены.
[Пакет](art/black-eyes-20261124/README.md): точечные копии в памяти,
неизменные PNG/alpha/геометрия/тайминг. Импорт и5 целевых наборов PASS,
детерминированная сборка/исходники PASS, независимое ревью APPROVE.
Full/core/F5/Editor/DPI/performance и художественная приёмка не закрыты.
Новые модели/анимации отдельно, без внедрения; их серия ещё выполняется.
Локальный commit, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-11.md).

## Компактнее лучница и разбойник — 2026-11-24

По U сделан [лист V2](art/original-reference-characters-20261124/README.md#v2-чуть-короче-лучница-и-разбойник)
с небольшой коррекцией пропорций. Нижний ряд — ориентир U для боя,
верхний для крупного показа; хаб не решён. Внедрения нет, приёмка открыта.
Просмотр рисунка, точная копия PNG/архив, diff; Godot не запускался.
Без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-10.md).

## Персонажи по первоначальному референсу — 2026-11-24

По U подготовлен [Imagegen-лист пяти классов](art/original-reference-characters-20261124/README.md),
без внедрения. Исходник и промпт сохранены; визуальный просмотр выполнен.
Godot/игровой масштаб/анимации не проверялись; приёмка U открыта.
Локальный этап, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-9.md).

## Одна модель костей независимо от количества — 2026-11-24

По уточнению U кости рисуются одной PL51 на клетке, без изменения64×64/якоря.
Hover-счётчик сохраняет реальное число записей; fresh/core прежние.
[Кадры на поле](art/single-bones-pile-20261124/README.md),
[отчёт](../test_reports/single-bones-pile-20261124/REPORT.md).
Isolated reimport/startup +counter81/0, fresh201/0, environment56/0 PASS.
2194 runtime/test файлов exact;1041/1041 пикселей PL51 exact.
Независимое code/visual review APPROVE. Full/core/F5/DPI/performance не заявлены.
Локальный этап, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-8.md).

## Счётчик останков только при наведении — 2026-11-24

По U внедрён выбранный hover-индикатор: corpse16×16 и гладкая цифра справа
внизу тайла, общее число всех fresh+bones из показанного DTO. Старое постоянное
число удалено; исходные рисунки/механики останков прежние.
[Реальные3 тела и кости на поле](art/remains-hover-count-integration-20261124/README.md),
[отчёт](../test_reports/remains-hover-count-integration-20261124/REPORT.md).
Fresh import/startup+4 suites PASS:71/0,201/0,120/0,56/0; launcher37/0.
2194 runtime/test файлов exact,64/64 icon pixels exact в6 GPU кадрах.
Code/visual review APPROVE; full/core/F5/DPI/performance не заявлены.
Локальный этап, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-7.md).

## PL51 и последние кадры свежих тел — 2026-11-24

По U внедрён PL51 native64×64 NEAREST; fresh удерживает конец собственного
клипа смерти, затем3 полных раунда→кости, нежить сразу bones. Core/schema прежние.
[Пакет/кадры](art/pl51-remains-integration-20261124/README.md),
[отчёт](../test_reports/pl51-remains-integration-20261124/REPORT.md).
Fresh import/startup+16 targeted suites PASS, новый GPU201/0, launcher37/0;
2190 runtime/test файлов exact,1041/1041 opaque пикселей обеих проекций exact.
Code/test/visual review APPROVE; full/core/F5/DPI/performance не заявлены.
Следующее уточнение — счётчик только при наведении; [эскиз](art/remains-count-hover-concept-20261124/README.md)
пока не реализация. Локальный этап, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-6.md).

## PL51–PL55 крупно и возле воина — 2026-11-24

По уточнению U показаны [пять существующих вариантов](art/bones-pl51-pl55-comparison-20261124/README.md)
по отдельности ×8 NEAREST и возле воина на настоящем поле при камере100%.
Запрос G45/PL55 заменён PL51–PL55. Новых генераций/изменений исходников нет.
5×4096 RGBA-блоков увеличения exact; GPU5 safe cells, state/RNG unchanged,
5212/5212 nativePL opaque pixels exact. Snapshot parity и независимый review PASS.
Повторный import/full/core/F5/Editor/DPI/performance не запускались.
Выбор открыт; lifecycle/боевые ресурсы не менялись. Локальный этап, без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261124-5.md).

## Останки носителя, дух и возвращение — 2026-11-24

По U реализован [HOST_POSSESSION_V1](HOST_POSSESSION_V1.md): смерть сохраняет
привязку; живой возврат4маны/12HP и поднятие2маны; очистка эффектов/pending,
повторные поднятия, PLAYER-контроль поднятого врагом носителя, обычное поражение
при гибели постоянного отряда. Перевыбор после боя использует save/retry.
[Пакет/кадры](art/mage-return-implementation-20261124/README.md),
[отчёт](../test_reports/mage-return-implementation-20261124/REPORT.md).
Fresh import/startup+28 suites+core31PASS/0; core9428/0;6GPU suites PASS,
Python launcher37/0, независимые core/docs APPROVE. Full до изменения:
209PASS/19FAIL/2TIMEOUT; финальный full и ручные F5/DPI/performance не заявлены.
Баланс, арт духа и пользовательская приёмка открыты. По явному поручению U
в публикацию входят все накопленные локальные коммиты и прежние меню/референсы;
33 исходных файла сохранены по SHA-256, их включение оформлено отдельно.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-4.md).

## Компактные рамки и декор хаба — 2026-11-24

По U на основе D01/D03 созданы [ещё5 Imagegen +5 PixelLab](art/hub-buttons-compact-dungeon-five-pairs-20261124/README.md).
Тоньше рамы, меньше декор, матовое дерево и признаки данжей сохранены.
Обе базы переданы каждой паре;10 PNG,30 lossless-деталей,10 обзоров.
PixelLab5jobs/125generations; PNG/SHA/prompts/refs/ссылки/crops PASS.
G review APPROVE как концептов. Все10 просмотрены; HTML проверен статически.
Browser/Godot не запускались, внедрения нет; выбор/приёмка U открыты.
Отклонения PL-C01/C02/C04/C05 перечислены в README, без reroll.
[Проверки](../test_reports/hub-buttons-compact-dungeon-five-pairs-20261124/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-3.md).

## Двадцать кучек с рёбрами и слабым черепом — 2026-11-24

По U подготовлены [G41–G50/PL49–PL58](art/bones-ribs-skull-twenty-20261124/README.md),
листы и примерка всех20 на настоящем поле.12 Imagegen вызовов,1PLjob/10generations.
Череп без лица, заметность различается; частьPL ярче задания, часть темновата.
20 RGBA/уникальность/alpha/источники/protected33 PASS. GPU camera100%, PLnative64,
G уменьшены при показе;20 safe cells, state/RNG unchanged,10353/10353 PLpixels.
Isolated runtime сверен с base f7c2f79a с явным CRLF/main_menu исключением;
чужие live core-правки не копировались. Parse/GPU и независимый review PASS.
Fresh import/full/core/F5/Editor/DPI/performance не запускались.
Выбор/приёмка U открыты, lifecycle и runtime этой задачей не менялись.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-2.md).

## Атрибутика данжей в кнопках хаба — 2026-11-24

По U подготовлены [5 Imagegen +5 PixelLab](art/hub-buttons-dungeon-five-pairs-20261123/README.md):
врата/ключи, своды/факелы, снаряжение, механизмы ловушек, склеп. Деревянные
лица кнопок и матовость сохранены;10 PNG,30 lossless-деталей,10 обзоров.
PixelLab5jobs/125generations. PNG/SHA/prompts/ссылки/crops PASS;
G review APPROVE для выбора. Все10 просмотрены; HTML проверен статически.
Browser/Godot не запускались, runtime не менялся; выбор/приёмка U открыты.
[Проверки](../test_reports/hub-buttons-dungeon-five-pairs-20261123/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124.md).

## Новые двадцать костяных кучек на поле — 2026-11-23

По U показаны [все G31–G40/PL39–PL48 рядом с персонажами](art/bones-field-next-20261123/README.md).
GPU BattleDemoBoard8×8, камера100%, tile128×64; PL native64×64/NEAREST1×,
G уменьшены при отрисовке до60×32. Это примерка, без подключения lifecycle.
[Проверки](art/bones-field-next-20261123/verification.json):20 safe unique cells/0fail,
state/RNG parity,8980/8980 PL pixels, crop1:1,1685 runtime hashes/protected33 PASS;
независимый review APPROVE. Использована импортированная isolated-копия;
свежий import/full/core/F5/DPI/performance не запускались. Выбор U открыт.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-28.md).

## «Поднять мертвеца» — 2026-11-23

U принял [концепт карты и параметры нежити](DESIGN_DIRECTION.md#mage-raise-dead-card-20261123).
Только документы; баланс проверить в игре позже. Прежнее поднятие/каталог,
две карты носителя и save/schema не изменены. Лимит новой карты остаётся Q.
[Проверки](../test_reports/mage-raise-dead-concept-20261123/validation.json);
[прежняя передача побайтно](CODEX_HANDOFF.history-20261123-27.md).

## Ещё пять пар деревянных кнопок хаба — 2026-11-23

По U сделаны [5 Imagegen и 5 PixelLab экранов](art/hub-buttons-wood-five-pairs-20261123/README.md):
ясень, дуб, резной орех, дерево с тканью, старые доски. Матовые деревянные
лица кнопок и рамки;30 lossless-деталей. PixelLab5jobs/125generations.
PNG/SHA/prompts/расход/ссылки/crops PASS; независимый G review APPROVE.
Все10 просмотрены; HTML проверен статически, browser/Godot не запускались.
Runtime не менялся; выбор/приёмка U открыты.
[Проверки](../test_reports/hub-buttons-wood-five-pairs-20261123/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-26.md).

## Ещё двадцать костяных кучек — 2026-11-23

По U созданы [G31–G40 и PL39–PL48](art/bones-twenty-next-20261123/README.md).
G:10 новых +1 коррекция ореола; PL:30generations/12POST, две первые партии
отклонены. Итоговые PL из fragment-redesign без референса; номера в selection.json.
Исходники/промпты/receipts сохранены, новые варианты не внедрены и не приняты.
[Проверки](art/bones-twenty-next-20261123/verification.json):20RGBA/alpha/уникальность/
точные G-копии/protected33 PASS; независимый review APPROVE для выбора.
У части длинные кости, пятно PL больше задания. G — уменьшенные концепты,
PL — native64×64; новые на поле не примерялись. Godot/full/core/F5/DPI не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-25.md).

## «Возвращение к жизни» — 2026-11-23

U принял [концепт карты](DESIGN_DIRECTION.md#mage-return-to-life-card-20261123):
4 маны,12 HP, до1 клетки, только свежий труп, без отдельного лимита воскрешений.
Каждый розыгрыш расходует карту/ману. Только документы, без добавления в runtime
или изменения прежних карт/save. Допуски и оставшиеся Q — у владельца.
[Проверки](../test_reports/mage-return-to-life-concept-20261123/validation.json);
[прежняя передача побайтно](CODEX_HANDOFF.history-20261123-24.md).

## Матовые деревянные кнопки хаба — 2026-11-23

По U сделана [новая пара Imagegen/PixelLab](art/hub-buttons-matte-wood-20261123/README.md):
деревянная подложка кнопок и меньше глянца. Один brief, два полных экрана,
восемь lossless-деталей; PixelLab25generations. Runtime не менялся, приёмка U открыта.
PNG/размеры/SHA/ссылки/provenance/crops PASS; G visual review APPROVE.
Godot/F5/DPI/performance и браузерный preview не запускались.
[Проверки](../test_reports/hub-buttons-matte-wood-20261123/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-23.md).

## Полоски двух соседних персонажей — 2026-11-23

По U сняты [три состояния воина и троглодита](art/adjacent-unit-bars-20261123/README.md)
на соседних клетках: без выбора, выбран воин, наведение атаки. Камера100/75%,
монтаж NEAREST2×; hover не выбирает цель. Runtime не менялся.
[Проверка](art/adjacent-unit-bars-20261123/verification.json):6 GPU кадров/0 отказов,
core/RNG parity,1685 runtime hashes, native crops/монтаж pixel-exact PASS;
независимый review APPROVE. Свежий import/full/core/F5/DPI/performance не запускались.
Пара постановочная без сильного перекрытия HUD/моделей; визуальная приёмка открыта.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-22.md).

## HP, очистка эффектов и пределы духа — 2026-11-23

U [уточнил концепт](DESIGN_DIRECTION.md#mage-corpse-anchor-20261123): HP задаёт
заклинание; смерть снимает эффекты погибшего, возвращение снимает эффекты трупа.
Дух без HP/блокировки клетки/обычных воздействий, может только кастовать;
при гибели отряда исчезает и не предотвращает поражение. Только документы.
[Проверки](../test_reports/mage-death-cleanse-concept-20261123/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-21.md).

## Десять стилей кнопок хаба — 2026-11-23

По U подготовлены [10 Imagegen и те же10 PixelLab экранов](art/hub-buttons-ten-styles-20261123/README.md).
Материалы, форма, рамки и иконки сравниваются при общей структуре «Похода».
PNG/промпты/usage сохранены; PixelLab250generations. Выбор U открыт,
runtime/темы/ассеты не менялись. Независимый визуальный review Imagegen APPROVE;
20PNG/размеры/SHA/ссылки/JS syntax PASS. Browser file:// отклонён политикой,
Godot/full/core/F5/DPI/performance не запускались.
[Проверки](../test_reports/hub-buttons-design-20261123/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-20.md).

## Счётчики статусов и полосы над тайлами — 2026-11-23

[Пакет](art/status-icons-vitals-order-20261123/README.md): иконки18px, Play Bold AA
только у статусов; полосы над землёй, обычные маскируются границами моделей,
selected снимает маску. Наведение атаки не считается выбором. Локальный z0
отклонён U: тайлы срезали полосы; итог переснят и проверен по пикселям.
[Отчёт](art/status-icons-vitals-order-20261123/verification.json): import/startup,
4 адресных suites, поле/state/RNG parity PASS; review APPROVE. Foundation2 отказа
совпадают с baseline6566f055. Full/core/F5/DPI/performance и приёмка не закрыты.
Кости остаются примеркой124d0d81; выбор и последний кадр свежего трупа открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-19.md).

## Книга заклинаний и сборка колоды — 2026-11-23

В существующей «Колоде» реализованы книга с разделом «Общие», восемь карт на
развороте, список состава справа, click/drag add и удаление копии кликом строки.
Один черновик с прежним редактором, save/cancel/retry сохранены; школы/core/save
не менялись. [Контракт](HUB_SCENES_V1.md#отдельная-колода--2026-10-24),
[кадры и границы](art/mage-spellbook-ui-20261123/README.md),
[проверки](../test_reports/mage-spellbook-ui-20261123/final-checks.json):
import/startup +6 UI suites PASS, hub_deck5869/0; review APPROVE.
Финальная копия baseline2ea6374f + собственный срез исключает незавершённый
параллельный боевой UI. Full/core/ручные F5/Editor/DPI/performance/баланс не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-18.md).

## Дух и возвращение носителя — 2026-11-23

U [уточнил концепт](DESIGN_DIRECTION.md#mage-corpse-anchor-20261123): обычные сроки
усилений, пропуск неприменимого, разложение/поедание тела снова разрешены.
Кости поднимаются; без останков — неподвижный кастующий дух на месте гибели.
Первый ход возвращённого — следующий ход своей команды. Живое воскрешение
сохраняет бойца после боя; нежить с параметрами заклинания окончательно погибает.
Только документы; runtime/баланс/save не изменены.
[Проверки](../test_reports/mage-spirit-revival-concept-20261123/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-17.md).

## Книга заклинаний по школам мага — 2026-11-23

U выбрал [концепт редактора](DESIGN_DIRECTION.md#mage-deck-spellbook-ui-20261123):
книга с разделами школ мага-игрока и «Общие», колода справа, добавление
нажатием/перетаскиванием. Школы/распределение карт и детали интерфейса открыты;
действующие правила колоды и единый черновик сохранены. Runtime не изменён.
[Проверки](../test_reports/mage-deck-spellbook-concept-20261123/validation.json):
diff/ссылки/архив/размеры/33 защищённых файла; Godot и игровые gates не запускались.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-16.md).

## Двадцать вариантов костей на настоящем поле — 2026-11-23

По U сначала [PL29/PL34 рядом с воином, затем все 20](art/bones-field-comparison-20261123/README.md).
Настоящая BattleDemoBoard, камера 100%, PL без ресайза, G уменьшены для примерки.
Изолированный import/GPU capture PASS, неизменность state/RNG, точный RGB всех
непрозрачных пикселей десяти PL; независимое review APPROVE. Runtime останков
не менялся, выбор открыт. Следующая UI-задача выделена отдельно.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-15.md);
[промежуточный снимок до параллельного документационного коммита](CODEX_HANDOFF.history-20261123-13.md).

## Защищённый труп носителя — 2026-11-23

U [уточнил концепт](DESIGN_DIRECTION.md#mage-corpse-anchor-20261123): труп носителя
не разлагается, его нельзя съесть/уничтожить; действия с останками — только
воскрешение или поднятие нежитью. Карты/усиления на труп сохраняются.
Только документы; существующие старение, каннибализм и host_defeat не изменены.
[Проверки](../test_reports/mage-host-remains-concept-20261123/validation.json);
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-14.md).

## Привязка магии к трупу и поднятому носителю — 2026-11-23

U [заменил прежний исход гибели носителя](DESIGN_DIRECTION.md#mage-corpse-anchor-20261123):
бой продолжается, карты привязаны к трупу/поднятому; поднятие врагом даёт игроку
контроль до конца боя. Усиления можно заранее наложить на труп; новый выбор
после боя нужен только при гибели/поднятии. Только концепт, без реализации.
Старый host_defeat и текущие правила поднятия в коде не изменены; оставшиеся Q у владельца.
[Проверки документации](../test_reports/mage-corpse-anchor-concept-20261123/validation.json);
игровые проверки не запускались. [Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-12.md).

## Ещё двадцать костяных кучек и новое решение о свежих телах — 2026-11-23

По U подготовлены [G21–G30 / PL29–PL38](art/bones-twenty-more-20261123/README.md)
для выбора; две независимые серии. PixelLab после первой партии получил одну
корректировку на короткие разные обломки. Исходники/расходы/проверки — в пакете.
U отменил универсальный свежий PL-F3: свежий труп должен быть последним кадром
смерти персонажа. Решение/отличие от текущего кода — ENVIRONMENT_D5.
Код/игровые ресурсы не менялись, Godot не запускался; выбор/внедрение открыты.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-11.md).

## Раздел «Маг» и огонёк от прокачки — 2026-11-23

По U принят [целевой концепт](DESIGN_DIRECTION.md#mage-section-progression-flame-20261123):
«Маг» → «Развитие»/«Колода», настройка мага в развитии, вид огонька от прокачки;
ручной контроль только для тестов. Прежняя свободная косметическая настройка
заменена в целевом дизайне. Текущие UI/controls/save/schema не менялись.
[Проверки документации](../test_reports/mage-section-progression-flame-concept-20261123/validation.json);
игровые проверки не запускались; параметры прогрессии/огня и приёмка открыты.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-10.md).

## Десять своих и десять PixelLab: костяные кучки — 2026-11-23

U возобновил поиск после остановки: [G11–G20 и PL19–PL28](art/bones-twenty-exploration-20261123/README.md),
две независимые серии; поиск готовых решений с проверкой авторских страниц/превью.
20 финальных PNG, PL 64×64/до 8 цветов, 44 прежних PNG побайтно сохранены.
Art review APPROVE для поискового показа с оговорками о похожести на щебень;
G — крупные растровые концепты с мягкой alpha, не готовые игровые спрайты.
Кадр BoundWorlds без головы — отдельное сравнение CC-BY 4.0 с атрибуцией.
Выбор/внедрение открыты, игровой код не менялся, Godot не запускался.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-9.md).

## Тёмная обводка огонька носителя — 2026-11-23

По U добавлен контур языка пламени в HostGlowAppearance; исходники/анимация
и игровые правила не менялись. [Снимки/проверки](art/host-flame-outline-20261123/README.md).
Import/startup/GPU host_ui44/0 и host_glow1036/0 PASS; review APPROVE.
Core/full/ручная приёмка/DPI/performance/баланс не повторялись, приёмка вида открыта.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-8.md).

## Более мелкие отдельные кости — 2026-11-23

По уточнению U переработаны [G6–G10 и PL14–PL18](art/small-bone-heaps-20261123/README.md):
меньше сами обломки, общий низкий силуэт примерно прежний. PL адаптирует новые G.
10PNG/RGBA/alpha проверены,17 прежнихPNG неизменны; art review для показа.
Выбор/внедрение открыты, runtime не менялся, Godot не запускался.
[Предыдущий HANDOFF побайтно](CODEX_HANDOFF.history-20261123-7.md).

## Разные кости внутри одной кучки — 2026-11-23

U уточнил предыдущий поиск: разными должны быть формы костей внутри каждой
кучки. [Пять G и пять PixelLab](art/mixed-bone-heaps-five-20261123/README.md)
для выбора, без внедрения; PL native64, G крупные концепты с ограничениями alpha.
10 финальныхPNG проверены,35 прежнихPNG неизменны; art review для показа.
Godot не запускался. Выбор U и прежнее внедрение пары/показ на поле открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-6.md).

## Носитель, две карты и окно вселения — 2026-11-23

По U реализован [HOST_POSSESSION_V1](HOST_POSSESSION_V1.md): явный выбор носителя,
две карты, исход после очереди и сохранение вещей/добычи у выживших.
[Игровые снимки и проверки](art/host-possession-runtime-20261123/README.md),
[PixelLab-огонёк и капюшон10](art/mage-host-flame-pixellab-20261122/README.md).
Import/core/targeted GPU PASS, независимое ревью APPROVE; full не зелёный:
12 отказов закрыты,18 воспроизведены на чистой базе. Ручная/художественная
приёмка и баланс открыты; старые nested save формы не мигрируются.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-5.md).

## Пять разных кучек костей перед внедрением — 2026-11-23

После выбора свежегоPL3 U запросил ещё5 костяных кучек и явный показ для выбора.
[PL4–PL8](art/bones-five-20261123/README.md), без высокой черепоподобной пластины;
5PNG64²/alpha/SHA и art review PASS для показа. Все15 прежнихPNG сохранены.
Интеграция и поле ждут отбора U; игровой код не изменён, Godot не запускался.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-4.md).

## Свежие кучки PixelLab: больше мяса — 2026-11-23

U предпочёл PixelLab и попросил немного увеличить мясные участки свежих.
[Три правки и сравнение](art/battle-remains-meat-v2-20261123/README.md),3PNG64²,
расход3generations; прежние12 PNG/сухие кости побайтно сохранены.
Независимое art review APPROVE для показа; приёмка U/игровой масштаб открыты.
Без внедрения. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261123-3.md).

## Собственное тело и личность мага — 2026-11-23

По U принят [маг за столом в хабе](DESIGN_DIRECTION.md#mage-identity-hub-20261123):
тело остаётся в хабе, сознание вселяется в носителя; имя/облик/огонёк сохраняются
за магом. В плане хаба — ссылка на владельца. Только концепт, без реализации;
финальный арт/UI/личная панель/ритуал открыты, карты/потери не менялись.
[Проверки документации](../test_reports/mage-identity-hub-concept-20261123/validation.json);
игровые проверки не запускались, параллельная реализация/арт не включены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123-2.md).

## Универсальные свежие останки и голые кости — 2026-11-23

U уточнил общий маркер для человека/монстра: свежие кости с мясом, затем голые.
[По3 пары imagegen и PixelLab](art/battle-remains-variants-20261122/README.md),
12 PNG и два листа сравнения; без внедрения. PNG/alpha/хеши проверены,
независимое art review APPROVE для показа. Выбор U и игровой масштаб открыты.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261123.md).

## Гибель носителя, разрыв связи и возвращение — 2026-11-22

По U принят [вариант подачи исхода](DESIGN_DIRECTION.md#mage-possession-defeat-presentation-20261122):
завершение последствий удара, разрыв связи, итоги с погибшими/выжившими,
возврат в хаб и выбор нового носителя. Условленный отход — объяснение возврата,
без отдельного игрового этапа побега. Только концепт; runtime/потери/карты не менялись.
[Проверки документации](../test_reports/mage-host-defeat-presentation-concept-20261122/validation.json);
игровые проверки не запускались, параллельная реализация/арт не включены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261122-10.md).

## Носитель в бою и обозначения карт — 2026-11-22

По U принят [вариант боевого интерфейса](DESIGN_DIRECTION.md#mage-possession-battle-ui-20261122):
постоянный знак/портрет носителя, метки «Носителю»/«От носителя», подсветка
целей и предупреждение о гибели по актуальному прогнозу. Только концепт;
игровой код/правила этим этапом не менялись, приёмка и баланс открыты.
[Проверки документации](../test_reports/mage-host-battle-ui-concept-20261122/validation.json);
Godot/игровые проверки не запускались, параллельный runtime не включён.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261122-9.md).

## С2: анимация смерти прямо на поле — 2026-11-22

По U записан полный C2 через настоящий death receipt на тестовой доске:
падение, неподвижная опора тени, затем штатный fresh corpse.
[GIF/WebP/замеры](art/troglodyte-c2-live-20261122/README.md),33 source frames0–32,
Godot import/GPU capture PASS,0 ошибок. Gameplay/арт не изменены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261122-8.md).

## Троглодит: смерть С2 и опора на плитке — 2026-11-22

По уточнению U подключена исходная С2; якорь опущен, тень расширена под лапами.
Размер и пиксели прежние. [Кадры/проверки](art/troglodyte-grounding-c2-20261122/README.md):
чистая база7b98b01c + только этот срез; import/startup и4 визуальные suites PASS,
независимое ревью APPROVE. Параллельные правки карт носителя не включены.
[Перед правкой HANDOFF — точный архив](CODEX_HANDOFF.history-20261122-7.md).

## Выбор носителя в подготовке и огонёк мага — 2026-11-22

По U принят [вариант интерфейса](DESIGN_DIRECTION.md#mage-possession-preparation-20261122):
выбор/отметка носителя, явное последствие гибели, сохранение косметики за магом.
Правила выбора между забегами и при изменении состава записаны у владельца;
план хаба обновлён ссылкой. Только документация, без реализации.
[Проверки](../test_reports/mage-host-preparation-concept-20261122/validation.json):
diff/ссылки/архив/размеры и33 защищённых файла; игровые проверки не повторены.
Параллельные runtime и арт не включены; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261122-6.md).

## Прирученный троглодит и три полных раунда свежести — 2026-11-22

По U добавлен противник с выбранным K1-артом, О3/О2/С1 и новым PixelLab Р2-рёвом,
двумя способностями и простым BT. [Контракт](TAMED_TROGLODYTE_V1.md),
[внедрение/кадры/проверки](art/tamed-troglodyte-integration-20261122/README.md).
Живые оставляют свежие тела на3 полных раунда, нежить — кости;
правило и исключения — ENVIRONMENT_D5. Core9428/0 и адресные проверки PASS,
независимое ревью APPROVE. Ручной баланс/DPI/performance и приёмка Р2 открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261122-5.md).

## Выбраны «Лёгкий шаг» и «Связующая нить» — 2026-11-22

По U в [концепте](DESIGN_DIRECTION.md#mage-possession-20261115) записаны
две карты со стартовыми ценами/эффектами/ограничениями. Баланс ещё не проверен
в игре; реализации и изменений текущего каталога нет. Остальные карты/потери Q.
[Проверки документации](../test_reports/mage-selected-cards-concept-20261122/validation.json):
diff/ссылки/архив/размеры и33 защищённых файла. Игровые проверки не повторялись;
параллельный пакет троглодита/трупов не включён, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261122-4.md).

## Полоска брони только при наличии запаса или штатной ёмкости — 2026-11-22

U поручил скрывать броню у изначально небронированных и показывать временную
до фактического0. [Внедрение/проверки/кадры](art/armor-bar-visibility-20261122/README.md):
пустая штатная броня остаётся, малый положительный остаток показан как `<0.1`.
Import/startup и4целевые GPU suite PASS; независимое ревью APPROVE.
K1-анимации отдельно, игровые ассеты этим этапом не менялись.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261122-3.md).

## Игровая проба2:1 с быстрым возвратом — 2026-11-22

U выбрал2:1 и поручил попробовать в игре на прежнем арте с быстрым откатом.
[Внедрение и реальные кадры](art/projection-2x1-runtime-20261122/README.md):
кнопка2:1↔4:3 между действиями; сцена хранит default, профиль не меняется.
Текстуры/клипы прежние, вертикальные бойцы/колонны/кладка не сжаты.
Предел цельных растров покрытий, проверки и независимое ревью — в пакете;
ручная приёмка нового ракурса остаётся открытой.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261122-2.md).

## Более пологая перспектива тайлов и покрытий — 2026-11-22

По U подготовлен [сравнительный лист](art/shallower-perspective-20261122/README.md):
4:3 и 2:1 на основе настоящего каменного поля с пятью текущими классами.
U исключил предыдущий чат с поиском стиля: первая основа заменена.
В пакете сырые PNG, промпты и проверка; пропорции приблизительные,
выбор ракурса и внедрение открыты.
Код и игровые ассеты не менялись; Godot/игровые проверки не запускались.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261122.md).

## Собственные простые персонажи под тайлы — 2026-11-21

U поручил самостоятельно придумать читаемых персонажей с индивидуальностью.
[Пять предложений](art/original-readable-characters-five-20261121/README.md) используют
поле как единственный вход: пять классов и маленький грибной противник.
Промпты, сырые PNG, технические проверки и визуальное ревью — в пакете.
Выбор/приёмка открыты; код и игровые ассеты не менялись.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261121-6.md).

## Пять сцен с врагами из пользовательского листа — 2026-11-21

U предоставил лист игровых фигур и выбрал их вместо прежнего состава.
[Пакет пяти сцен](art/kingdom-rush-enemy-sheet-five-20261121/README.md) сохраняет
лист, выбранные ячейки, промпты, сырые PNG и проверки. Каждый запрос напрямую
использует лист как главный референс фигур, выбранное поле — как композицию.
Приёмка/выбор U открыты, игровые ассеты/код не менялись.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261121-5.md).

## Пять вариантов вокруг уточнённого стиля Kingdom Rush — 2026-11-21

По U подготовлены [пять дальнейших предложений](art/kingdom-rush-refined-five-20261121/README.md)
на основе последней доработки №03. Различаются силуэты, пропорции, позы и контур;
небольшой масштаб фигур и пиксельный стиль тайлов остаются ограничением.
В пакете промпты, сырые PNG и проверки. Приёмка/выбор открыты, runtime не менялся.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261121-4.md).

## Выбранный №03 немного ближе к Kingdom Rush — 2026-11-21

U приложил №03 второй серии и поручил небольшую доработку в сторону Kingdom Rush
при прежнем стиле тайлов. [Один статичный вариант](art/kingdom-rush-tile-refinement-20261121/README.md)
сохраняет вход, промпт, сырой PNG и проверки. Основа выбрана для доработки;
приёмка результата и перенос в игру открыты. Runtime не менялся.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261121-3.md).

## Персонажи в пиксельном стиле исходных тайлов — 2026-11-21

По уточнению U подготовлена [ещё одна пятёрка](art/kingdom-rush-tile-style-five-20261121/README.md):
исходный масштаб фигур, крупные пиксельные формы, простая светотень и палитра поля.
Входы — исходные поля U; прежняя серия сохранена. Промпты, исходные PNG и проверки
сохранены в новом пакете; выбор и приёмка U открыты, runtime не менялся.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261121-2.md).

## Пять направлений стиля с героями Kingdom Rush — 2026-11-21

По U подготовлен [пакет пяти статичных предложений](art/kingdom-rush-style-five-20261121/README.md)
по двум полям пользователя и официальным карточкам героев. Генератор — image_gen;
промпты, входы, исходные PNG и проверки сохранены в пакете. Выбор стиля и художественная
приёмка открыты; игровые ассеты, анимации и код не менялись. Godot не запускался.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261121.md).

## Лица пяти человеческих классов, только рот — 2026-11-19

По U подготовлены [статичные примеры](art/mouth-only-faces-preview-20261119/README.md).
Последнее уточнение исключает монстров. Пять полных PNG256² и сравнение лиц;
новые черты — PixelLab, вне финальной маски RGBA прежний, alpha сохранена целиком.
[Проверки](art/mouth-only-faces-preview-20261119/verification.json),
[ревью](art/mouth-only-faces-preview-20261119/review.md),
[все попытки/расход41 генерация](art/mouth-only-faces-preview-20261119/provider.json).
Игровые ассеты не заменены; художественная приёмка и перенос на клипы открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261119-4.md).

## Предпочтение предыдущей версии удара — 2026-11-19

По [отзыву U](ART_DIRECTION.md#whole-body-preference-20261119) предпочтительна
[версия с переносом веса](art/whole-body-weighted-strike-20261118/README.md).
Последнее сглаживание сохранено как невыбранная проба. Изменены только
документы; изображения, анимации и код сохранены, новых генераций нет.
[Проверка документов](art/whole-body-smooth-strike-20261119/user-feedback-validation.json).
Выбор не означает полной художественной приёмки или разрешения внедрения.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261119-3.md).

## Плавные переходы цельного тела — 2026-11-19

По U подготовлена [автономная проба](art/whole-body-smooth-strike-20261119/README.md):
промежуточные цельные позы замаха/удара/возврата, отдельные меч/топор и шлем.
13idle+40attack PNG, цикл3330мс, точные стыки со стойкой; тело не разрезается.
[Проверки](art/whole-body-smooth-strike-20261119/verification.json),
[ревью](art/whole-body-smooth-strike-20261119/review.md),
[все попытки и расход42,2 генерации](art/whole-body-smooth-strike-20261119/provider.json).
Приёмка открыта; второй комплект и внедрение вне этапа. Без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261119-2.md).

## Перенос веса и доспех по игровому ориентиру — 2026-11-19

По U создана [следующая автономная проба](art/whole-body-weighted-strike-20261118/README.md):
цельное тело по «Красному бастиону», новый разворот/перенос веса в ударе,
отдельные меч/топор и шлем.13idle+33attack PNG,9 генераций PixelLab;
один кадр целиком исправлен провайдером от белой дуги. Без разрезания тела.
[Проверки](art/whole-body-weighted-strike-20261118/verification.json),
[ревью](art/whole-body-weighted-strike-20261118/review.md).
Приёмка открыта, второй комплект вне этапа, runtime не менялся; без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261119.md).

## Крупный показ цельного тела — 2026-11-18

По U экспортирован [крупный показ](art/whole-body-layered-20261118/closeup/sequence-3x.gif):
тело без предметов, затем меч и топор; без шлема, дыхание и удар.
Точный масштаб3× и исходная скорость; существующие рисунки/движение
сохранены. Новых запросов PixelLab и внедрения в игру нет.
[Проверки и ревью экспорта](art/whole-body-layered-20261118/closeup/report.md).
Художественная приёмка открыта; второй комплект вне этапа.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261118-6.md).

## Выбран один цельный облик — 2026-11-18

U ответил на вопрос объёма: сначала одно цельное тело. Выбор зафиксирован
в [пакете пробы](art/whole-body-layered-20261118/README.md); второй комплект
не входит в этап. Художественная приёмка остаётся открытой. Только текст,
без новых генераций/игровых проверок. [Проверка уточнения](art/whole-body-layered-20261118/scope-choice-validation.json).
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261118-5.md).

## Цельное тело вместо составных конечностей — 2026-11-18

По исправлению U предыдущая кукольная проба заменена
[автономным показом цельного тела](art/whole-body-layered-20261118/README.md).
Броня не делится: полный PixelLab-кадр тела, отдельные оружие и шлем.
Один новый облик, меч/топор, шлем; общий тайминг и привязки предметов.
52 браузерных проверки PASS,29 позиций ×6 сочетаний без касания края;
выбранные PNG тела побайтно сохранены. [Итог](art/whole-body-layered-20261118/verification.json),
[ревью](art/whole-body-layered-20261118/review.md), [расход/попытки](art/whole-body-layered-20261118/provider.json).
Второй анимированный комплект и художественная приёмка открыты.
Runtime/Godot не затронуты, без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261118-4.md).

## Движение и полный комплект брони — 2026-11-18

По U подготовлена [следующая послойная проба](art/natural-layered-character-20261118/README.md):
колени/локти, перенос веса, разворот корпуса, замах/удар/возврат.
Ровно3 видимых слота: броня целиком с руками/ногами, шлем, меч/топор.
Отдельные перчатки/сапоги не меняют внешность.28 статических PNG,
общий каркас; PixelLab рядом для сравнения. [Проверки](art/natural-layered-character-20261118/verification.json)
и [ревью](art/natural-layered-character-20261118/review.md) относятся к автономному
HTML/экспорту, не к Godot. Художественная приёмка открыта; внедрения/push нет.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261118-3.md).

## Общая анимация со сменными слоями — 2026-11-18

По U создан [автономный послойный прототип](art/layered-character-rig-20261118/README.md):
16 деталей, единая поза, два комплекта брони и меч/топор. PNG — image_gen,
движение — общие локальные JS-трансформации, без внедрения в игру.
12 браузерных проверок PASS,500 показов без касания края, review APPROVE.
GIF экспортированы из того же рендерера. Godot/performance не проверялись;
посадка/перекрытия/стиль/ощущение удара ждут отзыва U. Без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261118-2.md).

## Экипировка и движение: только визуальная проба — 2026-11-18

По U подготовлены2 комплекта ×3 оружия ×дыхание/удар через PixelLab.
[Пакет/галерея/проверки](art/modular-equipment-animation-20261118/README.md):
6 исходников,12 клипов,252 PNG; отдельно исправлена обрезка лёгкого копья.
Экспорт18/18 и9 проверок браузера PASS, независимое ревью APPROVE.
Это готовые кадры, не сборный runtime; внедрения и новых Godot-прогонов нет.
Швы/дрейф/художественная приёмка открыты. Расход39 генераций; без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261118.md).

## Вселение: карты относительно носителя — 2026-11-16

По U уточнён [концепт](DESIGN_DIRECTION.md#mage-possession-20261115): самого
героя вселение не меняет; часть карт усиливает носителя или зависит от его позиции.
Конкретные карты, баланс и потери остаются открытыми. Только документация,
без реализации и новых игровых прогонов. [Проверки](../test_reports/mage-host-cards-concept-20261116/validation.json):
diff/ссылки/архив/размеры и33 защищённых файла; без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261116.md).

## Целое равновесие и Guard−2 — 2026-11-15

U исключил дробное равновесие и накопление остатка, попросил фиксированное
снижение воздействия способностью. Вычет2 выбран ведущим; [контракт](BALANCE_INTEGER_V1.md).
Общий floor расчёта, целые секции, strict DTO/события, точные сигналы больших
значений и актуальный текст стойки. HP/броня остаются дробными.
[Отчёт/GPU/точные проверки](art/integer-balance-20261115/README.md).
15 наборов15876/0, import/startup и37 Python PASS, независимое APPROVE.
Параллельный design-only e4b0509c и33 чужих файла сохранены; без push.
Ручная F5/DPI/баланс/performance-приёмка открыта.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-23.md).

## Вселение мага: зафиксирован концепт — 2026-11-15

По U сохранён [концепт и открытые вопросы](DESIGN_DIRECTION.md#mage-possession-20261115),
без реализации. В плане хаба и индексе — ссылки на владельца;
предложения ведущего о потерях и конкретной магии не приняты автоматически.
[Проверки документации](../test_reports/mage-possession-concept-20261115/validation.json):
diff, ссылки, размеры, точный архив и33 защищённых файла; Godot/тесты не запускались.
Действующие правила боя/похода/сохранений не менялись, без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-22.md).

## Убраны буквы на персонажах — 2026-11-15

По U удалено рисование первой буквы имени поверх обычных/процедурных фигур
и временных силуэтов; карточки, полосы и статусы прежние.
[Отчёт/GPU](art/unit-letter-removal-20261115/README.md): import/startup PASS,
два существующих GPU-набора99/0, независимое APPROVE. Ручной F5/full/core
не выполнялись. Чужие33 файла сохранены; без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-21.md).

## Нездоровый хоб-гоблин в игре — 2026-11-15

U выбрал рык и поручил обычного противника без особенностей.
Внедрены idle3/idle2/рык1/смерть1 с закрытыми глазами, масштаб≈⅔ Воина;
каталог4 содержит пять классов плюс одного монстра, старые каталоги не мигрируют.
Числа ведущего: HP24/ход3/равновесие4/урон5/броня0. Рык косметический.
[Контракт](SICK_HOBGOBLIN_V1.md), [отчёт/GPU/SHA](art/sick-hobgoblin-integration-20261115/README.md).
После исправлений ID колоды, hub fixture и таймера refresh:
import/startup и10наборов PASS3733/0,37 launcher tests и обе сборки PASS,
независимое ревью APPROVE. Ручная F5/баланс/швы/DPI/performance открыты,
full/core не запускались.33 чужих файла сохранены, без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-20.md).

## Пять способностей Рваноуха без атак — 2026-11-15

U запросил ещё5 вариантов через PixelLab, атаку исключил.
[Пакет/галерея/кадры](art/rvanoukh-abilities-five-20261115/README.md):
рык/защита/поиск запаха/чутьё земли/встряска;5 jobs,25генераций,165raw PNG.
Кадры/происхождение/края/листы/тайминги PASS; независимое APPROVE как пакет выбора.
Браузерные hold/pause/step/restart/repeat/speed/zoom проверены, растягивание125% исправлено.
№5 слабо читается, точный шов возврата открыт; механика/runtime/F5 не затронуты.
Прежние выбранные idle и смерть,33 чужих файла сохранены. Без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-19.md).

## Выбраны idle3/idle2 и смерть1 Рваноуха, глаза закрыты — 2026-11-15

U выбрал основное ожидание3, редкое2, смерть1; атаки пока не делать.
[Выбранный пакет](art/rvanoukh-selected-20261115/README.md): один PixelLab inpaint-v3,
25 генераций; готовые фрагменты глаз/угла перенесены только внутри масок.
Вне масок RGBA-exact;33 кадра и3740мс прежние, кадры9–32 с закрытыми глазами,
угол чистый. Ожидания не изменены, частота редкого не придумана.
Validation/независимое APPROVE/LF-copy/browser PASS; runtime/Godot/F5 не менялись.
Исходники и33 чужих файла сохранены. Атаки не генерировались, без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-18.md).

## Рваноух: нативный вход и девять анимаций PixelLab — 2026-11-15

U передал выбранный образ с рваной тканью в стандартный animation pipeline.
[Пакет/галерея/кадры](art/rvanoukh-animation-20261115/README.md): по3 idle/атаки/смерти,
297 raw PNG,45 генераций; нативный силуэт101px против152px Воина.
Структура/исходные байты PASS; независимое APPROVE как пакет для выбора.
Quality FAIL только death1 (кластер в углу, карантин); шов и выбор U открыты.
Браузерные pause/step/scrub/speed/hold/zoom проверены; blob-ссылка исходника
блокируется IAB. Runtime/Godot не менялись, F5/посадка не проверялись.
Параллельный cb88eb28 и33 чужих файла сохранены; без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-17.md).

## Равновесие растёт ступенями Выносливости — 2026-11-15

U уточнил10–14→5,15–19→6: формула с шагом5, перк+2 отдельно;
ниже нейтрали прежний floor. [Итог](art/balance-vitals-20261115/endurance-step5.md).
Import/startup PASS;7 headless2821/0 +2 GPU2728/0 =5549/0, APPROVE;
5 source/test файлов совпали с tested copy,33 защищённых файла сохранены.
Оформление полос прежнее; core/широкий GPU предыдущего этапа не повторены.
Full/ручная F5/Editor/DPI/usability/performance и приёмка U открыты.
Параллельный артc4462204 сохранён; без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-16.md).

## Выбран Рваноух, одежда сделана рваной — 2026-11-15

U выбрал №5 последней пятёрки и попросил рваную одежду.
[Один imagegen edit, PNG/промпт/сравнение](art/kostyash-rvanoukh-rags-20261115/README.md):
крупные прорехи и лоскуты, поза и образ визуально сохранены.
PASS сборка/SHA/геометрия/независимое APPROVE как визуальная правка.
Ограничение P2: генератор меняет пиксели вне одежды, точная масочная правка
не заявляется. Показ304/456px; native/runtime/Godot не затронуты/не проверены.
Прежние исходники и33 чужих файла сохранены; правки stats/tests не включены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-15.md).

## Равновесие5, секции и читаемость полос — 2026-11-15

По U отключены всплывающие подписи равновесия; база5, постоянный рост от перков,
секция на очко; HP/броня контрастнее, цифры крупнее. Каталоги1–3/save schema,
временные эффекты и боевые команды сохранены. [Итог/кадры](art/balance-vitals-20261115/README.md).
Import/startup PASS; core9424/0 +9 headless3473/0 +7 GPU5813/0 =18710/0;
independent APPROVE. Исправлены3 первоначальных FAIL; логи сохранены в отчёте.
Full suite/ручные F5/Editor/DPI/usability/performance и отзыв U остаются открытыми.
Параллельный арт53396a74 и33 исходных защищённых файла сохранены; без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-14.md).

## Костяши в прорисовке Воина и пять развитий — 2026-11-15

По U [перерисована пара Кривозуб/Тяжёлый лоб](art/kostyash-warrior-style-two-20261115/README.md),
затем [получены пять развитий](art/kostyash-warrior-style-five-20261115/README.md).
Семь отдельных built-in imagegen выдач сохранены побайтно с промптами/SHA.
Сохранены горб, низкая голова, короткие ноги; укрупнены светотеневые формы,
мелких линий меньше. Выбор/сходство с Воином ждут U; светотень пары мягче эталона.
На листах Костяши304px, Воин456px, по нижней границе силуэта включая меч.
PASS сборки/py_compile/SHA/два независимых APPROVE;33 прежних чужих файла сохранены.
Нативные спрайты, runtime/Godot/F5/performance не выполнялись/не проверялись.
Параллельные stats/vitals/демо/тесты/контракты не включены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-13.md).

## Кривозуб и Тяжёлый лоб рядом с Воином — 2026-11-15

U не принял последнюю панцирную серию и запросил прежние №5/№1.
[Сравнение без перерисовки](art/kostyash-brow-crooked-compare-20261115/README.md):
Кривозуб/Воин/Тяжёлый лоб, видимые высоты304/456/304px, исходники неизменны.
PASS сборка/SHA/геометрия/визуальное APPROVE; runtime и Godot не затрагивались.
Выбор между двумя, нативная подготовка и интеграция открыты.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-12.md).

## Кузнец в игре и бесплатное восстановление брони — 2026-11-15

По поручению U внедрён [кузнец](art/hub-smith-implementation-20261115/README.md):
инвентарь/фильтры, герой с двумя слотами, сравнение и действия; native drag
надеть/заменить/снять через прежний copy→save→publish/retry. В хабе броня
восстанавливается бесплатно; походный износ и промежуточная починка сохранены.
Import/startup PASS;5 headless1030/0 +7 GPU3543/0 =4573/0; независимое APPROVE.
15 кадров кузнеца в3 размерах,5 в Git; текущие5 классов. Полные логи и manifests:
`test_reports/hub-smith-implementation-20261115/`. Full/core, ручные F5/DPI/
usability/performance не запускались; пользовательская приёмка открыта.
Параллельный арт924723a2 и33 чужих файла сохранены; без push.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-11.md).

## Звериные варианты выбранного костяного панциря — 2026-11-15

U выбрал №2 предыдущей серии: звериная морда, меньше мелких деталей, рост2/3.
[Пять новых PNG, промпты и сравнение](art/kostyash-shell02-beast-five-20261115/README.md).
Кабаний/гиений/крысиный/слепыш/широкопаст, крупные пластины и простые пятна.
Пять отдельных image_gen выдач сохранены побайтно. Показ304/456px, общая
линия земли; native101px и игровой размер не подготовлены/не проверены.
PASS build/py_compile/SHA5+refs3/33чужих файла/независимое APPROVE.
Выбор U и интеграция открыты; Godot/full/core/F5/DPI/performance не запускались.
Параллельные runtime-правки хаба/брони не тронуты и не включены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-10.md).

## Ещё пять вариантов Костяша через imagegen — 2026-11-15

U поручил пять вариантов развитого №5, сохранив звериную посадку и рост2/3.
[Пять PNG, промпты и сравнение с героями](art/kostyash05-imagegen-five-20261115/README.md).
Пять отдельных выдач image_gen сохранены побайтно; головы/ступни целиком.
На листе герои456px, Костяши304px; это масштаб концептов, не native101px/F5.
PASS build/py_compile/SHA5+refs3/33чужих файла/независимое APPROVE.
Выбор U, нативная подготовка и интеграция открыты. Runtime/Godot/full/core/
F5/DPI/performance не менялись/не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-9.md).

## Перетаскивание в макете кузнеца — 2026-11-15

[Интерактивный HTML и3 кадра](art/hub-smith-drag-20261115/README.md):
надевание/замена/снятие, подсветка/причины, отмена и паритет кнопок.
JS parse, standalone Edge21/0+drag27/0, размеры1024/736/320, визуальная проверка;
независимое APPROVE. Отчёт `test_reports/hub-smith-drag-20261115/`.
Локальный UI-state, без дискового save/retry/Godot; игровые gates не повторены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-8.md).

## Композиция кузнеца и перетаскивание приняты — 2026-11-15

U утвердил инвентарь слева, героя со значками поверх фигуры в центре,
сравнение/действия справа, без ремонта; дополнительно — drag вещей.
[План §4](HUB_DESIGN_PLAN.md#4-проектирование-экранов) фиксирует надевание/снятие,
замену, отказ/отмену, паритет с кнопками и сохранением; прямой перенос между
героями не вводится. [Принятый визуальный ориентир](art/hub-smith-preview-20261115/README.md).
Только документы: HTML/game drag не реализован, прежние21/0 не повторены.
Отчёт: `test_reports/hub-smith-choice-20261115/`; Godot/ручные gates не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-7.md).

## Развитие выбранного Костяша05 через imagegen — 2026-11-15

U выбрал№5 маленькой серии и поручил «сам рисуй», рост2/3 героя.
[Один новый концепт/промпт/точное сравнение](art/kostyash05-imagegen-20261115/README.md).
RawRGBA1402×1122 побайтно сохранён. На листе Воин/Маг456px, Костяш304px,
baseline544; размер152→101⅓ в масштабе эталона. Видимый ростalpha≥8 исключает
слабый внешний шум; это не подготовленный native101px и не F5-проверка.
PASS SHA/референсы/сборка/py_compile/независимое APPROVE;33 чужих файла сохранены.
Runtime/Godot/full/core/F5/DPI/performance не менялись/не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-6.md).

## Значки экипировки поверх героя — 2026-11-15

U выбрал размещение надетого поверх фигуры. [Обновлённая примерка кузнеца](art/hub-smith-preview-20261115/README.md#значки-поверх-героя--уточнение-u-2026-11-15):
два текущих слота weapon/armor, значки с hover/focus-подсказкой и осмотром справа.
JS parse; Edge21/0, overlay48×48/клик и визуальная проверка. Код игры не менялся,
новые слоты не добавлены; координаты/условные предметы остаются P.
Отчёт и ревью: `test_reports/hub-smith-overlay-20261115/`.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-5.md).

## Маленькие звериные Костяши — 2026-11-15

[Пять финальных вариантов PixelLab/происхождение/проверки](art/kostyash-feral-small-five-20261115/README.md):
97/86/95/84/95px, уменьшение29–38%, поля≥13, целые головы/лапы.
20 кандидатов, выбор1.1/2.4/3.3/4.1/5.3;3 cleanup черезPixelLab,6промежуточныхedit
и ранняяcleanup сохранены. Расход139, баланс сверён. PASS actual payload/response/
SHA/preview, export/build/validate/audit/py_compile5, standalone87reads, CUA5пар/
3фона/modal/4листа. Ревью APPROVE после исправления переносимости валидатора.
№2/4 ниже ориентира90px; детализация мельче Воина — художественная приёмка U открыта.
Runtime/Godot/full/core/F5/DPI/performance не менялись/не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-4.md).

## Примерка кузнеца без ремонта — 2026-11-15

[Интерактивный P-макет и кадры](art/hub-smith-preview-20261115/README.md):
инвентарь слева, герой/слоты в центре, осмотр/сравнение справа. Числа условные,
выбор U открыт; игровой код не менялся. JS parse, standalone Edge21/0,
размеры1024/736/320, независимое APPROVE после исправления выбора при фильтрации.
Отчёт `test_reports/hub-smith-preview-20261115/`; прежние Godot/gates не повторены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-3.md).

## Решение об автоматическом восстановлении брони в хабе — 2026-11-15

U принял полное бесплатное автоматическое восстановление в хабе с сохранением
износа внутри похода. [План хаба](HUB_DESIGN_PLAN.md#3-информационная-архитектура)
убирает предупреждения о броне; [правила восстановления](POST_BATTLE_V1.md#автовосстановление-брони-в-хабе--принято-u-2026-11-15)
убирают платную починку из финального отчёта перед хабом, сохраняя промежуточную.
Решение ещё не реализовано; текущий код явно отделён в H1/HUB_SCENES/POST_BATTLE.
Только документация, Godot/full/core/F5/DPI/performance не запускались.
Проверки: `test_reports/hub-armor-autorestore-plan-20261115/`.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115-2.md).

## Развитие выбранного Костяша — 2026-11-15

U выбрал №7 из исправленной десятки для развития. [Пять близких вариантов PixelLab](art/kostyash-development-five-20261114/README.md):
морда/наросты/болезненность/снаряжение/старый облик.5 raw RGBA256²,
рост137/135/137/135/135px, поля≥50px; исходник135px, Воин152px. Позы и дубинка сохранены.
PASS actual payload/PNG/SHA/IDs, export/build/validate/py_compile4,7embedded/4листа,
IAB5пар/3фона/эталоны/modal504². Независимое APPROVE; первоначальные ошибки
экспортёра и подписи масштаба исправлены, описаны в review. Расход50 генераций.
Новая версия пользователем ещё не выбрана; runtime/анимации не менялись,
Godot/full/core/F5/DPI/performance не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261115.md).

## Доводка краёв и болезненный облик хобгоблинов — 2026-11-14

[10 правок PixelLab/до-после/проверки](art/hobgoblins-repair-ten-20261114/README.md).
Головы и когтистые стопы дополнены, крупные волдыри и менее человеческие морды;
сгорбленные худые коренастые пропорции сохранены. Финальные128–136px < Воин152px,
дорисовка контуров+4–8px, без локального resize. №8 дополнительно выровнен по №3
через Pro reference edit; поза стала глубже, сходство сильнее — P2 для приёмки U.
10 inpaint вне маски побайтно точны; финальный №8 отдельный проход без этой гарантии.
PASS actual payload/SHA/alpha/рост, py_compile5,21embedded/4листа, IAB smoke;
независимое APPROVE целостности. Первичный height-RC и предел маски сохранены в review.
Расход109 единиц с невыбранной пробой. Runtime/Godot/full/core/F5/DPI/performance не менялись/не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-14.md).

## Сгорбленные худые хобгоблины PixelLab — 2026-11-14

Последнее U заменяет тучность: сгорбленные, тощие, но коренастые, ниже Воина,
крупные головы, короткие ноги и упрощённая фактура.
[Новая десятка/сравнение/проверки](art/hobgoblins-hunched-ten-20261114/README.md).
10 raw192×128, высоты120–128px < эталон152px, без локального уменьшения;
прозрачные поля только для показа. Расход110 генераций с отдельной пробой.
PASS py_compile4,10raw/payload/SHA/alpha,10padding,21embedded,3листа,IAB smoke;
независимое APPROVE целостности и измеренного роста. U-приёмка открыта:
все raw у нижнего края, часть у верхнего,8 грубее; границы требуют доводки.
Runtime не менялся, Godot/full/core/F5/DPI/performance не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-13.md).

## Утверждённый хаб — 2026-11-14

[Результат и GPU-кадры](art/hub-approved-implementation-20261114/README.md).
Реализованы выбранные Поход/отряд/подготовка/диорама и Наёмники с иконками;
игровой лимит3 прежний, интерфейс проверен3/5/6. Контракты HUB_SCENES_V1/H1.
PASS isolated import/startup,14 targeted suites8431/0, launcher37/0,
21новый GPU кадр,500 переключений, независимое APPROVE, сохранность33чужих файлов.
По5мин static/animated: CPU диорамы p950,274мс, узлы293→293;
полный frame p95≈18,3мс, стабильные60FPS не заявляются. Полные данные/первичные
FAIL и исправленные прогоны: test_reports/hub-approved-implementation-20261114/.
Full/core/F5/движение/zoom/OS-DPI/usability и окончательная приёмка U открыты.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-12.md).

## Десять бледных хобгоблинов PixelLab — 2026-11-14

[Концепты/галерея/промпты/проверки](art/hobgoblins-ten-20261114/README.md).
По U10 новых тучных бледных гротескных существ;10 raw RGBA256²,
расход100 генераций. Референс текущий Воин11; пиксели выдачи не менялись.
PASS py_compile4,10payload/SHA/alpha/IDs,11embedded,3листа, IAB smoke;
независимый review APPROVE целостности. Размерraw159–192px > эталон152px,
кожа/лица детальнее/мягче: выбор U/рост/точный стиль/посадка остаются открытыми.
Runtime не менялся; анимации/Godot/full/core/F5/DPI/performance не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-11.md).

## Ещё пять новых атак PixelLab — 2026-11-14

[Пакет/исходники/одиночные версии](art/warrior-attack-single-five-20261114/README.md).
Получено5×17 новых PNG, расход10 генераций. В raw1/3/4/5 лишние дуги;
из новых кадров сохранены5 монтажей по одному удару без ретуши,58 RGBA-поз.
PASS py_compile5,85raw/SHA/alpha/листы/GIF,58cells,15embedded, IAB smoke.
Независимое APPROVE целостности/одиночной структуры; U/возврат/шов открыты.
Runtime не менялся; Godot/full/core/F5/DPI/performance не запускались.
Следом U поручил10 низких тучных бледных хобгоблинов; генерация ещё впереди.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-10.md).

## Форма и подсказки значков Наёмников — 2026-11-14

U принял обновлённую примерку: круглые пассивки, квадратные способности,
название и описание при наведении. Владелец — [план хаба §4](HUB_DESIGN_PLAN.md#4-проектирование-экранов).
Копия `hub-mercenaries-icons.html`, три кадра и QA сохранены в
`test_reports/hub-mercenary-icons-choice-20261114/`. При примерке standalone Edge
с библиотекой значков и подсказками:25 PASS для hover/focus/touch, выбора,
состояния и геометрии1024/736/320; статическое ревью APPROVE. Это синтетическая
проверка макета, не Godot/экранный диктор/игровой плейтест. При фиксации не повторялась.
Изменены только документы; diff/ссылки/объём/точный архив/чужие33 PASS.
Сцены, код и игровые правила не менялись; прежние gates не запускались.
Параллельный этап одиночной атаки89ee91b3 сохранён; его приёмка U открыта.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-9.md).

## Одиночный резкий удар из варианта№2 — 2026-11-14

U выбрал№2 exaggerated как основу и попросил один удар с более резким выпадом
и акцентом. [Монтаж/порядок/тайминг/превью](art/warrior-attack-single-20261114/README.md).
13 точных исходных PNG, активная часть580мс, акцент100мс; пауза700мс.
Новых поз/ретуши/API/расхода нет, integration=false. Исходная проба сохранена.
PASS build/33 source SHA/13 raw и ячеек/GIF1280мс/автономное до-после;
IAB smoke playback/pause/scrub/step/replay/marker/zoom384².
Независимый review APPROVE целостности/одиночной структуры. Шов/край/резкие
переходы и отзыв U открыты. Godot/full/core/F5/DPI/performance не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-8.md).

## Гиперболизированная атака Воина11 — 2026-11-14

По следующему U созданы5 новых PixelLab проб с широкой дугой/следом меча
и акцентом удара. [Пакет, промпты, результаты и замечания](art/warrior-attack-exaggerated-20261114/README.md).
165 raw PNG,25 дополнительных генераций. Все raw сохранены; integration=false.
PASS py_compile4, целостность165 кадров/листов, alpha/исходник/GIF2300мс,
10 embedded assets; IAB smoke5 карточек/pause/scrub/replay.
Независимый review APPROVE упаковки. №5 рекомендован для сравнения, не выбран U;
удержания затянуты, №1/2/4 дают несколько взмахов; №2 касается края21.
Конечные RGBA отличаются у всех5. Ретуши/отбора/новых повторных POST нет.
Godot/full/core/F5/DPI/performance не запускались. Параллельный35a01659 сохранён.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-7.md).

## Композиция Наёмников и иконки особенностей — 2026-11-14

U принял «Мои герои» / «Найм»: портреты слева, выбранный герой в центре,
осмотр и действия справа. Пассивки/способности показывать иконками,
название и описание — при наведении; постоянный текст перка из эскиза заменён
этим решением. Владелец — [план хаба §4](HUB_DESIGN_PLAN.md#4-проектирование-экранов),
выбор — [DESIGN_DIRECTION §6.1](DESIGN_DIRECTION.md#61-хаб-герои-и-метапрогрессия--обсуждение-2026-09-28).
Исходная примерка/два кадра/QA: `test_reports/hub-mercenaries-choice-20261114/`.
Прежние15 Edge DOM/layout checks и статическое ревью APPROVE относятся к
композиции и выбору; новые иконки/подсказки ими не проверены. Иконки Lucide
в QA не загружались; это не Godot, реальный pointer или screen reader.
Фиксация — только документы; diff/ссылки/объём/архив/защищённые33 PASS.
Прежние gates не повторены; арт-пакет Воина и другие чужие изменения сохранены.
[Предыдущая передача побайтно](CODEX_HANDOFF.history-20261114-6.md).

## Пять атак Воина11 через PixelLab — 2026-11-14

По U получены5 вариантов обычной атаки «Красного бастиона»,165 raw PNG.
[Пакет, промпты, расход и визуальные замечания](art/warrior-attack-five-20261114/README.md).
25 генераций подписки; точный runtime-исходник, без ретуши и внедрения.
PASS py_compile/целостность165 кадров/листы/GIF/автономный HTML;
IAB проверил основные playback-контролы и квадратные102/384px canvas.
Независимое ревью APPROVE упаковки. Художественный выбор и швы открыты:
двойной меч№1, голубой след№2, край№4; конечные RGBA отличаются у всех5.
Godot/full/core/F5/DPI/performance не запускались; runtime не менялся.
Параллельный commit хаба a2d18290 и чужие изменения сохранены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-5.md).

## Состояния подготовки и постоянное место выхода — 2026-11-14

U принял три состояния панели: готово, предупреждения, блокировка черновиком
колоды. Предупреждения не мешают выходу; причина запрета и переход к исправлению
видны над кнопкой «В путь», положение которой одинаково во всех состояниях.
Владелец — [план хаба §3](HUB_DESIGN_PLAN.md#3-информационная-архитектура),
выбор — [DESIGN_DIRECTION §6.1](DESIGN_DIRECTION.md#61-хаб-герои-и-метапрогрессия--обсуждение-2026-09-28).
Макет, кадр и предыдущий QA: `test_reports/hub-preparation-choice-20261114/`.
При примерке standalone Edge:13 PASS для геометрии/DOM-кликов, статическое
ревью APPROVE; Lucide в QA заменён пустыми местами. Это не проверка Godot,
экранного диктора или реального игрового перехода. При фиксации QA не повторялся.
Свежие diff/ссылки/объём/точный архив/чужие33 PASS; изменены только документы.
Код/сцены/игровые правила не менялись; Godot и прежние gates не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-4.md).

## Прокрутка отряда и примерка шести героев — 2026-11-14

U принял внутреннюю прокрутку списка слева и автопрокрутку у края при drag.
Одинаковая высота карточек и совместный показ брони/очков сохранены;
точный игровой максимум остаётся Q. Детали — [план хаба §3](HUB_DESIGN_PLAN.md#3-информационная-архитектура),
решение — [DESIGN_DIRECTION §6.1](DESIGN_DIRECTION.md#61-хаб-герои-и-метапрогрессия--обсуждение-2026-09-28).
Принятый HTML-макет, кадр и QA: `test_reports/hub-scroll-choice-20261114/`.
При примерке standalone Edge подтвердил синтетические drag/autoscroll, перенос1→6,
выбор/замену, клавиатуру, demo и геометрию; статическое ревью APPROVE.
Иконки в QA заменены пустыми местами; реальные pointer/reader и Godot не проверялись.
Фиксация решения — только документы: diff/ссылки/объём/точный архив/чужие33 PASS.
Реализация, игровые лимиты и прежние gates не менялись/не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-3.md).

## Содержимое карточек и будущий размер отряда — 2026-11-14

U принял портрет/имя/класс/уровень и нижнюю строку повреждённой брони/свободных
очков. У готового героя строка пустая; высота карточек одинакова.
Предусмотреть5–6 героев в UI; точный игровой максимум ещё Q.
Владелец деталей — [план хаба §3](HUB_DESIGN_PLAN.md#3-информационная-архитектура),
направление — [DESIGN_DIRECTION §6.1](DESIGN_DIRECTION.md#61-хаб-герои-и-метапрогрессия--обсуждение-2026-09-28).
Копия принятого эскиза состояний и отчёт: `test_reports/hub-card-content-20261114/`.
Изменены только документы; diff/ссылки/объём/точный архив/чужие33 PASS.
Прокрутка остаётся P; пробы5–6 героев, Godot и прежние gates не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114-2.md).

## Выбор композиции и действий отряда — 2026-11-14

U оставил отряд слева, диораму в центре и подготовку справа. Карточки
перетаскиваются для смены порядка; клик открывает иконки всех своих героев
для выбора. Решение — [DESIGN_DIRECTION §6.1](DESIGN_DIRECTION.md#61-хаб-герои-и-метапрогрессия--обсуждение-2026-09-28),
детали и границы — [план хаба §3](HUB_DESIGN_PLAN.md#3-информационная-архитектура).
Копия принятого HTML-эскиза и его QA — `test_reports/hub-composition-choice-20261114/`.
QA эскиза в headless Edge: синтетические drag/keyboard-события, DOM-клики,
замена/обмен, подавление клика после drag и Esc/focus PASS. Это не проверка Godot.
При фиксации изменены только документы; diff/ссылки/объём/точный архив/чужие33 PASS,
отчёт `validation.json` в том же каталоге. Реализация, арт и прежние gates не запускались.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261114.md).

## Читаемые цифры и статусы над бронёй — 2026-11-11

По последнему U [внедрён горизонтальный ряд](art/status-readability-20261111/README.md)
ближе к полосам, над бронёй; вертикальный вариант отменён. Пять полевых SVG,
до трёх значков и +N, hover-only/подложка№4. Рамочный каталог UI прежний.
Цифры48×9 экранных шкал отделены от рамки1px, малый AA-штрих усилен.
Isolated import/startup,13 GPU suites PASS; точные количества — manifest пакета.
30 RGBA сравнений полос75/canvas113,8 непрозрачных масок соседей100/75,
core/RNG PASS. Независимое ревью runtime APPROVE; ошибочная нестабильная
idle-проба исправлена, P1 снято. Отчёт: `test_reports/status-readability-20261111/`.
Full/core, ручные F5/движение/zoom/OS-DPI/usability/performance не запускались.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261111.md).

## Внедрение непиксельных цифр и фиксированных полос9px — 2026-11-09

U принял пробу; [внедрение](art/vitals-smooth-integration-20261109/README.md)
сохраняет размер HP/брони при zoom/canvas, рисует Play Bold с AA и не меняет палитру.
VitalsHud выше рельефа, ниже основного UI/карточки; статусы прежние hover-only.
Isolated import/startup; unit_vital_bars488/0, presentation_status158/0,
presentation_contact414/0, unit_visual_contract45/0, visual_scene_contract106/0,
current_art_zoom520/0, status_counter_layout67/0, battle_camera_ui112/0,
battle_hud_input163/0, battle_character_card119/0. GPU15+30 RGBA совпадений,
core/RNG неизменны. Отчёт: `test_reports/vitals-smooth-integration-20261109/`.
Full/core, ручные F5/движение/zoom/OS-DPI/usability/performance не запускались.
Независимое APPROVE; diff/SHA/1403 ссылки/точный архив/чужие33 PASS.
Прежний HANDOFF сохранён [побайтно](CODEX_HANDOFF.history-20261109-5.md).

## Непиксельные цифры и фиксированные полосы9px — 2026-11-09

По U [P-пример100/75%](art/vitals-smooth-fixed-20261109/README.md):48×9
экранныхpx, Play Bold с AA/hinting, кегль11/растр7px в обоих масштабах.
Три GPU PNG;15 RGBA совпадений полос/чисел5 бойцов100↔75, рамки и core/RNG PASS.
Независимое APPROVE; SHA/diff/ссылки/точный архив/чужие33 PASS; решение хаба сохранено.
Временный isolated-source восстановлен побайтно; runtime/арт/гамма прежние.
Рисунок выше рельефа только в макете; это не реализация/picking/forecast.
Import/startup, прежние suites, full/core/manual F5/DPI/performance не повторены.
Прежняя передача хаба сохранена [побайтно](CODEX_HANDOFF.history-20261109-4.md).

## Выбор навигации хаба — 2026-11-09

U выбрал сочетание вкладок и зданий: сначала вкладки и диорама «Поход»,
кликабельные здания позже. Решение — [DESIGN_DIRECTION §6.1](DESIGN_DIRECTION.md#61-хаб-герои-и-метапрогрессия--обсуждение-2026-09-28),
приоритет и открытые вопросы — [план хаба](HUB_DESIGN_PLAN.md).
Изменены только документы; реализация/генерация не запускались.
Проверки diff, ссылок, объёма входных документов, точного архива и чужих33 —
`test_reports/hub-navigation-choice-20261109/validation.json`.
Godot и прежние проверки не повторены. Выбор полос HP/брони остаётся открытым.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261109-3.md).

## Примеры более тонких HP/брони — 2026-11-09

По U [P-сравнение](art/vital-bar-sizes-20261109/README.md): нынешние11px/font14
и варианты9/10,8/9,7/8.13 GPU PNG с дробями/трёхзначными значениями100/75%.
Новый растр вписывается в рамку, без округления значений; C75% плохо читается.
Isolated probe PASS: core/RNG/верхние якоря; source восстановлен побайтно.
Независимое APPROVE; SHA13 PNG/3 scripts, diff/ссылки/архив/чужие33 PASS.
Runtime/ассеты/гамма не менялись; компактные статусы C тоже остаются P.
Import/startup, прежние suites, full/core/manual F5/DPI/performance не повторены.
Прежняя передача сохранена [побайтно](CODEX_HANDOFF.history-20261109-2.md).

## Пример компактного HUD C — 2026-11-09

По U показан [P-макет C](art/status-compact-c-20261109/README.md): нынешние полосы,
до3 значков/+N без чисел, раскрытие пяти со счётчиками при hover и существующая
правая карточка. Восемь GPU PNG, без внедрения; текущий hover-only сохранён.
Isolated probe PASS: core/RNG/якоря/геометрия карточки; patch восстановлен побайтно.
Независимое APPROVE; SHA8 кадров/3 скриптов, diff/ссылки/архив/чужие33 PASS.
Нового арта/гаммы/механик нет. Прежние runtime suites, import/startup,
manual F5/DPI/performance/full/core не повторены.
Прежняя передача сохранена [побайтно](CODEX_HANDOFF.history-20261109.md).

## Скрытие всего ряда статусов и пробы вертикальной компоновки — 2026-11-08

По уточнению U без hover скрываются значки/числа/+N вместе с подложкой;
геометрия/picking/полосы и воплощённые эффекты прежние.
[Пакет](art/status-hover-layout-20261108/README.md) также содержит две запрошенные
P-пробы A/B с вертикальными полосами или статусами, без внедрения нового расположения.
Isolated import/startup PASS, GPU945/0, headless114/0, независимое APPROVE;
пробы core/RNG unchanged, временный isolated-patch восстановлен побайтно.
Ручные F5/DPI/performance/full/core и прежние hub suites не повторены.
Прежняя передача сохранена [побайтно](CODEX_HANDOFF.history-20261108-14.md).

## Аудит и план проектирования хаба — 2026-11-08

После внедрения значков `29c70f87` выполнен порученный осмотр UI хаба.
[План H0–H5](HUB_DESIGN_PLAN.md) описывает подготовку, навигацию, кнопки,
информацию, перенос прежних действий и анимированные диорамы; это предложение.
[Пакет](art/hub-ux-audit-20261108/README.md):24 GPU кадра,12 опорных в Git,
isolated probe62/0 и независимое APPROVE. Сцены/код/гамма хаба не менялись;
manual F5/DPI/performance/human usability/full/core не проверялись.
Прежняя передача сохранена [побайтно](CODEX_HANDOFF.history-20261108-13.md).

## Внедрение силуэтов и hover-панели№4 — 2026-11-08

Main, based4b0ef80c8b4c09a7a8e7d571f4b100d5287bc2b. По U24 простых значка
и серая компактная подложка№4 внедрены в отдельный новый каталог.
16px побайтно,32px nearest2×, UI-рамки прежние. Hover-only панель растёт,
нахлёст0–4px, торцы12px, все числа после рисунков; якорь/DTO/picker сохранены.
[GPU-пакет](art/status-silhouette-integration-20261108/README.md).
Isolated import/startup, builder100/99sidecars PASS; GPU1503/0, headless114/0;
независимое APPROVE. Full/core/ручные F5/zoom/DPI/performance не запускались.
Отчёт test_reports/status-silhouette-integration-20261108/validation.json.
Прежние gates не повторены; далее уже поручены аудит хаба и план, без реализации хаба.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261108-12.md).

## Простые силуэты24 состояний — 2026-11-08

Main, based477360498a6242ff819a7615c0121dea56a2fac. По U собран
[новый набор24 пиктограмм](art/status-icons-silhouette-20261108/README.md):
1–2 плоских цвета, минимум деталей,16px. PixelLab24 исходника и2 коррекции,
130generations;26 raw сохранены. Подготовка14² на16², alpha0/255, поле≥1px.
Листы до/после и ряды с/без чисел/подложки; макет над магом на прежнем H1-кадре.
Размеры/палитры/alpha/хеши/повторная сборка, ссылки/diff/архив/33 чужих файла проверены.
Отчёт: test_reports/status-icons-silhouette-20261108/validation.json.
Runtime не изменён; Godot и прежние gates не повторены. Ждёт отзыва U по узнаваемости.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261108-11.md).

## Цвет компактной hover-подложки №4 — 2026-11-08

Main, basea36c4143b70324b7c6c2e78aeca68d8b2a3486bb. U выбрал форму №4,
попросил проработать цвет. [Одна правка PixelLab](art/status-hover04-color-20261108/README.md):
нейтральная серая середина, приглушённая бронза; usage6generations.
Alpha совпала побайтно,128×48 и компактная геометрия сохранены.
Листы до/после1/3/6, все24 мотива и макет над магом; runtime не менялся.
Проверены размеры/alpha/хеши/повторная сборка, ссылки/diff/архив/33 чужих файла.
Отчёт test_reports/status-hover04-color-20261108/validation.json.
Godot и прошлые runtime gates не запускались; новая палитра ждёт отзыва U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261108-10.md).

## Пять отдельных hover-подложек — 2026-11-08

Main, base880549acf0f734f5b61e8eb169f1677666eaae2a. По U подготовлены пять
[растровых предложений](art/status-hover-five-concepts-20261108/README.md):
железо/кожа/сланец/бронза/дерево. PixelLab5×6=30generations, исходники128×48.
Листы1/3/6 эффектов показывают расширение40/68/100px и нахлёст0/2/4px;
второй лист — макет над персонажем на прежнем кадре, не runtime-снимок.
PNG/хеши/геометрия/повторная сборка, diff/ссылки/архив/33 чужих файла проверены.
Отчёт: test_reports/status-hover-five-concepts-20261108/validation.json.
Godot и прежние runtime gates не повторялись. Выбор U ожидается, подключения нет.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108-9.md).

## Подложка ряда только при наведении — 2026-11-08

Main, basee76bd01a5f875a039d8d5712c79282ee76c71ddd. По U общий фон дерева/железа
виден только при hover фигуры/ряда; значки и числа всегда видимы и не сдвигаются.
StyleBoxTexture переиспользует существующую панель; ряд включён в общий depth picker.
[Пакет с парами idle/hover](art/status-icon-frame-20261108/README.md).
Isolated import/startup PASS; counter34/0, status158/0, icons418/0, vital278/0,
hud_input163/0, visual_scene106/0 =1157/0; headless status96/0+counter4/0.
Независимое APPROVE. Пустой ряд/смерть/уход курсора скрывают подложку;
выбор и открытая карточка сами её не удерживают. H1-кадры используют тестовые DTO.
Full/core, ручные F5/мышь/движение/zoom/DPI/performance не запускались.
Отчёт test_reports/status-hover-backing-20261108/; ждёт визуального отзыва U.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108-8.md).

## Числа непосредственно на значках — 2026-11-08

Main, base67e4269db261f5d7a733576e543354d7e552670c. По U счётчики уменьшены
с12 до10px и наложены на разные углы прозрачного A: стаки слева сверху,
срок справа снизу, без плашек. Рамки панелей UI и поля данных прежние.
[Пакет и обновлённые кадры](art/status-icon-frame-20261108/README.md).
После того как U сам закрыл интерактивную игру, isolated import/startup PASS;
counters22/0, status146/0, icons412/0, vital278/0 =858/0; независимое APPROVE.
Проверены пиксели и углы100/75%, нулевые стаки,99+,переполнение; H1-кадры
используют тестовые DTO. Full/core, ручные F5/движение/zoom/DPI/performance не запускались.
Отчёт test_reports/status-counters-overlay-20261108/; ждёт визуального отзыва U.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108-7.md).

## Рамки только в интерфейсе — 2026-11-08

Main, base970f2a961fe7b6cb7ea5122b50db1b2b19c4ede0. Уточнение U: у персонажей
рамки не нужны. IsoVisual выбирает прозрачные A16; дерево/железо остаётся
в карточке и нижнем осмотре UI. Числа/позиции прежние, новых генераций нет.
[Пакет и обновлённые кадры](art/status-icon-frame-20261108/README.md).
Isolated import/startup PASS; counters19/0, status146/0, icons412/0; независимое APPROVE.
Кадры75/100% используют тестовые DTO в H1; ручные F5/движение/zoom/DPI,
performance и full/core не запускались. Отчёт test_reports/status-world-icons-20261108/.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108-6.md).

## Дерево/железо под значками, числа без плашек — 2026-11-08

Main, base e025abf93837acc575241677d8eb34daa3c3d402. По U48 композиций16/32
сохраняют прежние24 A поверх новой панели PixelLab (usage10);
стаки/срок/+N имеют только контур глифов. [Пакет и кадры](art/status-icon-frame-20261108/README.md).
Исходные A сохранены; гамма/полосы/механики и геометрия HUD прежние.
Builders,50 sidecars, isolated import/startup PASS; icons412/0, status146/0,
vital278/0, counters19/0, launcher37/0. Независимое ревью APPROVE;
перерисовка дочернего StatusHud дополнена явной подпиской на resize viewport.
GPU RGBA48 композиций равны A поверх панели; кадры75/100% — тестовые DTO в H1.
Отчёт test_reports/status-counters-no-panel-20261108/; full/core,
ручные F5/движение/zoom/DPI/performance не запускались. Ждёт отзыва U.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108-5.md).

## Значки A: игровые размеры и показ — 2026-11-08

Main, base87a981caf12f11224795184f4531a1a6bcff9cee. U выбрал A для всех24 мотивов.
[Пакет](art/status-icons-a-20261108/README.md) содержит проверенные области A,
4 восстановления края PixelLab (usage24), native PNG16/32 и GPU-кадры75/100%.
48 импортированных текстур равны PNG по RGBA; нижний ряд/цветной осмотр,
карточка и опубликованные состояния клеток используют новый каталог.
Поле/рука сохраняют геометрию; правила боя, гамма и сцены опасностей не менялись.
Владельцы: [ART](ART_DIRECTION.md), [HUD](BATTLE_HUD_SCENES_V1.md#значки-состояний-a--2026-11-08).
Свежие builder/import/startup PASS; адресные UI gates869/0, launcher37/0.
Независимое ревью APPROVE после исправления подписи настенной и списка совместных ловушек.
Снимки используют тестовые DTO на реальном H1-поле, не игровой сценарий.
Отчёт test_reports/status-icons-a-20261108/; full/core, ручные F5/zoom/DPI/performance
не запускались. Выбор A принят, итоговые размеры ждут отзыва U.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108-4.md).

## Растровые значки в стиле игры — 2026-11-08

Main, base47605034978ec9140a63423bc5d7f6ed8a58cd67. По U прежние SVG-схемы
переведены в [стилевую пробу PixelLab](art/status-icon-style-20261108/README.md):
3 листа384×512 RGBA,24 семейства×3 мотива,72 рисунка. Стилевой референс —
одобренный Grey Bastion; выбор остаётся P без runtime-интеграции.
Владелец [ART_DIRECTION](ART_DIRECTION.md); raw, запросы без секрета, job IDs,
usage и галерея сохранены. Фактический расход75 generations.
PNG/alpha/побайтная сверка API, повторная сборка HTML и локальные ссылки PASS.
Независимое APPROVE как концептов; сетка смещена, крайние элементы касаются
границ. Автонарезка128×64 недопустима; отдельные16px и показ при75% ещё не приняты.
Отчёт test_reports/status-icon-style-20261108/. Godot/full/core и ручные
F5/движение/zoom/DPI/performance здесь не запускались; прежние1123/0 не повторены.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108-3.md).

## Компактный HUD, осмотр по ПКМ и предложения значков — 2026-11-08

Main, basead8cf7c349705231d74fa488ac856b0348da6adc; UI commit
d0832d083556ca89bf2c157387ac74694059b550. По U удалён пустой слот сообщений
над картами без изменения геометрии при новых статусах. Карточка только по ПКМ;
drag камеры/отмена пустым ПКМ сохранены, обычный ЛКМ по врагу снова click_attack.
Владельцы [HUD](BATTLE_HUD_SCENES_V1.md), [ввод](TACTICAL_BATTLE.md);
[кадры](art/compact-hud-rmb-20261108/README.md).
Изолированные import/startup PASS; status146/0, card119/0, camera112/0,
authoring370/0, input163/0, execution61/0, click_attack152/0.
Ревью APPROVE после устранения перекрытия сообщения карточкой.
Отчёт test_reports/compact-hud-rmb-20261108/; исходный runner
demo-21b139795a254900ba8446e41556edcc. Full/core, ручные F5/движение/zoom/DPI/
performance не запускались; прежние результаты не объявляются повторёнными.
Также по U подготовлен [лист72 векторных эскизов](art/status-icon-proposals-20261108/README.md)
и фактический инвентарь. Это предложение символов, не финальный арт/внедрение.
Ожидаются выбор U и оценка читаемости в реальном размере.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108-2.md).

## Стабильные подсказки и цветные статусы — 2026-11-08

Main, base6f3cb90436ebce5fc038bbe7a1160efc1a032570. По U удалены DeckSummary и
обычная жёлтая инструкция; компактный осмотр и подсказки получили стабильные
высоты. Цвета статусов едины для осмотра/карточки, источники published/live DTO прежние.
Владельцы [HUD](BATTLE_HUD_SCENES_V1.md) и [ART](ART_DIRECTION.md);
[кадры](art/stable-status-hud-20261108/README.md).
Isolated import/startup PASS; status136/0, card105/0, input163/0, authoring370/0,
camera111/0, execution61/0, mage_presenter164/0, mage_deck_ui141/0.
Независимое ревью APPROVE. Две прежние layout-ошибки status устранены. Эталон мага согласован с14 скрытыми
сводками и22 прежними высотами300; отдельный baseline исходного HEAD сохранён.
Отчёт test_reports/stable-status-hud-20261108/, verified-checks.json;
исходный runner demo-ca72cb79a5074dc6b73fc73f96227f4d.
Full/core, ручные F5/движение/zoom/DPI/performance не запускались; отзыв U ожидается.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261108.md).

## Правая карточка персонажа — 2026-11-07

Main, base012db0a08eb19e22287b5abb170dd342eee74695. По U добавлен независимый
правый overlay без сдвига поля/камеры и перекрытия руки. Выбор/ввод и публикация
описаны в [HUD](BATTLE_HUD_SCENES_V1.md#карточка-персонажа-справа--2026-11-07);
[нативные кадры](art/character-card-20261107/README.md).
Isolated import/startup PASS; card98/0, HUD input163/0, authoring370/0,
inspection126/0, camera111/0, execution61/0. Первичный launcher6/2/0;
после поправок fixture адресные повторения PASS. Независимое APPROVE после
исправления показа временной брони и пустого статуса. Отчёт
`test_reports/character-card-20261107/`, runner demo-e43fcf3cdc9b4d13900911aac246b128.
Full/core и ручные F5/движение/zoom/DPI/performance не запускались;
прежние проверки не объявляются повторёнными. Визуальный отзыв U остаётся открытым.
[Предыдущий HANDOFF сохранён побайтно](CODEX_HANDOFF.history-20261107-16.md).

## Приглушённые полосы и компактный урон — 2026-11-07

Main, base2a9288b1ee41f9def801e238e3bff50578829027. По отзыву U приглушена
палитра HP/брони/равновесия, размеры и резкость чисел сохранены. Обычный урон
тёплый белый; новые результаты той же цели/клетки слегка перекрывают старые,
учитывая их возраст, без изменения суммы/контакта/after/срока жизни.
Владелец — [показ](BATTLE_PRESENTATION_REWORK.md); [кадры](art/muted-bars-damage-stack-20261107/README.md).

Isolated import/startup PASS; damage_feedback63/0, unit_vital_bars278/0,
current_art_zoom520/0, unit_visual45/0, visual_scene106/0, consequences2096/0,
environment364/0, camera111/0, execution61/0 и арт-gates runner PASS.
Launcher25/1/0: status82/4, из них2 старые layout-ошибки и2 устаревшие expected-color.
После поправки только тестового цвета isolated status84/2, прежний layout.
Contact379/0 расширен до35 попаданий и явного переноса в соседнюю колонку:
focused414/0. GPU просмотрены, независимое ревью APPROVE.
Отчёт test_reports/muted-bars-damage-stack-20261107/;
runner demo-b6d0084fcec8442fb941aeb2ef143bf8. Full/core, ручные F5/движение/zoom/DPI/
performance не запускались; прежние проверки не объявляются повторёнными.
33 чужих файла сохранены; [прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-15.md).
Предложение по карточке персонажа справа обсуждается; UI детализации не внедрялся.

## Резкость цифр полос — 2026-11-07

Main, baseef72c0a04d45da97f5f3690ac059ee791b805460. По замечанию U устранено
масштабирование сглаженных цифр HP/брони: целый экранный кегль и baseline,
приватный Jersey20 без мутации общего шрифта. Размеры/цвета полос и механики
прежние. Владелец — [показ](BATTLE_PRESENTATION_REWORK.md),
[кадры до/после](art/vitals-crisp-numbers-20261107/README.md).

Свежие isolated import/startup PASS; current_art_zoom520/0, unit_visual45/0,
visual_scene106/0, contact327/0, consequences2096/0, environment364/0,
camera111/0, execution61/0, запущенные арт-gates PASS. Launcher23/2/0:
status84/2 — две прежние layout-ошибки; unit_vitals276/2 — новый sampler
захватывал нижнюю тень HP. После поправки только координаты центра теста
isolated повтор278/0. Negative control со старым runtime246/32 провалил
все32 новые проверки резкости; финальный исходник восстановлен побайтно.
Независимое ревью APPROVE; GPU75/100/125/113% просмотрены. Отчёт
`test_reports/vitals-crisp-numbers-20261107/`; runner demo-7137574fab1a4622bd49c2ec633a2d28.
Full/core, ручные F5/движение/zoom/DPI/performance не запускались;
художественная приёмка открыта, прежние проверки не объявляются повторёнными.
33 чужих файла сохранены; [прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-14.md).

## Визуал полос здоровья, брони и равновесия — 2026-11-07

Main, base351c91a6451c1ba91e0bdce8db88776e8b320807. По U внедрена общая
проработка ресурсов; точные размеры/палитра/семантика —
[контракт показа](BATTLE_PRESENTATION_REWORK.md), направление — [ART_DIRECTION](ART_DIRECTION.md).
[Кадры до/после, галерея классов и текущий бой](art/unit-vitals-polish-20261107/README.md).
Рамка на75% не пропадает; янтарный запас остаётся второстепенным, цифры
HP/брони чёрные. Дробный максимум брони учитывается без подъёма до1.
Изменения только presentation; прежний общий урон над целью и тайминг сохранены.

Isolated import/startup PASS; unit_vital_bars245/0, current_art_zoom520/0,
unit_visual45/0, visual_scene106/0, contact327/0, consequences2096/0,
environment364/0, camera111/0, execution61/0; арт-gates выбранного runner PASS.
presentation_status84/2 — те же две layout-ошибки по прежнему baseline66/2,
здесь baseline не повторялся. Launcher24/1/0, не полный PASS; Python launcher37 PASS.
Первый прогон выявил реальную потерю рамки/высоты баланса на75% и неполный fixture;
после исправлений весь выбранный набор повторён. GPU кадры просмотрены,
независимое ревью APPROVE. Отчёт test_reports/unit-vitals-polish-20261107/;
runner demo-48064b03e699428696bddfb05c4a6105. Full/core, ручные F5/движение/
zoom/DPI/performance не запускались; художественный отзыв U открыт.
33 чужих файла сохранены; [прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-13.md).

## Тоньше полосы, чёрные цифры и рамка — 2026-11-07

Main, basef8dd00269bf2f5b1b91607b3ff09a24d6149ed7c. По U размер полос48×12→48×11,
цифры чёрные, рамка1px чёрная. Пустая подложка светлее для читаемости нуля;
заливка и прогноз помещаются внутри рамки, малый остаток не перекрыт краем.
Владелец — [показ](BATTLE_PRESENTATION_REWORK.md); механики/цифры урона прежние.
Isolated import/startup PASS; unit_visual_contract45/0, contact327/0;
presentation_status84/2: только прежние две ошибки размеров поля (baseline66/2
подтверждён прошлым этапом). Launcher4/1/0, не полный PASS; GPU просмотрены, независимое ревью APPROVE.
Первый TTF import прервался, неизменённый повтор PASS; прежняя причинная
связь с preload не доказана. Малый остаток под рамкой затем исправлен и проверен.
Отчёт test_reports/vitals-bar-trim-20261107/; runner demo-7135743558574b0790abc72da7dd1a91.
Full/core, ручные F5/движение/zoom/DPI/performance и прежние проверки не повторялись.
33 чужих файла сохранены; [прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-12.md).

## Урон над получателем и числа внутри полос — 2026-11-07

Main, baseab78ddbad1b259126d4e155d75014cbf47c7ea76. По повторному уточнению U
общая цифра урона теперь над target, включая ловушки, DOT, self и внешнего мага.
Источник без фигуры/после смерти не скрывает результат; отсутствующая цель
не заменяется автором. Сумма и момент контакта, after и очередь сохранены.
Полосы HP/брони48×12 содержат текущие числа, включая дробь/ноль;
HP зелёное, броня металлическая, прогноз/равновесие остаются отдельными.
Правила — [показ](BATTLE_PRESENTATION_REWORK.md).

Isolated import/startup и12 отдельных тестов PASS; presentation_status76/2:
те же две ошибки размеров поля подтверждены на исходном base66/2,
новые10 проверок полос PASS. Launcher14/1/0, не полный PASS.
Первый чистый импорт остановился при preload TTF из global class;
после перехода на общий lazy runtime load чистый импорт/startup PASS.
Отчёт test_reports/recipient-vitals-20261107/; runner demo-4f39a64ee7b841d5b5f5999f5676e7d4.
GPU цифры/полосы просмотрены; независимое ревью APPROVE. Full/core, ручные F5/движение/zoom/DPI/performance
не запускались; прежние арт/HUD-проверки не считаются повторёнными.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261107-11.md); 33 чужих файла сохранены.

## Общий урон сразу и цифры ловушек — 2026-11-07

Main, base92cae65dedab2fc30934c0c9a51c31805e2e847b. U уточнил предыдущий
результат: одно общее число вместо HP/брони, цифру сразу и убрать лишнюю
паузу после урона; ловушки тоже показывают нанесённое. Реализованы сумма
actual HP/расхода брони/щита и origin_cell для ловушки; убраны ожидание
цифры50мс, hit-stop35мс и hold шипов700мс. Возврат/смерть, выдвижение40мс,
втягивание100мс и after сохранены. Упор связывает только подтверждённый
соседний mandatory результат по строгому witness, без объединения after.
Контракты — [показ](BATTLE_PRESENTATION_REWORK.md), [ловушки](ENVIRONMENT_HAZARDS_V1.md).

Финальный isolated import/startup PASS; damage_feedback63/0, contact324/0,
attack_styles601/0, consequences2096/0, environment364/0, ranged238/0,
mage343/0, reactions1426/0, owned64/0, hazards_ui118/0; launcher12/0/0.
Python launcher37 PASS, независимое APPROVE; GPU смешанный удар/ловушка
просмотрены. Отчёт test_reports/total-damage-feedback-20261107/;
runner demo-ef0b43bcd98c4d44ac99466c2c74550e. Промежуточные тестовые
ожидания и поздний показ отдельного push_damage исправлены и перепроверены.
Full/core, ручные F5/движение/zoom/DPI/performance не запускались;
огонь29/HUD отдельно не повторялись. 33 чужих файла сохранены.
[Прежняя передача побайтно](CODEX_HANDOFF.history-20261107-10.md).

## Цифры нанесённого урона у атакующего — 2026-11-07

Main, base533a3f743352d75b44b32147732f96408fa9d888. По уточнению U
HP/расход брони/щита и нулевой результат перенесены к actor события,
без дублирования у получателя. Восстановление/статусы остаются у цели;
погибший/отсутствующий/нулевой/self источник не создаёт цифру урона.
Переполнение стека сверху размещается в соседней колонке или ниже занятых
подписей. Контракт — [второй срез](BATTLE_PRESENTATION_REWORK.md),
боевые события/значения и core/preview/queue/RNG/save не менялись.

Свежий isolated import/startup; GPU presentation_contact337/0,
presentation_consequences2044/0, presentation_environment364/0,
presentation_ranged252/0, presentation_mage349/0,
battle_presentation_owned64/0; launcher8/0/0. Независимое APPROVE.
Первый прогон выявил уход лечения за верх экрана и неверный тестовый
oracle без item healing; исправлены, весь выбранный набор повторён.
GPU chain-wall просмотрен. Отчёт test_reports/damage-at-attacker-20261107/;
runner demo-e119ce141e4a4547ac658cd907303f6e. Full/core и ручные
F5/движение/zoom/DPI/performance не запускались; огонь/шипы/HUD не перепроверялись.
33 чужих файла сохранены. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-9.md).

## Внедрение принятого natural02-middle огня29 — 2026-11-07

Main, base39518d9fc36254b8be0910489675683bf501df89. U принял последний огонь29
и поручил внедрение. [Пакет](art/fire29-natural-integration-20261107/README.md):
неподвижный исходный пол, постоянная маска, семь неизменённых PNG PixelLab,
12×120мс. Текущий terrain сохраняет прежние часы/геометрию/Y-sort/lifecycle;
shader учитывает родительский fade. Новых генераций и механик нет.
Стандартный fix_alpha_border менял прозрачную кайму; отключён в девяти
закреплённых import sidecar, проверяемых сборщиком.

Свежий isolated import/startup и четыре адресных GPU-теста PASS:
fire29_animation117/0, fire29_overlap31/0, visual_scene_contract106/0,
dungeon_room_comparison1983/0; launcher6/0/0. Все24 кадра при128/384 точно
совпали по RGBA с принятой пробой, WebP12×120мс PASS. Независимое APPROVE
для фиксированного runtime-патча;33 чужих файла сохранены. Отчёт:
test_reports/fire29-natural-integration-20261107/; runner demo-4e1bf2a8418e47b9856e1396013d8072.
Full/core, ручные F5/движение/zoom/DPI/performance не запускались.
Артовая цель принята U; текущая игровая приёмка остаётся отдельной.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-8.md).

## Ожидание художественной приёмки огня29 — 2026-11-07

Main, base6f01a1b633e80d7937ad93a00192d56407dbee28. Цель переведена в BLOCKED:
после трёх последовательных goal-ходов отсутствует обязательный отзыв U
о показанном natural02-middle. Сам кандидат, выборка и хеши двух превью
перепроверены и не изменились; новые генерации, внедрение и тесты не выполнялись.
Техническое APPROVE предыдущего этапа не заменяет художественную приёмку.
Состояние ожидания: test_reports/fire29-natural-20261107/continuation12/awaiting-art-audit.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-7.md).

## Объёмные языки29 из опорных поз PixelLab — 2026-11-07

Main, base2e3328acb3b09bc278f9458c4c0d80401184cf96.
[Продолжение пакета](art/fire29-natural-20261107/README.md):53 генерации,
7 завершённых запросов. VFX12 стал зубчатым/неподвижным,13 вернул его
без изменений — прежний recipe недоступен через старый continuation.
Перенос07 постоянными масками дал жёсткие полосы и отклонён после GPU.
Нейронные опорные позы и V3 дали более объёмный natural29-02; его крайние
кадры имели скачок фактуры. Последний показ берёт только raw1..7..2,
12×120мс, с одной постоянной маской и исходным неподвижным полом.
Это композиция поз PixelLab без локальной дорисовки/деформации.
Показан прямо в чате, ответ U ожидается; цель остаётся активной.

Свежие isolated GPU12×2 размера и оба WebP RGBA/тайминг PASS;
независимое ревью APPROVE для показа U. Риск — реверс может читаться
механически; реальное воспроизведение reviewer не заявляет. Helper-дельта
APPROVE. Полный ledger PASS:40 запросов/38 completed,111 raw PNG+384 atlas RGBA;
суммарно319.28936458333334 генерации, pending jobs нет. Отчёты/снимки:
test_reports/fire29-natural-20261107/, continuation12/.
Runtime/шипы/HUD и1688 исходных файлов сохранены. Full/core, новый полный
import и ручные F5/движение/zoom/DPI/performance не запускались; прежние
проверки не повторены. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-6.md),
его CRLF защищён адресным правилом .gitattributes.

## Естественный огонь29: движение, объём и распределение — 2026-11-07

Main, base cf41ed0fbd6b7f910589d3dd3ee63a1b3134053a.
U поручил работать до приемлемого результата. [Пакет проб](art/fire29-natural-20261107/README.md):
31 завершённый запрос PixelLab,82 исходных PNG и320 RGBA-вырезок VFX;
расход266.28936458333334 генерации. API422 и DNS до соединения сохранены;
повторных POST с прежними ключами нет, jobs завершены. VFX01 отвергнут U;
в07 движение заметно, остальное приемлемо кроме формы/расположения языков.
VFX11 распределяет их по поверхности; показан, ответ U ожидается. Независимое
арт-ревью REQUEST_CHANGES: свечеподобные силуэты, меньшее перекрытие края.
Цель остаётся активной; runtime/шипы/HUD не менялись.

Свежие provenance/atlas/оба WebP PASS,32×50мс. GPU capture07/10/11 PASS
в ранее импортированном isolated project; новый полный import не заявляется.
Helper-ревью APPROVE после защиты от смешения capture и неполных manifest;
пробы пропущенного кадра/загрузки и повторного label отклонены ожидаемо.
Отчёт test_reports/fire29-natural-20261107/;1688 исходных файлов сохранены.
Full/core, ручные F5/движение/zoom/DPI/performance не запускались; прежние
проверки/HUD-ревью не повторены. Технический PASS не художественная приёмка.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-5.md).

## Дорисовка низких языков29 и нижняя рука — 2026-11-07

Main, base0deb7c5ef9e2b2a083e353e5418d988c45cddef2.
U попросил заметное низкое нарастание языков через PixelLab вместо изгиба.
[Кандидат](art/fire29-growth-20261107/README.md): три завершённых запроса,
51 raw PNG,17 генераций. Выбраны7 неизменённых поз motion01,12 слотов×120мс,
сборка среди соседних тайлов и в номинальном128×96. Motion02 отклонён за
смену палитры/дрожание. Исходная палитра не побайтно сохранена; новый арт
остаётся кандидатом, runtime-огонь прежний. SHA/raw/маска/экспорт PASS,
независимое техническое ревью кандидата APPROVE; художественная приёмка отдельно.

Отдельный commit9d7ae928680fdf2752d3c6c6b1b8dc81484e42a8 убирает общую серую
подсказку H1 и ставит карты у нижнего края. Status/ошибки/terminal-сообщения
сохранены. [Контракт](BATTLE_HUD_SCENES_V1.md#нижняя-граница-руки--2026-11-07).
Свежий isolated demo-4be21bfba38a402b8880410cf3072793: import/startup PASS,
HUD authoring310/0, input163/0, hero_hub_ui44/0, mage_deck_ui140/0,
включая active/terminal/faulted при1280×720. Независимое HUD-ревью APPROVE.
Предыдущие проверки обнаружили минимальную высоту колонки; root замерил
размеры, скорректированы отступы/пустые резервы, затем адресный набор прошёл.
Логи/снимки/сохранность: test_reports/fire29-growth-hud-20261107/.
Full/core, ручные F5/zoom/DPI/performance и художественная приёмка открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-4.md).

## Кончики огня29 за границей тайла — 2026-11-07

Main, base6d4017bc0e16b10fb18a3e0f59724bdd2f40d75f. По уточнению U слегка
усилен огонь29 и снято ромбовое обрезание исходных языков. Основание остаётся
в ромбе, движение/часы/Y-sort прежние; новых поз или генераций нет.
[Пакет и снимки](art/fire29-overlap-20261107/README.md).
Свежие isolated import/startup PASS; fire29_overlap114/0, fire29_animation165/0,
visual_scene_contract106/0, dungeon_room_comparison1983/0. Два builder --check PASS,
независимое ревью APPROVE. Промежуточные неуспешные проверки описаны в пакете;
full/core, ручные F5/движение/zoom/DPI/performance и художественная приёмка открыты.
Сохранность: test_reports/fire29-overlap-20261107/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-3.md).

## Выбранный огонь29 подключён к текущему бою — 2026-11-07

Base f948431d9d2fe61ba6a1c053a93ce828937d3f6a, main; исправление плиты e793b571.
U разрешил внедрить показанную усиленную анимацию29. [Пакет](art/fire29-integration-20261107/README.md):
96 слотов/80мс,6 общих атласов, локальные pause/retire/reuse. Путь текущего Hub
использует выбранную поверхность на полном тайле без боковины исходного блока.
Новых генераций/поз нет; source/raw/отбор сохранены.
Builder --check PASS. Isolated import/startup и fire29_animation165/0,
environment_visual_contract56/0, hazards_ui118/0, acid247/0, visual_scene106/0 PASS.
Первый dungeon_room1982/1 — устаревшее ожидание статичного огня; после обновления
assert повторные import/startup PASS, dungeon_room1983/0. Независимое ревью APPROVE.
Выбор арта подтверждён U; новая посадка и движение в игре требуют отдельной оценки.
Full/core и ручные F5/движение/zoom/DPI/performance не запускались.
Сохранность/снимки: test_reports/fire29-flush-spikes-20261107/ и два GPU отчёта в README.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107-2.md).

## Плоская поверхность плиты01 — 2026-11-07

Base f948431d9d2fe61ba6a1c053a93ce828937d3f6a, main. U показал выступающий
торец после предыдущей подгонки. [Исправление](art/spike-flush-20261107/README.md)
берёт внутреннюю плоскость исходника; кадры/40мс прежние. На каменном полу
соседних клеток сравнение со старым вариантом воспроизводит и устраняет фаску.
Isolated import/startup, environment_visual_contract56/0 и hazards_ui118/0 PASS;
GPU три позы coverage1, mismatch0, unallowed0, прежний cap даёт1912 лишних пикселей.
Независимое техническое ревью APPROVE; ручная оценка U остаётся открытой.

## Полная подгонка выдвижной плиты к тайлу — 2026-11-07

Base328fb508e7a9924772f64c71ad4d4303307fdffd, main. U отклонил размер
внедрённой плиты01. Исправлено отображение полного исходного верха151×132
на тайл128×96 вместо центральной обрезки; поля девяти гнёзд сохранены.
Три позы, укол40мс, hold/retract, кальтропы и огонь29 прежние.
[Геометрия и снимки](art/spike-tile-fit-20261107/README.md).
Свежие isolated import/startup PASS; hazards_ui118/0,
environment_visual_contract56/0. Все три позы: покрытие1.0, mismatch0/65024,
неподдержанных пикселей вне ромба0; старый crop в отрицательном контроле0.7367.
Builder --check и независимое техническое ревью APPROVE. Ручная оценка U,
F5/движение/zoom/DPI/performance и full/core этим не подтверждены.
Сохранность файлов/33 чужих и документов — test_reports/spike-tile-fit-20261107/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261107.md).

## Резкие шипы в игре и усиление огня29 — 2026-11-07

Base1e750d3e1a99e62e28215d8882c9f9abf40ece59, main. Поручение U: внедрить
показанные шипы с резким выдвижением и ещё усилить движение огня29.
[Шипы](art/spikes-integration-20261106/README.md), commit df33a398:
плита01 переключает готовые позы за40мс, сохраняет after/hold700/retract100мс;
кальтропы03 имеют два300мс блика за15,6с. Боковины исходника скрыты, кончики
сохраняются маской. Хвост втягивания удаляет завершённую позу из клетки.
Первый isolated GPU прогон24 gates PASS и hazards_ui116/2; после очистки
повторные import/startup PASS, hazards_ui118/0. Смежные GPU: acid247/0,
environment_visual_contract39/0, contact300/0, environment364/0, reuse100/0.
Независимое ревью итогового кода APPROVE; исходные PixelLab-позы неизменны.

[Огонь29](art/fire29-readable-20261106/README.md): четыре более широких цикла
из26, частоты/фазы прежние,26/26 групп и145 raw проверены. Три новых jobs дали
51 PNG/6 генераций; два новых результата отклонены, применён один плюс три
расширения прежних raw. Активных jobs нет. 96 переходов, APNG и галерея1280/390
PASS; отдельное техническое ревью кандидата APPROVE. Огонь24 не менялся.
Низкая связанная кромка у левого края29 и плавность остаются оценкой U;
огонь не интегрирован. Сохранность7519 файлов (33 чужих), документов и
побайтной передачи проверяется отчётами test_reports/fire29-spikes-20261106/.
Full/core и ручные F5/движение/zoom/DPI/performance не запускались;
старые проверки вне новых gates не считаются повторёнными.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261106-4.md).

## Более заметное движение огня 24/29 и показ шипов — 2026-11-06

Base ecb49cd37da381ed7d9e8ca006861a771b0bfc56, main.
[Сравнение и ограничения](art/fire-readable-sway-20261106/README.md):
U подтвердил принцип полной сборки, попросил чуть заметнее движение.
Усилены 8 из 56 циклов; частота/фазы сохранены. Только raw PixelLab,
постоянные XY; у трёх проб отдельные ограничения контура/core и просмотр
source-over, прежние строгие gates не объявлены пройденными. Приёмка U открыта.
Четыре новых jobs завершены: 68 PNG, 8 генераций; активных запросов нет.
PASS происхождение PNG, 96 переходов, APNG, галерея1280/390, сохранность
7178 файлов, включая33 чужих. Независимое ревью фиксированного результата
записано в test_reports/fire-readable-sway-20261106/review.json.
Выдвижные шипы01 и кальтропы03 показаны из прежних кадров без изменений.
Runtime не менялся; Godot/core/full и ручные игровые проверки не запускались,
прежние APPROVE/проверки внедрения не повторены. Следующий шаг — отзыв U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261106-3.md).

## Полное покрытие огня 24/29 отдельными позами PixelLab — 2026-11-06

Base3ca6efe5f931525265480b14c3acc4a6d0be92f7, main.
[Пакет/галерея](art/fire-single-tongue-20261106/README.md): 56 исходных мазков
(30 у24,26 у29), raw RGBA в постоянных ROI и общий цикл7,68с. Полный тайл,
поверхность крупно, оригиналы рядом. U одобрил характер одиночной пробы;
готовые поля остаются кандидатами к выбору, без runtime-интеграции.
17 raw с точками/полосами исключены целиком; локальной дорисовки/деформации нет.
Короткие16-frame запросы лучше сохранили цвет, чем32-frame контроли;
отклонённые пробы, input/requests/raw и причины сохранены в пакете.
1217/1217 PNG побайтно сверены с API,65 завершённых jobs/173 генерации;
3 недоступных404 безPNG/terminal usage, наблюдаемый расход15 отдельно.
Очередь пуста. PASS56 групп/96 переходов/endpoint, браузер1280/390,
4856 файлов baseline, в том числе33 чужих и1613 runtime/tooling.
Независимое техническое ревью APPROVE. Godot/core/full и ручные проверки
не запускались; прежние APPROVE/проверки внедрения не повторены.
Кандидаты шипов предыдущего этапа сохранены побайтно.
Отчёты: test_reports/fire-single-tongue-20261106/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261106-2.md).

## Шипы и нерешённое колыхание огня — 2026-11-06

Base04473b6d4d567bb9e0805794a30722d9c092ab42, main.
[Пакет и галерея](art/hazard-motion-20261106/README.md): ловушка01 через три
позы прежнего PixelLab, кальтропы03 с двумя300мс бликами за15,6с. Это сборки
неизменённых пикселей провайдера на неподвижном исходнике; вне масок изменений0.
Независимое техническое ревью APPROVE, выбор U открыт. Для огня24/29 проверены
маски/окна, выделенный слой, ограниченная поза и интерполяция:44 raw PNG,
11 завершённых запросов/36 генераций; ещё один запрос явно отклонён422.
**Пригодное колыхание огня не достигнуто**, неудачные пробы не выданы за готовые.
Галерея1280/390px, тайминг/стык кальтропов, происхождение44/44 PNG и сохранность
4610 файлов baseline PASS. Godot/core/full/ручные F5/zoom/DPI/performance
не запускались; прежние проверки не повторены. Runtime не менялся.
Отчёты: test_reports/hazard-motion-20261106/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261106.md).

## Масочная микроанимация огня и кальтропов — 2026-11-05

По повторному поручению U сделаны [15 проб PixelLab](art/hazard-masked-retry-20261105/README.md):
по3 огня22/23/24/29 и три кальтропа03 по прежнему выбранному виду.
Сначала проверены два масочных пилота, затем13 запросов; всего60 raw PNG64²,
отдельно60 сборок256² без ретуши, расход15 генераций, баланс4612→4597.
Вне масок нет изменений во времени, первый и последний кадры всех15 совпадают.
Строгое совпадение с входом вне маски нарушено постоянной нормализацией alpha0/1.
Для кальтропов заданы2/2/3 смены блика, паузы4–10с; это показ исходных поз,
а не новые сгенерированные кадры. Огню ещё нужна оценка естественности движения,
кальтропам — заметности бликов. Приёмка пользователя открыта; серия не внедрена.
Метаданные пилотов уточнены после ревью, прежний снимок сохранён побайтно;
API payload и PNG не менялись. Godot/core/full/ручные проверки не запускались.
Отчёт: test_reports/hazard-masked-retry-20261105/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261105-3.md).

## Огонь, выдвижение ловушки01 и редкие блики кальтропов — 2026-11-05

По U сделаны [18 проб PixelLab](art/fire-spikes-animation-20261105/README.md):
по3 огня22/23/24/29, три перехода выбранной пары ловушки01, три пробы
статичных кальтропов03 по запросу2–3 редких бликов. Исходные состояния ловушки
выровнены до POST без перерисовки; история несданных SHA сохранена.
Получены186 raw PNG, расход87 генераций, баланс4699→4612.
Огонь23-01/24-01 площе, но меняют камень и имеют резкий сброс; строгий итог0/12,
подтверждён независимым просмотром всех60 кадров. Ловушка01-01 ближе по
движению;02 переключается,03 выдвигается сразу. Кальтропы0/3: лишние крупные
блики или растущие формы, видимый сброс фактуры на шве во всех трёх.
Сравнение выполнено по raw RGBA и на чёрном/сером/белом фоне.
Серия не внедрена; пользовательская приёмка открыта. Runtime не менялся,
Godot/core/full/ручные проверки не запускались; прежние результаты не повторены.
Отчёт: test_reports/fire-spikes-animation-20261105/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261105-2.md).

## Повторное колыхание нарисованного огня — 2026-11-05

По уточнению U в PixelLab V3 переданы исходные статичные рисунки22/23/24/29,
по3 варианта. [Галерея с исходником рядом и отчёт](art/fire-painted-sway-20261105/README.md).
10 запросов8→9 кадров и2 запроса4→5: всего12 клипов,100 raw PNG,88 генераций.
Перед POST четырёх последних запросов инструкция сокращена до позитивного
горизонтального движения; прежние отправленные запросы неизменны, история SHA сохранена.
Технически PASS100 API-byte matches, original/input SHA, margin, галерея/390px.
Художественно0/12: первые8 перерисовывают огонь;24-03 и29-01/02 спокойнее,
но масштабируют/смещают весь тайл;29-03 создаёт дугу/частицы. Огонь не внедрён.
Отчёт: test_reports/fire-painted-sway-20261105/. Прежние пакеты и33 чужих файла сохранены.

## Глубокая кислота без бортиков — 2026-11-05

По U жидкость теперь занимает полный ромб128×96 без рамки, ниже пола на8px.
[Снимки и проверки](art/deep-acid-full-tile-20261105/README.md).
Верх кладки следует за жидкостью, повторный sync не накапливает смещение;
FLOOR восстанавливает геометрию. Core/снимки/picking/Y-sort не менялись.
Свежий isolated import/startup PASS; GPU acid227/0, environment32/0,
visual106/0, dungeon1983/0, presentation_environment364/0; review APPROVE.
Core/full/ручной F5/performance не повторялись. Отчёт:
`test_reports/demo-afe6e9d35e8c4e539b668be43d780bf2/`.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261105-1.md).

## Выбранные кислота/кальтропы и глубокая кислота — 2026-11-05

[Внедрение и снимки](art/liquid-hazards-integration-20261105/README.md): прозрачная
acidfilm-05, блики caltrops03-01, отдельный DEEP_ACID=4 со смертью без трупа.
Старую кислоту05/01 опустили ниже края; C7 мелкая, D7 глубокая при свободной клетке.
BT исключает новую смертельную жидкость из маршрутов, player/forced вход разрешён.
PASS core9424/0, hazards165/0, move547/0, push636/0, core_reactions419/0;
GPU acid217/0, environment32/0, visual106/0, presentation_environment364/0,
dungeon1983/0. Runtime review APPROVE; hazards_ui91/2 воспроизведён на base84957c6b.
Full/ручной F5/performance не выполнены. `docs/.gdignore` исключает арт-архивы
из импорта (первоначально timeout120с и отказ animated WebP).
Отчёт: test_reports/liquid-hazards-20261105/; прежние артефакты и33 чужих файла сохранены.

По последнему уточнению U подготовлены [ровно12 повторных проб огня](art/fire-subtle-animation-20261105/README.md):
по3 для22/23/24/29. 396 API-byte matches,60 генераций; галерея/браузер PASS.
После просмотра всех кадров0/12 соответствуют ровному низкому колыханию;
fire24-03 кадр6 нарушает прозрачный отступ. Огонь не внедрён; новых запросов нет.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261105.md).

## Анимации опасностей и парные выдвижные шипы — 2026-11-04

По U получены [30 клипов PixelLab](art/hazard-animations-20261104/README.md):
по5 для огня29/23/24/22, кислоты01 «Зелёная плёнка» и кальтропов03.
30 completed,966 исходных кадров,153 генерации; сохранение байтов и браузерная
галерея PASS. Художественные требования не приняты: высокий огонь, дрейф камня/
цвета; fire24-01 имеет9 кадров с касанием края холста (margin FAIL).
Также нарисованы [10 пар ловушек](art/retractable-spike-traps-20261104/README.md):
спрятанные/выдвинутые шипы,10 исходных PNG и автономная галерея, проверки PASS.
Godot/интеграция не выполнялись. Отчёты: test_reports/hazard-animations-20261104/,
test_reports/retractable-spike-traps-20261104/, test_reports/hazard-animation-spikes-20261104/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261104-5.md).

## Двадцать низких вариантов огня21–40 — 2026-11-04

По новому отзыву U создана [серия цельных тайлов с низким огнём](art/fire-low-styles-20261104/README.md).
PNG1254²RGBA, точные промпты/SHA,20 встроенных изображений в автономной галерее.
PASS20 исходных байтов/SHA/alpha/кадров, масштаб70/100/160%,modal,390px/переносимость;
независимое ревью APPROVE. Сохранены360 исходных арт-файлов,33 файла предыдущей
серии и33 чужих файла. Отчёты: test_reports/fire-low-styles-20261104/.
Выбор U открыт; анимация/внедрение и Godot не выполнялись.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261104-4.md).

## Двадцать новых стилей огня — 2026-11-04

По U создана [серия20 прозрачных эффектов](art/fire-styles-20261104/README.md)
с экспериментами стиля, без внедрения. Сохранены PNG1254², промпты/SHA и автономная
галерея с отдельным эталонным тайлом. PASS20 исходных байтов/SHA/alpha/полный кадр,
21 встроенный ассет, оба режима, масштаб, modal,390px/переносимость.
Отчёты: test_reports/fire-styles-20261104/. Выбор U открыт; Godot не запускался.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261104-3.md).

## Кислота05/01 без каменного основания — 2026-11-04

По U выбранный цикл01 подключён в текущем окружении как самостоятельный
эффект на верхнем ромбе. Материалы пола и боковин сохранены во всех шести биомах.
[Пакет, GPU-снимки и границы проверки](art/acid01-integration-20261104/README.md).
Адресные проверки и независимое ревью APPROVE; hazards_ui105/2 остаётся красным,
те же сбои воспроизведены на base55d9605. Full/core и ручной плейтест не повторялись.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261104-2.md).

## Десять анимаций кислоты05 — 2026-11-04

По U [кислота05 анимирована в PixelLab десятью вариантами](art/acid05-animation-20261103/README.md).
10 completed,330 исходных PNG 256², листы, GIF и автономная галерея;
расход50 генераций, без повторных POST/отмен. В игру не внедрено.
PASS побайтный экспорт330 кадров, листы/GIF, галерея22 ассета, управление,
пропорции трёх размеров,390px/переносимость. Стык/мерцание и выбор открыты;
особенно заметно мерцание камня у03. Исходный результат не ретуширован.
Пакет хранит validation/browser-validation/usage; дополнительные отчёты —
`test_reports/acid05-animation-20261103/`. Godot/full/core/ручные F5 не запускались.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261104.md).

## Эталон текущего тайла и15 эффектов — 2026-11-03

По U [тайл текущей сцены](art/current-tile-reference-20261103/README.md) сохранён
новым эталоном: реальный прозрачный рендер, параметры, копии атласов/SHA.
На его основе созданы [по5 кальтропов, огней и кислот](art/hazard-variants-20261103/README.md),
с покрытием всей верхней грани.15 статичных PNG image_gen, промпты/источники,
общий лист, автономная галерея. Эффекты не внедрены; художественный выбор открыт.
PASS комплектность/исходные байты, галерея/390px/переносимость, сохранность33
чужих файлов. Godot только для изолированного GPU-экспорта эталона;
root import/full/core/ручные проверки не выполнялись.
Сводка и ревью — в пакете; логи test_reports/hazard-variants-20261103/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261103-6.md).

## Лучница14-04: idle2/4 и размер — 2026-11-03

По U idle1/5 заменены на2/4; по отзыву о размере фигура уменьшена на10%
вокруг прежней опоры. Смерть3/способность4, прочие модели и legacy сохранены.
[Отчёт, снимки, validation/review](art/archer-idle-scale-20261103/README.md).
PASS isolated import/startup; skins1074/0 headless и1130/0 GPU;
mage_archer_skins415/0 в обоих режимах, GPU zoom496/0, UI47/0, coverage53/0.
Сборщик43 результата/27 PNG/693 ячейки;37 остальных PNG/TRES побайтно прежние.
Независимое APPROVE. Full/core и ручная приёмка размера/стыков не заявлены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261103-5.md).

## Фиксация стилистики персонажей — 2026-11-03

По U текущие Воин11, Щитоносец02/17, Разбойник02, Маг02 и Лучница14-04
зафиксированы как эталоны в [ART_DIRECTION](ART_DIRECTION.md#зафиксированная-стилистика-персонажей--2026-11-03).
Уточнён приоритет над прежним форматом128²; качество игровых переходов,
посадка, zoom/DPI и performance не объявлены принятыми. Только документация,
runtime/ассеты не менялись; Godot/full/core не запускались.
Проверены diff, новые ссылки, сохранность входных правил, архива и чужих файлов.
Свидетельства: test_reports/character-style-20261103/validation.json.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261103-4.md).

## Маг02 и Лучница14-04 в игре — 2026-11-03

Внедрены выбранные idle1/5 и death3 обоим; Mage ability5, Archer ability4.
Портреты/обе команды, локальные idle-часы, полный кадр и штатный Tween;
боевые правила, RNG, preview, сохранения и прежние ресурсы сохранены.
[Отчёт, снимки и проверки](art/mage-archer-integration-20261103/README.md),
[контракт](CHARACTER_SKINS_V1.md). PASS isolated import/startup,
новые маршруты415/0 headless и GPU, skins1074/0 и1130/0, смежные и Python35/0.
Независимое APPROVE. Full/core и ручная художественная приёмка не заявлены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261103-3.md).

## Лучница14-04 и Маг02:30 анимаций PixelLab — 2026-11-03

По U созданы по5 idle/смертей/способностей каждого персонажа:
[Лучница](art/archer14-04-animation-20261103/README.md) и
[Маг](art/mage02-animation-20261103/README.md). Все30 задач completed,
990 PNG побайтно из API, расход150 генераций; отмен/повторных POST нет.
PASS990 кадров/990 ячеек/30 GIF, две автономные галереи по32 ассета,
браузер/390px, отрицательные SHA/metadata/input-копии и offline runner.
Независимое APPROVE обоих пакетов; художественный выбор клипов открыт.
Runtime не менялся, Godot/full/core не запускались.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261103-2.md).

## Пять переработок Лучницы14 — 2026-11-03

По U фигура14 переработана в14-01–14-05 с более компактными пропорциями.
[PNG, сравнение с Воином11/Защитником02, галерея и проверки](art/archer14-rework-20261103/README.md).
PASS5 уникальных PNG/5 исходных байтов,3 SHA референсов,8 кадров одинаковой
ширины, Edge headless/390px и переносимость; испорченный PNG отклонён.
Независимое APPROVE. Runtime не менялся; Godot/full/core не запускались.
Дальше — художественный выбор пользователя; анимации/внедрение не поручены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261103-1.md).

## Ещё10 вариантов лучницы — 2026-11-03

По U созданы женские концепты11–20; все10 PNG1254² побайтно из image_gen.
[Общий лист, галерея, промпты, происхождение и проверки](art/archer-variants-20261103/README.md).
PASS10 уникальных изображений,10/10 исходных байтов, Edge headless/390px,
переносимый HTML без PNG и сборка без выдач генератора; испорченный PNG отклонён.
Независимое APPROVE; художественный выбор пользователя остаётся открытым.
Runtime не менялся; Godot/full/core/ручные проверки не запускались.
Выбор, анимации и внедрение серии открыты; дальше — отзыв пользователя.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261103.md).

## Полный кадр персонажей с покрытием — 2026-11-02

По U промежуточная сетка выборки заменена покрытием исходных текселей у всех
текстурных production-фигур, включая прежние слои и NPC. PNG/геометрия/клипы,
палитры и игровые механизмы сохранены. [Отчёт/снимки/проверки](art/character-coverage-20261102/README.md).
Isolated import/startup и целевые GPU/headless проверки PASS; старый sampler
даёт18 ожидаемых FAIL нового oracle. Независимое APPROVE. Смежный
presentation_foundation141/2 одинаков на базе8f405fe и результате.
Full/core и ручная приёмка не заявлены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261102-4.md).

## Размер Разбойника и зернистость сцены — 2026-11-02

По U Разбойник уменьшен на10% вокруг прежней опоры. PNG/клипы сохранены,
picking следует профилю. Зернистость исследована сравнением256² кадра и
текущей дополнительной сетки128²; альтернативный shader остаётся пробой.
[Отчёт, игровые снимки и сравнение](art/rogue-size-sampling-20261102/README.md).
Isolated import/startup PASS; skins424/0, class UI40/0, attack styles611/0,
unit45/0, visual106/0, zoom496/0 GPU; legacy98/0 оба режима; probe22/0.
Независимое APPROVE. Full/core и ручная приёмка не заявлены.
Параллельный launcher-этап92bf0a1 сохранён; из-за пересечения импортов
performance не оценивается. Снимок launcher для наших checks — базаf9eea8b7.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261102-3.md).

## Автоочистка тестовых копий — 2026-11-02

Базаf9eea8b7. Launcher сохраняет3 последние завершённые тестовые копии,
`--keep-project` закрепляет нужную. Удаляется только `demo-<id>/project`,
результаты проверок остаются. [Контракт](REPOSITORY_STATE.md#автоочистка-тестовых-копий).
Неизвестные/активные копии защищены; native Windows process, reparse guards и lock.
[Аудит](../test_reports/auto-project-cleanup-20261102/): launcher35/cache15 PASS,
retention11 PASS+2 symlink skip, реальные Windows junction PASS;
py_compile/diff-check PASS. Native import/startup/HUD300/0 PASS. Независимое APPROVE.
Реальный render/full/core/ручная приёмка не заявлены; чужой runner, появившийся
во время импорта, не остановлен.36 пользовательских файлов SHA256 PASS.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261102-2.md).

## Очистка тестовых копий — 2026-11-02

База80201dd7; по запросу U удалены807 стандартных `demo-*/project` и одно
устаревшее поколение interactive-cache. Размер файлов: проект149,52→28,39 ГБ,
`test_reports`146,87→25,75 ГБ; сокращение121,12 ГБ. Единицы десятичные,
без учёта метаданных файловой системы; свободное место на D: выросло примерно
на125,35 ГБ за время удаления. Логи, manifest/timing, снимки, профили, сырые
трассировки, экспериментальные проекты и текущий кэш сохранены.
[Локальный аудит и точный список](../test_reports/cleanup-20261102/).
Границы808 путей/отсутствие активного runner проверены до удаления;
все цели удалены, текущий кэш сохранён,33 пользовательских файла SHA256 PASS.
Код не менялся; Godot/тесты не запускались. Автоочистка не добавлялась.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261102.md).

## Разбойник02: выбранные клипы внедрены — 2026-11-01

База541c6e5; U выбрал idle3/смерть2/способность3. short_cape подключён к
обеим сторонам боя и портрету; Guard использует выбранный ability3.
[Результат, снимки, исходные и итоговые проверки](art/rogue02-integration-20261101/README.md).
Isolated import/startup PASS; skins386/0 headless,424/0 GPU; class/UI/attack styles,
legacy fallback, смежные GPU PASS. Builder29 файлов/17 PNG/429 ячеек;
неполный skin отклоняется,4 отрицательных пробы PASS. Независимый APPROVE.
Full/core и ручная F5/zoom/DPI/художественная приёмка не заявлены.
Новой генерации и правок core/preview/queue/RNG/save/frozen нет.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101-9.md).

## Ещё20 концептов и9 анимаций разбойника — 2026-11-01

База4b6394d. В f8dfb1f сохранены10 новых магов и10 лучников; исходные одиночные
пробы не входят в счёт.20 уникальных PNG побайтно, автономная галерея23 карточки,
браузер/переносимость PASS; независимое APPROVE после исправления внешних путей.
[Статичные варианты](art/mage-archer-variants-20261101/README.md).
Выбранный Разбойник02 получил по3 idle/смерти/способности PixelLab:9 задач,
297 кадров,45 генераций. Структура/сохранность/автономная галерея/браузер PASS,
независимое APPROVE. Все3 idle и3 способности требуют приёмки стыка/возврата.
[Анимации и исходники](art/rogue-animation-02-20261101/README.md).
Runtime не менялся, Godot не запускался, выбор U открыт.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101-8.md).

## Выбран разбойник02; пробы мага и лучника — 2026-11-01

База2fb9018: U выбрал статичный образ Разбойника02. По следующему поручению
сделаны два концепта в том же масштабе: маг с посохом и лучник с луком.
Побайтная сохранность PNG, ссылки и diff проверены; визуальный просмотр ведущего
и game_scout. Runtime не менялся, Godot не запускался; обе пробы ждут отзыва.
[Артефакты и промпты](art/mage-archer-concepts-20261101/README.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101-7.md).

## Десять концептов разбойника — 2026-11-01

База81c5dc3: после слишком крупной первой пробы созданы10 отдельных вариантов
по пользовательскому референсу в масштабе Воина11. Исходники побайтно сохранены,
есть нумерованный лист и локальная галерея;10 уникальных PNG, browser13/13 PASS,
независимое APPROVE. Runtime не менялся, Godot не запускался, выбор открыт.
[Пакет и проверки](art/rogue-variants-20261101/README.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101-6.md).

## Только классы и направление команд — 2026-11-01

База e692392: новый F5 показывает пять классов без добивки до трёх врагов.
Именованный класс без арта не выбирает случайный NPC. Направление скинов
учитывает команду и исходную ориентацию; временная атака восстанавливает позу.
Изолированные проверки, реальный маршрут меню → бой, GPU и независимое APPROVE;
контроль старого поведения дал18 ожидаемых FAIL. Full/core не повторялись.
[Результат, снимки и границы проверок](art/class-roster-facing-20261101/README.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101-5.md).

## Облики классов и выбранные анимации — 2026-11-01

База f768d779: в новых профилях все классы представлены на поле, новейшие три
у игрока. В хабе добавлен выбор02/17 для Щитоносца; Воин использует11.
Внедрены выбранные PixelLab idle/death/ability и редкий второй idle02.
BT новых врагов использует настоящие классовые команды. Core9424/0,
целевые headless/GPU и независимое ревью прошли; прежний turn UI26/3 открыт.
[Результат, проверки, снимки и ограничения](art/character-skins-20261101/README.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101-4.md).

## Свежесть магии/карт и интерактивный бой32 — 2026-11-01

База 3e95983; повторные полные снимки на hover/готовом прогнозе заменены
точным свидетелем сырого графа с прежним полным fallback. Обновление режима
распределено по кадрам, готовая панель мага использует общую проверку свежести.
Live admission/preview/RNG не менялись. Изолированный import, целевые тесты
и независимое ревью прошли. Стабильные60 FPS ещё не приняты;
длительные бои32 с синтетической мышью/эффектами и PresentMon —
[отчёт и границы измерений](performance/battle-magic-pacing-20261101.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101-3.md).

## Подготовка прогноза и наведение32 — 2026-11-01

База f80bde6; после уточнения «хуже при движении мыши» обнаружен синхронный
prepare около91мс. Перенесён в фон с исключительным владением session,
возвратом владельца/semantic input и прежним detached-worker. Поиск unit/cell
объединён без смены перекрытия рельефом. Focused проверки и критическое ревью
прошли; известный turn UI26/3 сохранён. Headless/GUI probes32 подтверждают
меньшую стоимость обработчиков; стабильные60 FPS и длительный интерактивный бой
ещё не приняты. [Отчёт/остаток](performance/battle-interactive-forecast-20261101.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101-2.md).

## Графический/CPU ETL боя и отличие isolate — 2026-11-01

База ba81d12; два elevated пятираундовых боя32, по53 PASS/0.
Второй совмещает CPU scheduling/ISR/DPC/StackWalk с graphics и весь с фокусом.
36 display-пиков до23,9322мс после готовности кадра; длинное прерывание или
известное ожидание готового потока их не объясняет. Unknown сохранены.
Пользователь уточнил: тест плавнее обычного isolate. 1038 runtime/assets файлов
совпадают, но GUI/hover путь тестом отключён и требует отдельного замера.
Причина и стабильные60 FPS не установлены; runtime не менялся.
[Отчёт, данные CPU и границы сравнения](performance/battle-graphics-trace-20261101.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261101.md).

## Длительный бой32 и паузы test planner — 2026-10-31

База 0483b724; завершён foreground-бой с массовыми DOT/огнём. В нагрузочном
тесте убрана повторная синхронная валидация; штатный worker admission сохранён,
добавлены проверки свежего receipt и возврата владельца. Runtime не менялся.
Проверки теста и независимое ревью прошли. Остаточные задержки вывода и пределы
последующих автономных контролей — в [отчёте](performance/battle-foreground-soak-20261031.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-13.md).

## Уточнение фокуса и остановка повторного контроля — 2026-10-31

База 3045bde; пользователь подтвердил переключение в другое окно в Light-сборе.
Новый контроль32 остановлен после сообщения о невозможности держать окно
активным; собственные Godot/PresentMon завершены. Частичные данные сохранены,
новой FPS-приёмки нет. Runtime не менялся.
[Подробности](performance/battle-system-trace-20261031.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-12.md).

## Light ETL и live PresentMon с потерей фокуса — 2026-10-31

База a1ad026; пользовательский сбор получен, eventsLost=0, raw сохранён.
475/3600 кадров с фокусом; ошибка launcher относится к фокусу, а не записи.
66,6835 мс при смене present mode остаются в диагностической метрике;
причина всех прежних пиков и стабильные 60 FPS не подтверждены.
[Разбор и ограничения](performance/battle-system-trace-20261031.md).
Игровой код не менялся; новые GPU/admin-сборы не запускались.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-11.md).

## Системная трасса и наблюдение фокуса — 2026-10-31

База cbe2a30; получен и разобран пользовательский WPR ETL без потери событий.
Добавлена запись фокуса в performance tests; runtime не менялся.
Минимальный контроль с непрерывным фокусом воспроизвёл интервалы >20 мс.
Пятираундовый бой32:53 PASS, но фокус потерян, FPS-приёмка отклонена.
[Результаты, ограничения и следующий collector](performance/battle-system-trace-20261031.md).
Тестовый diff APPROVE, диагностические выводы APPROVE_WITH_LIMITATIONS.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-10.md).

## Контроль буферизации и блокер профилирования — 2026-10-31

База 68cb844; игровой код и настройки не менялись. Поддерживаемый контроль
queue2/images2 не убрал пики; запрос queue1 фактически дал RD delay2 и исключён.
[Результаты и следующий шаг](performance/battle-frame-pacing-20261031.md).
Raw traces/readback сохранены, исправленная интерпретация получила APPROVE.
Стабильные 60 FPS не подтверждены; отсутствуют системный CPU/GPU ETL и право
его сбора. Подготовленный helper ожидает внешнего запуска, без повышения прав агентом.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-9.md).

## Диагностика вывода кадров — 2026-10-31

На базе 8fdf1d8 добавлены display metadata в performance runners; runtime не менялся.
44 длинных интервала боя наступили после готовности кадров. Контроль 32 фигур
на явно выбранном 60 Гц повторил 15 пиков в событиях DxgKrnl VSyncDPC.
[Методика, проверки, ограничения и следующий шаг](performance/battle-frame-pacing-20261031.md).
Godot parse/headless/GPU metadata и независимое ревью PASS; строгие 60 FPS открыты.
Полный WPR CPU/GPU trace требует отсутствующего права системного профилирования;
подготовлен проверенный helper, ожидается внешний сбор. Без push/смены настроек ОС.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-8.md).

## Длительный бой с 32 персонажами — 2026-10-31

Mobile/D3D12, opt-in batching земли/поз, отделённый пакет кадров без повторного
копирования, освобождение префикса и сокращение повторной настройки среды/HUD.
Пять естественных раундов: 91 команда, 555 шагов, 106 DOT, минимум 29 живых.
[Измерения, проверки и оставшиеся ограничения](performance/battle-soak-20261031.md).
PASS 30 suites/19656 assertions (core 9424), launcher 30/30, независимое APPROVE.
Два прежних FAIL воспроизведены на ed41c4f. Строгие 60 FPS ещё не заявлены.
Main, base ed41c4f; без push; чужие 33 файла сохранены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-7.md).

## Бюджет кадра действий24 бойцов — 2026-10-31

Полный аудит владения и финальный refresh распределены по кадрам; сокращены
сборка/перерисовка подсветки и action areas. Порядок контакта и правила боя сохранены.
[Результат, A/B, проверки и границы](performance/action-60fps-20261031.md).
VSync p95 действий16.72–16.96мс, max20.048мс; постоянные40мс устранены,
строгие16.67мс для каждого кадра не подтверждены. PASS25 suites/18878 assertions,
core9424/0, launcher30/30; review APPROVE. Два прежних FAIL повторены на базе.
Main, base e413a9e; без push; чужие33 файла сохранены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-6.md).

## Плавность действий с24 бойцами — 2026-10-31

Устранён массовый no-op sync поз; кадры before/final перенесены в worker,
stat capture без клонирования, повторная сборка земли/финала сокращена.
[Метрики, проверки и ограничения](performance/action-smoothness-20261031.md).
A/B3×: пики движения86–92→39–41мс, атаки106–114→39–40мс; 25 suites PASS,
core9424/0, launcher30/30, review APPROVE. Два baseline FAIL сохранены отдельно.
Main, base ba4150f; без push. Чужие33 файла сохранены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-5.md).

## Автономная галерея шести воинов — 2026-10-31

По снимку U исправлена зависимость gallery.html от соседних файлов: встроены
6 моделей (input+source),72 PNG-листа и72 GIF; всего156 файлов, ~119 MB HTML.
[Пакет и воспроизведение](art/warrior-animation-six-20261031/README.md).
HTML исключён из Git как воспроизводимый дубликат; оригинальные ассеты сохранены.
PASS: декодирование/сверка156 SHA,6×12, копия в пустой папке, Python/JS parse;
старый HTML ожидаемо отклонён проверкой автономности. Независимое APPROVE. Отчёты:
test_reports/warrior-gallery-portable-20261031/ и standalone-validation.json в пакете.
Новый браузерный запуск не выполнен: file:// отклонён политикой, обхода нет;
ручной просмотр и художественная приёмка открыты. Runtime/API не менялись.
Base bd5b928, main; чужие33 файла сохранены, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-4.md).

## Шесть воинов: модели и72 пробы анимации — 2026-10-31

Для02/05/11/12/17/18 подготовлены прозрачные модели; получены54 PixelLab
и18 локальных проб idle/смерти/способности. [Пакет, галерея и ограничения](art/warrior-animation-six-20261031/README.md).
Структурно проверены2346 кадров/ячеек и72 GIF; галерея72/72, независимое APPROVE.
PixelLab:270 генераций; все36 idle/ability имеют отличия конечного кадра,
приёмка стыков/арта открыта. Локальные cutout-пробы не равны покадровой пластике.
Игровые сцены/механики не менялись; Godot/full/core/ручная приёмка не заявлены.
Base db3d831, main, без push. Чужие33 файла сохранены; следующий шаг — выбор U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-3.md).

## Исправление обрезки большого поля — 2026-10-31

U не принял результат прозрачного HUD: карта24×16 оставалась обрезанной.
В _sync_layout_geometry найдено повторное включение clip_contents для большой
карты; теперь обрезка выключена независимо от размера. [Контракт HUD](BATTLE_HUD_SCENES_V1.md).
Новый GPU-тест проверяет реальные пиксели и ввод вне старых четырёх границ,
refresh/resize/pending-геометрию; старый код дал13 ожидаемых FAIL, включая8 pixel.
Исправленный: import/startup PASS, GPU163/0, headless155/0, room1983/0,
camera110/0, HUD306/0. Независимое APPROVE. Отчёт/снимки104%:
test_reports/battle-hud-clipping-20261031/. Full/core, ручная F5/DPI и настоящий
worker/presentation lifecycle не заявлены. Base baab775, main; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031-2.md).

## Прозрачный боевой HUD — 2026-10-31

По U убраны фоновые экраны HUD, диагностики и прогноза; текст/отступы пропускают
клики к полю. Полнооконный BattleHudInput сохраняет прежние Board/camera/NodePath,
кнопки, карты и scrollbar. Нижняя страница хаба скрывается только на время боя.
[Контракт](BATTLE_HUD_SCENES_V1.md). Core/preview/queue/RNG/save/frozen прежние.
Import/startup, HUD authoring306/0, camera110/0, turn_forecast32/0 PASS;
новый ввод GPU113/0 и headless107/0, deck133/0, hero_hub40/0, Python launcher30/0.
Независимое APPROVE. Отчёт/снимки: test_reports/battle-hud-input-20261030/.
Full/core и ручные F5/движение/zoom/DPI/drag scrollbar не заявлены.
Base a1fe6e99, main; чужие файлы33/33 сохранены, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261031.md).

## Возврат модели17 и цветовой профиль — 2026-10-30

U уточнил: исходная форма была подходящей; исправлять нужно цвета. Восстановлены
первоначальные PNG/crop/anchor/scale и портрет из52bc624; редизайн не используется.
Opt-in RGB-профиль боевого материала делает сталь теплее, тени глубже,
цветные материалы насыщеннее. Alpha/геометрия прежние, обводки нет, остальные классы
не включают профиль. [Палитра и сравнение](art/shieldbearer-palette-20261030/README.md).
Import/startup,unit_visual_contract45/0,warrior_visuals39/0,shieldbearer_ui26/0 PASS.
Новый GPU-тест15/0, headless9/0; сравнительный render exit0. Первоначальное падение
теста было неверным чтением shader default, исправлено в тесте. Независимое APPROVE.
Full/core и ручная
F5/zoom/DPI/арт-приёмка открыты. Отчёт test_reports/shieldbearer-palette-20261030/.
Baseca2c62f, main, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261030-3.md).

## Читаемость Щитоносца17 — 2026-10-30

По U рисунок17 упрощён по native-эталону: крупнее лицо, яснее разделение материалов,
компактнее силуэт. Побайтный ImageGen PNG подключён к обоим направлениям и портрету;
равномерная высота64px на тайле128×96. Обводка выключена, fighter11/бой прежние.
[Исходники и сравнение](art/shieldbearer-readability-20261030/README.md).
Import/startup и unit_visual_contract45/0, GPUwarrior_visuals39/0, shieldbearer_ui26/0
прошли; сравнительный GPUrender exit0, независимое APPROVE.
Full/core и ручная приёмка не заявлены.
Отчёт test_reports/shieldbearer-readability-20261030/; base52bc624, main, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261030-2.md).

## Воин и модели классов — 2026-10-30

По U Щитоносец получил №17, отдельный Воин №11: Выносливость +20%,
Рассекающий удар (1main/CD1/1bleed), Пинок (2P/P÷4/1bonus/без CD).
Catalog3 добавляет fighter, прежние профили/классы не мигрируют. Последняя
поправка U: обводка отключена. Статичные рисунки не заимствуют прежние клипы.
[Правила](WARRIOR_V1.md), [ассеты](../assets/art_presets/trials/warrior_classes_v1/README.md).
Import/startup/core и адресные проверки прошли; итоговые новые тесты 67/0,
55/0 и GPU40/0; shieldbearer_ui24/0. Независимое APPROVE. Полный --full и
ручные F5/zoom/DPI/баланс не заявлены. Отчёт test_reports/warrior-class-20261030/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261030.md).
Base f6bbd0b5, main; чужие изменения сохранены. Локальный коммит, без push.

## Двадцать концептов воина и проба контура — 2026-10-29

По U сохранены 20 PNG ImageGen на тайлах, общий лист и автономная галерея.
Уточнения U: компактность Защитника без изометрического взгляда сверху;
тонкий адаптивный край по яркости фона. Браузерная проба контура на шести
игровых материалах не меняет пиксели прежнего персонажа; это не внедрение.
20/20 SHA исходников совпали, browser QA PASS, независимое APPROVE.
Godot/full/core/F5 не запускались, выбор рисунка/игровая посадка открыты.
[Пакет и ограничения](art/warrior-variants-20261029/README.md),
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261029.md).
Base11eb2a51, main; чужие изменения сохранены. Без push.

## Шесть биомов и большая первая комната — 2026-10-28

По U поле расширено до24×16, шесть участков8×8 с отдельными материалами пола,
торцов и обычными препятствиями. Обрушение оставляет настоящий просвет.
Камера показывает общий обзор и сохраняет управляемый zoom/pan; старый первый
участок не заменяется, новые образцы добавлены за его пределами.
Проверки:29 PASS,0 FAIL,0 TIMEOUT; launcher30/30, независимое APPROVE.
Full/core и ручной F5 не запускались. [Артефакты](art/biomes-showcase-20261028/README.md),
[контракт](BATTLE_VISUAL_SCENE_CONTRACT.md#шесть-биомов-в-увеличенной-первой-комнате),
[точный архив прежней передачи](CODEX_HANDOFF.history-20261028.md).
Отчёт:test_reports/biomes-showcase-20261028/; финальный render:
test_reports/demo-6e42a5c57f724474a2bf3cf3edd408d9/. Без push.

## Каменное подземелье 01, колонна и ловушка на уступе — 2026-10-27

По U прежняя A/B-проба заменена цельным полом и отдельно нарисованной кладкой
без растяжения по высоте. Колонна D1 — непроходимое препятствие без HP/разрушения;
ловушка крепится к уступу E4→F4. Новый wall_mount=ledge в hazards1 сохраняет
чтение прежних снимков без поля, профиль/план и enum не меняются.
[Контракт](BATTLE_VISUAL_SCENE_CONTRACT.md#каменное-подземелье-в-первой-комнате),
[правила ловушки](ENVIRONMENT_HAZARDS_V1.md),
[референс/4 PNG/промпты/кадры](art/dungeon-room-refinement-20261027/README.md).
Финальный render-check10 PASS/0 FAIL/0 TIMEOUT:
test_reports/demo-a87d3839e78d484ba6b73abb60c56b3a/.
dungeon1105/0, hazards144/0, hazards_ui107/0; независимое ревью APPROVE.
Full/core/F5 и художественная/DPI-приёмка остаются открыты.
Base e47a85b, main, без push; чужие33 SHA сохранены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-15.md).
Отчёт:test_reports/dungeon-room-refinement-20261027/.

## Два каменных набора в первой комнате — 2026-10-27

По U первая комната похода разделена между двумя полными листами подземелья:
колонки0–3 — первый/темнее, 4–7 — второй/светлее, с одинаковой раскладкой пола.
Оригинальные PNG сохранены побайтно; внутренние UV читаются сценой.
Геометрия4:3/128×96, высоты, picking, игровые препятствия/расстановка и остальные
комнаты прежние. [Контракт](BATTLE_VISUAL_SCENE_CONTRACT.md#сравнение-каменных-наборов-в-первой-комнате),
[пакет и PNG](art/dungeon-room-comparison-20261027/README.md).
Финальный render-check:5 PASS/0 FAIL/0 TIMEOUT — import/startup,
dungeon_room_comparison532/0, visual_scene_contract52/0, battle_camera_ui110/0;
test_reports/demo-c35b12f70f3c49f9b4eaea7cfeab2e93/. Launcher30testsOK.
Независимое ревью APPROVE; 19 SHA патча совпали. Full/core/F5 не запускались; выбор арта и ручные zoom/DPI открыты.
Base9fa9906, main, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-14.md).
Отчёт:test_reports/dungeon-room-comparison-20261027/.

## Play Bold для букв с цифрами Jersey 20 — 2026-10-27

По U внедрён вариант 02 [последнего сравнения](art/jersey20-letters-preview-20261027/README.md).
Общий Label использует прежний числовой Jersey 20 и новый полный Play Bold
как fallback для букв/HP. Числовой TTF/OFL побайтно сохранён; Play сохраняет
контуры/cmap/интервалы/метрики, em=1113 даёт H/К около14px при кегле24.
Производное имя `Combat Lettering` соблюдает RFN исходной OFL; лицензия точная.
Старый Pixeloid удалён только из runtime, шесть preview-пакетов сохранены.
Размеры24/20, тексты, цвета, outline/lifecycle, сцены и игровые механики прежние.
[Контракт](BATTLE_PRESENTATION_REWORK.md), [ресурсы/OFL/сборка](../assets/ui/combat_fonts/README.md).
Финальный render-check: 6 PASS, 0 FAIL, 0 TIMEOUT;
test_reports/demo-38a678928f1940ce916d1d8649788adb/.
19 проверок font assets PASS, 209 защищённых SHA совпали; отчёт/PNG/фиксация:
test_reports/combat-fonts-play-jersey20-20261027/.
Независимое ревью APPROVE: 12 SHA патча и 10 файлов manifest совпали;
верхнее лечение на y=17–30, первые три строки экрана свободны от glyph.
Full/core/F5 не запускались; ручная читаемость в движении/zoom/DPI открыта.
Base453a5fc, main, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-13.md).

## Другие буквы к цифрам Jersey 20 — 2026-10-27

По U подготовлены только [превью и шесть полных кадров](art/jersey20-letters-preview-20261027/README.md):
Tektur Bold, Play Bold, Exo 2 ExtraBold, Rubik Mono One, Rubik Bold и текущий
Pixeloid Sans Bold. Цифры Jersey 20 одинаковы во всех вариантах; кроме боевых
подписей есть строчные «Щит броня HP» и смешанная строка «КРИТ · −28.0 HP».
Runtime bb2fd00 не менялся. Browser-check: 7 шрифтов/cmap, 42 подписи,
30 строк образцов, 96 узлов без системного fallback; ошибок/переполнения нет.
Фон 6 PNG сохранён вне текста; четыре области чисел совпадают побиксельно.
Отчёт: test_reports/jersey20-letters-preview-20261027/.
Независимое ревью APPROVE: 35 SHA пакета, 179 защищённых SHA совпали;
15 новых upstream-файлов независимо перепроверены по закреплённому commit.
Godot/full/core/F5 не запускались; выбор и внедрение открыты.
Base bb2fd00, main, без push. Исходники/лицензии и метод — в пакете.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-12.md).

## Jersey 20 для цифр, Pixeloid Sans Bold для букв — 2026-10-27

По U внедрён вариант 03 [последнего сравнения](art/pixeloid-numerals-preview-20261027/README.md).
Общий Label использует числовое подмножество Jersey 20 и прежний полный Pixeloid
как fallback для букв, включая HP. Pixeloid TTF/OFL побайтно прежние;
Jersey сохраняет исходные контуры, em=1292 и метрики. Размеры 24/20, тексты,
цвета, outline/lifecycle, сцены и боевые механики не менялись.
[Контракт](BATTLE_PRESENTATION_REWORK.md), [ресурсы/OFL/сборка](../assets/ui/combat_fonts/README.md).
Финальный render-check: 6 PASS, 0 FAIL, 0 TIMEOUT;
test_reports/demo-9345680846994219b6dc1ad76dc43740/.
17 проверок font assets PASS; 174 защищённых SHA совпали. Отчёт, PNG и фиксация:
test_reports/combat-fonts-jersey20-20261027/. Верхнее лечение не обрезано;
тесты размещения/последствий не ослаблялись. Full/core/F5 не запускались.
Независимое ревью APPROVE: 13 SHA патча и 9 файлов тестового manifest совпали;
верхнее лечение занимает y=22–35, первые три строки экрана свободны от glyph.
Ручная читаемость в движении/zoom/DPI открыта; base 792414d, main, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-11.md).

## Поиск цифр к буквам Pixeloid — 2026-10-27

По U подготовлен [лист шести сочетаний и полные кадры](art/pixeloid-numerals-preview-20261027/README.md):
Jersey 10, новые Jersey 15/20/25, Oxanium Bold и Pixeloid. Буквы везде Pixeloid
Sans Bold; добавлена смешанная строка «КРИТ · −28.0 HP». Только оптическое превью,
runtime faa13e7 не изменён. Исходный кадр и четыре прежних пакета сохранены.
Проверки браузера: шесть локальных шрифтов, cmap, 42 подписи/24 строки без
переполнения, 90 текстовых узлов без fallback, ошибок нет; шесть PNG сохраняют
фон вне надписей. Источники/лицензии/SHA — в пакете, отчёт этапа:
test_reports/pixeloid-numerals-preview-20261027/. Godot/full/core/F5 не запускались.
Независимое ревью APPROVE; 32 SHA пакета и 145 защищённых SHA совпали;
12 новых upstream-файлов отдельно перепроверены скачиванием с закреплённого commit.
Выбор и внедрение открыты; base faa13e7, main, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-10.md).

## Единый Pixeloid Sans Bold для букв и цифр — 2026-10-27

По уточнению U числа и знаки тоже переведены на Pixeloid Sans Bold. Общий Label
использует один полный TTF; Jersey удалён только из runtime. Прежние рисунок,
em=2448, интервалы и метрики Pixeloid сохранены; изменены внутренние имена.
Кегли 24/20, тексты, цвета, outline, lifecycle, сцены и board script прежние.
[Контракт](BATTLE_PRESENTATION_REWORK.md), [ресурсы/OFL/сборка](../assets/ui/combat_fonts/README.md).
Финальный render-check: 6 PASS, 0 FAIL, 0 TIMEOUT;
test_reports/demo-85fb3c562a59425aac2c04933d95ecc6/.
17 проверок шрифта/контуров/числовых glyph/лицензии/пересборки PASS;
ревью APPROVE, PNG и SHA: test_reports/combat-fonts-pixeloid-20261027/.
Первый прогон дал ложный FAIL поиска лечения в top32: целая подпись на y=38..51.
Поиск расширен до 64 px при прежнем запрете glyph в первых 3 строках; проверено,
что исторический снимок с реальным обрезанием по-прежнему отвергается.
140 baseline SHA совпали, включая все прежние превью и пользовательские файлы.
Full/core/F5 не запускались; ручная читаемость в движении/zoom/DPI открыта.
Base bb426fc; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-9.md).

## Pixeloid Sans Bold для букв + Jersey 10 для цифр — 2026-10-27

По уточнению U внедрён вариант 03 последнего сравнения. Статический Pixeloid Bold
заменил Monogram в общем Label, включая кириллицу и HP; числовой Jersey побайтно
сохранён. Em Pixeloid 1836→2448 даёт заглавные 14px и сетку 2px при кегле24;
контуры, hmtx и метрики строки прежние. Кегли 24/20, строки, цвета, outline,
runtime-сцены/скрипты, контактная задержка и lifecycle не менялись.
[Контракт](BATTLE_PRESENTATION_REWORK.md), [ресурсы/OFL/сборка](../assets/ui/combat_fonts/README.md).
Финальный render-check: 6 PASS, 0 FAIL, 0 TIMEOUT;
test_reports/demo-3bc5380f544b4662b0b8682843dcb242/.
17 проверок ресурсов/контуров/лицензий/побайтной пересборки PASS;
ревью APPROVE, PNG и SHA: test_reports/combat-fonts-pixeloid-jersey-20261027/.
142 baseline SHA совпали, включая прежние превью, Jersey и пользовательские файлы.
Full/core/F5 не запускались; ручная читаемость в движении/zoom/DPI открыта.
Base 502e2e6; main, локально, без push. Monogram удалён только из runtime.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-8.md).

## Кириллица рядом с Jersey 10, только превью — 2026-10-27

У исходного Jersey 10 нет кириллицы. По уточнению U сравнили Font Island C Improved,
Chetyre, Pixeloid Sans Bold и Handjet Black, с одинаковыми цифрами Jersey 10.
Island — отдельная неофициальная переработка; оригинальный Jersey показан латиницей.
[Лист, 4 полных кадра, TTF/OFL/README автора и источники](art/jersey-cyrillic-preview-20261027/README.md).
Кадр прежний и побайтный; одинаковые позиции/цвета/видимая высота знаков.
Проверки браузера PASS: 5 fonts loaded, cmap русской азбуки/HP, 28 подписей без
пересечений, 16 строк образцов, 53 узла без системного fallback, errors 0.
Пиксельная проверка четырёх PNG: фон вне надписей неизменен; 122 прежних/защищённых
файла сохранены. Ревью APPROVE; отчёты: test_reports/jersey-cyrillic-preview-20261027/.
Godot/full/core/F5 не запускались. Только превью; игра остаётся Monogram + Jersey,
новое внедрение не разрешено. Выбор пользователя и читаемость в движении открыты.
Base 21d7690; main, без push. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-7.md).

## Возврат Jersey 10 для цифр — 2026-10-27

По U цифры боевых подписей снова Jersey 10 Regular; Monogram сохранён побайтно.
Рисунок, em и интервалы Jersey исходные; нижнее поле строки сокращено до 280 units
для сохранения верхней подписи в плотной цепочке. Кегли 24/20, тексты, цвета,
runtime-сцены/скрипты и lifecycle прежние.
[Контракт](BATTLE_PRESENTATION_REWORK.md), [ресурсы/сборка](../assets/ui/combat_fonts/README.md).
Финальный render-check: 6 PASS, 0 FAIL, 0 TIMEOUT; ревью APPROVE;
test_reports/demo-c1e0844894eb43a792c99283c6aace71/.
24 проверки ресурсов/пересборки PASS; отчёт и PNG:
test_reports/combat-fonts-monogram-jersey-20261027/.
Full/core/F5 не запускались; ручная читаемость в движении/zoom/DPI открыта.
Защищённые файлы и прежние превью сохранены. Base a4beebe; main, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-6.md).

## Monogram + Pixelify Sans по уточнению U — 2026-10-27

Буквы боевых подписей заменены на Monogram Extended, цифры/знаки — Pixelify Sans
Bold 700, вариант 02 прежнего сравнения. Кегли 24/20 сохранены; согласованы em букв
и вертикальные метрики числового подмножества. Контуры и интервалы в font units
не менялись. Runtime-сцены/скрипты, строки, цвета и lifecycle прежние.
[Контракт](BATTLE_PRESENTATION_REWORK.md), [ресурсы/CC0/OFL/сборка](../assets/ui/combat_fonts/README.md).
Финальный render-check: 6 PASS, 0 FAIL, 0 TIMEOUT, ревью APPROVE;
test_reports/demo-3285b4dcb9b34d5f850d64a0c6f25edd/.
24 проверки ресурсов/побайтной пересборки PASS. Отчёт и PNG:
test_reports/combat-fonts-monogram-pixelify-20261027/.
114 защищённых файлов и прежних превью побайтно сохранены.
Full/core/F5 не запускались; ручная приёмка движения/zoom/DPI открыта.
Base 2b0cc6a; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-5.md).

## Tiny5 + Jersey 10 для боевых подписей — 2026-10-27

По U внедрён вариант 03 из сравнения пар: буквы Tiny5, числа/знаки Jersey 10.
Общий Label получает FontVariation, кегль 24; последствия 20. Строки, цвета,
контактная задержка и lifecycle прежние; core/preview/queue/RNG/save не менялись.
[Контракт](BATTLE_PRESENTATION_REWORK.md), [исходники/OFL/сборка](../assets/ui/combat_fonts/README.md).
Реальный glyph shaping проверен для HP, кириллицы, чисел, знаков и многострочности.
Кегль 26 отклонён по сравнению с прежним рендером: обрезал верхнее видимое лечение
в chain-wall. Кегль 24 и пиксельная регрессия устраняют этот эффект.
7 render-наборов PASS на runtime 24/20: 6 в test_reports/demo-7c92aec1752b48768d80f6f0965ed48e/,
последствия окончательно в test_reports/demo-ab13b938e940425f9ccadd4a7cad64e3/
(import/startup/последствия: 3 PASS). Ранний assert рамок Label заменён проверкой glyph-пикселей.
20 проверок исходников/рисунков/метрик/OFL/побайтной пересборки PASS; ревью APPROVE.
Отчёт и PNG: test_reports/combat-fonts-integration-20261027/.
Full/core/F5 не запускались; ручная читаемость в движении/DPI открыта.
114 защищённых файлов/прежних превью побайтно сохранены. Base 8da9e9c; main, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-4.md).

## Ещё пять шрифтов с примерами — 2026-10-27

По U найдены Pixeloid Sans Bold, Kaph, Chetyre, Pixel Ultima Bold и Quest Square.
[Лист и 6 полных кадров](art/combat-font-options-preview-20261027/README.md) сравнивают их
с базой Tiny5+Pixelify на прежнем снимке: урон/крит/лечение/щит и три статуса.
Реальные TTF, авторские лицензии и происхождение сохранены. Проверены загрузка
7 шрифтов, cmap знаков, 42 подписи без пересечений/обрезаний, 18 строк образцов;
ошибок браузера нет, фон вне текста побиксельно прежний. Первые два пакета прежние.
Независимое ревью APPROVE. Это статическое оптическое сравнение, не игровая приёмка.
Godot/full/core/F5 не запускались; выбор, движение/DPI и пиксельная сетка открыты.
Отчёт: test_reports/combat-font-options-preview-20261027/.
Base 10b6a95f3e9f5ae253c43e92f2cf832f099bbda9; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-3.md).

## Сочетания букв и цифр для боя — 2026-10-27

После отзыва U о буквах Tiny5 и цифрах Pixelify подготовлено [четыре сочетания](art/combat-font-pairs-preview-20261027/README.md)
на прежнем кадре: Tiny5+Pixelify, Monogram+Pixelify, Tiny5+Jersey 10, Tiny5+Press Start 2P.
Добавлены БЛОК/ПРОМАХ/КРОВОТЕЧЕНИЕ; буквы и числа используют отдельные TTF.
Лист и 4 полных PNG, настоящие шрифты/лицензии и источники сохранены; первый пакет прежний.
Проверки: 5/5 шрифтов, cmap знаков, 28/28 подписей без обрезаний/пересечений,
8 строк образцов, ошибки браузера отсутствуют. Фон вне надписей побиксельно прежний.
Независимое ревью APPROVE. Это статический браузерный макет, не внедрение в игру.
Godot/full/core/F5 не запускались; выбор шрифтов и движение/DPI остаются открытыми.
Пакет изолирован через .gdignore. Отчёт: test_reports/combat-font-pairs-preview-20261027/.
Base 907b3a9cd4b51034191d23a45a73ebd638987407; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027-2.md).

## Сравнение шрифтов боевых чисел — 2026-10-27

По U подготовлено только превью Pixelify Sans Bold, Russo One и Tiny5:
одинаковый снимок, урон/крит/лечение/щит, равная видимая высота цифр.
[Пакет](art/combat-font-preview-20261027/README.md) содержит лист и 3 полных кадра,
исходник побайтно, настоящие TTF/OFL, происхождение и воспроизводимый HTML-рендер.
Проверены загрузка 3/3 шрифтов, наличие используемых знаков, границы 12/12 подписей,
размер исходника и отсутствие ошибок браузера. Визуальное ревью APPROVE.
Это статический Chromium/CSS, не игровой рендер; Godot/full/core/F5 не запускались.
Выбор и интеграция открыты; .gdignore изолирует пакет от Godot. Runtime прежний.
Base 46201bd58538b66b076ade0453ca30a7482cbcbf; main, локально, без push.
Проверки завершения: test_reports/combat-font-preview-20261027/.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261027.md).

## Общий разворот атакующего к цели — 2026-10-26

Все живые бойцы получают временный разворот рисунка по экранному направлению
атаки; по уточнению U после клипа возвращается авторская сторона. Общий путь
покрывает ближнюю/дальнюю атаку, прыжок и реакции, обе фракции и fallback.
[Контракт](BATTLE_VISUAL_SCENE_CONTRACT.md#разворот-живого-бойца-к-цели-атаки--2026-10-26).
Метаданные исходника учитывают его направление отдельно от фракции/локального flip.
Сохранение компонентов трансформа исправляет возврат уже зеркальных idle-слоёв.
Core/preview/queue/RNG/save, HUD/опоры и исходные изображения не менялись.
Финальный render-check по TESTING: 11 PASS/0 FAIL/0 TIMEOUT; 4 снимка разворота.
Логи: test_reports/demo-f452badf203a427999337faf2ba45996/;
SHA/closeout и ранние исправленные отказы: test_reports/attack-facing-20261026/.
Независимое ревью APPROVE; full/core и ручная F5/editor/DPI/GPU-приёмка отдельно.
Base 1c6dc626657cd547e8ed99dd7c29f6b86fc944e9; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261026-3.md).

## Проба очистки фактуры воина — 2026-10-26

По U уменьшена зернистость утверждённого воина встроенным ImageGen.
[Два исходных выхода, точные промпты, сравнение и ограничения](art/warrior-cleanup-20261026/README.md).
Первый вариант сохранён как статичное превью; повторная очистка alpha не решила
остаточные почти прозрачные точки. Reviewer REQUEST_CHANGES по прозрачным полям;
уменьшение зерна/узнаваемость подтверждены. Побайтные копии и SHA эталона PASS.
Runtime/анимации/утверждённый эталон прежние; Godot/F5 и арт-приёмка не заявлены.
Base 5f1defb127b05bc9b8cde4fdbe376b33005f5080; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261026-2.md).

## Четыре героя Kingdom Rush: ImageGen и PixelLab — 2026-10-26

По U найдены официальные 2D-референсы, исходный отряд U переработан в четыре
класса обоими генераторами. [8 PNG, бриф, референсы, сравнение и проверки](art/kingdom-rush-characters-20261026/README.md).
Тексты/байты входов совпали; 4 PixelLab jobs completed, всего100 генераций/USD0.
PNG/alpha/поля и браузерная галерея 8/8 PASS, снимки128/256; reviewer APPROVE.
ImageGen ближе к гладкому 2D; PixelLab дал пиксельную интерпретацию.
Это концепты, integration=false; runtime/warrior_format_v1 не менялись.
Godot/F5, анимации и художественная приёмка отдельно. Raw API/ревью/closeout:
test_reports/kingdom-rush-characters-20261026/.
Base 1a9bb842ffc1aa89da041e26ed9c64be0ef12771; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261026.md).

## Одиночный упор без урона оружия — 2026-10-25

По U из одиночного удара о стену/высокий уступ исключён WEAPON_DAMAGE.
Прямой удар и сила цепного столкновения сохранены; [правило](PUSH_CHAIN_K16.md#одиночный-упор--u-2026-10-25).
Регрессии добавлены в [test_push_chain.gd](../tests/test_push_chain.gd).
Import/startup + 8 suites из [TESTING](TESTING.md): 10 PASS/0 FAIL/0 timeout;
независимое ревью APPROVE, критические границы проверил ведущий.
Логи: test_reports/demo-0d9a305bc8154785b75cb68dd89853b9/;
отчёт/ревью/SHA: test_reports/solo-wall-damage-20261025/.
Full/core, render и ручная F5/editor/DPI/GPU/балансная приёмка не заявлены.
Base 5dd8ed0f9f55c3ed67c2d96d164d6aa7dd6fd64a; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261025.md).

## Отдельная кнопка Колоды в хабе — 2026-10-24

Каталог/осмотр/состав вынесены в независимую страницу внешнего мага.
Новая страница и BasePage используют один черновик и прежний set_mage_base.
Сохранены лимиты, copy/save/publish, отказ записи/retry и барьер запуска.
Изменение опубликованной колоды отменяет устаревший draft, прочие записи сохраняют.
[Отчёт/9 снимков/ревью](art/hub-deck-20261024/README.md).
Финальный gate15/0/0: deck2527/0, development2601/0, mercenaries215/0, smith1344/0, sections599/0, authoring307/0, dashboard82/0, H1 UI44/0, expedition UI58/0, mage UI131/0, hero_hub98/0, deck models36/0, deck expedition507/0; Python30/0. Reviewer APPROVE.
Full/core, ручные F5/editor/DPI/GPU и финальная арт-/баланс-приёмка не заявлены.
Base 53c8987cbf289febc9e855c3a32b67c148f1f5cb; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024-9.md).

## Развитие героя во вкладке Наёмников — 2026-10-24

Отдельная независимая панель XP/характеристик с черновиком, предпросмотром и
подтверждением через прежний allocate/copy/save/publish. Исходный снимок героя
защищает от старых/повторных запросов; failed write сохраняет черновик до retry.
Сохранены старое управление, колода, найм и экипировка. [Отчёт/9 снимков/ревью](art/hub-development-20261024/README.md).
Финальный gate13/0/0: development2601/0, mercenaries215/0, smith1344/0, sections599/0, authoring307/0, dashboard82/0, H1 UI44/0, expedition UI58/0, mage UI130/0, hero_hub98/0, progression248/0; Python30/0. Reviewer APPROVE.
Первый прогон выявил ошибку тестового клика вне viewport до завершения layout;
диагностика и исходный fail сохранены. Full/core, ручные F5/editor/DPI/GPU
и финальная арт-/баланс-приёмка не заявлены.
Base 4285e34d01fcdb3767032cfdea8a50d43b24c647; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024-8.md).

## Экипировка во вкладке Кузнеца — 2026-10-24

Выбор живого героя из всего состава, осмотр предмета и надевание/снятие
подключены к прежним H1-мутациям с copy/save/publish. Остаток брони, выбор
после записи/retry, черновик колоды и независимость узлов сохранены.
Улучшение/разборка/школы не входят. [Отчёт/9 снимков/ревью](art/hub-smith-20261024/README.md).
Финальный gate11/0/0: smith1344/0, mercenaries215/0, sections581/0, authoring307/0, dashboard82/0, H1 UI44/0, expedition UI58/0, mage UI131/0, hero_hub98/0; Python30/0. Reviewer APPROVE.
Full/core, ручные F5/editor/DPI/GPU и финальная арт-/баланс-приёмка не заявлены.
Base 76a4ca4338df7f7095783deea7366627707b2800; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024-7.md).

## Найм и состав во вкладке Наёмников — 2026-10-24

U предварительно принял компоновку скелетов и разрешил следующий предложенный этап.
Бесплатный найм выбранного кандидата и перевод отряд/резерв подключены к прежним
H1-мутациям и copy/save/publish; UI сохраняет выбор после записи/retry и независимость узлов.
Кузня/школы и перенос развития/экипировки не входят. [Отчёт/8 снимков/ревью](art/hub-mercenaries-20261024/README.md).
Финальный gate10/0/0: mercenaries215/0, sections563/0, authoring307/0,
dashboard82/0, H1 UI44/0, expedition UI58/0, mage UI131/0, hero_hub98/0; Python30/0.
Reviewer APPROVE после исправления P2 независимости подсказки. Два неуспешных
прогона layout/timeout сохранены; финальная проверка без исключений diagnostics.
Full/core, ручные F5/editor/DPI/GPU и финальная арт-/баланс-приёмка не заявлены.
Base f7c0f8e45d60885bfc4159dc3d95c35481518f0b; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024-6.md).

## Независимые каркасы Наёмников, Кузнеца и Школ — 2026-10-24

По U «всего лишь скелеты» три вкладки разделены на самостоятельные сцены/узлы.
Metadata-привязки сохраняют move/hide/delete/rename/reparent; профиль не меняется.
Наёмники/склад показывают текущие данные; школы и новые действия — заготовки.
[Отчёт, снимки, исходная ошибка, проверки и ревью](art/hub-sections-20261024/README.md).
Финальный gate8/0/0; sections556/0, authoring307/0, dashboard82/0,
H1 UI44/0, expedition UI58/0, mage UI131/0; Python30/0. Reviewer APPROVE.
Full/core, ручные F5/editor/DPI/GPU и финальная арт-приёмка не заявлены.
Base42dddb9e1e976905193e48c42668ef77ebae4788; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024-5.md).

## Первый рабочий каркас хаба — 2026-10-24

U разрешил Godot-реализацию выбранного V1: диорама с однотонными флагами,
живые панели/вкладки и прежний маршрут запуска. Управление отрядом сохранено;
кузня/школы пока заглушки. [Отчёт и снимки](art/hub-skeleton-20261024/README.md).
Финальный gate7/0/0; authoring307/0, dashboard82/0, H1 UI44/0,
expedition UI58/0, mage UI134/0; Python30/0. Reviewer APPROVE после исправления
возврата из боя. Исходные сбой и замечание сохранены в пакете.
Full/core, ручные F5/editor/DPI/GPU и финальная арт-приёмка открыты.
Base9c7ad7d885ef473bdd0a3e84089a032b76da6061; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024-4.md).

## Предпочтённый V1: флаги без знаков — 2026-10-24

U предпочёл первый макет и поручил убрать все знаки с флагов.
[Отдельный PNG, вход U, точный промпт, SHA и проверки](art/hub-expedition-mockup-20261024/plain-flags/README.md).
Один image_gen edit1672×941; флаги чистые, интерфейс/композиция прежние.
Небольшие отличия фактуры/узора коврика раскрыты. Reviewer APPROVE для preview.
PNG/побайтность входа и результата, восемь прежнихPNG и33защищённых файла PASS.
Приёмка U открыта; Godot/import/full/core/F5/editor/DPI/GPU не запускались.
Basebf7736a0283e0152d0c613f3febe65cdfd70270b; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024-3.md).

## Ещё два макета меню «Поход» — 2026-10-24

По U добавлены V2 с компактными боковыми панелями и V3 с нижним отрядом.
[Оба PNG, точные промпты, SHA, проверки и ревью](art/hub-expedition-mockup-20261024/variants/README.md).
Два встроенных image_gen, каждый1672×941; данные свежего профиля прежние.
PNG/побайтность двух результатов, сохранность шести прежнихPNG и33защищённых
файлов PASS. Reviewer APPROVE для концептов; выбор U открыт.
Runtime не менялся; Godot/import/full/core/F5/editor/DPI/GPU не запускались.
Base7bbadc959c99ded47030fbf11671cc8ebb0b7baa; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024-2.md).

## Статичный макет меню «Поход» — 2026-10-24

По референсу U создан один внешний PNG1672×941: общая крепость, верхние вкладки,
отряд/ресурсы и подготовка. Числа сверены со свежим профилем; игровых правок нет.
[Макет, пять входов, точный промпт, SHA, проверки и ревью](art/hub-expedition-mockup-20261024/README.md).
Один встроенный image_gen; персонажи перерисованы, не пиксельно точная вставка.
PNG/побайтность шести файлов и33защищённых файлов PASS; reviewer APPROVE.
Приёмка U открыта. Godot/import/full/core/F5/editor/DPI/GPU не запускались.
Base92f53cc2cd36144bd37bf8577a7102f1c5fe248e; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261024.md).

## Новая модель разбойника и Смерть3 — 2026-10-23

По поручению U обе фракции rogue используют выбранную зелёную модель и Death3.
17×150мс +прежниеhold/fade=3.60с; idle не выбран, guard общий; старые пакеты сохранены.
[Артефакты, рендеры, границы и проверки](art/rogue-model-death3-20261023/README.md).
25 итоговых PASS (агрегат первого24/1/0 и адресных исправленных fixture),
Rogue98/0, routes832/0, cloth148/0, zoom500/0, guard31/0, render333/0.
Исходные сбои сохранены;919 runtime/scene/asset SHA совпали при повторе.
Reviewer APPROVE; full/core и ручные F5/editor/DPI/GPU/арт-приёмка не заявлены.
Base719fc6af81689ccf0bd4927a3f90350119e95bd4; main, локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-13.md).

## Выбранный разбойник: шесть анимаций PixelLab — 2026-10-23

U приложил выбранный рисунок с поднятым правым кинжалом и поручил по3 idle/смерти.
Подготовлен вход128²/фигура66×72;6 jobs completed,102 оригинальных PNG.
[Артефакты, галерея, расход и ограничения](art/rogue-selected-pixellab-20261023/README.md).
Побайтность API/RGBA/первые кадры/границы/галерея PASS, Reviewer APPROVE внешней выдачи.
В idle движутся руки/ножи/местами лицо; смерти все вперёд-вправо, не влево/назад.
Приёмка клипов/посадка/переходы/runtime открыты. Расход25,1 генерации, USD0.
Игровые код/ассеты прежние; Godot/full/core/F5/editor/DPI/GPU не запускались.
Baseb44ad76995c67f15ce34972552311406e9042b9a; локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-12.md).

## Разбойник: поднятый кинжал и ближняя/дальняя стороны — 2026-10-23

U выбрал приложенный прежний зелёный дизайн; справа по картинке дальняя сторона,
кинжал вверх обычным хватом, глаз чёрный без белка/блика. Сохранены три финала,
четыре промежуточные генерации, исходник и точные prompts/SHA.
[Артефакты и проверки](art/rogue-upright-dagger-20261023/README.md).
Побайтность8 PNG/RGBA/галерея PASS; Reviewer APPROVE внешних статичных проб.
Слабые alpha1–7 на краях сохранены; игровые128²/посадка/новые анимации не сделаны.
Приёмка/выбор U открыты. Код/игровые ассеты прежние, Godot/full/core не запускались.
Base79f015d00ac71a64f71f133d33ad1c81d29aa5e1; локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-11.md).

## Компактный разбойник и две серии PixelLab — 2026-10-23

U сохранил зелёный капюшон/два кинжала и уточнил компактность под воина.
Один ImageGen edit и подготовка128²; итоговые3 idle/3 смерти PixelLab completed.
Первая серия на прежнем силуэте сохранена как промежуточная; всего12клипов/204 PNG.
[Артефакты, расход, проверки и визуальные ограничения](art/rogue-compact-pixellab-20261023/README.md).
Побайтное сохранение API, RGBA/alpha/границы, первые кадры и обе галереи PASS.
Направления смерти на бок/назад не выполнены; выбор U/посадка/интеграция открыты.
Игровые код/ассеты не менялись; Godot/full/core/F5/editor/DPI/GPU не запускались.
Base61c1adba675e1c0981fcf53cb71e9b2292094895; локально, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-10.md).

## Правка кинжалов разбойника05 — 2026-10-23

По приложенной U версии с плащом выполнен один ImageGen edit:
прямые клинки со стальным ребром, аккуратные гарды и более ясные рукояти.
Слева для зрителя сохранён обратный хват, справа — направление вниз.
[Исходник, результат, prompt и проверки](art/rogue-warrior-format-20261023/variants/05-shadow/dagger-refine/README.md).
PNG1254² RGBA/SHA проверены; приёмка U и подготовка128²/посадки открыты.
Runtime/анимации не менялись; Godot/full/core не запускались.
Base c74d56b6f41358c36d998b0e60a9fd2bdcdc2674; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-9.md).

## Три образа разбойника и исправление стороны ножа — 2026-10-23

U запросил ещё3 целых варианта. После ошибки ведущего исправлена сторона:
нож слева для зрителя направлен назад/вверх-влево, справа — вниз-вправо.
[Финалы03–05, происхождение и ограничения](art/rogue-warrior-format-20261023/variants/README.md).
Сохранены8 исходных ImageGen PNG/промпты/SHA, включая отклонённые промежуточные.
Три финальных рисунка1254² RGBA содержат по2 кинжала; выбор U открыт.
Нативный128²/посадка/анимации/интеграция не сделаны; Godot/full/core не запускались.
Base9a4f45888caa2f3c245540f46e19b9e6e76c020c; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-8.md).

## Разбойник под новый эталон — 2026-10-23

По поручению U сохранены два статичных ImageGen-предложения разбойника,
точные prompts и SHA/metadata; ведущий рекомендует компактный вариант02.
[Пакет и границы](art/rogue-warrior-format-20261023/README.md).
Нативный128², посадка и пользовательский выбор открыты; игровые ассеты,
анимации и код не менялись. Варианты воина для разных масштабов только обсуждены.
PNG/alpha и побайтное сохранение результатов проверены; Godot/full/core не запускались.
U о предыдущих проверках: «По тестам пока ок»; это не расширяет их область.
Base c5efa027c9c760b897c744b4c3bcc0a27352a910; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-7.md).

## Ускорение интерактивного isolate — 2026-10-23

Обычная cached-копия исключает docs/ с отчётами/арт-пробами; runtime-источники
сверяются прежним SHA, полные fresh/check/render копии сохраняются.
Парный warm-замер подготовки22,49→4,29с; cold27,44с. Миграция кэша выполнена.
Python launcher30/cache15 tests OK, реальные cold/warm и same-size/mtime texture
проверены. Независимое ревью APPROVE; full/core и ручная F5/editor/DPI/GPU не заявлены.
[Контракт](REPOSITORY_STATE.md), [отчёт и итог целевых проверок](../test_reports/isolate-startup-20261023/report.md).
Base2cec58fd287baea17658817f7f9cb898d82a061f; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-6.md).

## Death-2 и новый эталон персонажей — 2026-10-23

U выбрал смерть через колено №2 и нового воина эталоном всех следующих персонажей.
Enemy-warrior получил17 исходных кадров/2,55с на прежнем зеркальном sprite/anchor;
общий lifecycle и fallback сохраняются. [Отчёт](art/enemy-warrior-death-20261023/README.md),
[эталон](../assets/art_presets/approved/warrior_format_v1/README.md).
Начальный scoped render13PASS/1FAIL потребовал исправления assertions;
финальные death_routes889/0 и rogue_routes622/0, render audit107/0.
14 итоговых зелёных gates собраны по совпадающим runtime-исходникам; full/core
и ручная F5/editor/DPI/GPU не заявлены. Независимое ревью APPROVE — в отчёте.
Остальные классы не перерисовывались. Base b2d78510f7c3216f01ebf9bbc32d3c4f4a878e7f.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-5.md). Без push.

## Ещё три смерти PixelLab через колено — 2026-10-23

Параллельное поручение U выполнено:3 completed jobs,51 PNG128²,12 генераций,
баланс2222.6, без повторных запросов. [Пакет](art/warrior-death-kneel-round2-20261023/README.md)
показывает три GIF на текущем тайле и посадке71,83. Источники/API-байты/alpha,
51 Godot-render, GIF timing и15 ссылок проверены; reviewer APPROVE для выдачи превью.
Во всех колено перед падением; концовки схожи, разные направления не подтверждены.
Интеграции/художественной приёмки нет. Base319dfc9999f205ed0847296e0a7b9f0ddf11c579.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-4.md). Без push.

## Посадка воина по примеру U — 2026-10-23

U уточнил размещение отдельным изображением: прежний размер, стопы возле центра
тайла. [Пример и рендеры](art/enemy-warrior-placement-20261023/README.md).
Anchor71,83 одинаков для still/idle; picking и полосы следуют поднятому рисунку.
PNG, mirror, масштаб0.8 и тайминг не менялись. Fresh render-gate23/0,
idle135/0, zoom500/0, art_trial450/0, отдельный audit133/0; reviewer APPROVE.
Ручная арт-приёмка открыта.
Base33d26844dcfc0f8b815c7f8251c0e6b27913f6b2; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-3.md).

## Вражеский Защитник: выбранный PixelLab idle — 2026-10-23

По выбору U внедрены модель и первый PixelLab idle-1 только ENEMY+warrior:
17 исходных PNG,2,55с, зеркало и точка ниже ремня в центре тайла.
Полосы опущены под ноги; новые buff/death ещё не выбраны, используется общий показ.
[Отчёт и рендеры](art/enemy-warrior-idle-20261023/README.md),
[контракт](BATTLE_VISUAL_SCENE_CONTRACT.md#новый-вражеский-воин--2026-10-23).
Targeted render-gate22/0; финальный повтор: idle135/0, zoom500/0, art446/0,
unit contract33/0, audit116/0, import PASS. Независимое ревью APPROVE;
ручная F5/арт-приёмка открыта.
Отдельная PixelLab смерть через колено completed17 кадров,4 генерации,
остаток2234.6; внешняя проба без интеграции. Core/worker/RNG/save не менялись.
Base c60106260c94976c7c116a6010a915ad45ea460a; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023-2.md).

## Второй раунд PixelLab — 2026-10-23

По поручению U получены ещё3 idle и3 смерти:6 completed,102 PNG,24 генерации,
остаток2238.6; повторных запросов нет. [Пакет](art/warrior-pixellab-round2-20261023/README.md)
сравнивает12 клипов/204 PNG с прежним PixelLab. API-байты/alpha/размеры и JS PASS,
браузерный просмотр выполнен; независимое ревью APPROVE только для выдачи превью.
Все новые смерти падают вперёд поздно; idle меняют силуэт. Приёмка/интеграция открыты.
Base e4b5d750a2c38e1ca5592253d9967c65a7c6a3dc; runtime не менялся, Godot не запускался.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261023.md). Без push.

## Сравнение PixelLab и второго RD — 2026-10-22

U поручил по шесть новых idle/death проб обоим провайдерам.
[Сравнение](art/warrior-animation-comparison-20261022/README.md): 18 клипов с прежним RD,
294 кадра; исходники проверены по API, alpha/размеры PASS, обрезания нет.
Ревью APPROVE только для выдачи превью; новые дефекты поверхностей/силуэта/падения
сохранены для отбора. RD2 $1.17 (остаток $5.25), PixelLab 24 генерации (2262.6 осталось).
Один отказ RD charged=false, один успешный повтор. Runtime не изменён, Godot не запускался.
Base 4a42627027a6bed88219be5414d7898bcb326883; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261022-4.md).

## Воин: внешние idle/death пробы — 2026-10-22

U выбрал ImageGen-воина и допустил превью на M3; поручил RetroDiffusion по3 idle
и смерти с параметрами тайла. [Пакет](art/warrior-animation-20261022/README.md):
6 успешных GIF128×128,16 прозрачных кадров/2,4 с каждый; исходники и кадры
проверены побайтно/RGBA, ревью APPROVE для выдачи превью. Idle-1 двигает мечом,
падения выходят к краю тайла; художественный выбор и точная посадка открыты.
Расход$1.17, остаток$6.42. Артефакты внешние, runtime не изменён; Godot не запускался.
Base fa6cbd8ebcc51f47d392e3e621ca20d3e14c410a, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261022-3.md).

## Цифры вскоре после контакта — 2026-10-22

По уточнению U число урона появляется через 0,05 с после касания, параллельно
отдаче, включая смертельный удар. Общий Tween сохраняет динамику/длительность
ближнего/дальнего удара, наскока, реакций и mage.fire. Полный after/HUD ждёт
прежнего конца клипа; числа не дублируются. Правила — [R04/R05/R07](BATTLE_PRESENTATION_REWORK.md).
Все 10 выбранных render-наборов PASS: contact160, styles194, ranged250, mage326,
reactions428, consequences2007, environment323, battle44, defender death408,
rogue death433, везде 0 failed; import/startup PASS. Первый прогон 9 PASS/3 FAIL
(синтаксис новых тестов), после исправления повтор трёх наборов 5 PASS/0 FAIL.
PNG осмотрен, финальное независимое review APPROVE. Новых full/core/Python и
ручных F5/editor/DPI/GPU нет; ощущение задержки ожидает U. Без push.
Base 6bb08ed351a3da3ffd4a901d9e0e324ef8a21152;
[отчёт](../test_reports/hit-number-timing-20261022/README.md),
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261022-2.md).

## Очистка неиспользуемого кода — 2026-10-22

По U проверены ссылки в коде, сценах, ресурсах и инструментах. Удалены четыре
невызванных внутренних helper и осиротевшие ElevatedTileVisual/IsoCameraController
с UID: 174 строки. Действующие пути, проверки AttackRules, сохранения,
preview/live/worker/queue/RNG, поддерживаемые legacy-сценарии и frozen прежние.
ARCHITECTURE исправляет статус V1 и остаточную запись инициативы;
TESTING уточняет общий gate core и команду обоих Python-наборов.
Headless 13 PASS/0 FAIL/0 timeout, core 9424/0; render 5 PASS/0 FAIL/0 timeout
(visual contract 52/0, camera 110/0, HUD 306/0); Python 43/0.
Оба import/startup PASS, PNG хаба осмотрен; независимый review APPROVE.
Полного набора всех меток и ручных F5/editor/DPI/GPU, арт/балансной приёмки нет.
Base aaf2d95cf02646a5eaf553b5244cc092a4d3f6e1;
[отчёт](../test_reports/project-cleanup-20261022/README.md),
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261022.md).

## Затухающий импульс отталкивания — 2026-10-21

По U ровное скольжение получило начальный рывок и аналитическое затухание
скорости до нуля за прежние 0,24 с. Наклон/штрихи гаснут вместе со скоростью;
одиночный и цепной сдвиг используют общий путь. Атака/упор/падение,
core/preview/live/worker/queue/RNG/save/frozen, баланс и исходный арт прежние.
Import/startup PASS; render push 805/0, consequences 2007/0, environment 323/0,
contact 149/0, всего 3284/0. Независимый review APPROVE; PNG середины осмотрен.
Full/core/Python и ручные F5/editor/DPI/GPU не выполнялись; ощущение ждёт U.
Base 23adcdbdeb112df5b7aaa8c3fce382db5be47557;
[контракт](BATTLE_PRESENTATION_REWORK.md),
[отчёт](../test_reports/push-damping-20261021/README.md),
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261021-2.md).

## Небольшое замедление отталкивания — 2026-10-21

По U ровный одиночный и терминальный цепной сдвиг замедлены с 0,18 до 0,24 с.
Форма скольжения, атака/упор/падение, core и исходный арт прежние.
Import/startup PASS, render: push 386/0, consequences 2007/0, environment 323/0.
Всего 2716/0, независимый review APPROVE. Full/core/Python не повторялись;
ручная приёмка темпа открыта. Эффекты ударов и выбор стиля отложены по U.
Base 9340019a3151210c70aa4dc491e9570626181c37;
[контракт](BATTLE_PRESENTATION_REWORK.md),
[отчёт](../test_reports/push-slide-tempo-20261021/README.md),
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261021.md).

## Отталкивание со скольжением — 2026-10-18

По выбору U внедрён наземный сдвиг с наклоном тела вокруг стоп, торможением
за 0,18 с и затухающими штрихами. Одиночный и цепной толчок используют одну
позу; resize/zoom её восстанавливают, завершение/skip/cancel/replay очищают.
Атака/упор/падение, core и исходные картинки прежние. Поведение у
[BATTLE_PRESENTATION_REWORK](BATTLE_PRESENTATION_REWORK.md).
Import/startup PASS, девять render-меток 3965/0 (push 386/0, цепь 2007/0,
падение 323/0, контакт 149/0, стили 174/0, визуальные контракты и маршруты смерти),
Python 28/0. PNG осмотрены, независимый review APPROVE. Новых full/core,
ручных F5/editor/DPI/GPU и пользовательской приёмки ощущения нет.
Base b68776af226817491e232bfe35b44110359510ad;
[отчёт](../test_reports/push-slide-20261018/README.md),
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-18.md).

## Перки экипировки и парные кухонные ножи — 2026-10-18

Разбойнику выданы ножи по прежнему weapon:rogue, урон/пробивание сохранены.
[Перк](EQUIPMENT_ATTACKS.md) даёт +1 последовательную обычную атаку по той же цели;
сумма по надетым вещам, 1 main за серию. Снятие убирает источник. Preview/live,
оба worker, события и playback frames используют ту же очередь.
Import/startup PASS; equipment175/0, core9424/0; регрессии хаба, контратаки,
снимков, workers и текста PASS. Render хаба41/0, стиля174/0, контакта149/0,
rogue136/0; Python28/0. Независимый review APPROVE. Full-набор и ручные
F5/editor/DPI/GPU, пользовательская приёмка серии/баланса не выполнялись.
Base 7583b5e8484391bf5ac8c66054dc9a58f422f4ab; [отчёт](../test_reports/equipment-attacks-20261018/README.md).
[Прежний HANDOFF диорам побайтно](CODEX_HANDOFF.history-20261018-17.md).

## Четыре диорамы сохранены для возврата позже — 2026-10-18

U поручил сохранить все четыре варианта вместе с персонажами. [Набор](art/hub-diorama-layered-20261018/README.md)
уже полностью закреплён в `7c8581a`; фоны/кадры/слои/координаты/галерея не менялись.
Зафиксировано отложенное продолжение, без новой приёмки или внедрения.
Документальный этап: diff, сохранность файлов Git и защищённой сцены проверены;
новых browser/Godot/full/core/F5/editor/DPI/GPU нет.
[Отчёт](../test_reports/hub-diorama-preserved-20261018/README.md),
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-16.md).

## Четыре диорамы с анимированными слоями — 2026-10-18

По U выбранные crowd02, market05 и latest smith03 технически вставлены в обе
исходные и обе ImageGen16-битные диорамы. [Пакет](art/hub-diorama-layered-20261018/README.md)
содержит4неизменённых фона,27неизменённых кадров, отдельные слои и координаты.
Торговец/покупатель разделены по прозрачному промежутку, crop/nearest/flip;
передний план прилавка — точные пиксели исходного фона. Без новой генерации.
Hover/focus подсвечивает группу, pointer показывает возможность клика; клик
открывает выбранный GIF. Всегда/hover, пауза, шаг и fullscreen — только HTML-проба.
31SHA/alpha1769472/153hit/12композиций/DOM-модель/JS/AST/links/diff PASS.
Независимый review композиции/UI APPROVE. Browser playback,
Godot/full/core/F5/editor/DPI/GPU и приёмка размещения/подсветки не выполнялись.
Base ebe0df2d1c006bd4ddbca110bdeff906f7eecaca; [отчёт](../test_reports/hub-diorama-layered-20261018/README.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-15.md).

## Выбор анимаций и16-битные эталонные диорамы — 2026-10-18

U выбрал crowd02, market05 и smith03 из последней серии с пластиной; выбор
зафиксирован у ART_DIRECTION, GIF не менялись. U затем поручил более пиксельные
эталонные диорамы и уточнил встроенный imagegen вместо PixelLab.
[Пакет/галерея](art/hub-diorama-16bit-20261018/README.md):2ImageGen EDIT PNG1672×941,
эталоны/промпты/выходы/хеши сохранены. Две предшествующие PixelLab480×270
(2generations) оставлены как архив попытки. После уточнения новых PixelLab нет.
Copies/provenance/PNG/3GIF/links18/JS/AST/diff PASS; независимый review APPROVE
для preview. Детали переосмыслены, лучи справа почти исчезли; математическая
сетка/аппаратная палитра не подтверждены. Без новых browser/Godot/full/core/
F5/editor/DPI/GPU, внедрения или финальной приёмки фонов.
Base661ab3d1f3e93729bec43964a5ab952760547b28; [отчёт](../test_reports/hub-diorama-16bit-20261018/README.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-14.md).

## Кузнец: пластина и искры после удара — 2026-10-18

По U исправлены все5 вариантов: железная пластина в клещах, чистый контакт до
искр. [Пакет/галерея](art/hub-smith-plate-animation-20261018/README.md):1референс,
5анимаций и10правок PixelLab;16запросов,51generations.56оригинальных PNG сохранены;
45финальных кадров — побайтные копии по явной таблице, без ручного рисования.
Исходные клипы с ранними эффектами оставлены рядом. Provenance/PNG/links187,
JS/AST PASS; независимое review APPROVE порядка фаз во всех5петлях.
01/03 сохраняют крупные всплески; first/last различаются. Только preview,
без новых browserplayback/Godot/full/core/F5/editor/DPI/GPU или приёмки U.
Base f048f5d075601726561d35772e939bcf8efcbb21; [отчёт](../test_reports/hub-smith-plate-animation-20261018/README.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-13.md).

## PixelLab: две диорамы и15анимаций — 2026-10-18

По прямому U две приложенные диорамы перерисованы PixelLab; выбранные толпа8,
кузнец и продавец/покупатель получили по5анимаций. [Пакет/галерея](art/hub-pixellab-redraw-animation-20261018/README.md).
17запросов завершены, usage160generations;137providerPNG сохранены побайтно.
Диорамы479×307/816×439 изменили пропорции. Анимации256²: запрошено8кадров,
фактически9напробу; все135кадров сохранены, GIF/спрайтшиты/контакты отдельно.
5исходных копий,17тел запросов,137PNG,195ссылок, JS/AST PASS.
Независимый staticreview2диорам+15последовательностей APPROVE для previewarchive.
Все кузнецы добавили огонь/свечение вопреки промптам;04мерцает всем телом;
толпа очень тихая. Ограничения раскрыты; это не art acceptance или runtime.
Новых browserplayback/Godot/full/core/F5/editor/DPI/GPU нет. Без внедрения/push.
Baseb989b212fe6493dac2dfdcf9afa8a9000d9ff577; [отчёт](../test_reports/hub-pixellab-redraw-animation-20261018/README.md).
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-12.md).

## Пять наборов людей на прежних диорамах — 2026-10-18

U предпочёл фоны до cleanup и попросил отдельно сгенерировать новых кузнеца,
торговца и толпу, затем разместить; уточнил по5вариантов. [Пакет и галерея](art/hub-diorama-repopulation-20261018/README.md):
15 отдельных активных PNG (5толп8,5кузнецов,5пар торговец/покупатель),10 сцен
на прежних bright/muted.28 ImageGen-вызовов с сохранёнными промптами/цепочками:
15генераций,1 исправление толпы05,10 размещений,2 исправления яркой03.
Отклонённые варианты сохранены; финалы содержат8+1+2 добавленных фигур и прежнего мага.
32PNG/декодирование,3 исходные копии и28 копий выходов PASS; независимый review
15активов+10сцен APPROVE для preview. Яркая03 имеет1670×942, остальные1672×941;
точные слои/неизменность каждого пикселя не заявлены. Только проба, без внедрения,
Godot/full/core/F5/editor/DPI/GPU и финальной художественной приёмки.
Base676d7180184db09a79b7d390db399e64ef5ff101; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-11.md).

## Локальная очистка деталей двух диорам — 2026-10-18

По U обе версии разобраны по семи участкам. Пять ImageGen-проходов по muted
уточнили башню/скалу, крыши/опоры, лодку/мост, предметы кузницы/лавки и природные
поверхности; шестой перенёс яркую палитру на очищенные формы.
[Пакет/сравнение/аудит](art/hub-diorama-cleanup-20261018/README.md) хранит исходники,
выходы, промпты и provenance. 16PNG/CRC/декодирование PASS; 2 исходника и 6 выходов
побайтно сверены, 8 диагностических crop/nearest references сверены по пикселям.
Независимый game_reviewer: APPROVE для фиксированной пары1672×941, все семь зон
обеих палитр. Башня без входа/наружных лестниц, маг сохранён, удалённые11людей
не вернулись. Осталась разница мелкой фактуры; точные слои не заявлены.
Только preview, без внедрения/финальной приёмки; Godot/full/core/F5/editor/DPI/GPU
не запускались. Base d4397afe2887a9dc28a4029833e9ec52d90334c1.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-10.md). Без push.

## Стоящий герой перед панелью WallTrap — 2026-10-18

U показал перекрытие стоящего героя. Виновата перфорированная панель настенной
ловушки с общим z1; обычная стена сама по себе дефект не воспроизводила.
Четыре пресета переведены в z0 контактного тайла, без правок общего Y-sort,
геометрии, таймингов или механики. [Контракт](ENVIRONMENT_HAZARDS_V1.md),
[отчёт/парные кадры/review](../test_reports/wall-unit-occlusion-20261018/README.md).
Новый render test проверяет нативного enemy-warrior и панель в четырёх направлениях;
при старом z1 image assertion FAIL (UP83/LEFT27 сильно изменённых пикселей), при z0 — 0.
Чистые import/startup PASS; hazards_ui107/0, environment_visual_contract15/0,
presentation_foundation143/0; независимый game_reviewer APPROVE. Активные шипы
видимы, обычная передняя стена сохраняет перекрытие. Новых full/core/ручных
F5/editor/DPI/GPU/финальной приёмки нет. Base70a80fe677b9ec94dd79d25280dde75480108f6f
(арт-коммит; тестируемый игровой код совпадает с рабочим diff отc44d3ad).
Защищённые main_menu.tscn/серия03 сохранены, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-9.md).

## Диорама без группы, кузнеца и посетителей лавки — 2026-10-18

По U удалены восемь фигур группы, кузнец, продавец и зелёный покупатель в обеих
палитрах; маг/кузница/лавка сохранены. [Пакет](art/hub-diorama-people-cutout-20261018/README.md)
хранит точные V4-исходники, примерные позиции, фоны и вспомогательные прозрачные
наборы. Последние перерисованы/смещены и не являются точными вырезанными слоями.
ImageGen8 вызовов; muted V1–V4 оставляли фрагмент покупателя, muted V5 восстанавливает
коричневую заднюю доску лавки. Текущие bright/muted-v5 прошли review APPROVE.
11PNG/копии/хеши/альфа/ссылки PASS. Только preview, не внедрение/приёмка U.
Base c44d3ad018b34284520934b2a457ea2c7298a6cc; параллельная правка WallTrap отдельная.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-8.md). Без push.

## Широкая диорама: две палитры V4 — 2026-10-18

Из двух оригиналов U подготовлены яркий/приглушённый острова: заброшенные дома,
башня в верхней скале. По уточнениям убраны наружные лестницы по склону, башня
стала массивнее, её вход удалён, верх/часть стены разрушены. Нижняя пещера сохранена.
[Пакет](art/hub-diorama-wide-20261018/README.md) хранит оригиналы, V1–V4, точные
промпты/цепочки, хеши и review. Built-in ImageGen,8 вызовов; PNG1672×941.
Формат/CRC/копии/ссылки PASS; game_reviewer APPROVE для preview, приёмка U открыта.
Это концепты с перерисовкой деталей; в игру не внедрены, Godot-проверки арта не требуются.
Отдельная правка стрелки завершена вc981fb0; base этой записиc981fb05bbf2d54146cfdcae091579dbb060084f.
Чужие main_menu.tscn/серия03 сохранены; без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-7.md).

## Единственная конечная стрелка маршрута — 2026-10-18

U: «По приемке там ок», с поправкой убрать промежуточные стрелки и оставить
только конечную. Отзыв принят для прежних запуска/маршрута, без расширения на
все незакрытые HUD/art-пробы, F5/editor/DPI/GPU и отдельные отказные сценарии.
BattleDemoBoard рисует один шеврон в конце опубликованного пути; направление
берётся из последнего ненулевого сегмента. Pending/кольцо/расчёт прежние.
Base main48d99d64496574f0ae11dc6626c63145dc4e474f. Import/startup PASS,
move_forecast_ui80/0; game_reviewer APPROVE; [отчёт](../test_reports/movement-route-endpoint-20261018/README.md).
Новых full/core и ручных проверок нет. Новый вид конечной стрелки ждёт отзыва U.
[Контракт](BATTLE_HUD_SCENES_V1.md), [прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-6.md).

## Контрастный маршрут движения — 2026-10-18

По поручению U путь выделен золотой линией с тёмным контуром: pending пунктир,
готовый маршрут со статичными указателями направления. Кольцо конечной клетки
золотое для живого / красно-коричневое для прогнозируемой гибели.
Спокойные выделения солдат, hover, остальные зоны и UI сохранены.
Изменены только draw-блоки BattleDemoBoard/BattleDemoIsoVisual; состояние боя,
маршрут, pending/ready/interrupted/rejected и исполнение прежние.
[Контракт](BATTLE_HUD_SCENES_V1.md), [захваты и отчёт](../test_reports/movement-route-20261018/README.md).
Base main9a4f98e2170bc357bf0439154387b9f697eed419. Чистый import/startup PASS,
move_forecast_ui80/0, launcher3PASS/0FAIL/0timeout. H1/deck: парные кадры до/после,
масштабы75/100/140%, state/RNG неизменны. game_reviewer APPROVE.
Чужая main_menu.tscn и серия03 сохранены; core/preview/live/worker/queue/RNG/save/frozen
не менялись. Без push; full/core/ручная F5/editor/DPI и финальная приёмка не выполнены.
[Прежний HANDOFF — побайтный архив](CODEX_HANDOFF.history-20261018-5.md).

## Интерактивный кэш Python launcher — 2026-10-18

По поручению U tools/demo/isolate.py сохраняет интерактивную копию и импортированные
ресурсы, сверяет source/mirror SHA256, обновляет изменения и удаляет исчезнувшие пути.
Unchanged здоровый кэш пропускает import (SKIPPED); --fresh даёт прежний чистый запуск.
Профили/логи отдельные, OS lease до выхода игры; неизвестный исход импорта/игры
выбирает новое поколение. Windows console companion учитывается и запускается напрямую.
Check/render используют прежние чистые копии и обязательные gates.
[Правила запуска](REPOSITORY_STATE.md), [проверки](TESTING.md),
[отчёт/замеры](../test_reports/interactive-launcher-20261018/README.md).
Base main516dc1069d3dd279f4f228ed764afb68934d5a91. Python28/28+15/15 PASS;
реальные changed SVG/class, cancellation/lease и cached startup PASS.
Финальная пара: cold55.345с, warm7.827с подготовки, не key-to-menu; одиночные замеры.
Чистый targeted check: import/startup PASS, camera10/0; launcher3PASS/0FAIL/0timeout.
game_reviewer APPROVE после исправления Python compatibility и orphan lifecycle.
Чужая main_menu.tscn/серия03, core/preview/live/worker/queue/RNG/save/frozen прежние.
Без push; новых full/core/ручных GUI/F5/DPI/GPU, игровой/арт-приёмки нет.
[Прежний HANDOFF — побайтный архив](CODEX_HANDOFF.history-20261018-4.md).

## Диагностика медленного Python-запуска — 2026-10-18

U уточнил путь tools/demo/isolate.py. Проверены создание новой копии без .godot,
полный import до интерактивного Popen и отсутствие reuse/fast режима.
Свежий прогон: snapshot10.855с + import46.538с =57.394с общей подготовки;
startup3.492с, battle_board_camera1.869с (10/0), launcher3PASS/0FAIL/0timeout.
Итог62.760с относится к --check, а не к времени появления interactive меню.
Копия4786файлов/398672277байт; docs/art3072файла/373050513байт.
1136 импортируемых источников, 965 в docs/art; время этой группы отдельно не измерялось.
[Отчёт/первичные логи](../test_reports/startup-menu-20261018/README.md),
[правила запуска](REPOSITORY_STATE.md). Base main1db80b3eae259f499641bdfab26ad5258533fe63.
game_reviewer APPROVE: причинность, числа и границы выводов сверены.
Production-код и launcher не менялись; ускорение и новый этап не начинались.
Предварительная проба типизации меню осталась только в игнорируемой копии;
одиночные timings не считаются принятой оптимизацией.
Чужая main_menu.tscn и серия03 сохранены, без push.
Новых full/core, ручной F5/editor/DPI/GPU и финальной приёмки нет.
[Прежний HANDOFF — побайтный архив](CODEX_HANDOFF.history-20261018-3.md).

## Поле без прямоугольной обрезки HUD — 2026-10-18

По просьбе U отключён clipping Board в authored/fallback-разметке.
Строки/кнопки/карты HUD подняты выше слоёв поля; размеры и привязки прежние.
Это визуальная правка: GUI-ввод за прямоугольником Board не расширен.
[Контракт](BATTLE_HUD_SCENES_V1.md), [кадры и отчёт](../test_reports/hud-unclipped-20261018/README.md).
Base main621048d9e26e124d6b310e2b60cff864d11968c1.
Import/startup PASS; camera110/0, HUD306/0, execution28/0, launcher5PASS/0FAIL.
Парные H1/deck capture100%+pan и140% PASS; state/RNG неизменны.
game_reviewer APPROVE. Full/core/ручная F5/editor/DPI и финальная приёмка не выполнялись.
Core/preview/live/worker/queue/RNG/save/frozen, баланс и арт-палитра прежние.
Чужая сцена и серия03 сохранены, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018-2.md).

## Сцена с воином: первая палитра, второй масштаб — 2026-10-18

U поручил примерить эталон к тайлам и собрать сцену, затем выбрал спокойные
цвета первого листа и пропорцию фигуры к тайлу второго.
[Листы, сборка и все варианты](art/warrior-tile-scene-20261018/README.md).
Base main e07b4f7b18a0d4aac86d9738c6dd0ed20c548bd7.
Ведущий/game_reviewer APPROVE для итогового концепта; после двух проб
исправлены масштаб фигур и вертикальный водный стык.
[Проверки и сохранность](art/warrior-tile-scene-20261018/validation.json).
Только PNG/документы; точные RGB/сетка/исходные пиксели/anchors не подтверждены.
Runtime, approved-ассеты, водная механика и баланс прежние; без новых Godot/F5/full/core.
Старая посадка игрового эталона не переписана. Финальная арт-приёмка U открыта.
Чужая сцена/серия03 сохранены; без push. Дальше отзыв U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261018.md).

## Мелководье отдельной целой клеткой — 2026-10-17

U уточнил: мелководье — отдельный тайл. [Вариант4](art/battle-palette-scenes-20261017/pixel-v4/README.md)
заменяет непрерывную мелкую полку целыми светлыми клетками с видимым дном;
соседние глубокие клетки тёмные, граница идёт по швам сетки.
Base main 25f5f33a8fb136997034b42f3a31e5b5409ec7d8.
Ведущий/game_reviewer APPROVE для превью; точная геометрия/hex/UI не подтверждены.
[Сохранность и проверки](art/battle-palette-scenes-20261017/pixel-v4/validation.json).
Только рисунки/документация, без runtime/водной механики/Godot/F5/full/core.
V1–V3, чужая сцена/серия03 сохранены; без push. Дальше отзыв U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-18.md).

## Немного деталей по воину и два уровня воды — 2026-10-17

U поручил добавить немного деталей к простому пиксельному ландшафту
по приложенному эталону воина; затем мелководье с видимым дном/глубоководье.
[Вариант3 Брода/Руин](art/battle-palette-scenes-20261017/pixel-v3/README.md)
сохраняет крупные формы и вводит светлые мелкие/тёмные глубокие участки воды.
Base main 2d0dc1d7118f4c54155ac93cda41d1cc83f04a4e.
Ведущий/game_reviewer APPROVE для превью; дно в руинах заметнее вблизи.
[Сохранность и проверки](art/battle-palette-scenes-20261017/pixel-v3/validation.json).
Hex/сетка/UI/anchors не подтверждены; глубина только нарисована.
Нет новых runtime/водной механики/ассетов/Godot/F5/full/core.
Прежние PNG, чужая сцена и серия03 сохранены; без push. Дальше отзыв U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-17.md).

## Упрощённый пиксельный ландшафт двух сцен — 2026-10-17

По отзыву U прежние сцены слишком гладкие/сложные. Создан
[вариант2 Брода/Руин](art/battle-palette-scenes-20261017/pixel-v2/README.md):
крупные плоскости и ступенчатые края, меньше декора, прежняя палитра.
Base main b0b348b1c69a5237b691ec3b74e756ad0941c557.
Ведущий/game_reviewer APPROVE для превью; вода/кислота/фигуры читаются,
огонь/пузыри в руинах чуть мягче пола. Hex/сетка/UI/anchors не подтверждены.
Только документация/PNG, без игровых изменений и новых Godot/F5/full/core.
[Сохранность и проверки](art/battle-palette-scenes-20261017/pixel-v2/validation.json).
Прежние PNG, чужая сцена и серия03 сохранены; без push. Дальше отзыв U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-16.md).

## Палитра: Брод и Затопленные руины — 2026-10-17

U выбрал промежуточный ориентир, передал цвета и поручил две пробы с водой/кислотой.
[PNG, исходник и полные промпты](art/battle-palette-scenes-20261017/README.md).
Base main aaf50da8e31d7de88c5cd6748020a842dfda57aa.
Ведущий/game_reviewer APPROVE для иллюстраций; две композиции, читаемые жидкости
и фигуры. Генеративные UI/сетка, точные hex/anchors и пригодность для игры не приняты.
Только документация/превью; runtime, баланс и игровые PNG прежние.
Новых Godot/full/core/F5 проверок нет; исходные изображения сохранены.
[Проверки сохранности](art/battle-palette-scenes-20261017/validation.json).
Чужая сцена/серия03 сохранены, без push; дальше только отзыв U, без внедрения.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-15.md).

## Более толстые коричневые боковины тайлов — 2026-10-17

По следующему отзыву U floor/platform увеличены с18 до30px native128;
градиент боковин стал коричневым независимо от зелёного верха. WALL/VOID,
верх/UV/picking/логические высоты и опоры персонажей прежние.
Base mainf1542591be6c9e0c7a8fdad3aed24a382a336664.
[Снимки и проверки](art/tile-brown-depth-20261017/README.md): свежий gate23/0,
art_trial_battle450/0, current_art_zoom460/0, аудит17/0, независимое ревью APPROVE,
158 исходных PNG побайтно. Full/core, ручные F5/editor/DPI/GPU и арт-приёмка открыты.
Чужая сцена и остановленная серия03 сохранены; без push. Дальше только отзыв U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-14.md).

## Посадка Лучницы, яркий эталон и объём тайлов — 2026-10-17

Три последовательных поручения U, общий base main2b488ce1bb2a8cf5d35d66a295a486d53d663650.
`f416379`: [Лучница](art/archer-placement-20261017/README.md) сдвинута к тени,
still/idle обеих сторон; root/тень/picking/PNG/масштаб/тайминг прежние.
`0753628`: [актуальный яркий эталон Защитника](../assets/art_presets/approved/defender_brighter_v1/README.md),
рендер текущего материала, прежние игровые источники сохранены.
[Тайлы](art/tile-depth-gradient-20261017/README.md): толщина вниз18px native128,
градиент двух боковин; верх/UV/picking/высоты прежние, negative-side больше не
переворачивается поверх верха; WALL без добавленной толщины, VOID без граней.

Общий gate24PASS/1FAIL (parse нового теста), исправленный targeted446/0;
остальные24PASS включая Archer68/0, cloth206/0, zoom460/0. Первый Archer4/1
также исправлен в fixture после resize. Аудиты74/0 и17/0; эталон alpha0 изменений,
157 исходных PNG побайтно, независимое ревью APPROVE. Подробности/первые ошибки —
[отчёт](art/tile-depth-gradient-20261017/validation.md). Полного повтора gate не было;
full/core, ручные F5/editor/DPI/GPU и финальная арт-приёмка открыты.
Чужая сцена и остановленная серия03 сохранены; без push. Дальше только отзыв U.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-13.md).

## Простые круглые тени в игровой сцене — 2026-10-17

По U в существующий общий visual внедрён GroundShadow под живыми фигурами
обеих сторон/fallback. Пятно следует опоре, не деформации тела; reuse/retire
сохранены. Изометрия4:3, PNG/alpha, посадка и тайминги прежние.
Base main1be9bd14405d7efa7a8f5d875183f872ee9a68a4.
[Поле, сравнение, проверки и ревью](art/unit-round-shadows-20261017/README.md):
свежий render gate23/0, unit33/0, zoom460/0, аудит44/0, 157PNG побайтно,
независимое ревью APPROVE. Первый аудит12/8 исправлен в fixture (UNIT до ready),
runtime неизменен. Full/core, ручные F5/editor/DPI/GPU и арт-приёмка открыты.
Прежние ImageGen-тени/ракурс2:1 остаются preview. Чужая сцена/серия03 сохранены,
без push; дальше только отзыв U. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-12.md).

## Примерка прежнего ракурса2:1 — 2026-10-17

По U [перерисовано нынешнее поле и все6 бойцов](art/previous-isometry-preview-20261017/README.md)
с более низкой камерой и пологими тайлами. Старые128×64 подтверждены Git и
архивным сравнением; текущие128×96 остаются в runtime. Это новая ImageGen-проба,
не точный исторический экран: масштаб/детали дрейфуют, новые бойцы интерпретированы.
Base maine42decc583bf022a742688e4ad4af01205869be9. Visual review APPROVE для preview;
история/ссылки/hash/diff/архив PASS, PNG провайдера побайтный. Новых Godot/full/core
проверок не было, арт-приёмка открыта. Чужая сцена/серия03 сохранены, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-11.md). Дальше только отзыв U.

## Проба теней по снимку поля — 2026-10-17

U поручил после одежды Лучницы снять поле и наложить тени для оценки.
[Исходник Godot, проба ImageGen и точный промпт](art/battlefield-shadows-preview-20261017/README.md).
Base mainecac50c6ebb5f2ac66b561327ec4155967425083. Capture PASS, state/RNG/counters
прежние; visual review APPROVE для концепта. Генерация также изменила текстуру
и мелкие детали: это иллюстрация, не точный runtime-overlay. Тени не внедрены.
PNG провайдера скопирован побайтно, исходник сохранён; diff/ссылки/hash PASS.
Новых full/core/render-gate не запускали для preview, F5/арт-приёмка открыты.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-10.md).
Чужая сцена/серия03 сохранены; без push. Дальше только отзыв U.

## Гаммы одежды Лучницы — 2026-10-17

По U общий выбор «Одежда» подключён к союзной Лучнице: исходная+6 гамм,
маски12 idle-кадров и still0. PNG/alpha/опоры/тайминг и brighter-палитра сохранены.
Base main8976effd1e5f82feca7d6af915f58ebfffe40ea7.
[Рендер, проверки и ревью](art/archer-cloth-20261017/README.md): первый gate20PASS/2FAIL,
оба fixture исправлены; свежий targeted4/0, idle65/0, cloth206/0,
current_art_zoom460/0, Python23/23, 146PNG побайтно сохранены, review APPROVE.
Полный gate после fixture-правок не повторялся; full/core, F5/editor/DPI/GPU и
художественная приёмка не выполнены. Чужая сцена/серия03 сохранены, без push.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-9.md).

## Выделения под персонажами и скрытие плашек — 2026-10-17

U попросил убрать перекрытие тела выделением, приглушить все подсветки и
временно скрыть О/Д и правую плашку режима/заряда реакции. Наземные контуры
перенесены в GroundOverlay своей поверхности, маркеры юнита — в UnitHighlights
до ArtRoot. Плашки выключены по умолчанию; проекция/осмотр, полосы и состояния сохранены.
Base main2dea9077e8c33c66faf792b2f6637ccdb7b33d6d.
Чистый render gate24/0, current_art_zoom460/0, статусы68/0, реакции428/0;
pixel-аудит5/0: выбор+наведение не меняют ни один из1743 непрозрачных пикселей тела.
Независимое ревью APPROVE; интеграционная проверка ведущего без замечаний.
Первый gate24/0 не обнаружил визуальный дефект; аудит выявил два перекрывающих
слоя, оба исправлены и проверены свежим прогоном.
Отчёт, ревью и кадры: test_reports/battle-highlights-20261017/;
финальный gate: test_reports/demo-b570f6d5b034405199cb68c0a369ef1e/.
Ручные F5/editor/DPI/GPU и художественная приёмка открыты; full/core не запускались.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-8.md).
Core/PNG, чужая main_menu и остановленная untracked серия03 сохранены; без push.

## Поджог и яд внешнего мага — 2026-10-17

U поручил обновлять поджог до двух тиков с ростом урона, добавить яд при
прямом повреждении HP и дать способность внешнему магу. Реализованы
card.poison и legacy-кнопка, HP-only тики и накопление силы/срока;
правила — [K17](STATUS_EFFECTS_NEXT.md), схема — [Elemental4](BATTLE_SNAPSHOT_CURRENT.md).
Основная колода не заменена; стартовые числа яда требуют балансной приёмки.
Base main55e72629ee5cc2626057572e28d33113daeb487f.
Свидетельства: test_reports/burn-poison-20261017/validation.md и review.md.
Импорт/startup PASS; яд48/0, статусы74/0, core9424/0, render gate6/0,
Python22/22; независимое ревью APPROVE после исправления tooltip и test captures.
Full demo-ecef3b92efba4deba3981e9b22262e32:172 PASS/3 FAIL/0 timeout.
Все три отказа — устаревшие ожидания количества карт/страниц и schema3;
после исправления battle_panels92/0, hub_scene_authoring304/0, acid56/0.
Полный повтор после этих правок не запускался; финальный mage_presenter164/0.
Ручные F5/editor/DPI/GPU и балансная приёмка не выполнены.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-7.md).
Чужая main_menu и остановленная серия03 сохранены; PNG не изменялись, без push.

## Яркая палитра всех текущих персонажей — 2026-10-17

U поручил применить выбранную палитру стражника ко всем текущим персонажам.
[Внедрение, сравнение и свидетельства](art/character-brighter-palette-20261017/README.md):
RGB shader для Защитника/Разбойника/Лучницы, обеих сторон, всех подключённых
кадров и запасных фигур; исходные PNG, alpha, позы/тайминги сохранены.
Чистый current_art_zoom с visual gates:21/0, внутри current_art_zoom460/0;
отдельный render-аудит160/0, независимое повторное ревью APPROVE.
Первый gate20/1 обнаружил перенос texture между секциями сцены; исправление
проверено в чистой копии, история проверки сохранена в review.md пакета.
Ручная F5/editor/DPI/GPU-матрица и художественная приёмка открыты; full/core не запускались.
Base main821e12a9f76657740be150ee639da1b9feb6ace0.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-6.md).
Чужая main_menu и остановленная untracked серия03 сохранены; без push.

## Палитра эталонного стражника — 2026-10-17

U попросил слегка усилить яркость именно эталона. [Проба и сравнение](art/defender-brighter-palette-20261017/README.md):
один ImageGen edit, исходник, точный запрос, provider PNG и Canvas на эталонном тайле.
PNG/provenance/сохранность эталона и main_menu, загрузка HTML — PASS.
Выход другого разрешения; пиксельная идентичность контуров/alpha не утверждается.
Выбора U, анимаций, внедрения и Godot/F5 нет. Base main aec367bb853025652b7d5e18e92f60cc0724b22b.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-5.md). Без push.

## Изометрические idle-пробы из частей — 2026-10-17

U: по персонажу из двух приложенных сцен, примерка на тайле эталонного
Защитника и idle; затем явное напоминание об изометрии. [Пакет](art/cutout-idle-20261017/README.md):
A бронзовый рыцарь, B светлый минирыцарь, передний3/4. Восемь ImageGen-вызовов,
финальные и прежние атласы сохранены побайтно вместе с точными запросами/входами.
Последняя поправка U касается высоты камеры, не разворота; обе фигуры переделаны
с более сильным видом сверху по совместному эталону Защитник+тайл.
PixelLab не использовался. Отдельный Canvas двигает корпус/голову, ноги закреплены;
цикл3.2с, HTML с управлением, GIF и снимки. Игрового внедрения нет.
Технические проверки PNG/provenance, цикла/стоп/контролов и исходников — PASS.
Область независимого ревью и ограничения — review.md пакета.
Новые anchors, точный угол рисунка, F5/editor/DPI/GPU и художественная приёмка открыты.
Base main d0bc96b6b308c6419c3418b01ed5429286191dbe.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-4.md).
main_menu сохранена; серия03 не возобновлялась, без push.

## Минигерои и размеры монстров — 2026-10-17

U: десять сцен по листу минигероев, включить монстров и варьировать их размер.
[Пакет05](art/battlefield-reference-05-20261017/README.md): 10 финальных PNG,
по четыре героя и два монстра; палитра из понравившегося U референса.
18 ImageGen вызовов: четыре архивные сцены до монстров, десять с монстрами,
четыре исправления направления/лица/опор после визуального ревью.
PixelLab не использовался. Оценки героев и каждого монстра указаны отдельно;
размеры не назначают игровые footprint. PNG/CRC/SHA/байты провайдера,
пять референсов, оценки и локальные ссылки — PASS.
Визуальное ревью и ограничения: review.md внутри пакета.
Точная сетка4:3/anchors и устойчивость анимации не подтверждены;
выбор/приёмка U, внедрение и Godot/full/core/F5 не выполнялись.
Base main e768ac920e9b9c0c263fc5769f9204dd9cc9ef16, после пакета04 c071db6.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-3.md).
main_menu сохранена; без push. Остановленный U пакет03 остаётся untracked,
его manifest/validation устарели после G13; работа не возобновлялась.

## Зелёное подземелье и два монстра — 2026-10-17

[Пакет04](art/battlefield-reference-04-20261017/README.md): десять сцен по
зелёному подземелью, две с фронтальными фигурами; два отдельных монстра из
следующего листа U. 20 ImageGen вызовов: 12 первых и 8 поворотов фигур после
независимого ревью; все попытки/входы сохранены, ручной правки PNG нет.
Повторное концепт-ревью направления — APPROVE с небольшими ограничениями;
12 PNG/CRC/байты провайдера/референсы/оценки/ссылки — PASS.
M01 5/10, M02 4/10; анимация не проверялась. Точные углы/anchors не измерялись.
Локальный commit c071db6; сцены/ресурсы игры не менялись, Godot/F5 не запускались.

## Второй референс — 31 концепт и упрощённая серия, 2026-10-17

U: 10 ImageGen + 10 PixelLab по новому листу персонажей, затем упрощённая
проба для будущей анимации и ещё десять вариантов ведущего.
[Пакет](art/battlefield-reference-02-20261017/README.md): G/P01–10,
A-G01–10 и A01; оригиналы, точные запросы/входы, архив попыток и галерея.
Ракурс фигур и опора исправлялись через провайдеров; локальные Inpaint-маски
и все промежуточные PNG сохранены. RGB/alpha/позы вручную не менялись.
[Проверки и границы ревью](art/battlefield-reference-02-20261017/review.md),
[фактический расход PixelLab](art/battlefield-reference-02-20261017/pixellab-summary.md).
Точное 4:3 каждого тайла и снижение артефактов анимации не подтверждены;
это статичные концепты без внедрения и пользовательской приёмки.
Godot/full/core/F5 не запускались. Base/main 3ebc97558381838b933f66960c8fda536c2bbef0.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017-2.md).
main_menu сохранена, push нет; дальше — отзыв по кодам либо новый референс по U.

## Первый референс поля — 20 изометрических сцен, 2026-10-17

U уточнил объём: 10 ImageGen + 10 PixelLab, пять композиций в двух подачах фигур.
Пол изометрический в I и F; фигуры на тайлах без подставок. [Пакет](art/battlefield-reference-01-20261016/README.md).
20 основных PNG, 10 ранних top-down и 6 промежуточных P-F сохранены с промптами/референсами.
Финальные P-F исправлены PixelLab Inpaint; исходные позы/alpha вручную не менялись.
PixelLab: 525.1 подписочных генераций суммарно; USD0 по ответам провайдера.
PNG/размеры/alpha/SHA/байты провайдера/входные PNG и галерея проверены.
Независимое концепт-ревью и ревью галереи выполнены; ограничения записаны.
Точная сетка4:3, игровая посадка и художественная приёмка не установлены.
Игрового внедрения/Godot/full/core/F5 нет. Base/main 2d4b3642ad061e9f96565aa5ad88b7806dacab0a.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261017.md).
main_menu сохранена, push нет; следующий шаг — отзыв или новый референс по U.

## Поле боя — 20 стилевых проб, 2026-10-16

U: 10 ImageGen + 10 PixelLab, разные стили 8–16-bit, минимум средств / максимум информации.
[Пакет, галерея, точные промпты и ограничения](art/battlefield-bit-styles-20261016/README.md).
20 выбранных PNG и 7 первых попыток сохранены; PixelLab 300 подписочных генераций.
PNG/размеры/уникальность/SHA/байты провайдера и галерея проверены; инструменты review APPROVE.
Независимый визуальный просмотр выявил сходные стили: выполнены ограниченные замены;
прочие отклонения промптов записаны. Пользовательского отбора/приёмки ещё нет.
Игрового внедрения/Godot/full/core/F5 нет; прежний эталон остаётся действующим.
Base/main 92d27830b9c89c49b15717711557c41cd4dcf45c.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261016-2.md).
main_menu сохранена, push нет; следующий шаг — отзыв/выбор кодов.

## Хаб — 100 поисковых диорам PixelLab, 2026-10-16

U поручил массовый визуальный поиск с разными композициями и палитрами.
[Пакет 100 PNG, галерея, точные запросы и проверки](art/hub-diorama-search-20261016/README.md).
20 семейств, 19 Pro / 80 Pixen / 1 Pixflux; сохранены также неудачные/неопределённые попытки.
Архив/PNG/размеры/SHA и галерея проверены. Инструменты review APPROVE;
29 PNG просмотрены независимым агентом, остальные — ведущим после отказа модели по загрузке.
Отбор не принят пользователем; игрового внедрения/Godot/F5 нет.
Base/main d67139a42651b6035365a68f3f914c7aa1bb1274.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261016.md).
Пользовательская main_menu сохранена, push нет; следующий шаг — отзыв/выбор номеров.

## Рестарт уровня — пользовательский плейтест, 2026-10-15

После сценария проверки кнопки и R U ответил «Ну вроде все ок».
Ручная приёмка рестарта закрыта; область и ограничения —
[боевой HUD](BATTLE_HUD_SCENES_V1.md#рестарт-текущего-уровня).
Отдельные PASS по пунктам не сообщались. Код и сцены не менялись;
Godot/full/core/render и независимое ревью повторно не запускались.
Diff, локальные ссылки, размеры входных документов и побайтный архив проверены.
Свидетельства: `test_reports/restart-playtest-20261015/REPORT.md`, validation.json.
Base/main `bacfdc503375164529ea6dc23ec4684c6a016df9`.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261015-2.md).
Пользовательская main_menu сохранена; push нет. Следующий этап — только по U.

## Характеристики V1 — полный переход, 2026-10-15

После документации U отдельно поручил реализацию и уточнил генерацию, XP,
дроби, авторов DOT, прочие модификаторы и отказ старым сохранениям.
Владелец правил — [CHARACTER_ATTRIBUTES_V1](CHARACTER_ATTRIBUTES_V1.md).
Реализованы найм/развитие пяти характеристик, формулы основного боя, дробные
запасы, отдельные вклады наложений с общими сроками, UI и профиль v7.

Full174/0, core9424/0; после последней UI-правки отдельные import/startup,
V1 worker873/0 и оконный expedition UI56/0 PASS. Hub/HUD render PASS, PNG
просмотрены; Python22/22, независимое ревью APPROVE. Область и manifests:
`test_reports/character-attributes-v1-20261015/REPORT.md`, review.md/validation.json.
Ручные F5/editor/DPI/GPU-матрица и баланс остаются открытыми. Технический поход
с усиленным отрядом не подтверждает баланс новичка/ветерана20.

Base/main85d0e7c. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261015.md).
Пользовательский main_menu не изменён. По отдельному U только документ формул
опубликован в codex/character-attributes-design-20261015, commit5c006353;
код V1 остаётся локальным, worktree публикации архивирован. Новый этап по U.

## Характеристики и формулы — согласование дизайна, 2026-10-14

U поручил только документирование принятых решений, без реализации.
Единый владелец формул и открытых вопросов — [CHARACTER_ATTRIBUTES_V1](CHARACTER_ATTRIBUTES_V1.md).
В DESIGN_DIRECTION заменены прежние направления шкалы/роста/действий;
маршрут и ссылки из текущих контрактов отделяют будущий дизайн от runtime.
Техническое хранение дробей, момент считывания автора тика, алгоритм генерации,
темп опыта и остальные вопросы не выданы за утверждённую реализацию.

Проверки документации/арифметики и независимое ревью зафиксированы в
`test_reports/character-attributes-design-20261014/REPORT.md`.
Godot/full/core/F5/editor/DPI/GPU не запускались; баланс плейтестом не принят.
Base/main `130e21578ec566ce3a703a4b9c4b838359942390`.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261014-10.md).
Пользовательская main_menu сохранена; push нет. Следующий этап только по U.

## Рестарт текущего уровня из боя — 2026-10-14

U снял жалобу на 9/8 («Отбой сейчас ок») и поручил кнопку рестарта уровня.
В HeroHubBattleView открыт `Title/Reset`: «Рестарт уровня», R вызывает тот же
запрос. HeroHubScreen пересоздаёт текущую комнату из неизменённого начала боя;
profile/save/serial/RNG/награды не меняются. Блокировки и семантика —
[боевой HUD](BATTLE_HUD_SCENES_V1.md#рестарт-текущего-уровня).

Import/startup и пять оконных UI suites PASS; H1/U14/deck, восстановление
состояния и неизменность файла, worker/presentation/terminal/save guards.
PNG кнопки просмотрен; независимое ревью APPROVE. Свидетельства:
`test_reports/level-restart-20261014/REPORT.md`.
Full/core, ручные F5/editor/DPI/GPU-матрица не запускались; плейтест кнопки открыт.
Base/main23d526f. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261014-9.md).
Пользовательская main_menu сохранена; push нет. Следующий этап только по U.

## Общий бонус прямого урона за окружение — 2026-10-14

U: +10% всего прямого урона за каждого другого союзника, окружающего цель;
себя не считать, periodic исключить. [Контракт](SURROUND_DAMAGE.md): обе команды,
существующая ближняя угроза; двое/трое/четверо получают ×1.10/1.20/1.30.
Бонус применяется до D0 к физическим/огненным компонентам оружия, реакциям и
прямому Поджечь; перк вора +50% физической базы сохранён отдельно.
Прогноз/журнал объясняют бонус; новых save-полей нет.

Godot import/startup PASS; окружение423/0, расчёт20/0, смежные проверки PASS.
Полный запуск:169 PASS/2 FAIL (новый fixture и старый порог HP цепи), core9424/0.
Оба FAIL исправлены в тестах и закрыты адресно: окружение423/0, push_chain518/0.
После добавления прямого Поджечь повторены затронутые status/worker/UI проверки.
Оконные core_reactions_ui54/0, status_ui35/0, formatters PASS; PNG просмотрен.
Python22/22, независимое ревью APPROVE; full целиком после последних правок
не повторялся. Ручные F5/editor/DPI/GPU-матрица и приёмка механики открыты.
Запуски/ошибки/исправления: `test_reports/surround-damage-20261014/REPORT.md`.
Base/main6f76c82. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261014-8.md).
Пользовательская main_menu сохранена; push нет. Следующий этап только по U.

## Лучница: выбранная idle в походном бою — 2026-10-14

U: «Отлично, внедри эту анимацию лунице». Из [исправленной пробы](art/archer-perspective-20261014/README.md)
подключены12 кадров02–13/2.6s в текущий HeroHubBattleView через art_trial_unit.
[Runtime-пакет](../assets/art_presets/trials/archer_idle_v1/README.md): PNG побайтны,
статичная поза из первого кадра, общий idle lifecycle, отражение врага и пикинг.
Баффы/смерть используют общий путь; новые генерации/гаммы отсутствуют.
Import/startup/render PASS: archer_idle64/0, current_art_zoom460/0 и смежные
visual gates; Python22/22,12PNG SHA/сборка PASS, независимое ревью APPROVE.
Первый общий запуск имел сбой нового теста; синтаксис, typed fixture и явный
cloth_enabled=false исправлены, повторный focused run PASS. Production-дефектов
не обнаружено. Точные запуски: `test_reports/archer-integration-20261014/REPORT.md`.
Full/core/F5/ручной editor/DPI не запускались; отзыв на показ в бою открыт.
Клип выбран U для игры, прежний строгий motion-критерий не объявлен выполненным.
Base/main bd77eb7. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261014-7.md).
Пользовательская main_menu сохранена; push нет. Следующий шаг — поручение U.

## Лучница: новый ракурс и idle-проба — 2026-10-14

U поручил попробовать исправить изометрию, затем анимацию.
[Пакет](art/archer-perspective-20261014/README.md): одна статичная imagegen-
правка1254²RGBA, сравнение на тайле с B1/Защитником; один PixelLab Pixminimax
job,13PNG128²/2генерации. Показ02–13/2.6s исключает переходный partial-alpha
кадр01; все13PNG сохранены побайтно. Старые B/A–F и исходники сохранены.
Высокий ракурс читается, но движение головы/корпуса/лука и стоп остаётся:
motion-критерий не выполнен, арт-приёмка открыта. Игровых изменений нет.
HTML/контролы/13PNG против API/GIF2600ms PASS. Godot/full/core/F5/editor/
DPI/GPU не запускались. Base/main15b0ece; отчёт
`test_reports/archer-perspective-20261014/REPORT.md`.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261014-6.md).
Main_menu сохранена, push нет. Дальше — отзыв U, без новых запросов автоматически.

## Лучница B: примерка на тайле — 2026-10-14

U попросил поставить лучницу на тайл для оценки изометрии. Подготовлен
[отдельный Canvas-просмотр](art/archer-on-tile-20261014/README.md): B1/B2/B3,
Защитник, текущая поверхность grass A4:3, увеличение×4/условный масштаб×1.
B1 —90% высоты Защитника; масштаб/позиция фиксированы для всех кадров B.
Посадка предварительная; источники сохранены, генераций/интеграции нет.
HTML/контролы/SHA5источников PASS; PNG просмотрены. Godot/full/core/F5/editor/
DPI/GPU не запускались, арт-приёмка открыта. Base/main3321b359.
Отчёт `test_reports/archer-on-tile-20261014/REPORT.md`;
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261014-5.md).
Main_menu сохранена, push нет. Дальше — отзыв U о ракурсе.

## Лучница: временно выбран B — 2026-10-14

U: «Давай пока оставим b». Выбран [B](art/archer-idle-variants-20261014/README.md)
как текущая отдельная проба: 3PNG128²/2.6s. Выбор предварительный,
без новых генераций, правок PNG или игровой интеграции; альтернативы сохранены.
Изменена только документация, проверены diff/ссылки/объём/сохранность файлов.
Прежние технические проверки серии не перезапускались. Base/main f0f352ee.
[Предыдущий HANDOFF побайтно](CODEX_HANDOFF.history-20261014-4.md).
Main_menu сохранена; push нет. Следующий шаг — дальнейшее поручение U.

## Лучница: шесть отдельных вариантов idle — 2026-10-14

После отклонения двух проб U поручил сразу несколько вариантов через PixelLab.
[Серия A–F](art/archer-idle-variants-20261014/README.md): шесть завершённых запросов,
46 PNG, 35 генераций; 4/3/13/4/13/9 кадров, 128² или 64², все циклы 2.6 s.
Кадры ролика переданы напрямую в A/B/C; D использует четыре неподвижных входа
и маску груди, E/F — чистый first=last и текст. Ответы сохранены без правок.
D сохраняет каждый RGBA-пиксель вне маски, но 64² теряет детали и изменение
ткани может выглядеть как мерцание. A/B/C/E/F всё ещё двигают голову/лук/позу.
Выбор/арт-приёмка открыты, интеграции нет. Проверки PNG 46/46, источников,
12 GIF + общего GIF и HTML PASS; независимое ревью архива APPROVE.
Godot/full/core/F5/editor/DPI/GPU не запускались. Base/main d84bb2ba.
Отчёт `test_reports/archer-idle-variants-20261014/REPORT.md`;
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261014-3.md).
Main_menu сохранена, push нет. Следующий шаг — выбор/отзыв U.

## Лучница: повтор с едва заметным дыханием — 2026-10-14

U разрешил ещё одну [отдельную пробу](art/archer-idle-subtle-20261014/README.md)
с неподвижными стопами/луком, без бокового смещения. PixelLab animate-with-text-v3,
seed20261015,4requested/5returned128²,5×520ms/2.6s,расход1генерация.
Вход — неизменённый frame02 первой пробы; все новые PNG сохранены как получены.
Амплитуда меньше, но голова/лук всё ещё движутся; границы силуэта до3px влево
и5px вверх. Контур стоп в двух ROI совпадает; абсолютная пиксельная фиксация
не заявлена. Пакет технически проверен: PNG5/5/источник/3превью/HTML PASS,
ревью архива APPROVE, соответствие движению REQUEST_CHANGES. Интеграции нет.
После двух неудачных проб проверены полнота ограничений в запросе и API:
пространственных блокировок нет; дальнейших запросов и ручных исправлений нет.
Godot/full/core/F5/editor/DPI/GPU не запускались. Base/main d621a733.
Отчёт `test_reports/archer-idle-subtle-20261014/REPORT.md`;
[прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261014-2.md).
Main_menu сохранена, push нет. Ждать отзыва/поручения.

## Лучница: отдельная повторная idle-проба PixelLab — 2026-10-14

По поручению U выполнена одна [проба](art/archer-idle-pixellab-20261014/README.md)
по чистому рисунку и описанию движения присланного MP4; видео напрямую API
не передано.13PNG128²/2.6s,seed20261014,расход2генерации. PNG/исходники сохранены.
Движение слишком широкое: до8–10px вместо1px. Это архив неудачной по движению
пробы, без игровой интеграции и арт-приёмки. PNG13/13,исходники3/3,
3превью13×200ms,HTML pause/restart/end PASS. Независимое ревью архива APPROVE,
соответствие спокойному idle REQUEST_CHANGES. Godot/full/core/F5 не запускались.
Отчёт `test_reports/archer-idle-pixellab-20261014/REPORT.md`.
Base/main e5efedb; [побайтный архив передачи](CODEX_HANDOFF.history-20261014.md).
Main_menu сохранена; push нет. Ждать отзыва/поручения на дальнейшие действия.

## Разбойник: гаммы одежды по образцу Защитника — 2026-10-12

U поручил смену цветов: общий HUD «Одежда» теперь меняет союзных warrior/rogue.
[Пакет](../assets/art_presets/trials/rogue_cloth_v1/README.md) содержит32маски
для still/idle/B1/D3; исходные PNG/тайминг/fade/опора и generic-тело прежние.
Семь прежних гамм, отдельный атлас и материалы каждого рисунка; без save/core.
Python22/22,маски32+91,сборка37/37,idleRGBA12/12 PASS. Первый Godot targeted:
11PASS и parseFAIL нового теста (пропущен preload). После исправления повтор
import/startup+roguecloth3/3 PASS,Rogue163/0. Остальные11PASS актуальны.
Финальный повтор3/3,Rogue163/0; независимое ревью APPROVE.
[Снимки32пар/7гамм](art/rogue-cloth-20261012/README.md) просмотрены.
Отчёт `test_reports/rogue-cloth-20261012/REPORT.md`.
Full/core/manual F5/editor/DPI/GPU-приёмка не проводились; отзыв U остаётся.
Base/mainc5d7550; [побайтный архив передачи](CODEX_HANDOFF.history-20261012-21.md).
Main_menu сохранена, push нет. Лучница остаётся отдельным рисунком без интеграции.

## Лучница: отдельный образ и сравнение размера — 2026-10-12

По поручению U подготовлен [статичный пакет](art/archer-reference-20261012/README.md):
одна imagegen-правка, исходник/полный RGBA, сравнение с текущим Защитником.
Полная высота силуэта90%, пропорции сохранены; метаданные/alpha/ratio PASS,
сравнение×1/×5 просмотрено. U выбрал отдельный рисунок, без игровой интеграции.
Сохранён полный idle-промпт для опыта U во внешней модели; анимация не создана.
Приёмка рисунка/размера открыта. Godot/full/core/F5/editor/DPI/GPU не запускались.
Base/main432cbdc5; [прежняя передача побайтно](CODEX_HANDOFF.history-20261012-20.md).
Отчёт: `test_reports/archer-reference-20261012/REPORT.md`. Main_menu сохранена; push нет.

## Разбойник: быстрое падение, плавное исчезновение и затухающий развод — 2026-10-12

По новому отзыву U [пакет](art/rogue-timing-cleanup-20261012/README.md) ускоряет
D3 до0.65s и добавляет0.25s удержания+0.80s fade одним Tween. PNG смерти прежние;
after/generic-тело, падения и core не менялись. Native-сетка Rogue128 вместо512
снижает зернистость при уменьшении; PNG/scale0.73 прежние. PixelLab дал два этапа
раскрытия B1 с меньшим шагом у максимума:6кадров/1.02s,10generations.
Прежний пик исключён целиком из новой последовательности за сдвиг стоп.
Godot import/startup и целевой render:19PASS+2syntaxFAIL в тесте; после scope-fix
оба death routes PASS (Defender408/0,Rogue433/0), повтор4/4. Остальные19 проверок
не менялись: Rogue136/0,B1 38/0,zoom396/0,Защитник/lifecycle/HUD/execution.
Python22/22,сборка37/37,idleRGBA12/12,GIF6/6+13/13; capture-motion40/0.
Независимое ревью APPROVE. Full/core/manual F5/editor/DPI/GPU-приёмка не проводились.
Отчёт/GIF/A-B: `test_reports/rogue-timing-cleanup-20261012/REPORT.md`.
Main/base `c464c03`; [побайтный архив передачи](CODEX_HANDOFF.history-20261012-19.md).
Main_menu сохранена, push нет. Художественный отзыв U остаётся открытым.

## Разбойник: скорость смерти, изометрия, развод и размер — 2026-10-12

По игровому отзыву U [PixelLab-пакет](art/rogue-game-feedback-20261012/README.md)
заменяет B1-пик широким силовым разводом и D3 — падением к диагональной позе.
Смерть13×100ms/1.3s вместо2.6s; ArtRoot0.73, обычный силуэт меньше Защитника
примерно на5–8%. B1 остаётся0.97s с прежним стабильным возвратом. Новые позы
только PixelLab;23generations, отдельный запрос13 кадров отклонён без job.
Разрешённая RGB-коррекция B1 сохраняет alpha/геометрию. Idle/still/механики прежние.
Godot import/startup/render21/21 PASS; Rogue109/0,B1 37/0,D3 routes408/0,
zoom396/0, Защитник/lifecycle/HUD/execution/pounce. Python22/22, сборка36/36,
idleRGBA12/12, B1/D3 GIF5/5 и13/13; отдельный игровой tile capture PASS.
Независимое ревью APPROVE; full/core/manual F5/editor/DPI/GPU не запускались.
Ручной отзыв о трёх правках/швах остаётся открытым; гаммы одежды не начаты.
Main/base `d16bd00`; отчёт `test_reports/rogue-game-feedback-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-18.md), сохранён смешанный EOL.
Пользовательская main_menu сохранена, push нет.

## Разбойник: игровые idle, B1 и D3 — 2026-10-12

По поручению U выбранные анимации подключены в поход и пробную сцену обеих
сторон: idle12×200ms, B1 5кадров/0.97s для существующей «Защиты», D3 13×200ms.
[Пакет и источники](../assets/art_presets/trials/rogue_animations_v1/README.md);
поведение — BATTLE_VISUAL_SCENE_CONTRACT. Новых поз/генераций и механик нет.
После смерти штатное generic-тело; падения, core/preview/RNG/save прежние.
Godot import/startup/render21/21 PASS: Rogue109/0, B1 37/0, D3 routes408/0,
zoom396/0, регрессия Защитника/lifecycle/HUD/execution/pounce; пробное поле410/0.
Python22/22, сборка36/36+RGBA12/12; независимое ревью APPROVE.
Full/core/manual F5/editor/DPI/GPU не запускались; посадка/швы/тело ждут U.
Main/base `fe88f2b`; отчёт `test_reports/rogue-animation-integration-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-17.md).
Пользовательская main_menu сохранена, push нет. Гаммы одежды — после приёмки.

## Разбойник: убрать появившийся чёрный контур B1 — 2026-10-12

U попросил убрать обводку. Три пробы PixelLab (30 generations) не убрали её
полностью и сохранены в [пакете](art/rogue-buff-outline-20261012/README.md).
U явно разрешил локально исправить только цвета. Итог использует исходные позы
B1 из base `6bca61d`: новые слишком тёмные цвета заменены на #211e21 из эталона.
Изменены только RGB 670/896/221 пикселей; alpha, координаты и прочие RGBA прежние.
На внешней границе почти чёрных пикселей стало 0 во всех позах, как у эталона.
Пять кадров/0.97 s сохранены. Python/Node/PNG/SHA/alpha/GIF/native RGBA PASS;
независимое ревью APPROVE. D3/idle неизменны (28 файлов), приёмка U открыта.
Игра прежняя, Godot/full/core/F5/editor/GPU не запускались; интеграция не поручена.
Отчёт: `test_reports/rogue-buff-outline-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-16.md).
Пользовательская main_menu сохранена, push нет.

## Разбойник: размер кинжалов и резкое раскрытие B1 — 2026-10-12

U потребовал постоянный размер оружия и резкое разъединение с небольшим затуханием.
[Пакет PixelLab](art/rogue-buff-release-20261012/README.md): четыре completed job,
31 generation. Первые две правки размера не прошли ревью; переход на отдельный
reference исправил крест/раскрытие, оставшаяся короткая подготовка исключена целиком.
Семь/шесть кадров отвергнутых сборок сохранены; показ final — пять целых PNG,
0.97 s, резкое раскрытие/малая доводка, более рубленый вход в крест.
Первый/последний PNG одинаковы; локальной дорисовки/интерполяции нет.
Python/Node/PNG/API parity/SHA/alpha/границы/GIF/native RGBA PASS;
независимое ревью финальных пяти кадров APPROVE. Приёмка U и шов с живым idle открыты.
D3 (22 файла) и принятый idle неизменны, интеграция не поручена.
Godot/full/core/F5/editor/GPU не запускались: пакет артефактов, игра прежняя.
Main/base `7e13c96`; отчёт `test_reports/rogue-buff-release-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-15.md).
Пользовательская main_menu сохранена, push нет.

## Разбойник: правка B1 и выбор смерти D3 — 2026-10-12

U выбрал D3 (смерть на бок) и B1 усиления с правкой резкости/лишних клинков.
[Новый B1](art/rogue-buff-cross-fix-20261012/README.md) через PixelLab:
9 кадров, после генерации три плохих позы скрещивания исправлены edit-animation-v2.
В сборке corrected/ шесть исходных PNG и три целых PNG правки; без ручной дорисовки.
Ритм 1.18 s вместо 2.6 s, короткие переходы/остановка в кресте;
лишние лезвия в кресте устранены. Всего 2+10=12 generations.
PNG/API parity/alpha/границы/GIF/native visible RGBA PASS; ревью APPROVE экспорту.
D3 неизменна (22 файла). Ревью отмечает сдвиг опорной стопы при входе/выходе креста.
Новый B1 ждёт приёмки; первый/последний кадры различаются, шов с idle не проверен.
Игра прежняя; Godot/full/core/F5/editor/GPU не запускались. Main/base `a3ed01b`.
Отчёт: `test_reports/rogue-buff-cross-fix-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-14.md).
Пользовательская main_menu сохранена, push нет.

## Разбойник: три усиления и три смерти для выбора — 2026-10-12

U принял idle с ритмом эталона («Оно») и поручил по три следующих варианта.
[Шесть проб PixelLab](art/rogue-buff-death-variants-20261012/README.md):
по одному completed job, 13 кадров вместо запрошенных 12, всего 78 исходных PNG;
расход 18 generations. Превью дискретные, 200 ms/кадр, без интерполяции;
смерти удерживают финальное тело ещё 800 ms только для сравнения.
Python/PNG/API parity/alpha/границы/GIF PASS; независимое ревью APPROVE экспорту.
B3 раскрывает стойку; у D2 меняется лицо; швы усилений с idle ещё не готовы.
Выбор B1–B3/D1–D3 и художественная приёмка открыты. Runtime/механики прежние;
Godot/full/core/F5/editor/GPU не запускались. Main/base `21481904`.
Отчёт: `test_reports/rogue-buff-death-variants-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-13.md).
Пользовательская main_menu сохранена, push нет.

## Разбойник: ритм выбранного GIF по эталону — 2026-10-12

U приложил прежний layered GIF, выбрал это движение и попросил убрать избыточную
плавность по эталону. [Коррекция ритма](art/rogue-idle-cadence-20261012/README.md)
оставляет каждый четвёртый кадр: 48×50 ms → 12×200 ms, прежний цикл 2.4 s,
как у принятого основного idle Защитника. Кадры/пиксели не рисовались и не смешивались.
Node/export/decoded RGBA parity PASS; независимое ревью APPROVE для артефакта.
Новых API-запросов нет. Приёмка ритма/интеграция открыты, runtime прежний;
Godot/full/core/F5 не запускались. Main/base `b20340a`, main_menu сохранена, без push.
Отчёт: `test_reports/rogue-idle-cadence-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-12.md).

## Разбойник: повторная проба PixelLab после отказа от ручной — 2026-10-12

U отклонил ручную анимацию и поручил PixelLab тихое дыхание с запаздыванием
головы/капюшона. [Один новый job](art/rogue-idle-pixellab-follow-20261012/README.md)
completed: 33 PNG, 5 generations; исходные кадры сохранены без правок.
Python/извлечение/GIF PASS; ревью APPROVE экспорту, но лицо/стопы/замыкание
не выдержаны, интеграция не рекомендована. Приёмка открыта, повторная генерация
автоматически не запускается. Ручная проба сохранена с пометкой отказа U.
Main/base `56f99ce`; runtime прежний, Godot/full/core/F5 не запускались.
Отчёт: `test_reports/rogue-idle-pixellab-follow-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-11.md). Main_menu сохранена, без push.

## Разбойник: голова следует за грудью — 2026-10-12

U поручил сделать самому лёгкое движение головы/капюшона с запаздыванием.
[Ручная проба](art/rogue-idle-layered-20261012/README.md) использует жёсткие слои
одного прежнего кадра PixelLab: амплитуда 1.5 исходного px, задержка 100 ms,
стопы неподвижны. Новых генераций нет; локальное разрешение — GRAPHICS_WORKFLOW.
PNG/GIF 48×50 ms, nearest×4; Node/export, нейтральная сборка, вся голова/лицо,
стопы и границы PASS. Ревью APPROVE для показа; P3 — 18 уникальных поз,
возможен ступенчатый ритм. Приёмка/интеграция открыты; runtime прежний.
Godot/full/core/F5 не запускались. Main/base `1f5b12d`, main_menu сохранена, без push.
Отчёт: `test_reports/rogue-idle-layered-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-10.md).

## Устранено изменение лица в idle разбойника — 2026-10-12

После показа U отклонил первую пробу из-за скачущего лица. Новый
[набор PixelLab](art/rogue-idle-face-stable-20261012/README.md) закрепляет голову,
оставляя плечам/рукам движение1px. Область лица11×11 побайтно одинакова
во всех12 кадрах; прежний набор сохранён. PNG/alpha/рамка/GIF/Node PASS,
ревью APPROVE для пробы. Малое изменение края капюшона остаётся ограничением.
Usage3generations; цельная генерация completed. Предшествующая попытка
edit-animation отклонена HTTP400 по пределу кадров, без job; сведения в пакете.
Приёмка новой петли/интеграция открыты, Godot/full/core/F5 не запускались.
Base `23f08e1`, main; main_menu сохранена, без push.
Отчёт: `test_reports/rogue-idle-face-stable-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-9.md).

## Разбойник: первая проба idle — 2026-10-12

U поручил сверку рисунка с эталоном, правку и idle; подтвердил PixelLab для
всех анимаций. [Пакет](art/rogue-idle-20261012/README.md) сохраняет вложение,
статичную imagegen-правку и12 кадров дыхания PixelLab. Preview2.4s без интерполяции;
PNG/alpha/рамка/GIF/Node parse PASS; независимое ревью APPROVE для пробы.
P3: дискретность подъёма может дать ступенчатый ритм. Приёмка/интеграция открыты.
Usage3+0.1 generations; один animation job completed, без повторной генерации.
Игра не менялась; Godot/full/core/F5 не запускались. Main/base `16cfd6d`;
main_menu сохранена, без push. Отчёт: `test_reports/rogue-idle-20261012/REPORT.md`.
[Побайтный архив передачи](CODEX_HANDOFF.history-20261012-8.md).

## Приёмка гамм Защитника и правило для персонажей — 2026-10-12

U подтвердил «по приёмке ок» для текущих гамм и переходов анимаций/тела.
В [ART_DIRECTION](ART_DIRECTION.md#завершение-утверждённого-персонажа--2026-10-12)
закреплён заключительный этап вариантов одежды каждого утверждённого персонажа.
Это документальное закрытие на main/base `91785678a8f1907ccc961dace3b5ed2cc43a37e3`;
код/арт не менялись, Godot/full/core/F5 повторно не запускались.
Проверены diff, ссылки, объём передачи, побайтный архив и SHA256 main_menu.
Отчёт: `test_reports/defender-cloth-acceptance-20261012/REPORT.md`.
[Точный архив передачи](CODEX_HANDOFF.history-20261012-7.md); без push.

## Выбор гаммы одежды Защитника — 2026-10-12

По поручению U добавлены семь гамм ткани союзных Защитников и временный
селектор «Одежда» в боевом HUD. Маски90 кадров и статичной позы исключают щит,
кожу и металл; исходные PNG сохранены. Выбор локален текущей доске, без save.
Контракт — [lifecycle](BATTLE_VISUAL_SCENE_CONTRACT.md#выбор-цвета-одежды-защитника);
[ассеты/происхождение](../assets/art_presets/trials/defender_cloth_v1/README.md).
Import/startup и cloth render321/0 PASS; idle/buff/death/routes, unit lifecycle,
HUD/execution PASS; Python22/22, маски91/91 PASS; независимое ревью APPROVE.
Full/core/F5 не запускались; ручной отзыв о гаммах и переходах остаётся открытым.
Base `dfb0f9f2176374b407746e49f0ce1e02a5093c8d`; main; без push.
Отчёт и PNG: `test_reports/defender-cloth-palette-20261012/REPORT.md`.
main_menu пользователя сохранена; [точный архив передачи](CODEX_HANDOFF.history-20261012-6.md).

## Публикация утверждённых изображений — 2026-10-12

По поручению U в [отдельную ветку](https://github.com/KonisheffAnton/into-de-dung/tree/codex/approved-defender-art-20261012)
отправлены 90 игровых PNG (две idle-серии, buff, принятая death с бородой) и
выбранный «Ветеран», ресурсы кадров и происхождение. Commit `64ba319dff38d1d3e5cd95e894f1e1c62d05e8d0`.
Ветка от origin/main `2f3cebc`: остальные 23 локальных коммита не опубликованы.
Проверены SHA удалённой ветки, идентичность исходных blobs/91 PNG, зависимости
трёх SpriteFrames и diff только выбранных файлов. Godot повторно не требовался.
Main и пользовательская сцена сохранены; [архив передачи](CODEX_HANDOFF.history-20261012-5.md).
Манифест: `test_reports/approved-art-publish-20261012/publication.json`.

## Смерть и зеркальный набор вражеского Защитника — 2026-10-12

U принял исправленную бороду и поручил подключение, уточнив: враги смотрят
навстречу союзникам. [Death-пакет](../assets/art_presets/trials/defender_death_v1/README.md)
содержит 33 исходных кадра, 1.98 s без повтора. Враг получил тот же текущий
пресет, idle/усиление/смерть с отражением рисунка вокруг опоры; HUD не отражён.
Авторская смерть охватывает обычный урон, melee/ranged/mage.fire и столкновения;
падения/обвал и тело окружения сохраняют прежний lifecycle.
Godot import/startup и адресные проверки PASS; последний render routes —
353/0, idle PASS, независимое ревью APPROVE. Ранее в этом этапе проверены
общие contact/ranged/mage/consequences/environment/lifecycle и art/current-zoom
с PNG; полный/core/F5 не запускались. Ручная оценка переходов остаётся открытой.
Base `00541ce0d0d14908aab2990880011a3a86698f8d`; main; без push.
Отчёт: `test_reports/defender-death-integration-20261012/REPORT.md`.
Пользовательская main_menu сохранена; [точный архив передачи](CODEX_HANDOFF.history-20261012-4.md).

## Восстановлена борода в пробе смерти — 2026-10-12

U заметил исчезновение бороды после PixelLab-правки мимики и попросил исправить
самостоятельно. [Ручное восстановление](art/defender-death-beard-fix-20261012/README.md)
вернуло436 пикселей из исходника; узкий разрез рта/гримаса сохранены, новых API нет.
Проверены547 защищённых пикселей бороды, альфа/неизменность остального,33 кадра
и GIF2820ms. Независимое ревью APPROVE для показа; художественная приёмка открыта.
Игра не менялась, Godot/F5 не запускались; прежние пакеты сохранены.
Base `0fc481fe4a150049eaa1990489fd8a0cee71b871`; main; без push.
Отчёт: `test_reports/defender-death-beard-fix-20261012/REPORT.md`.
main_menu пользователя сохранена; [точный архив передачи](CODEX_HANDOFF.history-20261012-3.md).

## Гримаса в выбранном движении смерти — 2026-10-12

U предпочёл третью пробу с опорой на меч и попросил выражение лица вместо
каменного. [PixelLab-правка по маске](art/defender-death-expression-20261012/README.md)
меняет только кожу лица на кадрах02–19; позы/тайминг/альфа сохранены.
Один completed job,15 generations; исходник и предыдущие пробы не менялись.
1002 изменённых RGB-пикселя внутри маски;33 кадра/GIF2820ms проверены.
Ревью APPROVE для показа; гримаса местами похожа на оскал/ухмылку.
Приёмка мимики и подключение открыты. Игра не менялась, Godot/F5 не запускались.
Base `4453dd1e7df9801cefe19cf9cdcd2f24e4e123a6`; main; без push.
Отчёт: `test_reports/defender-death-expression-20261012/REPORT.md`.
main_menu пользователя сохранена; [точный архив передачи](CODEX_HANDOFF.history-20261012-2.md).

## Три пробы смерти Защитника — 2026-10-12

По запросу U получены три PixelLab-варианта на текущем образе в шлеме: вперёд,
назад, через колено с мечом. [Сравнение/источники/ограничения](art/defender-death-variants-20261012/README.md).
Все три задания completed,99 PNG,15 generations, без повторных POST.
PNG/хеши/границы/первые кадры и33 кадра/2820ms каждого GIF проверены.
Независимое ревью: APPROVE для показа; №2 с лишним красным эффектом требует
чистой версии перед интеграцией, №1/№3 имеют близкие конечные позы.
Выбор/подключение открыты; игра не менялась, Godot/F5/полный набор не запускались.
Base `f97dd371fc20b5de643f2fd5b481e517042d2499`; main; без push.
Отчёт: `test_reports/defender-death-variants-20261012/REPORT.md`.
main_menu пользователя сохранена; [точный архив передачи](CODEX_HANDOFF.history-20261012.md).

## Немного ускорен жест Защитника — 2026-10-11

По просьбе U игровой buff-клип ускорен25→30 кадров/с: +20% скорости,
около1.89s вместо2.27s, те же33 PNG и соотношения задержек. Idle не менялся.
Исходное превью сохранено; [игровой темп/происхождение](../assets/art_presets/trials/defender_buff_v1/README.md).
Base `470072feeb08d7ebf4aa6b02f50f160619d09e04`; main; без push.
Import/startup PASS; render buff298/0 и shieldbearerUI29/0.
Отчёт/ревью: `test_reports/defender-buff-speed-20261011/REPORT.md`.
F5/полный набор не запускались; ждём отзыв о темпе. main_menu пользователя сохранена.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261011-22.md).

## Жест усиливающих способностей Защитника — 2026-10-11

U принял цельную PixelLab-анимацию и поручил общий жест всем усилениям класса.
Подключены Поднять щиты и Guard/его доступные режимы:33 исходных PNG,2.27s,
общий Tween/скорость/пропуск/отмена, возврат idle, сохранение фазы при resize.
Охват и guards — [контракт](BATTLE_VISUAL_SCENE_CONTRACT.md#жест-усиливающих-способностей-защитника),
[источники и ритм](../assets/art_presets/trials/defender_buff_v1/README.md).
Base `3b5ba8458757adda80fab408a0516bf45fdbe7da`; main; без push.
Import/startup PASS; render buff298/0, shieldbearerUI29/0, idle102/0,
reactions427/0, unitvisual18/0; launcher22/0; независимое ревью APPROVE.
Первый buff-тест исправлен после19 ошибок подготовки fixture; повтор298/0.
PNG настоящего click→worker→жест просмотрен. F5/плавность и wall-clock ×1
не проверялись; полный набор не запускался. Ядро/схемы/RNG не менялись.
Отчёт: `test_reports/defender-buff-integration-20261011/REPORT.md`.
main_menu пользователя сохранена; [точный архив передачи](CODEX_HANDOFF.history-20261011-21.md).

## Связная проба вызова Защитника — 2026-10-11

U выбрал дальнейшее усиление вызова и плавности, продолжая здесь. Один запрос
PixelLab animate-pixminimax дал33 PNG, списаны5 генераций; завершение дождались.
[Кандидат/происхождение/проверки](art/defender-shield-taunt-fluid-20261011/README.md).
Два самостоятельных удара с отводом, плавнее прежнего монтажа; все33 позы сохранены
в исходном порядке. В основном превью укорочены только тихие участки, цикл2.27s.
Белые дуги/искры и слабая вызывающая поза остаются: независимый просмотр допускает
честный показ, окончательная арт-приёмка REQUEST_CHANGES. Игра не менялась.
Base `29cca5e08247844711fec24f14500bf5f831734c`; main; без push.
Проверены байты33PNG/размер/alpha,3GIF-счёт/тайминги, Python syntax/guards, diff/ссылки.
Godot/full/render не запускались; пользовательская main_menu сохранена.
Отчёт: `test_reports/defender-shield-taunt-fluid-20261011/REPORT.md`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261011-20.md).

## Более резкий вызов Защитника — 2026-10-11

U поручил усилить агрессию/вызов. PixelLab вернул17 PNG, списаны4 генерации;
первый POST500, один технический retry принят, затем только GET до completed.
Raw содержит вспышки/один затянутый контакт. Ведущий собрал отдельный монтаж
15 кадров/1.92s: два замаха с отводом, без кадров эффектов, PNG не менялись.
[Кандидат, raw и происхождение](art/defender-shield-taunt-defiant-20261011/README.md).
Независимый просмотр: raw REQUEST_CHANGES; монтаж APPROVE для честного показа,
не финальной арт-приёмки. Резкие переходы/повтор контакта/опущенная голова остаются.
Base `2490c9d396cca82c3d5b2b8d6ff50239fea96e97`; main; без push.
Проверены байты17PNG/размер/alpha, GIF-счёт/длительности, guard чужого job и
подмены PNG, синтаксис helpers, diff/ссылки. Игра не менялась; Godot не запускался.
Отчёт: `test_reports/defender-shield-taunt-defiant-20261011/REPORT.md`.
main_menu пользователя сохранена; [точный архив передачи](CODEX_HANDOFF.history-20261011-19.md).

## Получен кандидат shield taunt — 2026-10-11

По запросу U проверена прежняя задача PixelLab; completed, нового POST не было.
Сохранены все17 PNG128×128, GIF и раскадровка, списание4 генерации.
[Кандидат и визуальные ограничения](art/defender-shield-taunt-20261011/README.md):
два контакта плохо отделены, в11–12 лишняя белая вспышка. Ноги визуально устойчивы.
Ведущий и независимый просмотр: показать для обсуждения, пока не интегрировать.
Base `66bf9086d126ebf09533e023189843d492d9a445`; main; без push.
Проверены байты исходников, alpha/размер,17 кадров GIF/тайминги, синтаксис скриптов,
diff/ссылки. Игра не менялась; Godot/full/render не запускались. Арт-приёмка открыта.
Отчёт: `test_reports/defender-shield-taunt-20261011/REPORT.md`.
main_menu пользователя сохранена; [точный архив прежней передачи](CODEX_HANDOFF.history-20261011-18.md).

## Жест Защитника: задача PixelLab сохранена — 2026-10-11

U поручил два вызывающих удара мечом по щиту через PixelLab; отправлен один
запрос на16 кадров от текущего эталона. Сервис принял задачу, затем сообщил очередь.
U выбрал сохранить и вернуться позже; опрос остановлен. Результат, расход и
визуальная проверка открыты. [Пакет/номер задачи/продолжение](art/defender-shield-taunt-20261011/README.md).
Base `01ffb6144eb388fabc9697c4219998320aa624f7`; main; без push.
Проверены тело запроса/хеш эталона, синтаксис offline-скриптов и diff/ссылки.
Игра не менялась; Godot/full/render не запускались. Пользовательская main_menu сохранена.
Свидетельства: `test_reports/defender-shield-taunt-20261011/REPORT.md`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261011-17.md).

## Idle во время хода врага — 2026-10-11

Исправлена сообщённая U остановка дыхания на всём ходе врага: worker и общий
playback больше не выключают idle ожидающих фигур. Пауза адресуется участникам
текущего анимируемого кадра/общей цепочки; [контракт](BATTLE_VISUAL_SCENE_CONTRACT.md#idle-союзного-защитника).
Base `2230ce699cc006df2f4e2e1946b848172d2d483b`; main; без push.
Import/startup PASS; выбранные render: idle102/0, consequences1990/0,
contact149/0, executionUI28/0, environment323/0; независимое ревью APPROVE.
Проверены настоящий worker/движение ИИ, адресная пауза цели удара, chain/resize,
skip/cancel/finish и parity state/RNG/counters. Full/core и ручной F5 не запускались.
Отчёт и промежуточные ошибки fixture: `test_reports/defender-idle-enemy-turn-20261011/REPORT.md`.
main_menu.tscn пользователя сохранена; прежняя передача —
[точный архив](CODEX_HANDOFF.history-20261011-16.md).

## Idle Защитника: №2 основной, №1 редкий — 2026-10-11

U поручил подключить две сохранённые петли к текущему Защитнику.
Base `18c9a2ec03316d821d9cae9eba3abf0eb3203b69`; main; без push.
`BattleDefenderIdleVisual` показывает вертикальный idle союзного warrior,
периодически один цикл покачивания. [Ассеты/частота](../assets/art_presets/trials/defender_idle_v1/README.md),
[lifecycle/паузы](BATTLE_VISUAL_SCENE_CONTRACT.md#idle-союзного-защитника).
24PNG побайтно равны источникам; без новой генерации. Враг, масштаб/посадка и
«Ветеран» сохранены. Ручная F5/художественная приёмка и финальный арт открыты.

Import/startup и выбранные render-наборы17/17, затем12/12 PASS после удаления
лишнего sync на unchanged refresh. Idle67/0, clock24/0, Python launcher22/0;
независимое ревью APPROVE подтверждено на финальном коде. Full/core не запускались.
Отчёт: `test_reports/defender-idle-integration-20261011/REPORT.md`.
Пользовательская main_menu.tscn сохранена; прежняя передача —
[точный архив](CODEX_HANDOFF.history-20261011-15.md).

## Ветеран — сохранён выбранный образ, 2026-10-11

U выбрал предыдущую версию до омоложения и назвал её «Ветеран».
PNG сохранён побайтно в [пакете образа](art/veteran-20261011/README.md);
область выбора — [ART_DIRECTION](ART_DIRECTION.md#ветеран--образ-на-будущее-2026-10-11).
Base `a5e40c5d8a31155a481c1ad846edcdc0f4ed530b`, main; интеграция не поручена.
Проверены PNG/SHA, ссылки, diff, размер передачи, сохранность пользовательской сцены
и [точный архив прежнего HANDOFF](CODEX_HANDOFF.history-20261011-14.md).
Runtime/сцены не менялись; Godot/тесты не запускались.
Отчёт: `test_reports/veteran-20261011/REPORT.md`.

## Ручная приёмка остатка ревью — 2026-10-11

U: «Ручная приемка ок». Принят завершённый пакет §7.3–7 на
`5d24ad8e7488f5e523cb63b76dff7898fce66e14`; повторный F5-проход не требуется.
Отдельные измерения DPI/GPU/длинных кадров этим сообщением не подтверждены;
финальный арт/баланс остаются открытыми. Следующий этап графики/анимаций не запущен.
Фиксация меняет только документы: diff, ссылки, размеры входных документов,
побайтный архив и сохранность пользовательской сцены проверены; Godot не перезапускался.
Отчёт: `test_reports/review-acceptance-20261011/REPORT.md`.
Прежний HANDOFF сохранён в [точном архиве](CODEX_HANDOFF.history-20261011-13.md).

## Завершение остатка ревью §7.3–7 — 2026-10-11

U поручил продолжить и закончить остаток в этом чате; base `55e1dcc41e1f056d060049e7bdd55c55bebafe46`.
UI-координатор и production-маршрут зафиксированы в [контракте HUD](BATTLE_HUD_SCENES_V1.md).
Удалены инициатива и неиспользуемый Utility-выборщик; BT/DTO-адаптер,
сериализуемый enum-слот и граница отказа старого профиля сохранены.
Runner продолжает независимые проверки и честно сводит ошибки;
README/TESTING/WORKFLOW сокращают повторы. У 274 архивов точных дублей нет.
[HP/gear restore](BATTLE_SNAPSHOT_CURRENT.md#hp-и-экипировка-при-восстановлении)
подтверждён regression60/0 без изменения runtime или схем.

Первый полный прогон149PASS/9FAIL воспроизвёл shader diagnostics и test leak.
Shader выборка перенесена из sampler-helper в fragment с прежней математикой;
цикл M10 callbacks разорван после assertions. Окончательный full158/158PASS,
core9424/0 без leaks, Python22/0; независимые ревью APPROVE.
Render11/11PASS, HUD299/0;64/70 общих PNG равны, включая16 art/zoom.
Шесть отличий фаз разобраны:11/11 пар на одном кадре полностью равны.
CPU96 расшифрован как старый benchmark96 бойцов, причина исходного145.369ms
не восстановлена без samples; новых FPS/ускорений не заявлено.
Ручная приёмка подтверждена записью выше; измерения и финальная арт-приёмка отдельно.
Main_menu.tscn пользователя сохранена; локальные Conventional Commits без push.
Отчёт/проверки: `test_reports/review-cleanup-20261011/REPORT.md`, [TESTING](TESTING.md).
Прежний HANDOFF сохранён побайтно в [архиве](CODEX_HANDOFF.history-20261011-12.md).
Новая графика только по поручению.

## Live-панель мага — 2026-10-11

U «продолжай», base `2082414f6670c785309575cf24e19eeca3e6d6d4`.
`BattleMagePresenter` публикует подписи/доступность заклинаний и колоды,
pressed-состояние карт и набор кнопок pager. Demo сохраняет pending guard,
layout-границу, выбор, команды и detached DTO. Только два метода изменены,
остальные126 и поля равны base; весь §7.3 остаётся открытым.

Import/startup +6 suites PASS; golden26 из исходного Demo — base/current164/0;
Python16/0. Шесть authored/legacy HUD PNG равны; дополнительные13PNG равны
при фиксированных seed/визуальной фазе и завершении всплывающих чисел.
Исходные7PNG-различий разобраны как случайный профиль и время визуальных эффектов.
Независимое ревью APPROVE. [Владение HUD](BATTLE_HUD_SCENES_V1.md),
[команды](TESTING.md), отчёт: `test_reports/ui-mage-presenter-20261011/REPORT.md`.
Full/core не повторялись; прежние shader FAIL, exit leaks, сдвиг96 и ручная
F5/Editor/DPI/GPU/длинные кадры открыты. Main_menu.tscn пользователя сохранена.
Локальный Conventional Commit без push; следующий срез не запущен.
U просит обозначить конечный остаток ревью перед возвратом к основной работе;
предложенная группировка — отчёт/промпт, без запуска следующих этапов.
Прежняя передача побайтно в [архиве](CODEX_HANDOFF.history-20261011-11.md).

## Дескрипторы действий HUD — 2026-10-11

U «Давай дальше», base `ed7c9a966acfd044af50abd5f8c165d9e286d5d9`.
`BattleActionDescriptors` выделяет построение динамических действий, предмета
и причины прикрытия. Синхронные runtime-запросы идут под прежним guard Demo;
helper не хранит ссылки и не мутирует состояние. Formatter вызывающего Demo
сохраняет переопределения оболочек. Compact-фильтр, публикация, страницы,
фиксированные действия, ввод и live-проверки остаются Demo.
Изменены три метода, остальные125 и поля совпадают с base; весь §7.3 открыт.

Import/startup и десять выбранных suites PASS; девять общих с base имеют те же
результаты. Golden324 из исходного Demo: base/current715/0, с pending guard,
сохранностью snapshot/RNG/selection, свежей публикацией и formatter override.
Python runner16/0; восемь HUD/щит PNG пиксельно равны base. Ревью APPROVE.
[Контракт HUD](BATTLE_HUD_SCENES_V1.md), команды — [TESTING](TESTING.md);
локальный отчёт/хеши/логи: `test_reports/ui-action-descriptors-20261011/REPORT.md`.
Full/core не повторялись; прежние shader FAIL, exit leaks, сдвиг96 и ручная
F5/Editor/DPI/GPU/длинные кадры открыты. Пользовательская main_menu.tscn сохранена.
Локальный Conventional Commit без push; следующий срез не запущен.
Прежняя передача побайтно в [архиве](CODEX_HANDOFF.history-20261011-10.md).

## Сборка прежнего HUD — 2026-10-11

U «Давай дельше», base `0d1878405a95571554d0db22aacf07d4f977648e`.
`BattleLegacyHud` выделяет программную сборку узлов/стилей/сигналов старых
демонстраций и D4. Demo создаёт Board с сессией, передаёт callbacks, получает
ссылки и связывает roster. Изменены три метода Demo; остальные125 совпадают
с base. Authored binding, guards/worker/preview/live/queue/RNG/save прежние.
Весь §7.3 остаётся открытым; общие игровые пути и остальные UI-обязанности впереди.

Base/current import/startup и шесть выбранных suites PASS: HUD297/0, demo143/0,
battle298/0, D4 UI66/0, execution28/0, panels81/0. Расширенный legacy runner
сначала проверен на исходном Demo; шесть HUD PNG пиксельно равны base.
Независимое ревью APPROVE. [Контракт HUD](BATTLE_HUD_SCENES_V1.md),
команды — [TESTING](TESTING.md); отчёт/хеши/логи локально:
`test_reports/ui-legacy-hud-20261011/REPORT.md`.
Full/core не повторялись; старые shader FAIL, exit leaks, сдвиг96 и ручная
F5/Editor/DPI/GPU/длинные кадры открыты. Пользовательская main_menu.tscn сохранена.
Локальный Conventional Commit без push; следующий срез не запущен.
Прежняя передача побайтно в [архиве](CODEX_HANDOFF.history-20261011-9.md).

## Подробные прогнозы и расположение UI — 2026-10-11

Base `2f3cebc3f3e26ff1d3fe651fcb82fb2533dc3dab`. `BattleForecastText` получил
11 подробных прогнозов и причины отказа; Demo сохраняет guards/pending/dispatch,
compact forecast, живые имена/предметы/события и публикацию. Мана/cooldown разбираются
один раз, отказ повреждённых данных предшествует форматированию событий.
Пять прежних UI helpers и UID перенесены без изменений в `scripts/ui/battle/`.
Весь §7.3 не закрыт; следующие обязанности и игровые пути остаются открыты.

Base/current import/startup PASS; current 17 suites PASS. Эталон 280 случаев из
исходного Demo: 367/0, включая вход/live/RNG; event840/0, inspection126/0, HUD262/0,
execution28/0, battle298/0, move80/0, guard46/0, item29/0, raise32/0, turn32/0,
armor66/0, mage39/0, reactions51/0, entangle28/0, d5 27/0. Deck110/0→107/0
(число assertions зависит от fixture-маршрута). Четыре HUD PNG равны base;
Python runner15/0. Независимое ревью APPROVE. Команды — [TESTING](TESTING.md),
контракт — [HUD](BATTLE_HUD_SCENES_V1.md); локальный отчёт/хеши/логи:
`test_reports/ui-forecast-text-20261011/REPORT.md`.
Full/core не повторялись; прежние shader FAIL, exit leaks, сдвиг96 и ручная
F5/Editor/DPI/GPU/длинные кадры не закрыты. Пользовательская main_menu.tscn сохранена.
Локальный Conventional Commit без push; следующий срез не запущен.
Прежняя передача побайтно в [архиве](CODEX_HANDOFF.history-20261011-8.md).

## Передача GitHub для web GPT — 2026-10-11

U «Обнови наш гит с ним будет работать веб джипити» разрешил публикацию main.
Код: `d2e4c94ebe4f59e5d2808e77f2b0adbcaf5cf414`; после fetch локальная ветка
опережает origin/main на 21 коммит, удалённых новых коммитов нет.
Подготовлена актуальная передача для работы через GitHub. Сводки результатов
и ограничения доступны здесь; команды — [TESTING](TESTING.md), контракты —
[PROJECT_CONTEXT](PROJECT_CONTEXT.md). Игнорируемые test_reports с логами/PNG
остаются на десктопе; их наличие в веб-окружении не предполагается.
Пользовательская main_menu.tscn остаётся локально и не включается в публикацию.
Код не менялся; Godot/ревью не повторялись, проверяются diff/ссылки и Git.
Это разрешение текущей публикации, не будущих push или нового среза §7.3.
Прежняя передача побайтно в [архиве](CODEX_HANDOFF.history-20261011-7.md).

## Тексты опубликованного HUD-кадра — 2026-10-11

U «Дальше»; main, base `2ad04d11316e422b2389f06ef55fb98a314a178b`, без push.
BattleFrameText форматирует DTO бойцов/диагностики/маны/карт; узлы, порядок
публикации и pager остаются у BattleDemo. Строки и live/DTO-границы сохранены;
остальные методы BattleDemo совпадают с base. [Контракт HUD](BATTLE_HUD_SCENES_V1.md).
Новые 22 ожидания прошли сначала на исходном formatter, затем после переноса.
Base/current import/startup PASS; HUD262/0, execution28/0, status66/0;
deck110/0→107/0 (переменный маршрут, не полный trajectory parity).
Четыре HUD PNG пиксельно равны base; независимое ревью APPROVE.
Full/core не повторялись; прежние baseline FAIL и ручная приёмка открыты.
Отчёт — `test_reports/ui-frame-text-20261011/REPORT.md`; main_menu.tscn U сохранена.
§7.3 не закрыт: остальной UI и упорядочение игровых путей впереди.
Прежняя передача побайтно в [архиве](CODEX_HANDOFF.history-20261011-6.md).

## Привязка authored HUD — 2026-10-11

U «Давай» с остатком лимита; main, base `b0156e8110c54bb5b8565b05d871f418ace5cdd6`.
BattleHudBinding владеет NodePath/wiring; BattleDemo сохраняет fallback,
guard, Board session и roster. Legacy UI/обработчики прежние; пути не перенесены,
§7.3 остаётся открыт. Контракт — [HUD](BATTLE_HUD_SCENES_V1.md).
Base/current import/startup PASS; HUD240/0, panels81/0, execution28/0; deck107/0→110/0;
4 HUD PNG пиксельно равны base; независимое ревью APPROVE. Full/core не повторялись;
прежние baseline FAIL и ручная F5/Editor/DPI/GPU-приёмка открыты.
Отчёт — `test_reports/ui-hud-binding-20261011/REPORT.md`; main_menu.tscn U сохранена.
Без push; следующий пакет не запущен. Прежняя передача побайтно в
[архиве](CODEX_HANDOFF.history-20261011-5.md).

## Подробный осмотр бойца — 2026-10-11

U «Приступай»; main, base `9c4cc1fa1002e594f99e87f85f138b578ba2097a`, без push.
Срез §7.3: `BattleInspectionText` синхронно строит live-текст из unit/state и
параметров-значений, без удержания runtime. BattleDemo сохраняет guards,
выбор цели и публикацию; displayed Board DTO и карточная приписка прежние.
Контракт — [HUD](BATTLE_HUD_SCENES_V1.md); пути и остальной UI остаются открыты.
Import/startup PASS; inspect126/0, HUD240/0, execution28/0, presentation66/0,
battle298/0, control40/0, entangle28/0; Python15 OK; независимое ревью APPROVE.
103 текста равны base; четыре HUD PNG пиксельно равны base. Full/core не
повторялись; прежние baseline FAIL и ручная F5/Editor/DPI/GPU-приёмка не закрыты.
Отчёт — `test_reports/ui-inspection-20261011/REPORT.md`; main_menu.tscn U сохранена.
Следующий срез не запущен; прежняя передача побайтно в
[архиве](CODEX_HANDOFF.history-20261011-4.md).

## Форматирование боевых событий — 2026-10-11

U «Давай дальше»; main, base `ac5cfbc0267da6c6774d398f4d53d48453754c97`, без push.
Следующий срез §7.3: `BattleEventText` формирует тексты событий журнала/прогнозов
из значений; `BattleDemo` сохраняет свежий live lookup, guards, журнал и
дедупликацию. Контракт — [HUD](BATTLE_HUD_SCENES_V1.md); пути и остаток UI открыты.
Import/startup PASS; text840/0, HUD240/0, execution28/0, battle298/0,
attack113/0, status35/0, deck107/0; Python15 OK; review APPROVE.
458 строк равны зафиксированному base; четыре HUD PNG пиксельно равны base.
Full/core не повторялись; прежние baseline FAIL и ручная приёмка не закрыты.
Отчёт — `test_reports/ui-event-text-20261011/REPORT.md`; main_menu.tscn U сохранена.
Следующий срез не запущен; прежняя передача побайтно в
[архиве](CODEX_HANDOFF.history-20261011-3.md).

## Жизненный цикл списка бойцов — 2026-10-11

U «Приступай»; main, base `c5cc9b279946fe48fc6c0bf4876f048c99ff2b70`, без push.
Первый ограниченный срез §7.3: `BattleRosterPresenter` владеет узлами списка,
`BattleDemo` сохраняет формирование значений и guards живого клика.
Контракт — [HUD](BATTLE_HUD_SCENES_V1.md); игровые пути и остальные обязанности UI
пока прежние, весь §7.3 не закрыт. Main/H1/legacy сохраняют строки, author overrides,
состав и порядок из DTO, смену сессии/оболочки и одиночные обработчики.
Import/startup PASS; render HUD240/0, panels81/0, execution28/0, control40/0,
entangle28/0; независимое ревью APPROVE. Четыре HUD PNG равны base пиксельно.
Full/core не повторялись; прежние базовые shader FAIL и ручная F5/Editor/DPI/GPU-приёмка
не закрыты. Отчёт — `test_reports/ui-responsibility-20261011/REPORT.md`.
main_menu.tscn U сохранена; следующий срез не запущен. Предыдущая передача
сохранена побайтно в [архиве](CODEX_HANDOFF.history-20261011-2.md).

## Текущие форматы сериализации — 2026-10-11

U «Приступай»; main, base `f75213383e4e5ff4c0d94bf251cd0ef2ceb8d5de`, без push.
Profile6/run4/plan4/report3 и вложенные боевые формы заменяют старые читатели;
режимы сохранены явными полями, старые файлы отклоняются без записи/удаления.
Владельцы — [профиль](SAVE_FORMAT_CURRENT.md) и [боевые снимки](BATTLE_SNAPSHOT_CURRENT.md).
Unit9/Item11, D4, queue/RNG/checkpoint, capture/restore и worker lifecycle прежние.
Import/startup PASS; boundary588/0, D1 503/0, core9440/0; Python15 OK; review APPROVE.
Full141/11: D1/codec-эталоны и bleeding UI исправлены, повтор этих меток PASS;
остаются 8 базовых shader FAIL. Core exit47ObjectDB/18resources прежние; общего PASS нет.
Render6 PASS; 54 нормализованных command fingerprints и оба сквозных похода равны base.
57 D1 traces сверены с прежними хэшами до проекции представления; новый executor
не использован для ожидаемых значений. Отчёт — `test_reports/schema-cleanup-20261011/REPORT.md`.
main_menu.tscn U сохранена; F5/Editor/DPI/GPU/длинные кадры открыты.
Следующий срез не запущен. Прежняя передача сохранена побайтно в
[архиве](CODEX_HANDOFF.history-20261011.md).

## Разделение обязанностей ActionQueue — 2026-10-10

U «Приступай»; main, base `afec3d4388168f95ed15a1a0fd4e2fd6a89a67a6`, без push.
Допуск корня, проверка draft и политика каскада атаки выделены в ActionAdmission,
ActionEventValidator и ActionAttackPolicy. Queue сохраняет drain/IDs/checkpoints,
порядок последствий и FAULTED-префикс. Правила — [контракт очереди](COMMAND_ACTION_QUEUE_CONTRACT.md#разделение-обязанностей-actionqueue).
Import/startup PASS; validator7/0, counterattack242/0, core9440/0; Python15 OK;
54 полных fingerprints base/current совпали; независимое ревью APPROVE; render5 PASS.
Full143/8FAIL: все shader diagnostics равны base, core exit47ObjectDB/18resources;
общего PASS нет. Отчёт — `test_reports/action-queue-20261010/REPORT.md`.
main_menu.tscn U сохранена; ручные F5/Editor/DPI/GPU/длинные кадры открыты.
Следующий срез не запущен. Прежняя передача побайтно сохранена в
[архиве](CODEX_HANDOFF.history-20261010-29.md).

## Изоляция каталога штатного restore — 2026-10-10

U «Приступай — заверши всё тут»; main, base `b8c4cdab4787e02103d3053e832f2767500c46a3`, без push.
ForecastDefinitionCopy отделяет внешние `.tres` и отклоняет unsafe metadata до
копирования/Thread у Attack/Move/Action/Turn. Capture summon DTO больше не копирует
Resource до gate; цикл metadata воспроизведён и закрыт регрессией. Default restore,
clone opt-in; fresh validation/shared builders/queue/RNG/save/frozen сохранены.
Контракт — [BATTLE_SNAPSHOT_CURRENT](BATTLE_SNAPSHOT_CURRENT.md), команды — TESTING.
Import/startup PASS; helper48/0, restore2073/0, clone49232/0, item-graph11275/0;
Python15 OK, render5 PASS, review APPROVE после исправления capture-before-gate.
Command fingerprints25 и worker fingerprints7 совпали с base.
Full142/8FAIL: shader diagnostics повторены на base; core9440/0, exit47ObjectDB/18resources.
Общего PASS нет. CPU restore/deck до→после: 46.87→46.97мс;42/путь. Это CPU fixtures, не FPS/F5/GPU.
Отчёт: `test_reports/restore-isolation-20261010/REPORT.md`; ручная приёмка открыта.
main_menu.tscn U сохранена, следующий срез не запущен. Предыдущая передача — точный
[архив](CODEX_HANDOFF.history-20261010-28.md).

## Opt-in clone штатного прогноза — 2026-10-10

U «Давай»; base `7002f6ca225bd14528b52b426cd4f07118ddd391`, main, без push.
ActionForecastWorker и общий UI получили отключённый clone-путь с fresh capture,
одноразовым переносом, gate, audited fallback/refusal и прежним cancel/latest/join.
Контракт — [BATTLE_SNAPSHOT_CURRENT](BATTLE_SNAPSHOT_CURRENT.md), команды — TESTING.
Import/startup PASS; clone49231/0, worker65/0, UI14/0, render16/0; Python15 OK.
25 command fingerprints стабильны; 7 штатных результатов совпали с base/restore/clone.
Ревью APPROVE после исправления callback registry, metadata и внешних Resource.
Full140/8FAIL: shader diagnostics воспроизведены на base. Core9440/0 с выходом
47 ObjectDB/18 resources; общего PASS нет. CPU deck88.10→125.49мс, 42 samples
на путь: default restore сохранён. Это замеры CPU fixtures, не F5/GPU/FPS.
Legacy aliases каталога обычного restore и ручная приёмка остаются отдельно.
Отчёт/сырые samples/логи: `test_reports/forecast-clone-20261010/REPORT.md`.
main_menu.tscn U сохранена; предыдущая передача — точный
[архив](CODEX_HANDOFF.history-20261010-27.md). Следующий срез не запущен.

## Единая сборка item-графа и Thread parity — 2026-10-10

U «Делай»; base `f8325f6b42cfaad29183eca90bdf8fd8d0cc700b`, main, без push.
Restore и opt-in clone используют один внутренний builder; внешняя валидация
и fresh capture сохранены. Production clone не подключён. Контракт —
[BATTLE_SNAPSHOT_CURRENT](BATTLE_SNAPSHOT_CURRENT.md), команды — TESTING.
Import/startup и graph11275/0 PASS; 22 команды через настоящий Thread,
ownership/изоляция/публикации/FAULTED и join. Все 32 graph/command fingerprints
совпали с исходным codec в отдельной копии; независимое review APPROVE.
Штатные worker/deck/codec/checkpoint PASS. Full140/8FAIL(shader на base),
core9440/0 с прежним выходом47ObjectDB/18resources; общего PASS нет. Отчёт
`test_reports/item-clone-worker-20261010/REPORT.md`, там же baseline и логи.
CPU не измерялся; F5/Editor/GPU и production cancel/latest/fallback не закрыты.
Пользовательская main_menu.tscn сохранена. Предыдущая передача — точный
[архив](CODEX_HANDOFF.history-20261010-26.md).

## Opt-in clone полного item-графа — 2026-10-10

U «Давай дальше»; base `6886caedfe46dfd375e7a1c125d92c1f8100300d`.
Harness сохраняет полный fresh capture и строит отдельный ItemSimulationState:
точный board clone, owners/items/effects/facades/summons и optional ветви.
Production не подключён. Контракт — [BATTLE_SNAPSHOT_CURRENT](BATTLE_SNAPSHOT_CURRENT.md).
Import/startup PASS; graph10253/0, board4274/0, worker58/0, deck313/0;
Python12 OK, два paired10264/0 с чистым exit; независимое review APPROVE.
На deck fixture capture/restore21.1–21.9→capture+clone13.6–13.9мс; не FPS/worker.
Свидетельства, сырые CPU samples и остаток — `test_reports/item-graph-clone-20261010/`.
Full/core/render не повторялись; общего full PASS и ручной F5/арт-приёмки нет.
Ручной builder не переносить вторым codec в production; нужны единая сборка,
ownership/worker parity. Форматы и пользовательская main_menu.tscn сохранены.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20261010-25.md).

## Общий runtime validator — 2026-10-10

Base main `84cb7b4830f59dafd78569d1895cd4df1f9e0483`, U «приступай», без push.
Preflight capture/audit общий; проверки producer принадлежат Board/Unit/Stats/Stat.
Ручные дубли harness удалены; clone остаётся экспериментальным. Независимый
эталон из 236 результатов прежнего capture сохраняет admission/reasons/IDs/DTO.
[Контракт](BATTLE_SNAPSHOT_CURRENT.md), команды TESTING, отчёт/validation/comparison/
review — `test_reports/shared-validator-20261010/`. Import/startup и audit2228/0 PASS;
два текущих парных clone-прогона10023/0(239cases), review APPROVE.
Core9440/0 с прежним выходом47 ObjectDB/18resources; full140PASS/8FAIL:
все восемь shader diagnostics повторены на base, assertions без отказов.
Render mage_deck_ui/battle_execution_ui PASS, PNG осмотрены. Общего full PASS нет.
На96 runtime-audit+clone38.531–38.568→42.963–43.202мс, capture/restore
180.445–180.631→169.230–169.499мс. Board-only CPU, не FPS; сдвиг абсолютных
времён относительно прошлого этапа не объяснён. Полный clone/parity графа,
кэш и ручная F5/Editor/DPI/GPU-приёмка остаются открытыми. Меню U сохранено.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20261010-24.md).

## Точный экспериментальный board clone — 2026-10-10

Base main `5ad310f6b152ef088fe00b0aa7e4bc36dc8d8df5`, U «давай», без push.
Clone сохраняет явную occupancy, дубли cell, независимый height и всё допустимое
board-состояние; production прежний. Границы — [контракт](BATTLE_SNAPSHOT_CURRENT.md).
Import/startup/default/старый audit PASS; clone3565/0(236cases),
4paired9314/0(239cases), Python10/0. DTO/admission/ownership/purity/события
доски/cleanup/RNG/counters/UnitId PASS; независимое review APPROVE.
На96 clone с runtime-аудитом 19.465–20.207мс, с capture-аудитом 62.712–64.722,
capture/restore 90.154–92.841. Board-only CPU; FPS/hover и полный clone не доказаны.
Общий validator и full item/deck/worker parity остаются production gate.
Core/full/render/F5 не повторялись; прежние границы общего PASS/приёмки сохраняются.
Отчёт, сырые samples, validation/review — `test_reports/board-clone-20261010/`.
Сцена меню U сохранена. Прежний HANDOFF — точный
[архив](CODEX_HANDOFF.history-20261010-23.md). Прочие направления не начаты.

## Эксперимент свежего board-аудита — 2026-10-10

Base main `ed3ddc78d9012400a3eacbb4327356cd215f590a`, U «вперед», без push.
Без большого board/unit/stats/modifier DTO; вложенные валидаторы сохранены.
Четыре парных прогона: clone96 с runtime-аудитом19.828–20.093мс против
63.474–65.235мс с capture-аудитом, capture/restore89.871–92.703мс.
Admission/reasons/IDs, purity/ownership/DTO/cleanup/RNG/counters/UnitId PASS.
Import/startup/default PASS, verify1556/0(224cases),4paired1647/0(227cases),
Python8/0; независимое review APPROVE. Production/core/full/render/F5 не менялись
и не пересчитывались; общего full PASS и доказанного ускорения кадров нет.
Старый direct_board не сохраняет все допустимые occupancy/height, остаётся
fixture-only. Следующий кандидат/production gate — [контракт](BATTLE_SNAPSHOT_CURRENT.md).
Сырые samples/методика/review — `test_reports/board-audit-20261010/`.
Пользовательская сцена меню сохранена и исключена из commit. Прежний HANDOFF —
точный [архив](CODEX_HANDOFF.history-20261010-22.md). Прочие направления §7 не начаты.

## Исследование роста board clone — 2026-10-10

Base main `2002433f286d3bebfaf6b37bd0a4afe2140b20b3`, U «продолжай», без push.
Прежний проигрыш clone96 не воспроизведён: три повтора неизменённого benchmark
и четыре парных прогона с чередованием/обратным порядком. Медианы clone96
62.648–68.294мс, capture/restore89.665–97.121мс; рост24→96 в3.98–4.28 раза.
Причина прежних145.369мс неизвестна; сырых старых samples/фаз нет.
Добавлен opt-in `--clone-breakdown`/`--reverse`, исходный режим сохранён.
Capture-аудит занимает около81%; полный clone/кэш/новый аудитор не внедрены.
Границы и следующий кандидат — [контракт снимков](BATTLE_SNAPSHOT_CURRENT.md).
Import/startup/default+4diagnostic PASS, DTO/изоляция/cleanup/RNG/counters/UnitId
PASS, независимое review APPROVE. Production не менялся, core/full/render/F5
не повторялись; прежние ограничения общего PASS/ручной приёмки остаются.
Отчёт/сырые замеры/проверки — `test_reports/clone-growth-20261010/`.
Сцена меню U сохранена и исключена из commit. Прежняя передача — точный
[архив](CODEX_HANDOFF.history-20261010-21.md). Прочие направления §7 не начаты.

## Единый боевой snapshot и проверка стоимости — 2026-10-10

Base main `d18a45b9645eb410aab501ba9a3f9ec4f2f3107b`, без push.
По «Приступай» реализованы [Unit9/Item11](BATTLE_SNAPSHOT_CURRENT.md), удалены
старые runtime envelopes; свежий аудит сохранён, повторная работа restore сокращена.
Профили/компоненты/board/D4 прежние. Полный runtime clone и кэш не внедрены.
Последовательная медиана capture+restore 22.058→19.545мс; board clone быстрее на6/24,
медленнее на96. Улучшение hover/кадров не подтверждено. Control/probe state parity PASS.
Full136PASS/12FAIL: четыре ошибки переноса тестов исправлены и адресно перепроверены;
восемь headless shader diagnostics воспроизведены на base. Общего full PASS нет.
Core9440/0, прежние47 ObjectDB/18resources при выходе; import/startup+5render PASS.
Unit1007/0, M1 487/0, D1 503/0; 57 исходных D1 trace hashes проверены до проекции
только формата снимка. Независимые review APPROVE. Ручная F5/Editor/DPI/GPU открыта.
Отчёт/измерения/полные результаты — `test_reports/snapshot-current-20261010/`.
Пользовательская main_menu.tscn и ассеты не изменены. Прежняя передача — точный
[архив](CODEX_HANDOFF.history-20261010-20.md). Остальные согласованные направления не начаты.

## Десктоп и обязательное исследование снимков — 2026-10-10

Base main `9e7ff27e470954c42a4f372e2e3ce454618d88d8`, без push.
U подтвердил рассмотрение переработки снимков с учётом роста механик,
проверку кэширования/клонирования/повторных проверок; целевая платформа — десктоп.
UI hints и импорт/экспорт поручены усмотрению ведущего; текстуры, обновления UI
и пул потоков согласованы как направления проверки. Решения —
[DESIGN_DIRECTION §7](DESIGN_DIRECTION.md#7-порядок-разработки-и-задание-астре).
Только фиксация: код/графика/схемы не менялись, измерений/Godot/тестов нет.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20261010-19.md).
Docs diff/ссылки/объём/сохранность сцены — `test_reports/desktop-performance-direction-20261010/`.

## Решения по внешнему ревью и разбор производительности — 2026-10-10

Base main `4fb03fc318e86f158de893d348bf612a61a0304f`, без push.
U поручил пока зафиксировать ответы на семь пунктов ревью `e4e04e7` и разобрать
PERFORMANCE. Решения находятся в [DESIGN_DIRECTION §7](DESIGN_DIRECTION.md#7-порядок-разработки-и-задание-астре);
статус прежнего эксперимента обновлён в [INITIATIVE_COMPARISON](INITIATIVE_COMPARISON.md).
Реализация очистки схем/инициативы, рефакторинг и оптимизации не начаты.
PERFORMANCE сверён адресно по коду: benchmark измеряет full healing_reason,
тогда как UI уже использует hint без capture; _process в fixture отключён.
Внешние времена и 148/148 из ревью не воспроизводились. Проверены только docs diff,
ссылки, объём, запреты и точность [архива передачи](CODEX_HANDOFF.history-20261010-18.md).
Исходные внешние материалы, read-only выводы и проверка фиксации —
`test_reports/external-review-decisions-20261010/`. Godot/тестов/замеров нет.
Код, ассеты, idle-кандидаты и пользовательская main_menu.tscn не изменены.

## Сохранение двух idle-кандидатов и отсрочка доработки — 2026-10-10

Base main `71d2e0c7fd4a83d72ed01b286e2d45ffc29f1535`, без push. Последний U:
«в принципе получилось неплохо», пока выбирает между sway и vertical;
сохранить оба варианта, доработку анимаций отложить. [Кандидаты и план возвращения](ART_DIRECTION.md).
Оба пакета PNG/GIF/запросов/скриптов уже находятся в Git и оставлены без изменений.
Положительный отзыв не превращён в выбор, финальную приёмку или интеграцию.
Этап только документационный: manifest сохранности артефактов, diff/ссылки/объём/
правила и [точный архив передачи](CODEX_HANDOFF.history-20261010-17.md) проверены.
Новых генераций, Godot/tests/ревью/замеров нет. Сцены/код и пользовательская
main_menu.tscn не затронуты; расписаний/sidebar-задач нет.
Отчёт: `test_reports/animation-deferred-20261010/`.

## Вертикальный idle без сложного покачивания — 2026-10-10

Base main `fe506d93cb7e6b69d9c826bb7c187697b42faa74`, без push.
U сообщил об артефактах сложного движения и поручил простое вверх-вниз
конечностей/деталей с допустимым запаздыванием. [Новая проба PixelLab](art/defender-idle-vertical-20261010/README.md):
один запрос,12 PNG,3generations. Вход фиксирует X/глубину и внутреннюю
геометрию рук; обе руки поднимаются целиком с задержкой200ms, ноги закреплены.
Входные ограничения не считаются доказательством формы выходных PNG.
Сравнительный и native GIF —12×200ms; исходники сохранены без правки поз.
Независимое ревью APPROVE как пробы: движение щита/клинка вертикальное,
опора стабильна; небольшая перерисовка краёв и дискретность остаются для U.
Игровой PNG/масштаб80%/гаммаА/посадка и runtime прежние; main_menu.tscn не затронута.
Godot/tests/F5/замеров нет; новая приёмка U и интеграция открыты.
[Точный архив передачи](CODEX_HANDOFF.history-20261010-16.md), проверки артефактов,
diff/ссылок/объёма/правил: `test_reports/defender-idle-vertical-20261010/`.

## Живость idle: руки, щит и перенос веса — 2026-10-10

Base main `e4e04e7ea9e991d5c428e292566c657167b3a20a`, без нового push.
U признал направление дыхания верным и попросил убрать монолитность: немного
покачивать персонажа, оживить руки/щит в такт. [Уточнение через PixelLab](art/defender-idle-sway-20261010/README.md):
один запрос,12 исходных PNG/2.4s, usage3generations. Вход и seed прежние;
суставы рук движутся относительно корпуса, ступни закреплены во входном задании.
Предпросмотр сравнивает старую и новую петлю при одинаковой длительности.
Независимое ревью APPROVE как пробы: руки/щит движутся относительно корпуса,
опора стабильна, разворота нет; дискретный ритм остаётся для оценки U.
Игровой PNG/масштаб80%/гаммаА/посадка сохранены; runtime и main_menu.tscn не менялись.
Godot/tests/F5/замеров нет; новая художественная приёмка и интеграция открыты.
[Точный архив передачи](CODEX_HANDOFF.history-20261010-15.md), проверки артефактов,
diff/ссылок/объёма/правил: `test_reports/defender-idle-sway-20261010/`.

## Публикация кода и документации на GitHub — 2026-10-10

U отдельно разрешил загрузить проект на GitHub. Base main
`57f40ce91287fd33a112c126848962ef4b7a3039`; назначение — существующий origin
[`KonisheffAnton/into-de-dung`, ветка main](https://github.com/KonisheffAnton/into-de-dung/tree/main).
Перед публикацией main на origin отсутствовала; dry-run создания ветки успешен.
Передаются отслеживаемые Git файлы и история; локальная пользовательская правка
main_menu.tscn исключена. Игнорируемые файлы не добавляются.
Это разовое разрешение push; дальнейшие публикации — по отдельному поручению.
Godot/tests не запускались: игровой код не меняется. Idle остаётся пробой без
приёмки U и без интеграции. [Точный архив передачи](CODEX_HANDOFF.history-20261010-14.md).
Результат push, сверка SHA origin/main и локального HEAD, diff/ссылки/объём/правила:
`test_reports/github-publish-20261010/`.

## Дыхание Защитника без поворотов — 2026-10-10

Base main `5a28b699268bd7d561e85f89e0914bdf7c5411d8`. U выбрал PixelLab для
следующих анимаций и уточнил idle: солдат только дышит. [Три пробы, запросы,
исходники и GIF](art/defender-idle-breathing-20261010/README.md).
Текстовая проба поворачивала солдата, первая суставная была почти неподвижна;
обе отклонены. Третья показывает дыхание с опорой и без видимого разворота:
8 кадров/2.4s, независимое ревью APPROVE как отдельной пробы, не арт-приёмка.
Общий расход7.1generations, включая оценку суставов. PNG/GIF/хеши/опора/стык,
diff/ссылки/объём/правила и [точный архив](CODEX_HANDOFF.history-20261010-13.md)
проверены; `test_reports/defender-idle-breathing-20261010/`.
Runtime, игровые PNG/масштаб80%/гаммаА/посадка сохранены. Godot/tests/F5/замеров
нет; отзыв U и интеграция открыты. main_menu.tscn вне коммита, без push.

## Idle Защитника: imagegen и PixelLab — 2026-10-10

Base main `c1b310afecf5ed57522be5a56449155c4915bf3c`. U поставил idle перед
P-пакетом удара и поручил параллельный вариант PixelLab. [Сравнение, запросы,
исходники и ограничения](art/defender-idle-20261010/README.md): общий игровой
PNG, восемь кадров на1.6s в предпросмотре. Imagegen — лист и одна коррекция;
PixelLab — один запрос,2generations, девять исходных кадров сохранены.
Пробы не внедрены. Проверены технические свойства анимационных файлов,
ссылки/diff/объём/правила и [точный архив](CODEX_HANDOFF.history-20261010-12.md).
Независимое read-only ревью артефактов APPROVE; это не художественная приёмка.
Игровые Godot/tests, замеры и F5 не запускались; арт-приёмка открыта.
Отчёт: `test_reports/defender-idle-20261010/`. PNG/масштаб80%/гаммаА/посадка
игры сохранены; пользовательская main_menu.tscn вне коммита, без push.

## Выбор первого клипа Защитника — 2026-10-10

Base main `a367b6378ddbb922aa498734ee1a0573fe1a18ba`. По запросу сверены
playback/lifecycle и выбран P-срез: стойка → замах → ближний удар → контакт →
возврат текущего союзного Защитника в походе. [Пакет и критерии](BATTLE_PRESENTATION_REWORK.md#первый-авторский-клип-защитника--пакет-p-2026-10-10).
Общий показ уже есть; авторские позы, их фаза/restore и новые кадры ещё не созданы.
Код, сцены, PNG, размер80% и гаммаА не менялись. Scout выполнил адресный поиск;
ведущий сверил setters поз, порядок публикации и restore. Это не ревью реализации.
Diff/ссылки/объём/правила и [точный архив HANDOFF](CODEX_HANDOFF.history-20261010-11.md)
проверены; Godot/тесты/замеры и независимое code review не запускались.
Отчёт: `test_reports/defender-animation-slice-20261010/`. Пользовательская
main_menu.tscn сохранена вне коммита; без push.

## Передача к анимациям, тени отложены — 2026-10-10

Base main `773f8b00cdd0d40cf16f462da833ace157ad6b91`. U сохранил размер бойца
в текущей сцене, затем после рисунка отложил тени и попросил работу над анимациями
в новом чате. Владелец решения — [ART_DIRECTION](ART_DIRECTION.md);
[свидетельства](art/shadow-preview-20261010/README.md). Новый PNG не внедрён;
анимации здесь не начаты. Изменены только документы/сохранённые иллюстрации.
Проверены diff/ссылки/объём/правила и точность [архива HANDOFF](CODEX_HANDOFF.history-20261010-10.md).
Godot/тесты/ревью не повторялись; пользовательская main_menu.tscn не затронута.
Без push. Отчёт: `test_reports/animation-handoff-20261010/`.

## Рисунок Защитника на тайлах — 2026-10-10

Base main `10b808286e3ab967389850e37001fff171f5818e`. По запросу U показан
отдельный Защитник на девяти тайлах с ориентиром на гаммуА. image_gen,
одна коррекция завышенного размера; [рисунок и запросы](art/palette-defender-20261010/README.md).
Это приблизительная композиция, не Godot-рендер и не интеграция нового PNG.
Проверены файл/ссылки/diff, объём и сохранность передачи; новых Godot/тестов/ревью нет.
Игра и пользовательская main_menu.tscn прежние; без push. Предыдущий HANDOFF —
[точный архив](CODEX_HANDOFF.history-20261010-9.md).

## Гамма А в походе и уменьшение Защитников — 2026-10-10

Base main `17b93410cfab8c59243da95cf99583eb1e94971f`. U поручил внедрить гамму
первого рисунка и подтвердил размер воина; изображение доработать отдельно.
В trial-пресетах похода/F6 применены общий оттенок травы и масштаб Защитников80%:
связанные эффекты, picking, контакт снарядов/магии и якоря чисел согласованы.
HUD, боевые PNG, native-сетки, игровая опора/правила и lifecycle прежние.
Отдельный рисунок по чистому эталону создан image_gen, в бой не подключён.
Владельцы: [арт](ART_DIRECTION.md), [представление](BATTLE_PRESENTATION_REWORK.md).
[Кадры похода, отдельный рисунок, параметры/запросы и проверки](art/palette-defender-20261010/README.md).

Import/startup и9 адресных render-runner PASS, включая current_art_zoom360/0
и art_trial410/0. Финальная копия `test_reports/demo-619c302868944b4995250fa804f8ee29/`;
индекс этапа `test_reports/palette-defender-20261010/`. Full/core и новые замеры
производительности не запускались. Новая ручная F5/Editor/GPU и художественная
приёмка открыты; независимое ревью APPROVE. Пользовательская main_menu.tscn сохранена
вне коммита, без push. Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261010-8.md).

## Предложения света и размера Защитника — 2026-10-10

Base main `0370f447ca292d8bbed6cd97d23e8bc036010b16`. Пользователь отметил
светлую плоскую сцену, попросил Защитника примерно на20% меньше и уточнил:
сцену не менять, пока предложить рисунки. Подготовлены три отдельных эскиза
встроенным image_gen по сохранённому кадру похода; [PNG, запросы и ограничения](art/scene-depth-proposals-20261010/README.md).
Это предложения без точной геометрической гарантии20%, не интеграция/приёмка.
Код/сцены/runtime-ассеты не менялись; пользовательская main_menu.tscn сохранена.
Визуально просмотрены результаты; проверены diff/ссылки/объём/точный архив.
Новых Godot/tests/review нет; без push. Продолжение — отзыв в текущем чате.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261010-7.md).

## Приёмка движения и ИИ после оптимизации — 2026-10-10

На main `8bcd61d012d104d2d4d6d0bf6578dfe3297b10d3` пользователь ответил:
«Движение и ИИ устраивают». Это приёмка ощущений движения и хода ИИ
в открытой игре по маршруту главного меню → тест → поход.
Запущена проверенная изолированная копия с новым отдельным профилем,
`--screen 0`; 669 runtime-файлов совпали с рабочим checkout по SHA256.
Свидетельства запуска и границы: `test_reports/manual-movement-20261010-ebbd2e26/`.

Код не менялся. Godot/full/render и независимое ревью повторно не назначались;
предыдущие результаты остаются в записи пакетов ниже. Проверены diff,
ссылки/объём входных документов и точность архива HANDOFF.
Редактор/F5, OS DPI/GPU, плавность иных сценариев и финальные арт/анимации/баланс
этой приёмкой не закрыты. Измеренные редкие длинные кадры остаются фактом.
Следующий пакет требует отдельного поручения; продолжаем в текущем чате.
Пользовательская `main_menu.tscn` сохранена вне коммита; без push.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261010-6.md).

## Пакеты оптимизации боя: фигуры и подготовка — 2026-10-10

Base main `5788f0094a7712a0fd290221746025b27cd30287`. По поручению реализовать
все пакеты оптимизации завершён общий lifecycle визуальных сцен: managed-фигуры
сохраняют корни и авторские дочерние узлы, получают fresh DTO, сбрасывают и
восстанавливают позы. Legacy fallback сохранён. Аудит worker повторно использует
только имена script-полей внутри вызова, перечитывая значения/подписки каждого
объекта. Action areas обходят строку/столбец в прежнем порядке через те же правила.
Art/reuse gate расширен на позы, ловушки, камеру и worker/ИИ UI.
Владельцы: [lifecycle](BATTLE_VISUAL_SCENE_CONTRACT.md),
[исполнение](BATTLE_EXECUTION_UI.md), [архитектура](ARCHITECTURE.md).
PNG/посадка/геометрия/темп/правила боя не менялись.

Состав full/render: 147 runner PASS + import/startup, включая core9440/0;
продолжен после исправления двух старых тестовых ожиданий 2:1. Их ошибки
воспроизведены на base, исправленные oracle прошли на обеих версиях.
Legacy core сохраняет диагностические сообщения при выходе; чистое завершение
движка этим результатом не заявлено. Launcher8/8; независимое review APPROVE.
Финальный расширенный art gate также прошёл отдельным запуском.

Чередующиеся A/B, два повтора на версию: движение p95 18.080–18.538→
17.780–18.009ms, max22.379–24.819→21.422–22.217ms. После движения ИИ:
p95 22.376–23.332→21.146–21.530ms, кадров >25ms 13–14→6–8.
Обычный production ИИ: p95 21.340–22.876→20.893–21.597ms.
Оба сценария сохраняют обычный `_process` в измеренных окнах; 78 и 87
publications, полные before/after/events/steps/RNG/counters/admission равны
в четырёх прогонах каждого сценария. Длинные кадры остаются, hover не ускорен.
Отброшен замедливший configure вариант MageBar; snapshot-валидация сохранена.
Ручные F5/editor/GPU/OS DPI и общая плавность, финальные арт/анимации/баланс открыты.
Отчёт и manifests: `test_reports/battle-optimization-20261010/`.
Пользовательская `main_menu.tscn` сохранена вне коммита; без push.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261010-5.md).

## Контракт сменного арта: опоры и окружение — 2026-10-10

Base main `9b95f7501f617fb04bc403707868edf5dcfc36ab`. По поручению «Приступай»
реализован первый пакет защиты от повторения фризов после замены тайлов.
Явные typed roots сохраняют lifecycle без allowlist путей; свежие видимые
значения применяются с пропуском неизменной настройки, позы reset/restore
сохранены. Допуск actual Hero Hub presets/dynamic scenes и структурная проверка
движения включаются автоматически вместе с адресными art/reuse runners.
Контракт — [BATTLE_VISUAL_SCENE_CONTRACT](BATTLE_VISUAL_SCENE_CONTRACT.md).
PNG/геометрия/посадка, бойцы, темп и расчёт не менялись.

Import/startup PASS; render contract36/0,environment_contract15/0,reuse100/0,
current_art_zoom109/0,art_trial410/0,presentation_environment323/0,
battle_camera_ui110/0,hazards_ui79/0; Python launcher8/8; review APPROVE.
Production A/B с обычным `_process`, два повтора baseline/final:
движение p95 20.418–20.424→18.111–18.446ms, max28.759–28.879→23.025–27.117ms.
Пять записанных прогонов вместе с промежуточным: полные before/after,
87publications/events/steps/RNG/counters/admission равны. Редкие длинные кадры
остаются; ручные F5/editor, OS DPI/GPU/общая плавность не приняты.
Core/full не запускались; прежний full138PASS/2FAIL не общий PASS.
Отчёт: `test_reports/visual-scene-contract-20261010/`.
Пользовательская `main_menu.tscn` сохранена вне коммита; без push.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261010-4.md).

## Фризы при движении: сохранение поля и накладок — 2026-10-10

Base main `a6148dfbc390cf30dc81ca6f7bba403b438fd494`. Пользователь предварительно
согласился с графикой и сообщил о фризах при движении. Подключение trial-тайла
обходило прежний terrain reuse; вместе с каждым after пересоздавались также
деревья авторских ловушек. Доска сохраняет проверенные trial/default тайлы и
штатные накладки под прежней опорой; свежие значения, завершение/восстановление
поз, смена сцены/доски/размера и custom lifecycle проверены отдельно.
Независимая смена canvas теперь обновляет стыки сохранённых тайлов.
PNG/сцены/посадка/shader, темп движения и игровой расчёт не менялись.
Render production A/B с обычным `_process`: движение p95 46.3–52.9→20.5–20.6ms,
max65.0–75.7→28.5–30.4ms, >25ms9/90→1–2/90; полный AI p95 51.5–52.6→24.1–24.4ms,
max106.1–111.2→39.7–42.2ms. Все записанные before/after/publications, RNG/counters/
admission совпали; это fixture, не ручная приёмка F5/GPU/общей плавности.
Import/startup PASS; render reuse100/0,current_art_zoom109/0,art_trial410/0,
presentation_environment323/0,hazards_ui79/0; independent review APPROVE.
Ранний reuse98/1 выявил canvas-only seam; исправлен, reuse/zoom повторены.
Core/full не запускались; прежний full138PASS/2FAIL не общий PASS.
Отчёт/замеры/логи/review: `test_reports/movement-freeze-20261010/`.
Пользовательская `main_menu.tscn` сохранена вне коммита; без push.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261010-3.md).

## Пробный арт в актуальном походе и масштабирование — 2026-10-10

Base main `3a31e560ced84745a9c4cac8400baab551c91bca`. Пользователь поручил
перенос пробы на актуальный экран похода и поправку контуров/тонких линий при
отдалении. Board в `hero_hub_battle.tscn` получил пробные пресеты без замены
HeroHubBattleView или supplied-session. PNG/посадка/отражение сохранены;
фиксированная сетка спрайта и экранное покрытие смягчают выпадение тонких деталей,
QuietSeam имеет минимум1.15 экранного пикселя. Камера/HUD/профили не изменены.
[Параметры, сравнение и границы](art/pixel-zoom-20261010/README.md).
Import/startup PASS; render current_art_zoom109/0, art_trial_battle410/0,
battle_camera_ui110/0 PASS; launcher5/5; независимое review APPROVE.
Fixture: текущая сессия фабрики, A/B,75/100/125%, fractional canvas/resize,
shader opacity, picking/state/RNG. Промежуточные исправления и ревью —
`test_reports/pixel-zoom-20261010/`. Мягкость при дробном масштабе остаётся
компромиссом. Ручной F5/арт-приёмка, GPU/плавность/AI p95 не доказаны;
core/full не запускались. Пользовательская `main_menu.tscn` сохранена вне коммита.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261010-2.md).

## Трава по двум референсам — 2026-10-10

Base main `4025155623ec3df18d98b488ef9e83eb694e13d8`. Пользователь отклонил
траву v1/v2, дал поле как ориентир цвета и отдельный тайл как эталон; поручил
новую попытку. В той же `art_trial_battle.tscn` четыре цельных варианта земли,
верх128×96 с внутренними UV, тихий контур клетки и таблица8×8 без RNG.
Восемь image_gen: четыре рисунка, затем удаление повторяющихся светлых россыпей.
[Референсы, запросы, PNG/SHA/параметры](art/grass-reference-20261010/README.md).
Import/startup/render art_trial_battle410/0 PASS; независимое review APPROVE.
PNG100/75% и6×6 просмотрены; прежние live/worker/refresh/snapshot/RNG/picking/
movement/death/void проверки сохранены, дополнены верхушками и UV-границами.
Первоначальная ошибка теста (удалённый decorated) исправлена до итогового прогона.
Отчёт `test_reports/grass-reference-20261010/`. Бойцы/основнойM3/№4/F5/меню сохранены.
Core/full/ручнойF5/производительность не запускались. Повтор почвы заметен;
цвет/естественность/стыки/посадка/камера и вся художественная приёмка открыты.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261010.md).

## Поправка неестественной травы — 2026-10-09

Base main `d2a38b9b451e9b7c18f2a4daab3c6e1c9a0ed105`. Пользователь отклонил
траву первой сцены и поручил общий тон, низкие широкие пучки, группы с пустотами.
В той же `art_trial_battle.tscn` общая основа и отдельный декор: пустая и четыре
авторские композиции двух PNG, постоянная таблица8×8 без RNG;15клеток из64 украшены.
Три image_gen; [исходники/запросы/SHA/параметры](art/grass-natural-20261009/README.md).
Бойцы, контроллер/сессия, основной M3/№4 и пользовательское меню сохранены.
Import/startup/render art_trial_battle386/0 PASS; независимое review APPROVE.
Просмотрены бой100/75% и36опор6×6; общая основа, варианты/границы/void,
refresh/snapshot/RNG, worker движения, picking/стыки/смерть проверены.
Отчёт `test_reports/grass-natural-20261009/`. Core/full/ручнойF5/производительность
не проверялись; естественность и приёмка арта остаются открытыми.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261009-17.md).

## Игровая проба: три тайла и два Защитника — 2026-10-09

Base main `2762b21fdda85de71ba272c82a5b8e16c835f7a5`. По поручению создана
`art_trial_battle.tscn`: штатный бой8×8 с новой землёй из вложения пользователя,
тремя вариантами и новым союзным Защитником; прежний№4 отражён у врагов-воинов.
Четыре image_gen; [PNG/запросы/SHA/параметры](art/defender-field-20261009/README.md).
Геометрия/UV/посадка в сценах, выбор варианта без RNG. Исходные BattleDemo/session,
основной M3/№4, F5 и пользовательская main_menu.tscn сохранены.
Import/startup/render: art_trial_battle292/0 и foundation143/0 PASS;
launcher unittest5/5. Worker движения, отделённый показ, снимок/RNG,
стабильность рисунков,36опор6×6, picking/стыки/смерть/пустота проверены.
Независимое ревью APPROVE; `test_reports/defender-field-20261009/`.
Core/full/ручнаяF5-приёмка не запускались. Пропорции, посадка, оттенки/стыки,
камера, анимации и финальный арт открыты. Прежняя передача —
[точный архив](CODEX_HANDOFF.history-20261009-16.md).

## The Animator's Survival Kit и новая арт-проба — 2026-10-09

Base main `d4cd69d552de017d6f3744faf89c029533362c5c`. По поручению пользователя
разобрана пятая книга, Richard Williams, *The Animator's Survival Kit*.
В PDF346 сканов без текста; командный обзор миниатюр всего файла и адресное
чтение. Не полное построчное; издание/год/полнота не подтверждены.
В [памятку](PIXEL_ART_GUIDE.md) добавлены девять принципов с проверенными
парами PDF/печать. Книжные советы и применение к игре разделены.
[Арт-проба](art/animators-kit-20261009/README.md): один вызов встроенного
image_gen на основе выбранного эталона; PNG/точный запрос/manifest сохранены.
Новая поза умеренно отличается, светлый кант остаётся; улучшение не доказано.
Не утверждена/не подключена; не проверены игровой масштаб, повторение6×6,
точная геометрия/посадка и анимация. Действует M3/Защитник№4.
Источник/SHA, охват, проверки и ревью — `test_reports/animators-kit-study-20261009/`.
Независимое ревью APPROVE;14пар страниц, diff/ссылки/SHA/объём/архив PASS.
Godot/core/full/render/F5 не запускались; игровой код, пресеты и сцены не менялись.
Пользовательская main_menu.tscn сохранена. Прежняя передача —
[точный архив](CODEX_HANDOFF.history-20261009-15.md).

## Framed Ink: композиция и последовательность — 2026-10-09

Base main `1f5572bac4d8b327703b29f74cc700b7f37855cd`. По поручению пользователя
разобран Marcos Mateu-Mestre, *Framed Ink*, ©2010, первое издание, третий тираж.
В PDF128 сканов без текстового слоя; обзор всего файла и адресное чтение,
не полное построчное. Полнота издания не подтверждена.
В [памятку](PIXEL_ART_GUIDE.md) добавлены шесть тезисов: задача кадра,
передача фокуса, смена поз при одной камере, ритм контраста, география действия
и выразительность тела. Все9пар PDF/печать сверены по изображениям;
независимое ревью выжимки APPROVE. Diff/ссылки/объём/SHA/архив PASS.
Применение к игре отделено от автора; советы не меняют стиль M3/Защитник№4,
геометрию4:3, посадку, игровые длительности или порядок публикации состояния.
Источник/SHA, охват и проверки — `test_reports/framed-ink-study-20261009/`.
Памятка7134→9421символ LF: рост обоснован шестью дополнениями четвёртой книги,
проверенными ссылками и одним пунктом применения; прежние тезисы сохранены.
PDF/полные рендеры в Git не входят. Godot/core/full/render/F5 не запускались;
игра, арт и пользовательская main_menu.tscn не менялись. Ручная оценка игры/проб
и приёмка остального арта/анимаций/баланса остаются открытыми.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261009-14.md).

## Color and Light: свет и материалы — 2026-10-09

Base main `30addf729e951311a711f09554b836fac5c978cb`. Пользователь предоставил
James Gurney, *Color and Light: A Guide for the Realist Painter*, ©2010.
В PDF226 сканов; текстовый слой фрагментарный, нумерация PDF/печать местами
расходится: есть перестановки и дубль. Полнота издания не подтверждена.
Пары ссылок проверены визуально; независимое ревью выжимки APPROVE.
В [памятку](PIXEL_ART_GUIDE.md) добавлены шесть тезисов: схема света,
контактные тени, различия материалов, видимый цвет, ограничение гаммы и зелень.
Применение к полю обозначено как гипотеза для будущего сравнения с эталоном.
Учебные советы не меняют стиль, геометрию, посадку или игровые контракты.
Источник/SHA, точный охват и проверки — `test_reports/color-light-study-20261009/`.
Diff, ссылки, размеры, SHA и точный архив PASS. Памятка5070→7134символов LF:
рост обоснован шестью дополнениями третьей книги, прежние тезисы сохранены.
PDF/полные рендеры в Git не входят; новые изображения не генерировались.
Godot/core/full/render/F5 не запускались. Арт, код, сцены и пользовательская
main_menu.tscn сохранены; ручная оценка игры/проб и финальная приёмка открыты.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261009-13.md).

## Graphic L.A.: краткие выводы и ритм поля — 2026-10-09

Base main `98c74937e4bc3f8f866c9b89d1995f6cf873b165`. Предоставленный как первое
издание скан Robh Ruppel, Graphic L.A. содержит 124 страницы без текстового слоя.
Просмотрен предоставленный файл; есть пропуски печатных страниц, полнота издания
не подтверждена. Использованные пары PDF/печать сверены по отдельным изображениям.
В [PIXEL_ART_GUIDE](PIXEL_ART_GUIDE.md) добавлены только три новых тезиса:
покой рядом со сложностью, варианты крупных масс, тональные отношения до отделки.
Повторы сокращены: памятка 4671→5070 символов LF, меньше исходных 5347 до двух книг.
Независимый review памятки APPROVE; охват/SHA/проверки —
`test_reports/graphic-la-study-20261009/`. PDF и полные рендеры в Git не входят.

Прошлая проба получила сдержанный отзыв, не выбрана. Один image_gen-вызов дал
[новый эскиз](art/graphic-la-tiles-20261009/README.md): группы и паузы на поле,
но фактура напоминает мох, светлый кант заметен; улучшение не доказано.
PNG просмотрен; запрос/источник/SHA рядом. Не утверждён и не интегрирован.
Игровые PNG/preset/scenes и пользовательская main_menu.tscn сохранены.
Проверены diff, ссылки, объём, SHA и точность архива; Godot/core/full/render/F5
не повторялись. Остаток — ручная оценка игры/проб; весь арт/анимации/баланс открыты.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261009-12.md).

## Pixel Logic: краткая памятка и проба тихих швов — 2026-10-09

Base main `b2ebc34fca824b03d518169e5bce5d5582d09ee1`. Пользователь предоставил
Michael Azzi, Pixel Logic v1.0 (2019), PDF242стр., поручил выписать самую суть
для следующих чатов, затем оценить текущие тайлы и сразу нарисовать предложение.
Разобран текст9глав; ключевые иллюстрации просмотрены. Анимационных приложений
нет, воспроизведение не проверялось. [PIXEL_ART_GUIDE](PIXEL_ART_GUIDE.md)
переработан в12принципов со страницами: 5347→4671символ LF, старые источники
сохранены. Советы книги отделены от применения;4:3/стиль/приёмка не переопределены.
Независимый review памятки APPROVE; источник/SHA/охват и audit —
`test_reports/pixel-logic-study-20261009/`. PDF/полная выгрузка в Git не добавлены.

Осмотрены M3, чистое поле и игровой рендер прошлого этапа. Предложено ослабить
светлую решётку и одинаковый повтор травы, сохранить спокойный центр и гамму.
Два image_gen-вызова дали [учебную пробу](art/pixel-logic-tiles-20261009/README.md):
основной вариант proposal-02; точные запросы/исходники/SHA рядом. PNG просмотрены.
Это неутверждённый концепт целого поля, не новый игровой рендер/набор тайлов;
геометрия, идентичность фигуры и посадка генератором точно не гарантированы.
Игровые PNG/preset/scenes и пользовательская main_menu.tscn сохранены;
Godot/core/full/render/F5 не запускались. Проверки документов: diff/check,
ссылки, объём, SHA, точность архива. Ручная оценка игры и новой пробы открыта.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261009-11.md).

## Выбранный M3/Защитник и перенос поля4:3 — 2026-10-09

Base main `f15c4fdb2f1634e0b157600fdf5239a0f547034a`. Пользователь выбрал правую
чистую композицию, поручил сохранить стиль/референс, собрать игровую сцену,
заменить воинов и перевести весь показ на новый ракурс. Владелец стиля —
[ART_DIRECTION](ART_DIRECTION.md); [утверждённые пресеты](../assets/art_presets/approved/README.md)
дают следующему чату PNG, параметры/SHA и пути сцен. [Пакет](art/style-reference-20261009/README.md)
содержит исходное вложение, выбранный эталон и рендеры. Новых генераций/списаний0.
Сетка128×96, направления/грани/footprint опасностей, выбор клеток и fit согласованы;
вертикальная высота стены32 и вылет16шипов по36 сохранены. Воин обеих сторон
использует №4 с эталонной посадкой; прочие классы и боевые данные прежние.
Отдельная редактируемая сцена art_style_preview показывает поле6×6 без HUD.

Выбран render-пакет геометрии/ввода/показа, без core/full: grid-математика,
камера/реальный ввод/worker, независимость snapshot/RNG, отрисовка/выбор классов,
terrain reuse, панели, контакт, выпад, среда и все ориентации ловушек.
Первый запуск остановился на области видимости переменной нового теста;
второй выявил верхнюю фигуру вне input-области. Исправлены scope и кадрирование
100% (+64px вниз); отдельный тест теперь проверяет видимость головы.
Финальный `demo-9a8604db90d14ec195ce4d5a7c575197`: import/startup PASS;
foundation143/0, camera110/0, panels81/0, contact149/0, attack_styles174/0,
environment323/0, hazards79/0, camera math10/0. `demo-a3143cdd81c341cbb24f67e5a4cea92a`:
import/startup/reuse26/0 PASS. Все с `--render-check --only … --screen 0`.
Независимый review после исправлений APPROVE, PNG просмотрены. Логи, команды,
границы и проверки документов — `test_reports/art-integration-20261009/`.

Полный render/core/full и ручной F5 не запускались; прежний full138PASS/2FAIL
не общий PASS. Ручная оценка интеграции, прочий арт/анимации/баланс открыты.
Пользовательская main_menu.tscn сохранена побайтно и исключена из коммита.
По просьбе о книге рекомендована Michael Azzi, Pixel Logic: платный полный PDF
не получен и не прочитан; рекомендация сверена по официальному сайту.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261009-10.md).

## Эталон посадки из Paint и возврат к ранним тайлам — 2026-10-09

Base main `5476cff0ce88dfc362c31515ef2a5b3f64e84dcb`. Пользователь отклонил
посадку terrain-fluffy, сам совместил выданные PNG, поручил запомнить пример,
воспроизвести его и попробовать первые тайлы. [Пакет](art/placement-reference-20261009/README.md)
хранит вложение побайтно, чистую сборку, регистрацию переводов координат,
одинаковую постановку на9 однородных и2 смешанных полях. Первые A–F взяты
именно из tiles-20261009; прежняя смесь A18/C6/D6/E6 сохранена и приведена к4:3.
Одобренный статичный №4 не менялся. ART_DIRECTION закрепляет пользовательский
эталон вместо прежних предположений о центре; точные числа описывают одну позу.
По явному «запоминай» также добавлена заметка памяти вне Git.

Новых генераций/списаний0. PNG/SHA/масштаб/положение/раскладки/фон проверены;
ревью APPROVE; отчёт — `test_reports/placement-reference-20261009/`.
Godot/core/full/render/F5 не запускались. Сцены/игровой код не менялись;
пользовательская main_menu.tscn сохранена. Выбор тайлов/интеграция открыты.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261009-9.md).

## Посадка №4 и чуть пышнее трава — 2026-10-09

Base main `58d1fc5cfad87696c7388f3f657dc5e5a009d80b`. По отзыву пользователя
перед воином было слишком много земли; тайлам нужна чуть более пышная трава.
В [новом пакете](art/terrain-fluffy-20261009/README.md) тот же одобренный №4
высотой72px сдвинут(4,24)px, оба контакта остаются внутри ромба; показано до/после.
K2/L2 — image_gen, M3 — PixelLab после уменьшения чрезмерного пучка M2.
Собраны однородные и смешанные поля, сохранены исходники/промпты/монтаж/usage.
image_gen2; PixelLab2 списания4956→4954; RD0. HTTP422 первого запроса — до задания.
Установки/неполная приёмка обновлены в ART_DIRECTION. Новая посадка/тайлы не приняты.

PNG/alpha/SHA/раскладки/контакты/фон проверены; композиции просмотрены.
Независимое ревью APPROVE; отчёт: `test_reports/terrain-fluffy-20261009/`.
Godot/core/full/render/F5 не запускались, игровые сцены/код не менялись.
Пользовательская main_menu.tscn сохранена. Прежняя передача —
[точный архив](CODEX_HANDOFF.history-20261009-8.md).

## Повторная серия тайлов и одобрение статичного №4 — 2026-10-09

Base main `ac7f38db2194306c0a26e8ee5328e4d5b4b5aa6b`. Пользователь отклонил
H/I/J, поручил новые тайлы через image_gen и PixelLab и композиции из одинаковых
и перемешанных тайлов с воином. Статичный светлый №4 одобрен («пойдёт»);
исходник из quiet-clusters сохранён без изменений,72px по высоте и опоры в центре.
[Пакет K/L/M](art/terrain-retry-20261009/README.md): K/L через image_gen,
M через PixelLab96 по подготовленному концепту K. Три поля6×6, смесь12 каждого,
дополнительно A18/K6/L6/M6 и A18+18кандидатов на прежних позициях A.
Угол4:3 в монтаже: верх128×96/шаги64,48; боковины≤8px. Крупные исходники K/L
нормализованы, не заявляются native96 или точной3D-камерой.
Первоначальные PixelLab M/N отклонены по цвету/толщине; повторный N и его
правка — по шуму/контурам, в основные композиции не включены. Оригиналы и запросы
сохранены. PixelLab5 списаний4961→4956; image_gen4; RD0.
PNG/alpha/SHA/неизменность №4/раскладки/опоры/фон проверены, PNG просмотрены;
review APPROVE. Игра/сцены не менялись; Godot/core/full/render/F5 не запускались.
Тайлы и финальная пиксельная сетка не выбраны, анимации/интеграция открыты.
Отчёт — `test_reports/terrain-retry-20261009/`. Прежний HANDOFF —
[точный архив](CODEX_HANDOFF.history-20261009-7.md). Пользовательская
main_menu.tscn сохранена вне коммита; push нет.

## Спокойные кластеры и памятка по пиксельной графике — 2026-10-09

Base main `b54ab7f8ef619f47b0e3a08ef00cc4ada4bc5fd3`. Пользователь попросил
тайлы по приложенной методичке, сохраняя4:3; прежний солдат слишком пиксельный
и шумный, нужно меньше дробных деталей. Позднее поручил выписать ключевые
моменты учебников: создана [памятка](PIXEL_ART_GUIDE.md), установки уточнены
в ART_DIRECTION. Изучены первоисточники Saint11 и Arne Niklas Jansson.
[Арт-пакет](art/quiet-clusters-20261009/README.md): три тайла H/I/J,
поля6×6/смесь18H9I9J, две переработки№4 (PixelLab96 и image_gen с крупными
плоскостями), прежний64 контроль. Упрощённый светлый вариант предложен ведущим;
выбор/поза/финальный арт открыты. Верх128×96/боковины≤8px — нормализация монтажа,
фигуры около72px по середине подошв; image_gen1230×1278 не native96.
PixelLab7 списаний4968→4961; image_gen1; RD0. Две правки H убрали симметричные
угловые пятна и оставшуюся линию; правка I оставила два пучка. Промежуточные
результаты и запросы сохранены. J при полном повторении образует полосы;
это видимое ограничение кандидата, не скрытое вращением/подкраской.
PNG/alpha/SHA/раскладка/центр/фон проверены, PNG просмотрены; review APPROVE.
Игровой код/сцены не менялись. Godot/core/full/render/F5 не запускались.
Отчёт — `test_reports/quiet-clusters-20261009/`; предыдущий HANDOFF —
[точный архив](CODEX_HANDOFF.history-20261009-6.md). Пользовательская
main_menu.tscn сохранена вне коммита; push нет.

## Палитра Защитника №4 и собственный тайл G — 2026-10-09

Base main `4c2c547a39a4992c19832eed4e55f3aa3accbc60`. Пользователь поручил
родственную тайлам гамму №4, более пиксельный рисунок и собственный тайл;
уточнил, что точные RGB солдату не обязательны. Ракурс4:3 принят и записан
в [ART_DIRECTION](ART_DIRECTION.md#выбранный-ракурс-поля); прочий арт ещё оценивается.
[Пакет](art/defender-palette-20261009/README.md): №4 PixelLab64×64, G после
image_gen-концепта и PixelLab-прохода, все A–G и смеси A18/C6/D6/E6, A18/G18
с одной фигурой72px на центре клетки(2,2). Строгая семицветная тёмная проба
сохранена как контроль. Основной №4 — близкая гамма со светлыми акцентами.
Верх128×96/боковины≤8px — нормализация монтажа, исходники сохранены;
точная3D-камера не заявлена. PixelLab5 списаний4973→4968; image_gen2;
Retro Diffusion0. Первый422 из-за размера init_image исправлен без списания.
PNG/alpha/SHA/палитра тайлов/геометрия/раскладки/фон проверены, PNG просмотрены.
Независимое ревью APPROVE. Godot/core/full/render/F5 не запускались;
игра/сцены не менялись, игровая проекция пока2:1. Финальный арт/масштаб/позы
и интеграция открыты. Отчёт — `test_reports/defender-palette-20261009/`.
Прежний HANDOFF — [точный снимок](CODEX_HANDOFF.history-20261009-5.md).
Пользовательская main_menu.tscn сохранена вне коммита; push нет.

## Ракурс 4:3 и уменьшенные защитники — 2026-10-09

Base main `281669353b4c17b5fd38d8298968afe233621f07`. Пользователь уточнил наклон
как у Into the Breach и поручил полный новый монтаж, затем уменьшить солдат
и ставить центр опор в центр клетки. [Пакет](art/projection-4x3-20261009/README.md):
четыре новых тайла, смешанное поле A18/C6/D6/E6, четыре перерисованных защитника,
отдельные поля и контроль прежнего арта 2:1/4:3. Верх128×96; солдаты72px;
опоры по середине контактов подошв, округление≤0.5px. Нативные генерации тайлов
не все4:3: в монтаже измеренные верхи нормализованы, лишняя толщина скрыта
до8px. Оригиналы сохранены; у image_gen№4 крупный растр, не native64.
PixelLab12 списаний (9тайлов с5 отклонёнными +3правки героев),4985→4973;
image_gen1; Retro Diffusion только бесплатная оценка0.18 при остатке0.14.
Позднее пожелание о динамике/угрозе/харизме записано для следующих генераций
в ART_DIRECTION; текущие фигуры после него не перегенерировались.
Палитра/alpha/SHA/раскладка/масштаб/опоры/неизменность фона проверены;
PNG просмотрены. Независимое ревью APPROVE. Godot/core/full/render/F5 не
запускались, игра не менялась. Арт/размер/позы требуют пользовательской оценки.
Локальные ответы/проверки — `test_reports/art-angle-20261009/`.
Прежний HANDOFF — [точный снимок](CODEX_HANDOFF.history-20261009-4.md).
Пользовательская main_menu.tscn сохранена вне коммита; push нет.

## Защитник на смешанном поле — 2026-10-09

Base main `7636de05ab819a62c50dbab61de8bce492b25c4c`. Пользователь поручил
PixelLab-пробы Защитника в смеси Warcraft/Kingdom Rush, с объёмом/видом сверху
под тайлы и монтажом на его изображении поля. Затем разрешил ведущему собственные
варианты. [Пакет](art/defender-20261009/README.md): №1–3 PixelLab, №4 image_gen,
общее поле/крупные планы и каждый кандидат на одной общей клетке отдельно.
Предложены для выбора №3/4; финальная приёмка и интеграция открыты.
У №1 исправлено лишнее пятно под ногами, у №3 обрезанный гребень шлема;
исходники до правок сохранены. Слишком фронтальная промежуточная проба исключена.
PixelLab 4 генерации + 2 правки, баланс4991→4985; image_gen 1 запрос,
отдельный денежный usage не возвращён. Оригиналы/alpha/SHA и неизменность фона
вне наложений проверены, монтаж просмотрен; независимое ревью APPROVE.
№4 — большой растр с пиксельной
стилизацией, не нативный64×64; точная 3D-камера не доказана.
Godot/core/full/render/F5 не запускались, сцены/механики не менялись.
Локальные свидетельства — `test_reports/defender-art-20261009/`.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261009-3.md).
Пользовательская main_menu.tscn вне коммита; push нет.

## Смешанное поле A/C/D/E — 2026-10-09

Base `0a9f41a6e65348031cc9837b8d7d290bfb87d603`. По поручению собран
[PNG поля 6×6](art/tiles-20261009/mixed-A50-CDE-field.png): 18 клеток A,
по 6 C/D/E, перемешаны. Источники прежние, новых запросов провайдерам нет.
Состав и SHA исходников проверены, изображение просмотрено; Godot/ревью
не повторялись. Это монтаж, не интеграция/приёмка арта. Раскладка рядом с PNG;
скрипт — `test_reports/tile-art-20261009/compose_mixed.py`.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20261009-2.md).
main_menu.tscn сохранена вне коммита; push нет.

## Минималистичные травяные тайлы: сравнение — 2026-10-09

Base main `9d94c7b9674ba962867fe4b033c8f9deade36687`. Отзыв о предыдущем
результате: «Пока всё ок»; затем пользователь поручил сравнение травяных тайлов
PixelLab/Retro Diffusion с минимумом деталей и точной палитрой Into the Breach.
Установки теперь имеют владельца [ART_DIRECTION](ART_DIRECTION.md).
Семь RGB извлечены из установленной игры; новая графика сгенерирована отдельно.
Получены A — Retro Diffusion и B–F — PixelLab, для каждого поле 6×6 и исходник:
[сравнение и происхождение](art/tiles-20261009/README.md). Предложение — C или B;
пользовательский выбор открыт. Статичная основа и отдельные анимации покрытий — P.
Игра/сцены/механика не изменялись. PNG/alpha/SHA/принадлежность палитре проверены;
обзор и поле C просмотрены; независимое ревью артефактов APPROVE.
Поля собраны nearest из целых исходников в общей проекции 2:1; это не рендер движка.
API, usage, причины ошибок и отбор проб — README; локальные свидетельства —
`test_reports/tile-art-20261009/`. Godot/core/full/render/F5 не запускались.
Финальный арт/баланс и интеграция открыты. Прежний HANDOFF сохранён
[точным снимком](CODEX_HANDOFF.history-20261009.md).
Пользовательская main_menu.tscn вне коммита; push нет.

## Редактируемые пресеты ловушек и полная стена — 2026-10-08

Base `4ca16abcbb7137235092229df504015104d45515`; перенос пути отдельно
зафиксирован `d60a0bd`. Пользователь принял предыдущий вид/паузу шипов с
поручением расширить настенную ловушку и хранить заглушки в пресетах.
Новые пол/стена/кислота теперь используют шесть редактируемых PackedScene;
16 шипов стены занимают всю грань в четырёх направлениях. Геометрия хранится
в сценах, runtime меняет только показ/позу. Правила и авторинг —
[ENVIRONMENT_HAZARDS_V1](ENVIRONMENT_HAZARDS_V1.md), устройство — ARCHITECTURE.
Механика, порядок HP и интервалы 0.04/0.70/0.10 с не менялись.
Import/startup PASS; финальный render hazards_ui79/0, environment323/0;
contact149/0 проверен до поправок пресетов. Новые проверки охватывают полную
грань, сетку 4×4, направление 36px и сохранность авторских силуэтов, прежние —
HP/числа/resize/skip/cancel/speed/packet/live/RNG/counters. PNG просмотрены;
независимое ревью исправленного результата APPROVE. Первый прогон остановился
на несовпадении имени узла; второй выявил углы двух направлений стены.
Оба дефекта устранены; при интеграции также исправлены форма/раскладка/слои
пресетов и кодировка комментариев. Core/full и механические suites не повторялись.
Ручной F5/Editor и оценка обновлённой стены/пресетов остаются открытыми;
финальный арт/баланс этим отзывом не приняты. Пользовательская main_menu.tscn
сохранена вне коммитов; push нет. Отчёт/PNG —
`test_reports/hazard-presets-path-20261008/`. Прежний HANDOFF —
[точный снимок](CODEX_HANDOFF.history-20261008-9.md).

## Перенос локального проекта на D — 2026-10-08

Рабочий каталог — `D:\Games\into-de-dung`, main с base
`4ca16abcbb7137235092229df504015104d45515`. Проверены Git/worktree/remote,
отсутствие alternates/commondir/локальных зависимостей, файлы проекта и настройки
Godot/Codex. Codex уже использовал новый путь; запись старого проекта в
Godot `projects.cfg` заменена на новый путь, исходный конфиг сохранён в отчёте.
Операционных ссылок на прежний checkout не найдено; исторические упоминания
не менялись. Инвентаризация оставшихся старых файлов, включая test_reports,
не нашла old-only; `.git`/`.godot` исключены. Старый каталог менялся вне этой
задачи во время проверки, поэтому инвентаризация не доказывает тождество всего
первоначального каталога. Агент ничего оттуда не удалял.
Свидетельства — `test_reports/hazard-presets-path-20261008/path-audit*`.
Актуальная инструкция запуска — [REPOSITORY_STATE](REPOSITORY_STATE.md).

## Шипы по всему тайлу и пауза при уроне — 2026-10-08

Base main `8e6bf07c846cf5ef9bbd7e2b65c55077e9a409b3`. По прямому поручению
пользователя плита растянута на ромб тайла с 16 шипами. Укол остаётся резким;
после публикации HP/числа шипы удерживаются 0.70 с и втягиваются за 0.10 с.
Прежний порядок втягивал шипы до числа урона. Теперь after публикуется атомарно,
а отдельная заключительная часть анимации удерживает позу перед следующим кадром.
Вхолостую шипы также анимируются. Механика/очередь/RNG/save не менялись.
Правила — [контракт](ENVIRONMENT_HAZARDS_V1.md); кодер менял только геометрию,
ведущий — порядок playback. Import/startup PASS; render hazards_ui36/0,
contact149/0, environment323/0; review APPROVE. Проверены интервалы на настоящем
кадре урона, совместный показ шипов/HP/числа, resize/skip/cancel/speed,
пустое срабатывание, неизменность packet/live/RNG/counters. PNG просмотрены.
Отчёт — `test_reports/spikes-visibility-20261008/`. Core/full не повторялись;
ручная приёмка вида/темпа, финальный арт и баланс остаются открытыми.
main_menu.tscn сохранена вне коммита, push нет. Прежний HANDOFF —
[точный снимок](CODEX_HANDOFF.history-20261008-8.md).

## Выдвижные шипы и кислота в первой комнате — 2026-10-08

Base main `9a78ea1885c3e5c6f3900ccc2674a832978e9b71`. Реализовано по прямому
поручению пользователя с уточнениями задержки/кислоты и размещением в первой
комнате Mage Deck. Правила и координаты — [контракт](ENVIRONMENT_HAZARDS_V1.md),
устройство — ARCHITECTURE, команды проверок — TESTING. Графика схематична;
шипы намеренно летальны, это не приёмка итогового арта или баланса.
Новые состояния входят в snapshot/worker и detached показ, старые схемы без
capability и persisted планы/profile1–4 сохранены. Покрытия/реакции не запускались.
Проверки: import/startup PASS; hazards97/0, acid50/0; core9440/0 с прежними
47 ObjectDB/18 resources при завершении. Status models35/0, snapshots64/0,
effects72/0, capture33/0, deck battle313/0, expedition512/0, playthrough155/0;
move forecast520/0, turn41/0, D5 state23/0/integration168/0,
collapse state22/0/phase67/0, push chain515/0/reactions124/0.
Render: hazards_ui23/0, foundation116/0, status62/0, environment323/0;
четыре PNG проверены. Независимое ревью после исправлений — APPROVE.
Проверки нашли и закрыли ошибку guard после предшествующей смерти, недостаточный
резерв событий летального укола, отсутствие root-запрета внутренних команд и
сравнение bool-версии схемы до проверки типа. Исправлены также тестовые обёртки.
Успешные Mage Deck journey используют допустимых ветеранов с магом и настоящие
бои/сохранения/награды; пассивное поражение остаётся на новичках. Это снимает
покрытие победы новичками, а не утверждает баланс комнаты с летальными ловушками.
Full не запускался; прежние138PASS/2FAIL — история, два отказа control/entangle
закрыты адресно прошлым этапом. Нового общего PASS нет. Ручная приёмка
ловушек/спрайтов, полный F5/редактор/HUD/финальный арт/баланс остаются открытыми.
Отчёт, границы прогонов/сравнение manifest и PNG —
`test_reports/retractable-hazards-acid-20261008/`. main_menu.tscn сохранена вне
коммита, push нет. Прежний HANDOFF — [точный снимок](CODEX_HANDOFF.history-20261008-7.md).

## Три изометрических пресета противника — 2026-10-08

Base main `3d7e9ca8f7a4e23868cc9235a0567d8fb21bcac8`. Пользователь сообщил
«Пока играется ок» и поручил произвольно подключить новые картинки врагам.
Это предварительный отзыв о прежнем состоянии. В сообщении три приложения;
все три использованы. Исходники RGB сохранены в assets/battle_units/sources,
встроенный image_gen подготовил прозрачные производные. Новые PNG, происхождение
и ограничения — assets/battle_units/README.md; правила показа — BATTLE_PRESENTATION_REWORK.
Сцена задаёт кадрирование/размер/фильтрацию, опубликованный ID — стабильный
вариант без RNG. Союзники прежние; механика/классы/save не менялись.
Foundation проверяет три разных рисунка в настоящем U14 opening, refresh,
detached playback, смерть, fallback без группы/при null-текстуре и snapshot/RNG.
Первый fallback-тест исправлен из-за порядка очистки fixture metadata;
интеграция исправила обрезание щита и скрытие пресетов при неполной группе.
Итог: import/startup PASS; headless foundation105/0; render foundation116/0,
status62/0, contact149/0, PNG opening/движения проверены; review APPROVE.
Full/core не повторялись; прежние control/entangle отказы закрыты адресно прошлым
этапом, нового общего PASS нет. Технический результат не означает приёмки новых
пресетов, всего Editor/F5/HUD, финального арта/анимаций или баланса.
Отчёт — `test_reports/enemy-iso-presets-20261008/`. main_menu.tscn сохранена
вне коммита; новых API-запросов PixelLab/Retro Diffusion нет.
Прежний HANDOFF — [точный снимок](CODEX_HANDOFF.history-20261008-6.md).

## Исправление сценариев осмотра control/entangle UI — 2026-10-08

Base main `7c8abd5880c15c7584ca5382ffa7fe75380b47a4`; пользователь поручил
разобрать два отказа в этом чате. Оба воспроизведены: control25/1, entangle21/1.
Тесты ошибочно ожидали осмотр от ЛКМ по врагу на поле; текущий контракт
TACTICAL_BATTLE задаёт атаку, а осмотр — кнопку врага в списке.
Оба runner используют настоящий клик этой кнопки с down/up в разных кадрах.
Прежние проверки текста сохранены; добавлены неизменность выбранного союзника,
snapshot/RNG/counters/receipt и обновление осмотра после истечения контроля.
Исправлена связанная устаревшая подсказка демо; игровая логика не менялась.
Headless: import/startup PASS, control33/0, entangle25/0. Render после правки
подсказки: import/startup PASS, control40/0, entangle28/0; PNG осмотра проверены.
Смежный click_attack152/0 проверен до правки только текста. Независимое ревью
совокупного diff: APPROVE. Команды/области — TESTING, отчёт и пути прогонов —
`test_reports/control-entangle-ui-20261008/`. Full/core не повторялись:
прежние138PASS/2FAIL остаются историческим результатом, оба отказа закрыты адресно.
Это не новый общий PASS и не приёмка F5/редактора/HUD/арта/баланса.
Пользовательская main_menu.tscn сохранена вне коммита; viewport baseline открыт.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261008-5.md).

## Пользовательская приёмка capture/live_valid — 2026-10-08

На main `7639d9d785d8c4cf8cad3a4c690844d4969245d3` пользователь подтвердил:
«По приемке ок» в ответ на предложенную оценку при обычном прохождении.
Ручная оценка последних срезов capture/live_valid принята; её ожидание закрыто.
Прежний worker-аудит остаётся предварительно ок. Этот отзыв не расширяет
приёмку полного маршрута/редактора, всего HUD, финального арта или баланса;
F5/колода/спрайты в общей области остаются предварительными.
Новых измерений нет: ограничения fixture/GPU и прежние результаты ниже сохранены,
в том числе full138PASS/2FAIL с обоими отказами на base, а не общий PASS.
Обновлены только документы; Godot и независимое ревью не повторялись.
Проверены diff, точность архива, ссылки, объём HANDOFF и сохранность пользовательской
main_menu.tscn. Отчёт — `test_reports/capture-live-valid-acceptance-20261008/`.
Новых оптимизаций/механик нет; следующий пакет — по отдельному поручению.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261008-4.md).

## Короткий Unit DTO для live_valid колоды — 2026-10-08

Base main `f4fa5180fe7720cc67c63d0e43e9cd80f25f8b9e`; реализация по «Давай».
UnitState проверяет компоненты/связи общим producer полного и короткого DTO;
MageDeckRules.live_valid получает свежие id/faction/vitals.is_alive. Частота
опроса руки, диагностика, raw-форматы/нормализация, queue/RNG/save неизменны;
кэша нет. Владение — ARCHITECTURE, опрос — BATTLE_EXECUTION_UI.
Два probe: idle live_valid median2.05–2.17→1.54–1.69ms, выигрыш0.48–0.51ms;
180 опросов/180 кадров прежние, вместо1080 полных Unit DTO — короткие.
Три production A/B: hover p95 20.58–20.67→19.68–20.08ms, AI total меньше,
но AI p95/пики не улучшились устойчиво. Общая плавность не доказана.
Полная parity всех6 controls/4 probes; fixture не F5/редактор/GPU.
Import/startup PASS; producer809/0 (schema1–8,128 сочетаний, malformed runtime,
freshness/изоляция), live capture41/0, render deck UI110/0/PNG; review APPROVE.
Первый targeted обнаружил лишний запрет producer и ошибку фикстуры живости;
оба исправлены, повтор и full проверяют фиксированный итог. Full с продолжением:
138PASS/2FAIL из140 уникальных меток; control25/1 и entangle21/1 повторены на base.
Это не общий PASS. Core9440/0 с прежними47ObjectDB/18resources.
Логи, manifests, полные parity, review/verification/completion и детали метода —
`test_reports/deck-live-valid-20261008/`. main_menu.tscn сохранена вне коммита.
Ручная оценка capture/live_valid остаётся открытой; новых механик нет.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261008-3.md).

## Передача локального board DTO в capture — 2026-10-08

Base main `b174552fde0d4c8c12d6a6c1ed4447065e1dafff`; пользователь разрешил
следующий срез оптимизации, прежнему worker-аудиту дал предварительное «пока ок».
Внешний capture принимает уже скопированную локальную доску без второй копии;
остальные ветви копируются, все проверки/нормализация прежние. Владение —
ARCHITECTURE; codecs/queue/RNG/save/правила/допуск не менялись.
Два probe: median capture11.57–11.77→10.92–11.27ms, выигрыш0.50–0.65ms.
Три control A/B: hover p95 20.37–20.76→20.12–20.40ms; устойчивое улучшение
max/ИИ/shield не доказано. Все6 controls и4 probes имеют полную parity
before/after/publications. Это fixture, не F5/редактор/GPU или ручная приёмка.
Import/startup PASS; live capture41/0, value copy12/0, deck313/0,
render presentation44/0/PNG; независимое APPROVE. Новый тест сначала отказал
из-за конфликтующей фикстуры общего ID определения; после её исправления PASS.
Full остановился на известном control_ui; оставшиеся14 наборов исполнены адресно:
138PASS/2FAIL из140 уникальных меток, включая import/startup. Control25/1 и
entangle21/1 точно воспроизведены на base; это не общий PASS. Core9440/0,
прежние47ObjectDB/18resources. Области, логи, полные hashes,
A/B, review/verification/completion — `test_reports/capture-preflight-20261008/`.
Пользовательская main_menu.tscn неизменна вне коммита. Команды — TESTING.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261008-2.md).

## Один аудит перед запуском worker — 2026-10-08

Base main `7d7777273d66e49e5b518afbe9ed43b910c6dc13`; пользователь поручил
продолжить оптимизацию. Раздельный probe выявил16 аудитов can_transfer на8
запусков ИИ. Start теперь объединяет полный аудит, before/capture и запуск;
sync-only и отказ запуска сохраняют показ без повторного допуска. Контракты —
ARCHITECTURE/BATTLE_EXECUTION_UI. Нет кэша допуска/изменения snapshot codecs.
За ход8 аудитов, суммарно CPU137→74ms. Два production control A/B:
AI8.03→7.95–7.98s, p95 24.0–24.6→21.6–23.0ms, >25ms21→19–20,
max33.9–38.1→32.8–33.0ms. Hover p95~20.5ms не улучшен.
Полные before/after/events/steps/RNG/counters/admission/publications всех
4 controls и2 probes совпали; это fixture, не F5/редактор или GPU-профиль.
Import/startup PASS; worker195/0, execution UI28/0, presentation44/0,
capture33/0, deck battle313/0; независимое ревью APPROVE. Проверен отказ ОС
при запуске потока и однократный sync fallback; full/core не повторялись.
Инструмент замера и команды — TESTING; метод/логи/manifests/parity/review/
verification — `test_reports/worker-preflight-20261008/`, baseline breakdown —
`test_reports/snapshot-preflight-20261008/`. Текущие render/headless логи —
`test_reports/demo-596de17dcdf8453f8bf7a37fe4f60fc0/`.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261008.md).

## Приёмка последнего улучшения плавности — 2026-10-08

На main `7d7777273d66e49e5b518afbe9ed43b910c6dc13` пользователь подтвердил:
«По приемке ок - давай дальше». Последний срез переиспользования поля/HUD
принят; прежнее ожидание его пользовательской оценки закрыто. Это не приёмка
полного маршрута/редактора, всего HUD, финального арта или баланса.
Технические замеры и ограничения прошлого этапа остаются в записи ниже;
этот отзыв не является новым прогоном тестов или измерением GPU.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261008.md).

## Переиспользование узлов боя — 2026-10-07

Base main `dfd08f619b59294fc6a80614ff0685598744b4b5`. Штатные опоры/стены
и runtime-строки HUD сохраняются между свежими публикациями; новый board/размер/
оболочка сбрасывают владение. Контракты — ARCHITECTURE/BATTLE_HUD_SCENES_V1.
Два production A/B: весь AI >25ms44–56→24–25, >50ms2–3→0, max55→34–43ms;
время8.50–8.56→8.04–8.09s, shield max71–72→46ms. CPU поле median6.07→2.64ms,
HUD1.06→0.21ms; создание визуальных корней5751→486, строк486→0 за ход.
Hover/capture не улучшались. Полные snapshots/events/steps/RNG/counters/
admission/ordered publications совпали. Fixture не закрывает F5/редактор.
Import/startup; targeted headless reuse26/0, HUD230/0, environment312/0;
21 адресный render suite PASS, launcher Python5/0, независимое APPROVE.
Ошибка отступа в первом import исправлена. В HUD-тесте смена session вынесена
перед setup прогноза для PNG; утверждения сохранены, финальный render повторён.
Full/core не повторялись, прежние failures/leaks не объявляются новым PASS.
Методика, исходники probes/AB, manifests, результаты/ограничения, review и
verification: `test_reports/battle-view-reuse-20261007/`.
Render: `test_reports/demo-4c4239089e5b49b39155b3e793a51683/`; окончательный HUD
и его исходники указаны в verification.json. Пользовательская main_menu.tscn
сохранена вне коммита; без push. Остаток — F5/темп и prepare/capture/preflight.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007-9.md).

## Адресное улучшение плавности — 2026-10-07

Base main `b13e41059555bec20772b74a60f5b12a7ec36422`. Общий аудит руки
разделён внутри синхронного refresh без persistent/revision-кэша; сохранён
PackedScene строки HUD; технический after уступает рендеру перед следующим.
Поведение — MAGE_DECK_V1/BATTLE_PRESENTATION_V1/BATTLE_HUD_SCENES_V1.
Два финальных production A/B: hover p95 27–28→20.2ms, >25ms29–36/180→0;
весь AI max312–356→53–66ms, >50ms14–15→2–3. Но >25ms25→41–56,
показ +0.7–0.8s; полное устранение рваности/приёмка F5 не заявлены.
Полные before/after/events/steps/RNG/counters/admission/publications совпали.
Import/startup, headless battle_presentation41/0, mage_deck_ui93/0,
move_forecast520/0;20 адресных render suites PASS. Первый UI-прогон выявил
типизацию пустого словаря (исправлена); тест обвала переведён на ожидание
начала клипа после технической границы, его прежние утверждения сохранены.
Независимое ревью конечного runtime и адаптации теста — APPROVE.
Отчёт/таблицы/CPU probes/manifests/логи/review: `test_reports/battle-smoothness-fix-20261007/`.
Render: `test_reports/demo-92d92b16093741b492ec8ce3218eb596/` (до остановки
на старом ожидании обвала), `test_reports/demo-29d9445acca547eb84f8add63cd60e7f/`
(исправленный обвал и оставшиеся suites). Это fixture/PNG, не F5/редактор.
Full/core не повторялись; исторические failures/leaks не объявляются PASS.
Пользовательская main_menu.tscn сохранена вне коммита; без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007-8.md).

## Приёмка Щитоносца и диагностика плавности — 2026-10-07

Base main `8ad3ef8c62cde7630c740c2787db48f9c2811188`. Пользователь принял класс:
«По приемке ок»; отдельно отметил общую рваность боя. Приёмка — SHIELDBEARER_V1;
финальный арт/баланс и прочие открытые границы не закрываются. Runtime не менялся.
Изолированный production HeroHubBattleView/catalog2/deck с обычным _process:
import и два render запуска exit0, без ошибок; --screen0. Idle p95~17ms,
при циклическом hover p95~27.3ms, 34/180 и29/180 кадров >25ms.
Во втором запуске действие щита max98.5ms; окно end-turn/AI max304.5ms.
Это воспроизведение неровных кадров, не установленная причина или A/B регрессия.
Старый profile_smoothness отключает _process и не проверяет обычный idle.
Следующий рекомендуемый срез — профилирование prepare/capture/apply/refresh/
presentation и адресное исправление. Новые механизмы не начинались.
Методика, ограничения, runner/manifest/логи: `test_reports/battle-smoothness-20261007/`.
Full/core не повторялись; прежний full137PASS/2FAIL не объявляется общим PASS.
Проверки документации: diff, точный архив, ссылки/размер HANDOFF. Независимый
scout изучил владельцев; отдельное ревью runtime не проводилось, код не менялся.
Пользовательская main_menu.tscn вне коммита; без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007-7.md).

## Щитоносец V1 — реализация 2026-10-07

Base main `3cd3e757088aeb189eeef2c46c9a3aef6ba2db3c`. Поручение пользователя
«Все да, только откат сделай 1, и поехали». Контракт — SHIELDBEARER_V1;
новый profile5/catalog2 заменяет warrior Щитоносцем, старые профили остаются v1.
Пассивный Оппортунист/bonus, RaiseShields90%/1main/CD1, preview/live/queue,
снимки и UI подключены. Общая автостойка/случайный набор героя не реализованы.

Import/адресные/core9440/0 PASS, Python launcher5/0; ревью APPROVE.
Full остановился на control_ui25/1; в оставшемся расписании entangle_ui21/1.
Оба отказа осмотра после Escape воспроизведены из git archive исходного HEAD;
старые тесты не ослаблялись. Полный набор не объявляется PASS; остаток расписания
проверен отдельными targeted запусками, точные результаты — отчёт этапа.
Core сохраняет47ObjectDB/18resources exit diagnostics. Затронутый render PASS;
production UI нового класса22/0, PNG просмотрены, --screen0. После full snapshot
изменялись лишь четыре UI-файла, покрытые адресными повторными проверками.
Исправлены подпись оружия, visual override старого спрайта и показ эффекта щита.
Пользовательский F5 нового класса, финальный арт/баланс и общий viewport остаются открыты.
Артефакты: `test_reports/shieldbearer-v1-20261007/`.
main_menu.tscn сохранена вне коммита; без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007-6.md).

## Щитоносец и первая атака — 2026-10-07

Base main `08535f757d021bdd62a30eb5e472029bdd9c3aa6`. U в DESIGN_DIRECTION §3.1:
Щитоносец заменяет Защитника, получает пассивку Оппортунист и фиксированную
активку «Поднять щиты» (90% урона первой атаки, включая удар/заклинание).
Самостоятельный урон среды/тиков не расходует щит; Прикрытие остаётся
неназначенной активкой. Точный триггер/оплата пассивки, цена/срок/откат и границы
активки открыты. Обновлены указатели H1, K10 и обычной стойки; runtime прежний.
Только документы: diff --check PASS; Godot/full/core не запускались.
Независимое ревью записи концепции — APPROVE, не ревью реализации.
Артефакты: `test_reports/shieldbearer-concept-20261007/`.
main_menu.tscn сохранена вне коммита; без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007-5.md).

## Классовая и врождённая пассивки — 2026-10-07

Base main `f7054ab93ac7da48704c25965cb2d8e1b5a84ef1`. Новое U в DESIGN_DIRECTION
§3.1 заменяет две случайные пассивки фиксированной классовой и одной случайной
врождённой из плюсов/компромиссов. Старая матрица пар снята, дубли запрещены.
Оппортунист оставлен примером; переход от его ручного режима к пассивному
триггеру требует отдельного контракта. Активные слоты и A автостойки прежние.
Код не менялся. Diff --check PASS; Godot/full/core не запускались.
Независимый анализ концепции — не ревью реализации; артефакты:
`test_reports/class-passive-concept-20261007/`. main_menu.tscn сохранена, без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007-4.md).

## Набор героя и автоматическая защита — 2026-10-07

Base main `3760cf4c06ed1221d6b83626a29183611ada0bbe`. Пользователь повторно
подтвердил фиксированную + случайную активки, две пассивки и атаку.
По переданному усмотрению ведущий выбрал автоматическую обычную защиту
вместо ручной кнопки: A и границы записаны в DESIGN_DIRECTION §3.1.
ACTION_PANEL_GUARD отделяет целевую концепцию от прежней реализации.
Scout сверил код стойки/границ хода, reviewer разобрал концептуальные риски;
это не ревью реализации. Только документы, diff --check PASS;
Godot/full/core не запускались. Артефакты: `test_reports/auto-guard-concept-20261007/`.
main_menu.tscn сохранена вне коммита, без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007-3.md).

## Варианты действий отряда — 2026-10-07

Base main `0930c7968ea358ab57c9b8a9d94dae9df75b93ed`. В DESIGN_DIRECTION §3.1
уточнены масштаб ориентира ~10, случайный источник отхода и запрет одинаковых
пассивок. Неоднозначный ответ о двух случайных активках и пропуск фиксированных
в примере подсчёта оставлены Q; карточный контракт и код не менялись.
Текстовый diff --check PASS, Godot/full/core не запускались.
Свидетельства — `test_reports/squad-options-20261007/`; пользовательская
main_menu.tscn вне коммита, без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007-2.md).

## Набор героя и случайный найм — 2026-10-07

Base main `f4676dd70a9be10a4827c53bafb7015432e0d93e`. Ответы пользователя
закреплены как U в [DESIGN_DIRECTION §3.1](DESIGN_DIRECTION.md#31-классы-и-индивидуальность--выбор-2026-09-27),
предложения и открытые вопросы отделены. H1 явно сохраняет текущую реализацию;
код, генератор и сохранения не менялись. Предварительный отзыв на спрайты
и пожелание изометрии записаны в BATTLE_PRESENTATION_REWORK.
Только текстовые правки: diff --check PASS; Godot/full/core не запускались.
Свидетельства — `test_reports/hero-generation-concept-20261007/`.
Пользовательская main_menu.tscn сохранена вне коммита; без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261007.md).

## Пробные спрайты воинов в бою — 2026-10-06

Base main `fcc6c98bdc8103d6a098915e7cbc354f90db53ce`. Пользователь назначил
PixelLab вражеским воинам, Retro Diffusion — союзным. Исходники в
`assets/battle_units/`; область назначения и статичный показ —
[контракт](BATTLE_PRESENTATION_REWORK.md). Игровые классы/save/RNG прежние.
Import/startup PASS; адресный render foundation97/0, contact149/0, status62/0,
28.11s, 3 PNG осмотрены. Независимое ревью APPROVE; прежняя буква имени
остаётся поверх рисунка (неблокирующее замечание). Full/core не повторялись;
ручной F5 и финальный арт не приняты. Прогон `demo-4189beec05d64ed68359c39dfa5bb7d6`,
отчёты `test_reports/warrior-sprite-integration-20261006/`.
Пользовательские изменения main_menu.tscn сохранены вне коммита, без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261006-4.md).

## Сравнение воина PixelLab / Retro Diffusion — 2026-10-06

Base main `9a552c5af5d1fed8e7ac98f0e4c70426bc5cf641`. По поручению пользователя
созданы два пробных спрайта по общему описанию: PixelLab Pixflux / RD Pro default.
По одной генерации; исходники 64×64, прозрачность проверена, оба PNG и общий
лист 6× осмотрены. Usage: 1 generation подписки / $0.18. Запросы и результаты —
путь в [GRAPHICS_WORKFLOW](GRAPHICS_WORKFLOW.md); свидетельства —
`test_reports/warrior-provider-comparison-20261006/`. Стиль не принят,
интеграции в игру нет; Godot/full/core не запускались, документы проверены diff.
Ключи DPAPI вне Git; пользовательская правка main_menu.tscn сохранена.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261006-3.md).

## Предварительная приёмка тестового запуска — 2026-10-06

На main `7fa067275cee3302dc9251e6610e0ab4d14162da` пользователь сообщил:
«По приемке пока ок». Текущий тестовый запуск предварительно принят.
Это не подтверждает отдельно полный маршрут, редактор, весь HUD или финальный
арт/баланс. Нового поручения на реализацию нет. Изменены только документы;
Godot не запускался. Предыдущая передача — [точный снимок](CODEX_HANDOFF.history-20261006-2.md).

## Временный профиль для F5 — 2026-10-06

Base main `3c4446fbcf838526672e90893da10a82443c141b`. По просьбе пользователя
меню по умолчанию запускает чистый тестовый профиль и удаляет его при выходе.
Прежнее сохранение не изменяется; opt-out продолжает его. Жизненный цикл и
оговорка принудительной остановки — [REPOSITORY_STATE](REPOSITORY_STATE.md).
Import/startup PASS; адресный render authoring/lifecycle306/0 и legacy U14 UI53/0;
Python5/0, 24.59s Godot-прогон, 2 PNG осмотрены. Независимое ревью APPROVE.
Full/core не повторялись; ручной Editor/F5 и финальный арт/баланс открыты.
Артефакты — `test_reports/temporary-profile-20261006/`;
пользовательские UID/unique_id/offsets main_menu.tscn вне коммита, без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261006.md).

## Старт похода, атака кликом и область проверок — 2026-10-05

Base main `e09fb99e11ef983de0b8cae1f2e6ebb0faeeecc1`. Поручение пользователя:
одна стартовая комната со всеми существующими опасностями и типами врагов,
обычная атака кликом с подходом, короткий ПКМ отменяет действие, drag сохраняет.
[EXPEDITION_U14](EXPEDITION_U14.md), [TACTICAL_BATTLE](TACTICAL_BATTLE.md):
новые plan3/content2 и буквальная совместимость plan1/2, прежние команды и RNG.
[TESTING](TESTING.md): `--only`, `--list-checks`, timing и выбор объёма по риску;
full/render не запускаются автоматически для локальных изменений.
[GRAPHICS_WORKFLOW](GRAPHICS_WORKFLOW.md): выбран PixelLab, ключ DPAPI вне Git.

Import/startup PASS; 16 адресных headless и 3 render сценария PASS; Python5/0.
Click152/0, сквозной поход156/0; камера78/85, deck UI87/101. Полные suites не повторялись.
Ревью APPROVE после исправления безопасного обхода; последние текстовые подсказки
проверены ведущим (повтор reviewer — model capacity) и отдельным camera render85/0.
5 итоговых PNG осмотрены, 18 сохранены; ручной Editor/F5 и арт/баланс открыты.
Свидетельства, source manifests, измерения — `test_reports/playthrough-input-20261005/`.
Пользовательская main_menu.tscn вне коммитов; без push. HEAD/status — completion/ответ.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261005.md).

## Редактируемый боевой HUD — 2026-10-04

Base main `94b4ec51a924ead9add48880c66cc78a91c8d56a`, поручение «Приступай».
[BATTLE_HUD_SCENES_V1](BATTLE_HUD_SCENES_V1.md): постоянные сцены основного боя/H1,
панели/рука, ход/показ, прогноз/осмотр и диагностика; overrides/identity сохраняются.
При визуальной проверке исправлены привязки и слой диагностики. Core/queue/RNG/save прежние.
Import PASS; full/render по133 PASS, core9440/0 с прежними exit diagnostics.
Authoring209/213; H1 UI31/35, U14 UI46/53, deck UI91/102 (headless/render).
Независимое ревью APPROVE с повторным просмотром исправлений; 7 итоговых PNG осмотрены.
Свидетельства/manifests — `test_reports/battle-hud-scenes-20261004/`.
Ручная проверка редактора/целого F5, финальный арт/баланс открыты.
Пользовательская правка main_menu.tscn сохранена вне коммита пакета. Без push.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261004-8.md).
Финальный HEAD/status — completion и ответ.

## Редактируемые сцены меню и хаба — 2026-10-04

Base main `084516331de3116d6b814844e7ad8b39f9713746`, поручение «Приступай».
[HUB_SCENES_V1](HUB_SCENES_V1.md): меню, база/колода, походные услуги/костёр,
награды и итоги перенесены в Godot .tscn; постоянные страницы сохраняют настройки,
повторяющиеся записи используют сцены-шаблоны, обработчики кнопок не копятся.
Core/бой/сохранения/RNG/queue/preview/frozen не изменены.
Import PASS; full/render по132 PASS, core9440/0 с прежними exit diagnostics.
Authoring272/0; H1 UI31/35, U14 UI46/53, deck UI87/98 (headless/render).
Независимое ревью APPROVE; 12 ключевых PNG осмотрены, 22 сохранены.
Свидетельства и manifests — `test_reports/ui-scenes-20261004/`.
Пользователь предварительно принял прежнюю колоду: «по приемке пока ок».
Новая разметка/редактор требуют ручной проверки; финальный арт/баланс открыты.
Боевой HUD — отдельный следующий пакет, автоматически не начат.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261004-7.md).
Без push; финальный HEAD/status — completion и ответ.

## Реализация Mage Deck V1 — 2026-10-04

Base main `e2a254749add81dadfce7a3676c1c6b3605cdc64`, поручение «Вперед».
[MAGE_DECK_V1](MAGE_DECK_V1.md): связный путь база/рука/награда/костёр/итог,
все12 карт, versioned profile/run/runtime, legacy H1/U14 dispatch,
atomic save/retry, отдельные RNG, сквозной UI и точный runtime snapshot.
Дисковый checkpoint по-прежнему начало боя; новых школ/кузни/экипировки нет.
Независимые journey/core ревью APPROVE; core замечания о владельце усиления
и подмене ordinary binding исправлены, смерть очищает бафф до dispatch.
Import PASS; full/render по131 PASS, core9440/0 с прежними exit diagnostics.
Targeted боевой runner313/0, остальные проверки и области свидетельств —
`test_reports/mage-deck-v1-20261004/verification.md`; review/completion/PNG рядом.
Ручная приёмка всего пути и баланс открыты, исторический R14 PASS не подменяет их.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261004-6.md).
Без push; финальный HEAD/status — completion и ответ.

## Технический контракт колоды — 2026-10-04

Base main `d2c70d19521a3a9ac2820e351682cae837edea85`.
[MAGE_DECK_V1](MAGE_DECK_V1.md) закрепляет будущие codec/ID/владельцев,
совместимость H1/U14, барьеры записи/retry, руку/эффект и связный UI-путь.
Пользователь выбрал дефолт базы и выдачу трёх разных типов: U-D13/D14 у
владельца DESIGN_DIRECTION §6.3. Код не поручен и не изменён.
Адресная сверка scout и независимое ревью относятся к контракту, не реализации.
Документальные проверки PASS / ревью контракта APPROVE —
`test_reports/mage-deck-contract-20261004/`;
Godot не запускался. Прежняя передача —
[точный снимок](CODEX_HANDOFF.history-20261004-5.md). Без push.

## Каталог колоды и граница совместимости — 2026-10-04

Base main `2be09a457130c3f753d336b286d0b8e4d3a2343f`.
Приняты весь набор заклинаний + U-D3, одно лечение за 1 (12 типов),
переработка только находок по 10 и финальная карта/отказ вместо 10 эссенции.
Владелец U/A — DESIGN_DIRECTION §6.3; там же будущий маршрут завершения
legacy H1/U14 до включения колоды. Режим правил ещё не реализован.
Код не менялся; Godot не запускался. Diff/ссылки/объём/точный архив/frozen PASS.
Read-only scout сверил каталог и сохранения; ревью кода не проводилось.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261004-4.md).
Отчёт: `test_reports/mage-deck-catalog-20261004/`; без push.

## Согласование границы колоды и исходов открытия — 2026-10-04

Base main `c0710c4c8c7f6424967c712c16991aa75445e616`.
Пользователь принял D4–D9 и исправил D7: потеря артефакта при поражении
не открывает тип для создания в кузне. Итоговый U — DESIGN_DIRECTION §6.3.
Реализация не поручена; точный каталог/цены и совместимость предстоит описать.
Только документы; diff/ссылки/объём/архив/frozen проверены, Godot не запускался.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261004-3.md).
Отчёт дополнен в `test_reports/mage-deck-boundary-20261004/`; без push.

## Граница первого пакета колоды — 2026-10-04

Base main `ae2290f40b45fee9cc16be7899fbb1a380859f2c`, чистый старт.
В DESIGN_DIRECTION §6.3 добавлена P-граница связного пути подготовки/боя/
наград/костра/итога и вопросы D4–D9; ответов и поручения реализации ещё нет.
Read-only scout сверил владельцев H1/U14, маны/команды мага и snapshots.
Код/текущие контракты не менялись; Godot и ревью кода не запускались.
Статические проверки: diff, ссылки, объём, точный архив, сохранность frozen.
Прежняя передача — [точный снимок](CODEX_HANDOFF.history-20261004-2.md).
Отчёт: `test_reports/mage-deck-boundary-20261004/`; push не выполнялся.

## Новый дизайн экипировки и колоды; сверка R14 — 2026-10-04

Base main `4bbde3de1dafed3ef1027ce84b64b6ed757d5ff2`, чистый старт, без push.
Приняты ответы пользователя 1–12 и три уточнения; владелец нового U/Q/P —
[DESIGN_DIRECTION §6.3](DESIGN_DIRECTION.md#equipment-mage-deck-20261004).
Контракты действующего кода отмечены как прежняя реализация, не новая колода.
Два read-only scout уточнили охват R14, владельцев вещей/снимков и первичный код Duelyst.
Статическая сверка не выявила конкретной отсутствующей функции строки R14;
заряды публикуются из item_used/runtime, а не ActionPresentationState.
Наличие специализированных тестов не выдаётся за свежий PASS; код не менялся.
Проверки этапа: diff, точность архива, ссылки/объём/сохранность frozen.
Godot и независимое ревью кода не запускались: этап только документационный.
Прежняя передача сохранена [точно](CODEX_HANDOFF.history-20261004.md).
Отчёт: `test_reports/equipment-mage-deck-design-20261004/`.

## Приёмка реализованного пакета R14 — 2026-10-03

Base main `b0032aa2b1f1a4a8d22acb85849fa4fdf2ad093d`, чистый старт.
Пользователь принял пакет («по приёмке ок»); статус обновлён у владельцев.
Прежняя передача сохранена [точно](CODEX_HANDOFF.history-20261003-9.md).
Полнота R14 требует адресной сверки с каталогом; перечень остатка не задан.
R16/R17 остаются предложением. Только документы: diff, архив, ссылки и размер;
Godot/ревью повторно не запускались. Отчёт — `test_reports/r14-acceptance-20261003/`.

## Поддержка верховного мага и показ R14 — 2026-10-03

Base main `17302bff52bf02beb1b05ca2a96cd3b017957782`; чистый старт, без push.
Прежняя передача сохранена [точно](CODEX_HANDOFF.history-20261003-8.md).
По поручению пользователя призыв/поднятие верховного мага перенесены в зону
любых союзников без владельца/лимита; прежний вариант с владельцем сохранён.
Добавлены щит и его кнопка, показ флакона/печати/появления/поднятия.
Правила — [MAGE_SUPPORT_R14](MAGE_SUPPORT_R14.md), показ — BATTLE_PRESENTATION_REWORK.
Щит поглощает любой числовой урон, включая тики/среду; очередь сохраняет полный
prefix в предельных сочетаниях щита, брони и смерти. Боевой envelope9/armor2
сохраняет новые значения, readers1–8 и D4-save остаются прежними.
Import и адресные тесты PASS: mage133/0, щит72/0, цепь515/0;
F5→хаб→бой, 12 кнопок/стрелки и применение щита39/0. Независимые ревью APPROVE.
Full/render по125 PASS, core9440/0; исходники совпали с manifests,
прежние exit diagnostics совпали с action-hud-20261002; логи не полностью чистые.
Итоговые full/render, PNG, manifests и сверка diagnostics —
`test_reports/r14-supreme-20261003/validation.json`, review.md, completion.json.
Тестовый доступ/листание прошлого этапа предварительно приняты; общий просмотр
нового пакета и полный R14 открыты. R16/R17 автоматически не начинались.

## Клики панели мага — 2026-10-03

Base main `197131389367e6401a062742c55f89880c1c8c47`; чистый старт.
Все кнопки выглядели активными, но кадровый hide/show сбрасывал нажатие
до отпускания мыши. Refresh теперь сохраняет конечную видимость кнопки;
настоящая смена страницы/каталога продолжает скрывать нужные кнопки.
Боевые правила и данные не менялись. Владелец — BATTLE_PRESENTATION_REWORK,
устройство — ARCHITECTURE, постоянный регресс — test_mage_ui с работающим
`_process` и mouse down/up в разных кадрах. Старый тест посылал их в одном кадре.
Import PASS, mage UI35/0, pager16/0. Реальный F5→хаб→бой и удержание кликов
всех11 заклинаний/стрелок —34/0, два PNG осмотрены, независимое ревью APPROVE.
Full/render — по123 PASS, core9440/0. Исходники сверены с manifests/review,
архив точный, ссылки/размеры проверены. Legacy exit diagnostics совпали с
action-hud-20261002; логи не полностью чистые. Сверка — validation.json отчёта
`test_reports/mage-availability-20261003/`; там же review.md и completion.json.
Приёмка тестового доступа и полный R14 открыты. Прежняя передача —
[точный архив](CODEX_HANDOFF.history-20261003-7.md).

## Тестовые заклинания R14 и страницы мага — 2026-10-03

Base main `7c0127d00a0ccbd335e0c2771aaf002b8bbc386e`; чистый старт.
Пользователь поручил тестовые заклинания и листание панели, затем выбрал
вариант за 1 ману без main/предметов героя. Реализованы mage.test_heal/summon/raise,
связь помощника с выбранным союзником и две страницы 8+3. Владельцы правил —
BATTLE_PRESENTATION_REWORK, раздел тестовых действий R14, и ARCHITECTURE.
Старые K18/предметы/поднятие сохранены; новые definitions/source ID необязательны,
схемы/save не мигрировали. Проверка создания помощника допускает прежний schema8.
Import PASS; адресно headless107/0, render108/0, pager16/0; отдельная UI QA48/0,
осмотрены 3 PNG. Независимое ревью APPROVE после исправления заголовка отказа
и ложного кольца цели в cast-only prefix; добавлены постоянные регрессии.
Full/render — по123 PASS, core9440/0; все runtime/review хеши сверены.
Legacy exit diagnostics точно совпали с action-hud-20261002; логи не полностью
чистые. Инициатива исключена, viewport baseline открыт. Сверка — validation.json отчёта
`test_reports/mage-r14-tests-20261003/`; также review.md и completion.json.
Первый полный результат заменён свежим после последних исправлений показа.
Полный R14 и пользовательская приёмка тестовых заклинаний остаются открытыми.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261003-6.md).

## Приёмка наскока и R12/R13 — 2026-10-03

Base main `0a513fb7bf523d1f73dcb40561cee0d3e8a88f50`; чистый старт.
Пользователь: «по приемке ок, что дальше». Приёмка наскока R02 и реализованного
показа R12/R13 записана в BATTLE_PRESENTATION_REWORK; полный R11 и финал
представления/арта/баланса остаются открыты. Рекомендован R14, затем R16/R17;
реализация следующего пакета не поручена.
Только документация: diff, точность архива, ссылки и размеры проверены;
Godot и независимое ревью не запускались. Отчёт —
`test_reports/pounce-environment-acceptance-20261003/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261003-5.md).

## Вариант атаки: наскок разбойника — 2026-10-03

Base main `3fca15cea5137fcf369fee3fd83bb44048801a05`; чистый старт.
По поручению пользователя добавлен второй вариант ближней атаки R02 — наскок
для класса rogue из H1/F5. Базовый выпад и дальний выстрел сохранены.
Владелец поведения — BATTLE_PRESENTATION_REWORK, раздел ближнего контакта;
класс копируется при безопасном refresh, playback не читает живой session.
Механики, receipt/кадры, очередь, RNG и save не менялись.
Import PASS; адресно headless171/0, render174/0; осмотрены 3 промежуточных PNG.
Full/render — по121 проверке launcher PASS; core9440/0; независимое ревью APPROVE.
Все 7 хешей ревью и 784 исходника/ассета каждого полного прогона сверены.
Legacy exit diagnostics full/render точно совпали с action-hud-20261002;
логи не полностью чистые. Инициатива исключена, viewport baseline открыт.
Отчёт — `test_reports/rogue-pounce-20261003/validation.json`, `review.md`,
`completion.json`, `screenshots/`. Diff, ссылки, размеры и архив проверены.
Пользовательская приёмка наскока и R12/R13 открыта; далее общий просмотр боя.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261003-4.md).

## Падение, тела и окружение R12/R13 — 2026-10-03

Base main `0b1291557e08495f868d300ea1896286ec62dc83`; чистый старт.
По «Продолжаем» реализован согласованный показ падения/смерти/тел, трещин
обвала и акцентов существующих опасностей. Необходимый стык R11 допускает
подтверждённый moved+died в общие часы цепи; полный R11 остаётся открыт.
Владелец поведения — BATTLE_PRESENTATION_REWORK, раздел R12/R13;
команды, очередь, RNG, сохранения и последствия не менялись.
Import PASS; адресно headless312/0, render323/0; осмотрены 11 промежуточных PNG.
Full/render — по120 проверок launcher PASS; core9440/0. Независимое ревью
APPROVE после исправления задержки терминального падения за возвратом соседа.
Все 16 хешей ревью и 782 исходника/ассета из каждого полного прогона сверены.
Legacy exit diagnostics в full/render точно совпадают с action-hud-20261002;
логи не полностью чистые. Инициатива исключена, viewport baseline остаётся открыт.
Отчёт — `test_reports/r12-r13-20261003/validation.json`, `review.md`,
`completion.json`, `screenshots/`. Прерванный full до исправления заменён свежим.
Diff, ссылки, размеры и точность архива проверены; пользовательская приёмка
нового показа открыта. Далее один связный просмотр; R14/R16/R17 не начинались.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261003-3.md).

## Согласование показа R12/R13 — 2026-10-03

Base main `977faa52a8ec757b21479d62d666421c6c132a1f`; чистый старт.
Решения о падении, силуэте тела, обвале без постоянной надписи и опасностях
записаны в BATTLE_PRESENTATION_REWORK, раздел R12/R13. Реализация не поручена.
Только документация: diff, точность архива, ссылки и размеры проверены;
Godot и независимое ревью не запускались. Отчёт —
`test_reports/r12-r13-design-20261003/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261003-2.md).

## Предварительная приёмка текущего образца — 2026-10-03

Base main `b193d1ba2ef78f962ad3e08a0def4c7dd1d07815`; чистый старт.
Пользователь: «ПО приемке - пусть пока так, что у нас дальше».
Предварительная приёмка нового боя/R10/HUD с пробным грунтом записана
в BATTLE_PRESENTATION_REWORK; финал представления/арта/баланса остаётся открыт.
Рекомендован пакет R12/R13 со стыками R11; реализации не поручено.
Только документация: diff, точность архива, ссылки и размеры проверены;
Godot и независимое ревью не запускались. Отчёт —
`test_reports/presentation-acceptance-20261003/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261003.md).

## Пробный грунтовый PNG — 2026-10-02

Base main `cfe523289de3b78829f89c08e912039a6f830783`. Пользователь поручил
подключить выбранный рисунок к тайлам. PNG сохранён без изменения, верх
FLOOR/PLATFORM вне пустоты подгоняется AtlasTexture к128×64. Боковины прежней
геометрии получили оттенок грунта; стены/пустота/fallback сохранены.
Поведение и приёмка — BATTLE_PRESENTATION_REWORK, устройство — ARCHITECTURE.
Отчёт/исходники/PNG — `test_reports/ground-tile-20261002/`.
Import PASS; headless foundation61/0, camera10/0; render foundation70/0,
panels81/0, camera78/0, status62/0, reactions427/0, presentation38/0; APPROVE.
Diagnostics нет. Полный full/render/core не перезапускался: срез только показа.
Кадры main/H1/поднятой площадки/стены проверены ведущим, пользовательская
приёмка остаётся открытой; далее один общий просмотр нового боя.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261002-7.md).

## Сверка активной документации — 2026-10-02

Base main `cbe86360dcd7b361f9132b88317c06379fe8e686`. Уточнены текущие ссылки
на оплату реакций, codec, четыре слота main/H1 и F5 через меню/хаб.
Убраны повторные правила из обзорного дизайна; владельцы контрактов сохранены.
Статус безопасного отхода U11 исправлен на реализованный K14. Архивы/frozen
не переписывались; датированные сведения старых проверок не выдаются за новые.
Ссылки 49 активных документов, стартовые размеры и diff проверены; код неизменен,
Godot не перезапускался. Отчёт — `test_reports/doc-cleanup-20261002/`.
Следующий шаг/приёмка R10/HUD прежние: один общий просмотр нового боя.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261002-6.md).

## Дополнительное действие и боковой HUD — 2026-10-02

Base main `ad55cc1960d026e57707616e8b26f9413f9f4c07`; пользователь прямо поручил
объединить bonus/реакцию после запроса боковых счётчиков. Новые бои оплачивают
каждую реакцию дополнительным действием; цена стойки остаётся 1 main.
О/Д вынесены слева от фигуры, справа режим без отдельного круга запаса.
Поведение/совместимость — [REACTION_BONUS_ACTIONS](REACTION_BONUS_ACTIONS.md).
Schema5 без reaction_left; legacy1–4 сохраняют точное чтение/прежнюю оплату.
Отчёт, ревью, манифесты и PNG — `test_reports/action-hud-20261002/`.
Адресные reaction_bonus99/0 и прежние K10/K12/worker/preview/R10 проверки PASS.
Независимое APPROVE после исправления refill без перков и уточнения подсказок;
повторное APPROVE скрытию пустой рамки. Полные результаты — final-validation.json.
Godot4.7.2: full119/render119 PASS, core9440/0. После их копий изменено только
условие скрытия пустой рамки; финальные render R10:427/0 и status:62/0 PASS.
Исходники сверены; teardown diagnostics прежние, новых нет.
Пользовательский общий просмотр нового боя/R10/HUD остаётся открытым.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261002-5.md).

## Стойки и реакции — R10, 2026-10-02

Base main `5a756ec4716aa174235d6b167ce4b3293e446919`, чистый старт, без push.
Показ стойки/режима/общего заряда, связи Прикрытия и причин реакционных ударов;
поведение и открытая пользовательская оценка — BATTLE_PRESENTATION_REWORK R10.
Расширен value-only DTO показа; команды/очередь/события/RNG/save прежние.
Отчёт, ревью, финальные исходники и PNG — `test_reports/reactions-r10-20261002/`.
Godot4.7.2: full118 PASS, render118 PASS, core9440/0. После этих копий изменены
только положение индикатора по замечанию ревью и адресные R10 тесты;
финальные headless395/0, render427/0, status-render47/0, повторное APPROVE.
Состав проверенных исходников — final-validation.json/review-final-manifest.json.
Teardown diagnostics сверены с R07 и совпали; новых в R10 нет. Инициатива
вне full/render. Capture cost не измерен; технические PASS не означают приёмку.
Следующий шаг — один общий просмотр R10, без запуска остального каталога.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261002-4.md).

## Предварительная приёмка R07 — 2026-10-02

Пользователь: «Да пока устраивает» после пояснения показа огня/лечения и границы
публикации HUD. Текущий схематичный R07 предварительно принят; владелец статуса —
BATTLE_PRESENTATION_REWORK R07. Окончательная приёмка представления/арта/баланса
остаётся открытой. Следующий пакет не выбран и не запускался.
Только документация поверх `f9d4a0e3376a22e62404b4a8b7d68d7b8a9a37d2`:
diff/точность архива/ссылки/объём проверены; Godot повторно не запускался.
Отчёт — `test_reports/mage-r07-acceptance-20261002/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261002-3.md).

## Внешний маг — R07, 2026-10-02

Base main `3fff17498ff976c6a10f3b94a545b72d09802abf`, чистый старт, без push.
Существующие огонь/лечение K18 получили внешний источник без фигуры, доставку,
контакт/лечебный импульс и атомарную публикацию HP/маны/отката. Параметры и
границы — BATTLE_PRESENTATION_REWORK R07; устройство — ARCHITECTURE.
Core/очередь/события/RNG/DTO/save не менялись. Preview/live проверяются целиком;
отказы, FAULTED prefix, камера/resize, ×3/skip/reset/exit покрыты адресным runner.
Отчёты, проверки, ревью и PNG — `test_reports/mage-r07-20261002/`.
Godot4.7.2: full117 PASS до узкой правки по ревью; финальный render117 PASS,
R07 headless259/0 и render292/0, core9440/0; APPROVE. Диагностика совпала с прошлым
этапом. Изменение после full (одна строка допуска контакта и тесты) и точный
финальный manifest — final-validation/source-handoff-audit; SHA — completion.
Пользовательская оценка R07 открыта; следующий шаг —
единый просмотр огня/лечения в общем бою/H1. Остальной каталог не запускался.
Полный R11, выбор при busy и окончательная приёмка представления остаются открытыми.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261002-2.md).

## Запас равновесия — 2026-10-02

Base main `ab52f05c9cfb1198dcccf0b9a7643127fa6f1b0d`, чистый старт, без push.
После оценки восстановления/карточки «в целом ок» пользователь поручил обратный
показ шкалы. Полоса, осмотр, компактный/подробный прогноз и подписи показывают
оставшийся запас; runtime, события, очередь, RNG, DTO и сохранения не менялись.
Пробное восстановление остаётся прежним; пробой не выводится из пустой шкалы.
Правила показа/границы — BATTLE_PRESENTATION_REWORK R06/R15, устройство — ARCHITECTURE.
Проверки, ревью, manifest/PNG и completion — `test_reports/balance-reserve-20261002/`.
Import/адресные PASS, full/render по116 PASS, core9440/0; прежние teardown warnings.
Независимое ревью APPROVE; ведущий сверил исходники двух копий и осмотрел PNG.
Следующим намечен R07 внешнего мага K18; его реализация не начата.
Полный R11, окончательная приёмка представления и баланс остаются открытыми.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261002.md).

## Восстановление равновесия и компактный прогноз — 2026-10-02

Base main `71078c049835a48ed76974afcbedf2e636a25192`, чистый старт, без push.
По поручению пользователя введено пробное восстановление равновесия 1 в начале
своего командного хода для живых, включая помощников. Снижается накопленное
нарушение; выбора/толчка оно не создаёт. Правило — TACTICAL_BATTLE.
R15: компактный прогноз у цели, явные отказы/pending и разные метки выбранного,
наведённого и действующего; контракт — BATTLE_PRESENTATION_REWORK.
Очередь, RNG и сохранения не менялись. Full/render116PASS, core9440/0,
прежние teardown warnings; независимое ревью APPROVE после исправления
контроля зарядов предметов при callback восстановления. Ручная оценка новых
параметра/карточки, полного R11 и окончательная приёмка представления открыты.
Проверки/исходники/логи/PNG/ревью/completion — `test_reports/balance-forecast-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-16.md).

## Предварительная оценка показа — 2026-10-01

После `3701555b33a6a5d624d29ce866f2b02d03932de1` пользователь оценил текущий удар
и перекрытие цепи: «Пока сойдет» и спросил о следующем шаге. Оценка зафиксирована
в BATTLE_PRESENTATION_REWORK; окончательная приёмка всего представления открыта.
Предложен ограниченный пакет R15: компактный прогноз, причины отказа и выделения.
Реализация не начиналась. Только документы, проверен diff; Godot не запускался.
Свидетельства — `test_reports/presentation-checkpoint-20261001/`;
проверки неизменного кода — `test_reports/chain-overlap-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-15.md).

## Перекрытие цепи и более резкая атака — 2026-10-01

Base main `236b161e5a7bddfe9e675676919bcba0e1ee9ae8`, чистый старт, без push.
По отзыву пользователя соседние контакты K16 перекрываются: следующий участник
разгоняется при начале возврата предыдущего. Терминальный сдвиг/упор включён
в общую временную шкалу, порядок всех after сохранён. Выпад усилен и сокращён,
перед отдачей добавлена фиксация контакта. Ядро/очередь/RNG не менялись.
Контракт — BATTLE_PRESENTATION_REWORK R02/R06/R11; устройство — ARCHITECTURE.
Ощущения требуют ручной оценки; полный R11 и частичная регенерация не закрыты.
Проверки/ревью, manifest/логи/PNG, completion — `test_reports/chain-overlap-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-14.md).

## Контакт с препятствием и ускорение анимаций — 2026-10-01

Base main `3be04cced9a084ca72d48592e85df7530130c65c`, чистый старт, без push.
Пользователь подтвердил наблюдение работающего толчка, но столкновение было
неочевидно. Добавлены направленный контакт/отскок от стены/уступа/бойца,
разгон движения/выпада и ранняя затухающая отдача. Ядро/очередь/RNG не менялись.
Параметры — BATTLE_PRESENTATION_REWORK; устройство — ARCHITECTURE.
Частичное восстановление равновесия выбрано как направление, величина/момент
не заданы; механика не реализована. Новые ощущения и полный R11 не приняты.
Оконные тесты направлены на второй монитор через параметр launcher `--screen`.
Проверки, ревью, manifest/PNG, ограничения и completion —
`test_reports/obstacle-easing-20261001/`; исходная диагностика толчка —
`test_reports/balance-push-audit-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-13.md).

## Причины брони, равновесия и остановки сдвига — 2026-10-01

Base main `e573b9f3e6bac5fd5821160c613bbf7689d52139`, чистый старт, без push.
Добавлены подписи фактических последствий и блок причин под фигурой; ядро,
очередь и RNG не менялись. Ручная оценка читаемости остаётся открытой.
Поведение — BATTLE_PRESENTATION_REWORK R06/R11; устройство — ARCHITECTURE.
Проверки, ревью, manifest/PNG и completion —
`test_reports/consequence-feedback-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-12.md).

## Реакция критического удара и проверка равновесия — 2026-10-01

Base main `b86010eac077607471b2bdbca321feb838c029f4`, чистый старт, без push.
Крит получает усиленную отдачу с затухающей встряской только рисунка цели.
Поведение — BATTLE_PRESENTATION_REWORK; устройство — ARCHITECTURE.
Проверены пробой/стена и полная полоса после снижения порога при снятии пут;
новые правила равновесия не вводились. Общая оценка итогов/ремонта — POST_BATTLE_V1.
Проверки, ревью и completion — `test_reports/crit-equilibrium-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-11.md).

## Итоги боя, восстановление и достижения — 2026-10-01

Base main `23b177c81222e4aab4ff4e076ebdb5867b1564ec`, чистый старт, без push.
Профильный U14/H1 сохраняет сводку, восстановление живых победителей, платную
починку и постоянные очки достижений. Покупки мага и улучшение процента не реализованы.
Поведение/совместимость — POST_BATTLE_V1, принятое направление — DESIGN_DIRECTION §6.2.
Проверки, ревью, manifest/логи/PNG и completion — `test_reports/postbattle-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-10.md).

## Постоянное равновесие и два счётчика состояний — 2026-10-01

Base main `310c03a054cee1de24b01b4db4c73ab4b7c134b9`, чистый старт, без push.
Полоса равновесия постоянно видна у живых фигур. У значков разнесены счётчики
реальных стаков и оставшегося срока; компактное положение сохранено.
Поведение — BATTLE_PRESENTATION_REWORK; устройство — ARCHITECTURE.
Проверки, ревью, manifest/логи/PNG и completion —
`test_reports/status-counters-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-9.md).

## Компактные неподвижные значки состояний — 2026-10-01

Base main `adba0a32de9f9bbecd383f5ddad53e1838d9e140`, чистый старт, без push.
По запросу пользователя значки приближены к полосам, уменьшены и закреплены
за фигурой без обхода соседей; локальная сортировка допускает перекрытия.
Полоса равновесия тоньше. Контракт — BATTLE_PRESENTATION_REWORK;
устройство — ARCHITECTURE. Читаемость остаётся предметом пользовательской оценки.
Проверки, ревью, manifest/логи/PNG и completion —
`test_reports/compact-status-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-8.md).

## Четыре слота, панель мага и области действия — 2026-10-01

Base main `34625b91ab49fdcd55b328a167cd88474753596d`, чистый старт, без push.
По уточнению пользователя main/H1 показывает атаку/защиту и два назначения
вертикально слева, мага снизу. Добавлены шесть тестовых заклинаний состояний
через существующую команду мага; области реакций различают стороны/источник
и текущую готовность. Поведение/временные параметры — BATTLE_PRESENTATION_REWORK;
устройство — ARCHITECTURE. Читаемость и тестовые числа не объявлены принятыми.
Проверки, независимое ревью, manifest/логи/PNG и completion —
`test_reports/battle-panels-20261001/`.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-7.md).

## Состояния у фигур и осмотр — 2026-10-01

Base main `08437c012a903d324232ca106f9e399c76c17e58`, чистый старт, без push.
Срез R06/R08/R09/R15: оглушение над головой, лёд и выбранные пользователем корни
у ног; остальные состояния — значки со стаками, до пяти и +N. Общая value-only
проекция обслуживает осмотр main/H1 во время worker/показа; сроки и ресурсы
раскрываются в подсказке. Переходы/тики получают отдельные короткие подписи.
Точное поведение/остаток — BATTLE_PRESENTATION_REWORK, устройство — ARCHITECTURE.
Бой/очередь/RNG/save не менялись; приёмка читаемости и масштаба остаётся открытой.
Проверки/ревью/manifest/логи/PNG/completion — test_reports/presentation-status-20261001/.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-6.md).

## Читаемый базовый масштаб и направление состояний — 2026-10-01

Base main `0dff453ab74f49dd55ca4386db7d41a0a4a7164e`, чистый старт, без push.
В main/H1 базовые клетки не уменьшаются под свободное место, увеличены фигура,
лёд, якоря и область выбора; камера от 75%. При малом окне края 100% требуют
сдвига или отдаления. Параметры и направление визуальных состояний/+N —
BATTLE_PRESENTATION_REWORK, устройство — ARCHITECTURE. Совместные покрытия тайлов
остаются предложением; новые механики масла/кислоты не реализованы.
Пользователь одобрил дугу/скорость снаряда; новый масштаб требует оценки.
Проверки/ревью/manifest/логи/PNG/completion — test_reports/readable-battle-scale-20261001/.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-5.md).

## Парабола снаряда и ускорение — 2026-10-01

Base main `532a11768ede5553343218380d7f66ea08177268`, чистый старт, без push.
По отзыву пользователя R03 получил параболический подъём с увеличением
крутизны на дальних целях, ориентацию по касательной и более быстрый полёт.
Точные параметры/пределы — BATTLE_PRESENTATION_REWORK; устройство — ARCHITECTURE.
Бой/достижимость/очередь/RNG/save не менялись. ×3/skip/камера/resize сохранены.
Проверки/ревью/manifest/логи/PNG/completion — test_reports/projectile-arc-20261001/.
Приёмка ощущений остаётся открытой; финального арта/клипов нет.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-4.md).

## Выбор покомандного хода — 2026-10-01

Пользователь подтвердил покомандный ход и попросил убрать прогоны инициативы.
Решение принадлежит DESIGN_DIRECTION §7. Из full/render удалены только
initiative_session/initiative_ui; экспериментальные сцены/тесты сохранены,
старый viewport FAIL не исправлялся. Остальные 109 проверок каждого режима,
их команды/флаги/порядок сохранены; подтверждено сравнением планов launcher.
Base `bcf98d7c07dc1258e88c0f1b93acb5e4b1fa1036`, без изменений игрового кода.
Повторного Godot-прогона нет; проверки/итог — test_reports/team-turn-decision-20261001/.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-3.md).

## Дальний выстрел R03 и уточнение выпада — 2026-10-01

Base main `42a15bcae2d28b68f253816e175a568511ef61cd`, чистый старт, без push.
По повторному отзыву выпад ещё ускорен; следующий срез добавляет сменяемый
снаряд, подготовку/полёт/контакт в обычном бою и H1/U14. Классификация использует
дальность из отделённого кадра, включая соседнюю цель. Поведение/границы —
BATTLE_PRESENTATION_REWORK, устройство — ARCHITECTURE. Бой/очередь/RNG/save
не изменены, магические клипы и полные значки состояний остаются впереди.
Проверки/ревью/manifest/PNG/completion — test_reports/presentation-ranged-20261001/.
Технические проверки не заменяют пользовательскую приёмку представления.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001-2.md).

## Резкость выпада и сдвиг ПКМ — 2026-10-01

Base main `eb0e29e6a51a2670df6e8e890ff8c713a384ec98`, чистый старт, без push.
По отзыву ускорены forward-выпад и обычный шаг, сдвиг камеры перенесён на ПКМ без отмены
выбранного действия/осмотра. Колесо сохраняет точку под курсором; Esc/M отменяют.
Точные параметры — BATTLE_PRESENTATION_REWORK; устройство — ARCHITECTURE.
Проверки/ревью/manifest/PNG/completion — test_reports/camera-impact-tuning-20261001/.
Бой/RNG/preview/save и остальные фазы не менялись; пользовательская приёмка открыта.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20261001.md).

## Возвращение камеры поля — 2026-10-01

Base main `d3ded53565ad33c26748c6691709fa3a71a42024`, чистый старт, без push.
После отзыва «стало лучше» пользователь попросил вернуть приближение.
Старый Camera2D был привязан к удалённой test_grid_scene; нынешнее поле Control
получило собственное преобразование визуалов. Колесо/сдвиг/экранные кнопки
доступны во время показа, UI и бой не масштабируются/не исполняются повторно.
Контракт — BATTLE_PRESENTATION_REWORK; проверки/ревью/PNG и итоговый SHA —
test_reports/battle-camera-20260930/. Тайминги контакта не менялись;
пользовательская приёмка представления открыта.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-12.md).

## Ближний контакт и независимые цифры — 2026-09-30

Base main `b4eb8ac6f9ddeee918c7e6ba5abd0a35486c3858`, чистый старт, без push.
Второй срез каталога: подготовка/выпад/отдача тела, отдельная сцена импакта,
цифры HP/брони/лечения с самостоятельным временем жизни и разведением по строкам.
Пара attack/attack_hit сопоставляется по очереди/участникам, не по нулевому
mandatory parent_event_seq; сохраняются атомарные снимки и фактические дельты.
Контракт — BATTLE_PRESENTATION_REWORK; устройство/владение — ARCHITECTURE/UI.
Проверки, review, PNG фаз/вариантов, manifest и итоговый SHA —
test_reports/presentation-contact-20260930/. Пользовательская приёмка открыта.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-11.md).

## Первый срез переработки представления — 2026-09-30

Base main `3c0c24b3856703a235a38d9ce09ff7e96fb15950`, чистый старт, без push.
Пользователь поручил начать каталог и уточнил наложение огня/ледяной глыбы.
Подключены сцены с SVG-заглушками, отдельные накладки, ускорено движение,
исправлен порядок опор внутри сегмента; осмотр читает только показанные значения,
диагностика открывается поверх поля, игровые слоты сохраняют место при показе.
Контракт/границы — BATTLE_PRESENTATION_REWORK; устройство/владение —
ARCHITECTURE/BATTLE_EXECUTION_UI. Удар/отдача/цифры и полный UI состояний впереди.
Проверки, фиксированное ревью и PNG — test_reports/presentation-foundation-20260930/;
точные результаты full/render, адресных прогонов и ограничения — validation/completion.
Технические проверки не заменяют пользовательскую оценку нового среза.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-10.md).

## Отзыв о V1 и каталог переработки — 2026-09-30

Base main `5fd032124301014986d6e6769be3a582c80d427a`; изменены только документы.
Пользователь не принял представление V1: темп, читаемость, блокировки и перекрытия;
поручил разложить работу на сцены-заглушки, взаимодействия и информацию на поле.
Направление U — DESIGN_DIRECTION §7; каталог предложений и аудит —
[BATTLE_PRESENTATION_REWORK](BATTLE_PRESENTATION_REWORK.md). Два game_scout
адресно сверили код. Причина перекрытий пока гипотеза, Godot не запускался.
Документы проверены по diff/ссылкам/точному архиву/объёму; новые анимации,
сцены и изменения UI не реализованы. Отчёт —
test_reports/presentation-rework-catalog-20260930/.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-9.md).

## Первый образец показа боя V1 — 2026-09-30

Base main `02309c3ef5957b309e75bc435ae207ee0f573117`; чистый старт, без push.
После аудита receipt добавлены value-only кадры очереди и сбор roots одного
session-вызова. Обычный бой и H1/U14 показывают действия штатным Tween,
согласуют поле/HUD, ждут исхода, поддерживают пропуск/скорость и смену визуала.
Игровые правила, RNG, сохранения и окончательный арт не менялись.
Контракт — BATTLE_PRESENTATION_V1; устройство и владение — ARCHITECTURE/BATTLE_EXECUTION_UI.
Независимое ревью APPROVE после исправления фокуса Space и позиции подписи падения.
Full/render до этих UI-правок: по 105 PASS, прежний initiative_ui viewport FAIL;
core9440/0, legacy-диагностика 47 ObjectDB/18 resources. После правок — import,
capture31/0, UI34/0, render37/0, execution UI20/0, mage28/0, hub29/0 PASS.
PNG просмотрены; предельная стоимость capture/rebuild и пользовательская оценка
темпа остаются открыты. Образец не считается окончательными анимациями.
Отчёт — test_reports/battle-presentation-v1-20260930/; точные прогоны — runs.json,
фиксированное ревью и финальные адресные проверки — final-check/manifest.json.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-8.md).

## Подготовка представления боя — 2026-09-30

Base main `d5faf3a1d4fb42f81992a4e536963288942b3c31`; игровой код не менялся.
Пользователь согласовал уточнённый порядок §7: направление → временный образец
→ графика и окончательные анимации вместе. Предварительно выбран пиксель-арт,
конкретный стиль отложен для самостоятельного подбора другими инструментами.
Подготовлен BATTLE_PRESENTATION_V1: предложение связи событий боя со штатными
средствами Godot и сменяемыми визуалами, границы исполнения/показа и проверки.
Это не реализация анимаций; изображения не создавались. Устаревшая строка U14
в таблице DESIGN_DIRECTION приведена к уже реализованному состоянию.
Только документы: diff/ссылки/архив/объём PASS, Godot не запускался.
Отчёт — test_reports/visual-foundation-plan-20260930/.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-7.md).

## Пользовательский плейтест U14 — 2026-09-30

Base main `f10d22e690806edbeaef842aa1e4d9fc0f7f22dd`; код не менялся.
Пользователь оценил поход положительно, но отряд погиб в боях; техническую
блокировку причиной не назвал. Граница приёмки обновлена в CORE_READINESS:
финал и баланс остаются непроверенными пользователем. По DESIGN_DIRECTION §7
предложен этап анимаций; реализация не запускалась и не поручена этим отзывом.
Документы/diff/ссылки/точный архив/объём проверены; Godot не запускался.
Отчёт — test_reports/u14-playtest-20260930/.
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-6.md).

## Первый полный цикл U14 — 2026-09-30

Base main `f506f4c44d4d4b7ba8f7200f3fa700a1063d5cd6`, чистый старт, без push.
Реализованы меню/карта, комнаты/переходы/выход, шесть артефактов, награды/потери,
профиль schema2 и snapshot v8. Контракт — EXPEDITION_U14, правила — DESIGN_DIRECTION.
Исправлены замечания независимого ревью: каталог сохранённого контента, исключения
мага, сведения доступных встреч, кошелёк; код после поправок прошёл повторный просмотр.
Общий full/render до поправок: по103 PASS, прежний initiative_ui viewport FAIL;
core9440/0, диагностика без прироста. После поправок import, все шесть U14 runner,
H1 state/UI и render PASS; итог независимого ревью и числа — отчёт этапа.
Победа ветеранов/ранний выход новичков/поражение проверены реальными боями;
баланс и пользовательский плейтест полного цикла остаются открыты.
Отчёт — test_reports/u14-implementation-20260930/ (validation/review/sizes/completion,
runs/review-manifest, логи, PNG). Прежняя передача —
[точный архив](CODEX_HANDOFF.history-20260930-5.md).

## Закрытие противоречия топологии U14 — 2026-09-30

Base main `d8af77524c66b464af5966776744033c3d34ff27`, чистый старт, без push.
Пользователь принял Q14-T1: безопасной точке три выхода во все три следующих
узла, остальным максимум два. DESIGN_DIRECTION/EXPEDITION_U14 обновлены;
размер карты и остальные правила сохранены. Код не запускался.
Проверены diff/ссылки/архив/объём и свидетельствующий граф: 14 достижимых узлов,
48 полных путей с нужными развилками. Это проверка непротиворечивости размеров,
не тест отсутствующего генератора. Отчёт — test_reports/u14-topology-20260930/
(validation, graph-witness, sizes, completion, next-chat-prompt).
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-4.md).

## Контракт первого полного цикла U14 — 2026-09-30

Base main `4ecee316f0de62155f5e9cd5a3071eaab9909d11`, чистый старт, без push.
Подготовлен EXPEDITION_U14: владельцы/фазы/receipt, походная собственность,
артефакты/очередь/preview, schema2 с сохранением старого H1-боя и единый пакет
проверок. Это будущая интеграция; игровой код не менялся.
Ведущий сверил H1/save, game_scout — боевые seams, game_reviewer — фиксированный
контракт. Уточнены потери снятой/переданной обычной экипировки и manifest receipt.
Найдено противоречие графа Q14-T1: один лагерь с max2 выходами не даёт вход
трём следующим узлам; пользователю предложено исключение max3 для лагеря.
Остальной принятый дизайн не пересогласовывался. Статус вопроса — HANDOFF.
Проверены diff/ссылки/объём/архив/защищённые разделы; Godot не запускался.
Отчёт — test_reports/u14-contract-20260930/ (evidence/validation/review,
review-manifest/sizes/completion/next-chat-prompt).
Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-3.md).

## Принятые решения U14 и включение артефактов — 2026-09-30

Base main `8da4aa3c88e1be8cafbc76565ae5a4bfd578d847`, чистый старт, без push.
Пользователь принял Q14-2–Q14-7; в первый цикл включил артефакты с
распределением после боя. Приняты Q14-A1–A5: стартовый каталог, выдача/переработка;
огненный артефакт складывается до 3 постоянных неделимых стаков, два одинаковых
предмета носить нельзя. Пакет дизайна закрыт; владелец U — DESIGN_DIRECTION §6.2,
повторный опрос закрытых правил не нужен. Окончательный баланс остаётся открытым.
Код U14/артефактов не запускался. Продолжение — в этом чате по просьбе пользователя.
Проверены diff, архив, ссылки, размеры и защищённые разделы; Godot не запускался.
Свидетельства — test_reports/u14-answers-20260930/ (validation, sizes, completion,
next-chat-prompt). Прежняя передача — [точный архив](CODEX_HANDOFF.history-20260930-2.md).

## Пакет решений первого полного цикла/U14 — 2026-09-30

Base main `0c9cb86941a7ac71aaf0243c68ff2318baac1acc`, чистый старт, без push.
В DESIGN_DIRECTION §6.2 подготовлены связный вариант P и вопросы Q14-1–Q14-7;
ответов/приёмки новых правил нет, карта не реализовывалась. Принятые U сохранены.
Адресно сверены границы H1 по state/factory и правила опыта/K18; проверены
diff, ссылки, точность архива, объём и неизменность защищённых разделов.
Godot/игровые тесты не запускались: этап только документационный.
Отчёт — test_reports/u14-design-20260930/ (validation, sizes, completion,
next-chat-prompt). Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260930-1.md).
Далее ответы пользователя и запись согласованных решений; код — по поручению.

## Плейтест H1, ближняя скрытая атака и выбор U14 — 2026-09-30

Base main `c9f3539c891a42b19b71504145bf2a415d424b3c`, чистый старт, без push.
Пользователь: «По тесту — ок», замечание — дальний стрелок давал вторую угрозу
для скрытой атаки. H1 принят в пределах реализованного цикла, баланс и полный
D4 этим не приняты. K10 исправлен: ближние участники с reach1, сам атакующий
обязан участвовать. Обычные атаки/реакции сохраняют свою дальность.
Пользовательскую проверку исправления технический прогон не заменяет.

game_coder реализовал ограниченный пакет; проверки/интеграция — ведущий,
game_reviewer: APPROVE пяти файлов по фиксированному manifest, замечаний нет.
Адресный K10: 428 passed/0 failed, import/startup PASS. Full/render: по97 PASS,
только прежний initiative_ui viewport FAIL (exit1), новых отказов нет.
K10 UI 45/49 PASS, H1 29/58/40 и UI29/33 PASS; legacy core 9440/0,
прежние diagnostics без прироста. Свидетельства — test_reports/sneak-close-20260930/
(validation/review/completion, manifest, логи).
Ранние ошибки тестовой расстановки исправлены до итогового адресного прогона.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260930.md).

После H1 выбрано направление U14: случайные связи/комнаты/модификаторы,
модификатор одной комнаты, точные модификаторы только ближайших доступных.
Владелец U/P/Q — DESIGN_DIRECTION §6.2; код карты не начат.

## Первый рабочий хаб H1 — 2026-09-28

Base main `108c30ab07cee33d7298cf5886157e5bc4a3f0b3`, чистый старт, без push.
Девять ответов приняты, пользователь поручил реализацию. F5: хаб/найм/рост/
отряд/экипировка → настоящий бой K18 → XP/потери/сохранение → хаб.
Правила — [HERO_HUB_H1](HERO_HUB_H1.md), U — DESIGN_DIRECTION §3/3.1/6.1.
Временные числа/каталог выбраны ведущим по поручению; баланс и плейтест H1
не объявляются принятыми. Принятый бой ядра остаётся отдельной сценой.

Участвовали game_scout (адресный поиск), game_coder (модель/UI/полные бои),
game_reviewer (APPROVE фиксированного результата после исправления трёх P2); ведущий —
владение профилем/сохранение/боевое отображение/интеграция и проверки.
Результаты — test_reports/hub-h1-questions-20260928/ (validation/review/completion).
Финальные full/render: по97 PASS, только прежний initiative_ui viewport FAIL,
exit1. H1: progression29, model58, playthrough40, UI29 headless /33 render — PASS.
Новые отказы устаревшей привязки двух UI-тестов к F5 исправлены: отдельный бой
проверяется по своей сцене, новый вход — H1 UI. Старый FAIL не исключался.
Архив/ссылки/объём/сохранность правил
проверены; прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-16.md).

## Равный опыт бойцов и база доли резерва — 2026-09-28

Base main `048ae50dea08945bb00a4f6120c422f241bfaa35`, чистый старт, без push.
U DESIGN_DIRECTION §3.1: бойцы получают одинаковый опыт за бой. §6.1: каждый
резервист получает 10% опыта одного бойца, не суммы команды и не общий фонд.
Округление/дробный остаток, исходы и конкретные улучшения остаются Q.
Код не поручен и не менялся; Godot и отдельный reviewer не запускались.
Документальные проверки PASS: test_reports/reserve-experience-basis-20260928/
(validation/sizes/completion). Прежний HANDOFF —
[точный архив](CODEX_HANDOFF.history-20260928-15.md).

## Пассивный опыт резерва — 2026-09-28

Base main `8d22b47ec24224f2a57e4e55e68fb374334573cd`, чистый старт, без push.
U DESIGN_DIRECTION §6.1: резерв получает 10% опыта текущей боевой команды,
позднее предусмотрены улучшения. База процента, получатели, округление и
состав улучшений остаются Q; §3.1 отсылает к принятому развитию резерва.
Код не поручен и не менялся; Godot и отдельный reviewer не запускались.
Документальные проверки PASS: test_reports/reserve-experience-design-20260928/
(validation/sizes/completion). Прежний HANDOFF —
[точный архив](CODEX_HANDOFF.history-20260928-14.md).

## Опыт и уровень после каждого боя — 2026-09-28

Base main `3491f7f08c601af9c741782e039786a35e4fc3ea`, чистый старт, без push.
U DESIGN_DIRECTION §3.1: опыт начисляется после каждого боя; достигнутый уровень
получается тогда же. Места распределения очков прежние; числа/получатели опыта,
развитие резервистов и текущие запасы при росте максимумов остаются Q.
Код не поручен и не менялся; Godot и отдельный reviewer не запускались.
Документальные проверки PASS: test_reports/post-battle-level-design-20260928/
(validation/sizes/completion). Прежний HANDOFF —
[точный архив](CODEX_HANDOFF.history-20260928-13.md).

## Карточка кандидата и предварительное распределение — 2026-09-28

Base main `cf545c47925668c3c7f622a7db3605f67b72ee75`, чистый старт, без push.
U DESIGN_DIRECTION §3.1: состав карточки до найма, показ последствий вложения
очков и изменение предварительного распределения до «Применить».
Перераспределение подтверждённых вложений и числовые правила остаются Q.
Код не поручен и не менялся; Godot и отдельный reviewer не запускались.
Документальные проверки PASS: test_reports/candidate-card-design-20260928/
(validation/sizes/completion). Прежний HANDOFF —
[точный архив](CODEX_HANDOFF.history-20260928-12.md).

## Распределение очков в хабе и на карте — 2026-09-28

Base main `39818e17801b7e26837802768c070a25b7882f98`, чистый старт, без push.
U DESIGN_DIRECTION §3.1: первый срез распределения очков — хаб; в дальнейшем
распределение доступно также между боями на карте данжа. Опыт/уровни,
резервисты и текущие запасы при росте максимумов остаются открытыми.
Реализация и карта U14 не поручены. Документальные проверки PASS:
test_reports/attribute-allocation-design-20260928/ (validation/sizes/completion).
Код неизменен; Godot и отдельный reviewer не запускались.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-11.md).

## Границы первого среза характеристик — 2026-09-28

Base main `78b324fdaea0a3da60a5c4176ee8f92c0c1f445d`, чистый старт, без push.
U DESIGN_DIRECTION §3: временная защита от стихий для Интеллекта; поддержка/
ослабления/область при 10 отложены. Отдельным ответом выбрана Ловкость только
для перемещения в первом срезе, без дополнительных действий. Код не поручен.
Карточка кандидата/рост героя и распределение очков только в хабе остаются P.
Документальные проверки PASS: test_reports/simple-attribute-scope-20260928/
(validation/sizes/completion). Godot и отдельный reviewer не запускались.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-10.md).

## Функции характеристик и простой срез — 2026-09-28

Base main `814e946933a97f920aebc524cbcea6bceeb4b555`, чистый старт, без push.
Пользователь принял Мощь вместо Силы и затем уточнил направления: Мощь — урон/
лечение, Ловкость — ресурсы действий/перемещения, Выносливость — жизнь/равновесие.
Для Интеллекта попросил простой временный вариант. P ведущего — защита от стихий;
связь с прежними U и риск обязательной Мощи открыты. Владелец — DESIGN_DIRECTION §3.
Подробный набор новых приёмов в результат не включён; реализация не поручена.
Документальные проверки PASS: test_reports/might-class-design-20260928/
(validation/sizes/completion). Код неизменен; Godot и отдельный reviewer не запускались.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-9.md).

## Боевые роли четырёх классов — 2026-09-28

Base main `30975eea6f13845faa05dfcda1c004442db5cac7`, чистый старт, без push.
В DESIGN_DIRECTION §3.1 записаны роли воина, стрелка, разбойника и мага-наёмника
из уточнения пользователя. Жрец с усилениями/лечением — кандидат на потом.
Примеры зависимостей Интеллекта в §3 уточнены как P; приёмы, параметры,
преимущество разбойника в отходе и реализация остаются открыты.
Документальные проверки — PASS; свидетельства test_reports/class-roles-design-20260928/
(validation/sizes/completion). Код не менялся, Godot и отдельный reviewer не запускались.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-8.md).

## Роль Интеллекта и порог области — 2026-09-28

Base main `96d3c616ac00329413e88fc8a626d10b260be548`, чистый старт, без push.
Пользователь уточнил высокий порог: 10 Интеллекта дают бонус к области.
Отдельно выбрал: «Да, поддержка и ослабления — основная роль».
Оба U записаны в DESIGN_DIRECTION §3; размер/форма/применимость области,
повторные пороги, конкретные приёмы и коэффициенты не утверждены.
Документальные проверки и финальное независимое ревью — PASS/APPROVE;
свидетельства test_reports/intellect-role-design-20260928/
(validation/sizes/review/completion). Код не менялся, Godot не запускался.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-7.md).

## Универсальная польза характеристик — 2026-09-28

Base main `7985862e8fd1ae4357bf7bdc9a362417466698b2`, чистый старт, без push.
Пользователь потребовал полезность каждой характеристики каждому классу,
с ориентирами Pillars of Eternity/League of Legends. U и новые P — DESIGN_DIRECTION §3.
Ответ на общую Мощь «идея неплохая» с оговоркой об области Интеллекта и
«каком-то капе» не записан как окончательное утверждение механики.
Документальные проверки и финальное независимое ревью — PASS/APPROVE;
область/свидетельства test_reports/universal-attributes-design-20260928/
(validation/sizes/review/completion). Код не менялся, Godot не запускался.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-6.md).

## Роли Силы и Ловкости — 2026-09-28

Base main `d045df13a6da860eb6f364ee311465f2f132f477`, чистый старт, без push.
Ответ пользователя: «Физический урон от Силы; Ловкость — манёвренность».
Область вопроса — обычные физические атаки, включая лук/лёгкое оружие.
U/P/Q обновлены в DESIGN_DIRECTION §3; коэффициенты и реализация не поручены.
Вопрос о Выносливости (HP/равновесие либо только HP) задан, ответа пока нет.
Проверки документов — test_reports/hero-stats-design-20260928/
(decisions/validation/sizes/completion); код не менялся, Godot/reviewer не запускались.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-5.md).

## Принятое направление развития героев — 2026-09-28

Base main `e7934aa6eff0029e23456e5a3ccaa971cbb49ea3`, чистый старт, без push.
Пользователь передал согласованную модель из внешнего обсуждения словами
«Вот что мы решили»; она перенесена в DESIGN_DIRECTION §3.1/6.1 с границами U/P/Q.
Отдельный ответ здесь: «Уже распределены при генерации кандидата» — закрыт выбор
стартовых очков. Постоянство/уровни/врождённые перки/переработка — дизайн,
не реализация; прежние PASS/APPROVE к новым решениям не приписываются.
Код/боевые правила не менялись, Godot не запускался. Проверки документов и
независимое ревью DESIGN_DIRECTION — test_reports/hero-progression-design-20260928/
(validation/sizes/review/completion; точный источник accepted-discussion.txt).
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-4.md).

## Уточнение хаба и обсуждение развития — 2026-09-28

Base main `535d07a9d329d88938717a2cb49bacb4c8d9243d`, чистый старт, без push.
Уточнения пользователя и открытые альтернативы записаны в DESIGN_DIRECTION
§3.1/6.1: классы, диорама, школы мага и резерв между боями. Постоянство
выживших/развитие/ранения и точные потери не выбраны; реализация не поручена.
Код не менялся. Проверки документов и независимое ревью DESIGN_DIRECTION —
test_reports/hub-design-20260928/ (validation/sizes/review/completion).
Godot не запускался; прежний initiative_ui FAIL остаётся.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-3.md).

## Предложение первого пакета хаба — 2026-09-28

Base main `615dc058b3982a3255433117c46d4aa535f3b469`, чистый старт, без push.
По поручению обсудить хаб записано [P в DESIGN_DIRECTION §6.1](DESIGN_DIRECTION.md#61-первый-связный-пакет-хаба--p-для-обсуждения-2026-09-28).
Классы/конкретные потери/первое улучшение остаются открыты; новые U/A не приняты,
реализация не поручена. Адресно сверены D4RunState и контракт поднятия D5.
Код не менялся. Проверены diff, ссылки, точный архив, объём и сохранность правил;
Godot/отдельный reviewer для обсуждения/документов не запускались.
Отчёт — test_reports/hub-proposal-20260928/ (validation/sizes/completion).
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928-2.md).

## Общая пользовательская приёмка ядра — 2026-09-28

Base main `7939df3dca607ed6ef6bb1eb8ba9990ac090878f`, чистый старт, без push.
Ответ пользователя: «Приемка ок, все остальное на этапе графики и анимаций
что у нас дальше». Общий бой F5, включая K18, принят; область и оставшиеся
границы — [CORE_READINESS](CORE_READINESS.md#статус-приёмки). Полировка
представления отложена до анимаций/графики. Полный маршрут D4 и баланс не приняты.
Следующий этап по DESIGN_DIRECTION §7 — метапрогрессия и хаб;
предложен пакет постоянного состава/найма/потерь, реализация не поручена.
Обновлены статусы в документах; код и игровые правила не менялись.
Diff, ссылки, точный архив, объём и сохранность правил проверены.
Godot/отдельный reviewer не запускались для документального изменения;
прежний технический FAIL initiative_ui не исправлен.
Отчёт — test_reports/acceptance-core-20260928/ (validation/sizes/completion).
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260928.md).

## Реализация мага и откатов K18 — 2026-09-27

Base main `1719f091e24403acbf176bc472323d12bbe10cb0`, без push.
Связный пакет по [K18](MAGE_COOLDOWNS_K18.md): runtime/codec, команды,
переход команд, preview/workers, диагностический UI и регрессии.
Свидетельства — test_reports/mage-cooldowns-k18-20260927/;
итоговые проверки и независимое ревью записаны в validation/review/completion.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-16.md).
Общая пользовательская приёмка F5 остаётся открытой.


## Контракт K18 мага и откатов — 2026-09-27

Base main `907272583e91ae5a1cbc011c0877a676f3b287ec`, чистый старт, без push.
По «продолжаем» подготовлен [контракт K18](MAGE_COOLDOWNS_K18.md), без реализации.
Сверены владельцы очереди/фаз/снимков/источника/прогноза и реестр действий;
адресный scout дополнил пассивки/предметную идентичность. Точные правила перенесены
из DESIGN_DIRECTION к владельцу K18; карта/архитектура явно отделяют план от кода.
Независимое ревью контракта — APPROVE, блокирующих замечаний нет.
Diff, ссылки, точный архив и объём входных документов проверены. Godot не запускался.
Отчёт — test_reports/mage-cooldown-contract-20260927/ (validation/review/completion).
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-15.md).
Следующий шаг — порученная реализация K18; прежняя приёмка F5 остаётся открытой.

## Параметры первого среза магии — 2026-09-27

Base main `a0b048de84165d6d19388903767cd18fabd0f435`, чистый старт, без push.
Пользователь подтвердил магию между завершёнными действиями героев внутри хода
игрока без их main и отдельную ману 6 с восстановлением +2 в начале своего хода;
цены атаки/лечения 2/3. Также приняты эффекты 4/4, откаты 2/2 (остальным 0),
допустимые цели на всей доске и новый бой с полной маной/нулевыми откатами;
restore сохраняет остатки. Владельцы — DESIGN_DIRECTION §3.2–3.4.
Подтверждены отсутствие общего лимита, независимость от оглушения/смерти
выбранного героя без спасения последнего союзника и отсчёт в конце следующих
своих ходов; пропуск/оглушение живого владельца его не останавливают.
Принятые правила отделены от оставшихся P. Реализации U15/U16 по-прежнему нет.
Код не менялся. Diff, ссылки, точный архив и объём проверены;
Godot/ревьюер не запускались. Отчёт — test_reports/mage-cast-window-20260927/.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-14.md).

## Охват и смысл отката способностей и действий — 2026-09-27

Base main `6950681c0644b9a32a11f8b569fb7501b8e3f6cd`, чистый старт, без push.
Пользователь включил в U16 все способности/действия; где задержка не нужна — 0.
Выбрал пропуск N полных следующих своих ходов: откат 2 после №1 готов на №4.
DESIGN_DIRECTION §3.3 владеет решением; §3.4 и CORE_READINESS больше не считают
базовые/предметные действия спорным охватом. Момент уменьшения, перенос и
значения ещё обсуждаются; прежний P с готовностью на №3 исправлен.
Код не менялся. Проверки diff, ссылок, точного архива и объёма —
test_reports/cooldown-scope-20260927/; Godot/ревьюер не запускались.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-13.md).

## Проект первого среза мага и откатов — 2026-09-27

Base main `68c83fc645ba14a8b5642e9377542dd0433ebf53`, чистый старт, без push.
Пользователь выбрал лечение одного союзника первым защитным заклинанием.
DESIGN_DIRECTION §3.4 хранит этот выбор U и отдельный проект P остальных правил;
CORE_READINESS — предлагаемый пакет/критерии. Согласования остальных P и
поручения на реализацию нет. Код, текущие механики и приёмка не менялись.
Diff, ссылки, точный архив и объём входных документов проверены;
Godot/отдельный reviewer не требовались для документационного этапа.
Свидетельства — test_reports/mage-cooldown-proposal-20260927/.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-12.md).

## Общий параметр отката способностей — 2026-09-27

Base main `257b3f445f53a68880e6edef5c563e9af0d9f9b5`, чистый старт, без push.
По уточнению пользователя добавлен U16: время отката у всех способностей,
включая способности героев и заклинания мага. Владелец — DESIGN_DIRECTION §3.3;
наличие cooldown больше не открытый вопрос §3.2, правила отсчёта/значения открыты.
CORE_READINESS отделяет U15/U16 от проверенного состава. Код не менялся.
Diff, ссылки, побайтовая точность архива и объём входных документов проверены;
Godot/отдельный reviewer не запускались для документационного изменения.
Отчёт — `test_reports/ability-cooldown-direction-20260927/`.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-11.md).

## Отдельные заклинания мага-игрока — 2026-09-27

Base main `e17a98942763ffb1e808e1c33ed24facdd3e67f8`, чистый старт, без push.
Пользователь подтвердил работу нынешних механик и дополнил концепцию U15:
маг управляет отрядом извне и имеет свои атакующие/защитные заклинания.
Владелец направления, предложений P и открытых правил — DESIGN_DIRECTION §3.2;
CORE_READINESS отделяет новое требование от завершённой сверки K10–K17.
Адресно проверен ElementalCastCommand: нынешний actor — герой на доске,
применение списывает его main. Код, формулы и сохранения не менялись.
Проверены diff, ссылки, объём входных документов и точность архива; Godot
и отдельный reviewer для документационного этапа не запускались.
Отчёт — `test_reports/mage-direction-20260927/` (validation/completion).
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-10.md).
Следующий шаг — правила ограниченного среза U15; автоматического старта нет.

## Завершающая сверка K10–K17 — 2026-09-27

Base main `fa77bd9f56b586760fa8c2687ef1fed903ffb6c4`, чистый старт, без push.
Сверены контракты, исполнение и существующие тесты; карта покрытия, конечный
состав v1, расширяемость и переносы закреплены в CORE_READINESS.
Добавлены два адресных дополнения: единый каскад смерти среднего помощника/
реакций/шипов/обвала и интеграционный runner статусов, реальных collision/fall
добиваний, restore/preview/live и FAULTED на границе хода.
Дефектов нынешних механических правил/потерь параметров определений не выявлено;
production-код/формулы/схемы не менялись, общий движок статусов не строился.

Godot 4.7.2: свежие import/startup и core 9440/0; диагностические ERROR/WARNING
core совпадают с прежним K17 (три строки, включая известные утечки на выходе).
Новый status runner после ревью 29/0; расширенный chain reactions 124/0.
Headless full и render: по 89 PASS; прежний initiative_ui28/1 и34/1 —
инструкция/панель выходят за высоту viewport. Между manifests изменились только
два теста: уточнены подписи и усилена проверка столкновения перед падением.
Render прошёл на финальном коде; подробности — validation.json ниже.
Полный launcher не объявляется зелёным; ошибка относится к отложенному
эксперименту инициативы, не к механическим правилам основного боя.
Независимый game_reviewer: APPROVE по финальному SHA256-пакету;
ведущий сверил очередь/admission/снимки/детерминизм. Два PNG K17 осмотрены.
Технический состав v1 готов к одному цельному бою F5 до исхода; общая ручная
приёмка открыта. После неё можно переходить к проектированию хаба по §7.
Хаб, классы/развитие/формулы, огонь/заклинания ИИ и остальной backlog не запускались.

Отчёт — `test_reports/core-audit-20260927/`: audit, validation, review,
metadata-verification, completion и полный next-chat-prompt.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-9.md).

## Уточнение передачи на сверку K10–K17 — 2026-09-27

Base main `5678e15a158fc2045ff1c305ba786d04b0af1588`, чистый старт.
По просьбе пользователя уточнён пакет следующего чата: пробелы сочетаний
K10–K17, конкретные препятствия расширению и конечные границы ядра первой
версии. Пакет — CORE_READINESS; сама сверка/разработка ещё не начаты.
Общая ручная приёмка остаётся одним цельным боем; микроплейтест не требуется.
Изменены только документы, проверены diff/ссылки/объём и точность архива;
Godot не запускался. Отчёт — `test_reports/core-audit-handoff-20260927/`.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-8.md).

## Приёмка K17 и рекомендация следующего шага — 2026-09-27

Base main `16535f8e4f95f76e1f540af2a03f7115820a2436`, чистый старт.
Пользователь: «По приемке - ок. Что дальше». Зафиксирована приёмка K17;
это не распространено на все прежние открытые границы ядра.
Рекомендована завершающая сверка состава/сочетаний/переносов перед хабом
по DESIGN_DIRECTION §7; новое поручение на разработку не получено.
Текущий статус и предложение — CORE_READINESS. Убрана устаревшая строка
DESIGN_DIRECTION, отрицавшая реализацию K17. Игровой код не изменён.
Проверки: diff, точность архива, ссылки и объём входных документов;
Godot не запускался. Отчёт — `test_reports/k17-acceptance-20260927/`.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-7.md).

## K17 — эффекты и напольные опасности — 2026-09-27

Base main `e33d0cca237e66560876736db11759261f7aa392`, чистый старт.
Принятый первый пакет включён в основной бой: кровотечение со стаками,
поджог/мокрый/заморозка, шипы и огонь, три проверочных действия.
Точные U/A, параметры и границы — [STATUS_EFFECTS_NEXT](STATUS_EFFECTS_NEXT.md).
Новые вложенные схемы сохраняют старые формы; Board/Item/D4 envelope прежние.
Интегрированы очередь/guards/FAULTED, реакции/помощники, оба worker и прогноз.
Список прежних действий/клавиш сохранён; новые способности добавлены после него.

Godot 4.7.2 import/startup PASS; core9440/0, K16 490/0 и79/0.
K17: модели35/0, снимки64/0, механика71/0, UI31/0 headless и33/0 render.
После исправлений совместимости повторены все UI runner на финальном коде:
итог full/render — по88 PASS, кроме исходного initiative_ui28/1 и34/1
(инструкция ниже viewport, ранее воспроизведено на f8e915d).
Диагностики core точно совпали с K16. Два итоговых PNG осмотрены.
Game_reviewer APPROVE со всеми follow-up; ведущий проверил критическую
интеграцию/снимки/детерминизм и дельту manifests между full и финальным UI.
Общая ручная приёмка открыта; микроплейтест не запрашивается.
Классы/характеристики, создание/распространение огня, выбор заклинаний ИИ
остаются за границами этого пакета. Следующий срез автоматически не запускается.

Свидетельства — `test_reports/status-effects-20260927/`: validation,
metadata-verification, review, completion и next-chat-prompt.
Полные прогоны: `demo-89910bf4bd22435aa261f9b905e88b8c` и
`demo-69dfd9166eec4f16bdf1ec3ea79afa40`; финальные UI:
`demo-0d4da32e728c42c7ad74a3b85735e784` и `demo-25142f5d29ef4035aaa7f3c40fd75a67`.
Промежуточные неуспешные прогоны сохранены; итоговые validators не ослаблены.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-6.md).

## Сроки статусов и возврат к концепции персонажей — 2026-09-27

Base main `1ed927af5bb535d9c484a2d58ab4f49ec18c4297`, чистый старт.
Подтверждены сроки мокрого/заморозки и порядок начала хода — STATUS_EFFECTS_NEXT.
До реализации пользователь поручил проверить прежнюю концепцию характеристик
и выбрал классы ради образа/принадлежности персонажа. U7/U9 и архив 2026-09-20
сверены с кодом; выбор U и отдельные рекомендации P — DESIGN_DIRECTION §3.1.
Список классов, ограничения, развитие и формулы характеристик ещё не выбраны.
Изменены только документы. Проверены diff/ссылки/объём и точный архив;
Godot не запускался. Отчёт — `test_reports/character-concept-20260927/`.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-5.md).
Детали классов оставлены на дальнейшее обсуждение; реализация статусов ещё не начата.

## Принятие K16 и уточнение эффектов — 2026-09-27

Base main `7098a44b16c62393f43da2bee8edc4215922080a`, чистый старт.
Пользователь подтвердил цепное отталкивание («по цепному отталкиванию ок») и
порядок этапов; до завершающей проверки ядра уточняет среду и взаимодействующие статусы.
Принятые новые правила и открытые вопросы — [STATUS_EFFECTS_NEXT](STATUS_EFFECTS_NEXT.md).
Изменены только документы: игровой код и схемы сохранений не менялись.
Проверки: diff, ссылки, объём входных файлов и точность архива; Godot не запускался.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-4.md).
Отчёт/completion — `test_reports/status-effects-design-20260927/`.
Общая ручная приёмка ядра остаётся открытой; следующий код требует уточнения правил.

## K16 — цепное отталкивание — 2026-09-27

Base main `47edf16c1a9b3b3fedf3765b3c780cd704b750b8` (противник первым).
Пользователь выбрал цепь и подтвердил 75% силы/звено, урон от дошедшего импульса,
сохранение передачи при смерти промежуточного. Реализованы обычные атаки общего
боя, очередь/guards/FAULTED, прогноз/оба worker и UI. Правила — [K16](PUSH_CHAIN_K16.md).
Godot 4.7.2 import/startup PASS; core9440/0, K16 490/0 и79/0. Full/render:
все runner PASS кроме исходного initiative_ui (28/1 и34/1), воспроизведённого
до этапа. Core diagnostics точно совпали с предыдущим этапом. После осмотра PNG
исправлены ложные стрелки столкновений/упора/края: импульс пунктиром, moved стрелкой.
Повторены import/startup, K16 UI33/0 headless и37/0 render, шесть render runner PASS;
четыре итоговых PNG осмотрены. Source-дельта между полными и финальным UI сверена.
Game_reviewer APPROVE, включая исправленный UI follow-up; ведущий проверил
очередь/guard/RNG/preview. Save-схемы и legacy-режимы не менялись. Плейтест общий,
автоматического следующего среза нет. Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-3.md).
Свидетельства — `test_reports/push-chain-20260927/`; full
`demo-951f657b5fbe4b4ca7674f292ed2f61f`, render `demo-06b62c107ddd4b709ec5908f34e9ded1`,
финальный UI — `ui-final/` в отчёте этапа.

## Противник ходит первым — 2026-09-27

Base main `f8e915d26424e3edb75baed2f422771d016bceef`. По ручному тесту K15
пользователь сообщил «ок» и изменил порядок общего боя: противник → игрок →
окружение → новый раунд. Контракт — ENVIRONMENT_COLLAPSE_K15. K13/K14 сохранены.
Godot 4.7.2 import/startup PASS, core9440/0, enemy-first32/0, K15 phase67/0.
Полные headless/render: все runner PASS кроме исходного initiative_ui (28/1,34/1),
дефект размещения инструкции воспроизведён на исходном HEAD. Основной бой:
K15 UI37/0 и39/0; финальный K13 UI29/0 и32/0. Три PNG осмотрены.
Ревью APPROVE с follow-up, core diagnostics совпали с K15, source-дельта сверена.
Прежний HANDOFF — [точный архив](CODEX_HANDOFF.history-20260927-2.md).
Свидетельства — `test_reports/enemy-first-20260927/`; full
`demo-065bd4d7fe0e4426a3d0346d0e5e2d29`, render `demo-508ff0aad1ef4725b7f1c6661f149d6c`.
Следующим пользователь выбрал цепное отталкивание; согласованные правила до
реализации остаются указателем в передаче, а не заявлением готовности.

## K15 — случайное обрушение — 2026-09-27

Base main `5aab47a7fcd6e2dcebc9fd27058510915e9f5afc`. Пользователь выбрал
случайную отметку в начале хода окружения и обрушение только в следующий;
окружение первым либо последним, не между командами. Реализован последний ход,
очередь/guarded смерть, legacy/v2 среды, live-worker, условный preview/worker,
предупреждение и BT. Правила — [ENVIRONMENT_COLLAPSE_K15](ENVIRONMENT_COLLAPSE_K15.md).
Godot 4.7.2 import/startup/full/render PASS; core 9440/0, K15 state 22/0,
phase 66/0. После осмотра исправлено размещение кнопки/подсказки; повторены
import/startup и шесть UI render runner, финальный K15 UI 32/0 headless и 34/0
render. Два финальных PNG осмотрены. Новых diagnostics нет; старые core
совпадают с baseline K14. Manifests сверены: после общего прогона изменены
два UI-файла и удалён хвостовой пробел в phase-тесте (повторно 66/0);
механический код после полного прогона неизменен.
Game_reviewer APPROVE, включая узкий UI follow-up. Ведущий проверил
очередь/guards/FAULTED/RNG/preview. Общая ручная приёмка остаётся открытой;
инициатива, новая шкала падения, нижняя поверхность и D4 не расширены.
Прежняя передача сохранена [точным архивом](CODEX_HANDOFF.history-20260927-1.md).
Отчёт, validation, review, lead-review, completion и финальные PNG —
`test_reports/collapse-20260927/`; full — `demo-645edb87e2b84b12a0bb969579ecd394`,
render — `demo-9ac2875e0bee494c918d6c473d603479`, финальный UI — `ui-final/` отчёта.

## K14 — безопасный отход — 2026-09-27

Base main `a1ccf483a362e7e521b15ae1978ec13cfc44f652`. Пользователь принял пакет
базового действия; реализованы команда, оплата первого сегмента, изолированный
прогноз, live-worker и ввод общего боя. Правила — [SAFE_RETREAT_K14](SAFE_RETREAT_K14.md).
Godot 4.7.2 import/startup/full/render PASS; core 9440/0, K14 38/0 и 133/0,
UI 85/0 headless и 87/0 render. Два PNG осмотрены, новых diagnostics нет:
прежние diagnostics core побайтно совпали с K13. Source manifests сверены.
Game_reviewer APPROVE; ведущий проверил очередь/guards/preview/FAULTED.
Общая ручная приёмка открыта. AI не выбирает отход; другие режимы не расширены.
Прежний HANDOFF сохранён [точным архивом](CODEX_HANDOFF.history-20260927.md).
Отчёт, validation/review/completion/progress — `test_reports/safe-retreat-20260927/`.

## Передача для безопасного отхода — 2026-09-26

По просьбе пользователя сохранён следующий срез для нового чата через неделю.
Выбор направления и рабочее предложение — TACTICAL_DESIGN_NEXT §8.1; отход ещё
не реализован. Изменены только документы поверх c3284f98099be94921c3e731a740748af2ace2c4.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260926-13.md).
Проверены diff/ссылки/объём/архив; Godot не повторялся, прошлый PASS относится к K13.
Отчёт/completion/промпт — test_reports/safe-retreat-handoff-20260926/.

## K13 — прогноз конца командного хода, 2026-09-26

Base main `2cda1ac598c676411a9c5b820a3abe43ab7d08dc`. Реализован hover границы
основного общего боя до первого решения ИИ: настоящее исполнение на отделённой
сессии без reset, все root receipts, ранний исход, FAULTED prefix и worker UI.
Контракт — ATTACK_FORECAST §K13; формулы/цены/правила ходов не менялись.
Godot 4.7.2 import/startup/full/render PASS, core 9440/0; K13 40/0,
UI 27/0 headless и 30/0 render. Три PNG осмотрены; diagnostics без новых,
baseline core и manifests сверены. Независимый game_reviewer: APPROVE.
Full — test_reports/demo-c80f99b8b45a41fba463f6f99238a0bf/;
render — test_reports/demo-c3107ce7ba6d4922992be7037fb250a5/;
отчёт/validation/review/completion — test_reports/turn-forecast-20260926/.
Точные передачи: [до начала](CODEX_HANDOFF.history-20260926-11.md),
[точка восстановления](CODEX_HANDOFF.history-20260926-12.md).
Общая ручная приёмка ядра остаётся открытой; отдельный микроплейтест не назначен.

## Имена в прогнозе атаки — 2026-09-26

Base main `a86d1d526be5d1ef6a217b3f98b04332f226815b`, чистый старт. Заголовок
ожидания и результата показывает атакующего и цель по ID существующего запроса.
Контракт — [ATTACK_FORECAST](ATTACK_FORECAST.md); нового кэша мира нет.
Прежняя передача точно сохранена в [архиве](CODEX_HANDOFF.history-20260926-10.md).
Godot 4.7.2: import/startup/full/render 74 PASS, core 9440/0, 23 render runner;
async UI 76/0 headless и 78/0 render. Два PNG осмотрены. Новых diagnostics нет,
manifests сверены. Независимое ревью финального diff: APPROVE (game_reviewer).
Отчёт/validation/review-result/финальный SHA — `test_reports/attack-header-20260926/`.
Первый адресный тест уточнён: после удара допустим новый прогноз движения;
production не менялся. Финальный snapshot — `test_reports/demo-5104b1e0e74d44868b546320a32fcade/project`.
Ручной микроплейтест не запрашивался; общая приёмка ядра и backlog не закрыты.

## Выбор союзника из атаки — 2026-09-26

Base main `2f616c04d335135a3851627e23d6753d4ec39cd6`, чистый старт. Пользователь
уточнил наблюдение про толчок: при первом клике другой боец не выбирался, и
поручил переключать его сразу. BattleDemo направляет клик по живому своему бойцу
в обычный выбор и движение, отменяя прежний прогноз без submit/расхода/отказа.
Ядро атаки и расчёт направления не менялись. Правила — [TACTICAL_BATTLE](TACTICAL_BATTLE.md).
Прежняя передача точно сохранена в [архиве](CODEX_HANDOFF.history-20260926-9.md).
Проверки/ревью/финальный SHA — `test_reports/ally-selection-20260926/`.
Godot 4.7.2: import/startup/full/render — 74 PASS, core 9440/0, 23 render runner;
тактический UI 270/0 headless и 291/0 render, async UI 57/0 и 59/0. Один PNG осмотрен.
После snapshot полного прогона уточнён только cleanup неуспешного теста; финальные
import/async UI повторены. Старый UI с новым тестом даёт ровно два ожидаемых FAIL.
Baseline diagnostics совпали, новых нет. Reviewer недоступен из-за лимита агентов
(включая повторное обращение к прежнему); выполнена самостоятельная замена ведущим,
независимое APPROVE этого этапа не заявляется. Production manifest совпал.
«Ну и едем дальше» разрешает продолжить работу без отдельной приёмки этой правки;
не означает приёмку всех механических границ ядра или запуск будущего backlog.

## Контратака K12 — 2026-09-26

Base main `293de676bd92fc1a349a3d969a057965c6e5c0c3`, чистый старт. Пользователь
выбрал «Общий»: контратака, Оппортунист и Прикрытие делят один заряд; ответ
сохраняет стойку. Правила принадлежат [COUNTERATTACK_K12](COUNTERATTACK_K12.md).
Прежняя передача точно сохранена в [архиве](CODEX_HANDOFF.history-20260926-8.md).
Реализованы перк/режим, совместимый codec, ответ после всего исходного каскада,
прогнозы, worker, UI и BT. Godot 4.7.2: составная полная матрица 74 PASS,
core 9440/0, codec 53/0, контратака 220/0; 23 render runner, новый UI 27/0,
два PNG осмотрены. Baseline diagnostics совпали, новых нет.
Независимое ревью: после замечания о capability counter_strike добавлена
проверка reaction_strike и два regression-сценария; итог APPROVE. Полный прогон
предшествовал этому ограниченному исправлению, финальные import/контратака
повторены отдельно; manifest подтверждает только эти два изменённых файла.
Один общий пользовательский плейтест подготовлен; отзыв ещё не получен.
Это не приёмка всего ядра и не новый замер плавности. Отчёт, составная матрица,
review и финальный SHA/status — `test_reports/k12-20260926/`.

## Приёмка текущей плавности — 2026-09-26

После единого запуска пакета `97ed30af298e8fd2cd2217f01b750ce1fdd3de78`
пользователь сообщил: «Сейчас ок, едем дальше». Текущая плавность общего боя
принята как достаточная для продолжения ядра; повторный плейтест этого
исправления не требуется. Это не гарантия FPS на всех состояниях и не приёмка
всех ещё не проверенных границ C1/D3/D4/D5 или будущих механик.
Технические результаты предыдущего пакета остаются в записи ниже.
Прежняя передача точно сохранена в [архиве](CODEX_HANDOFF.history-20260926-7.md).

## Исполнение общего боя вне render — 2026-09-26

Base main `89b1225bbbe830173fef0db1347c5dfdbdf08e59`, чистый старт, без push.
Основной общий бой передаёт session одному worker; отрисовка использует значения
последнего завершённого состояния. Callback audit, sync fallback и join до reset/
выхода сохраняют прежние команды и guards. Владелец — [BATTLE_EXECUTION_UI](BATTLE_EXECUTION_UI.md).
Прежняя передача точно сохранена в [архиве](CODEX_HANDOFF.history-20260926-6.md).

Godot 4.7.2: составная полная матрица 72 PASS, core 9440/0, 22 render runner,
worker 117/0, UI 20/0 headless и 22/0 render; два PNG осмотрены. Старые проверки
визуалов переведены с live identity на ID; ожидания async UI и null в D4 menu
исправлены, соответствующие runner повторены. Baseline diagnostics совпали,
новых нет; manifest финального кода совпал. Независимое APPROVE и аудит ведущего.
A/B: 8 окон на версию, медианный пик кадра движения 52→28 мс, удара 76→26,
конца хода 49→27, тяжёлого шага ИИ 81→26; fingerprint/RNG/counters равны.
Один сценарий/машина, не FPS и не гарантия; полная плавность не принята.
Единый пользовательский плейтест подготовлен, результат ещё не получен.
Отчёт/матрица/A/B/ревью: `test_reports/execution-smoothness-20260926/`.
Итоговый snapshot: `validation-final/project` внутри этой папки.

## Снижение стоимости live исполнения — 2026-09-26

Base main `a22ae10cca13974f4ada1eb80dd89f45a80af05e`, чистый старт, без push.
Общий snapshot избегает повторного копирования/проверки локального board DTO;
scalar copy рекурсивен только для контейнеров. Призыв и поднятие используют
проверенную DTO-проекцию ожидаемого изменения вместо второго полного runtime.
Весь post-state/callback checkpoint и реальный preview сохранены. Владельцы —
SUMMON_ITEM, ENVIRONMENT_D5, ARCHITECTURE. Прежняя передача точно сохранена
в [архиве](CODEX_HANDOFF.history-20260926-5.md).

Godot 4.7.2: единый import/startup/full, 69 headless записей, core 9440/0;
новые copy/capture/checkpoint 12/0,30/0,70/0. Девять связанных render runner PASS;
два PNG осмотрены. Старые diagnostics core совпали, новых нет; source manifests
и базовый commit для A/B сверены. Независимое APPROVE и ревью ведущего.

Чистый A/B с рендером, восемь окон на версию: медианный пик кадра движения
77 → 61 мс, удара 110 → 88, конца хода 74 → 56, призыва врага 161 → 102.
Fingerprint/RNG/counters итогового боя равны. Это новый замер на одной машине,
его абсолютные числа не сравниваются с прежним этапом; не FPS/гарантия плавности.
Live очередь по-прежнему синхронна, полная плавность и общий плейтест открыты.
Следующий крупный пакет — безопасное отделение представления от исполнения.
Отчёт, матрица, A/B и остаток: `test_reports/live-smoothness-20260926/report.md`,
`validation.json`, `benchmark-final/`; full snapshot:
`test_reports/demo-421406f2de014b5d8cbc4d9f5e3d0ff4/`.

## Сокращение микрофризов общего боя — 2026-09-26

Base main `e0fbd733895da7d1446d14a4d520d943fff62fde`, чистый старт, без push.
Ответ на жалобу пользователя: локальные hints для панели/BT, строгий допуск
сохранён; фоновые прогнозы стойки/реакций, обоих применений M3, поднятия/брони;
ускорен успешный raw snapshot walk. Контракты — ATTACK_FORECAST/ITEM_USE_M3/D5.
Прежний HANDOFF точно сохранён в [архиве](CODEX_HANDOFF.history-20260926-4.md).

Godot 4.7.2: 66 headless записей матрицы закрыты, core 9440/0, worker 58/0,
walker 239/0, новый async UI 13/0; 21 render runner, async UI 15/0.
Первый full snapshot `test_reports/demo-a1858ef83a6448208208d76aba42d102/`
остановился после core на BT-проверке повреждённого fixture. Исправлен выбор
SUMMON: hint отсекает локальный отказ, подходящий кандидат проверяется строго.
Tactical 270/0 и 291/0, K10 323/0, K11 218/0; остаток матрицы выполнен адресно.
Незатронутое ядро повторно не запускалось. Старые три diagnostics core совпали,
новых нет. Независимое APPROVE после финального BT fix; три PNG осмотрены.

Чередующийся A/B с рендером на одной машине, восемь окон на версию:
медианный пик кадра hover лечения 109 → 17 мс, призыва 135 → 17, стойки 53 → 18;
refresh 57 → 33, движение 97 → 58, удар 103 → 79. Fingerprint/RNG/counters
итогового боя совпали. Это интервалы выбранного сценария, не FPS и не гарантия.
Полная плавность не достигнута/не принята: live очередь синхронна, шаг призыва ИИ
остаётся около 110 мс. Дальнейший приоритет — исполнение команд без обхода guards.
Пользовательская приёмка K8–K11 остаётся общей и открытой.

Отчёт, сверка исходников, матрица, замеры и ограничения —
`test_reports/smoothness-20260926/report.md`, `validation.json`, `benchmark3/`.
Финальные production snapshots — `final-headless/project`, `render2/project`;
полный snapshot отличается только исправленным BT, проверенным отдельно.

## K11: оглушающий удар и независимые иммунитеты — 2026-09-26

Base main `7ad88d491b3d738e8c471018404c31bed61ef1fa`, чистый старт, без push.
Пользователь подтвердил наложение оглушения и два иммунитета одним пакетом.
[CONTROL_PACKAGE_K11](CONTROL_PACKAGE_K11.md) владеет правилами; общий бой
K10/K9 получил действие, назначения перков, BT и полный прогноз/журнал.
Путы и оглушение используют общий ControlApplyCommand, совместимый с K8.
Прежняя передача сохранена точно в [архиве](CODEX_HANDOFF.history-20260926-3.md).

Godot 4.7.2 import/startup PASS; 64 headless записи матрицы закрыты. Полный
снимок `test_reports/demo-3ca71b262e2f4db68e7329c6582ec770/` прошёл 61 запись,
затем остановился на устаревшей ожидаемой фразе HP-gate в тесте K8. После её
уточнения остаток (K8 UI, движение, инициатива) завершён адресно, ядро не повторялось.
Core 9440/0; K11 218/0; codec 77/0, включая финальную проверку binary/JSON bytes
schema1. K8 42/0; K10 323/0; worker 47/0. Прежние 3 legacy diagnostics совпали,
новых нет. 17 render UI runner прошли. После выявленного на PNG растяжения roster
ограничена ширина строк и HP поставлен перед длинными перками; K11/K10/async UI
повторены headless/render: 19/0 и 21/0, 45/0 и 49/0, 32/0 и 34/0.
Два итоговых PNG осмотрены; полные подписи доступны в tooltip/осмотре.

Независимый game_reviewer: APPROVE, включая последнюю UI-правку; ведущий проверил
контракты/очередь/codec/preview. Отчёт `test_reports/control-package-20260926/`:
focus*, full-launcher, final-ui, layout2-ui, review.md, diagnostics.json,
source-coverage.json, handoff-archive.json, context-volume.json, completion.md.
Manifest ядра совпадает; последующие изменения только UI/тестов подтверждены
соответствующими снимками. Входные документы в пределах ориентиров, уникальные
ограничения/неполная приёмка сохранены. Один общий плейтест K8–K11 открыт;
технические результаты не объявляют готовность всего ядра или всех переходов.

## Фоновый прогноз атаки — 2026-09-26

Base main `cb66d1d2448e63f2b5093812ce912c101776427a`, чистый старт, без push.
Пользователь сообщил о долгом прогнозе, затем ответил «это пока ок» и попросил
продолжить после обрыва связи. Это ограниченный отзыв об улучшении, не полная
приёмка K10/ядра. Прежняя передача сохранена точным отдельным
[архивом](CODEX_HANDOFF.history-20260926-2.md).

Обычный удар/руна/K8 используют detached AttackForecastWorker с прежним реальным
исполнением; UI заменяет ожидающую цель и отбрасывает старый результат.
SpatialRules.Guard не десериализует повторно неизменные canonical stats;
изменение DTO/selected values возвращает прежний fallback. Контракт ожидания —
[ATTACK_FORECAST](ATTACK_FORECAST.md#ui-и-приёмка), устройство — ARCHITECTURE.

Godot 4.7.2 import/startup PASS. Полная headless матрица закрыта: 61 запись
включая import/startup/core, core 9440/0, K10 323/0, worker 47/0, stats guard 15/0.
Новый async UI 32/0 headless, 34/0 render; K10 UI 45/0 и 49/0. Render прошли
16 затронутых UI runner. Первые full/render остановились на неверном типе
аргумента в адаптации старого D4 теста; исправлены два вызова helper, D4 56/0,
остаток UI выполнен адресно без повторного core. Production-код не менялся.
Прежние legacy occupied-cell/47 ObjectDB/18 resources совпали с предыдущим core;
новых diagnostics нет. Независимый game_reviewer: APPROVE, включая D4 delta.
Два PNG ожидания/готового прогноза осмотрены, код сверён с manifests.

Отчёт: `test_reports/attack-forecast-perf-20260926/`; полный исходный прогон —
`test_reports/demo-93931bbb3e524a49a25e9176dc891a4f/`, render и адресное завершение —
`render/` и `final-ui/` внутри отчёта. `verification.json` связывает успешные записи
и manifests; `review.json`, `legacy-diagnostics.json`, `handoff-archive.json`
фиксируют отдельные свидетельства. Технические проверки не доказывают все
переходы приложения или окончательную пользовательскую плавность.

Чередующиеся замеры base/current/base/current, по 9 проб без параллельных Godot,
первые 2 отброшены: по 14 проб на версию, исходный K10 Бор → Щит, шесть бойцов.
Медиана синхронного расчёта 102.064 → 91.127 мс; блокировка обработчика наведения
100.695 → 0.550 мс. Теперь отдельно 11.524 мс подготовки на основном потоке;
полная готовность 100.698 → 96.845 мс, во время ожидания проходило 13–15 кадров
headless runner. Это не измерение FPS. Events/steps/snapshot/RNG/counters всех
замеров совпали. Данные — `benchmark-summary.json`, runner — TESTING.

## K10: скрытая атака и общая реакция танка — 2026-09-26

Base main `27657736e6243013526b900f9ac17ec7a71442f8`, чистый старт, без push.
После просьбы объединять работу ядра пользователь подтвердил параметры перков
и совместимость транзита. Представление пути K4 принято («Хорошо, пусть так»),
вся плавность и полные K8/K9 не объявлены принятыми. Новый общий бой F5 наследует
K9; [CORE_REACTIONS_K10](CORE_REACTIONS_K10.md) владеет точными правилами.
Скрытая атака выдаётся только владельцам; Оппортунист/Прикрытие используют
оплачиваемую стойку и общий заряд. Реальные команды работают в preview/live,
включая броню, предметы, контроль, динамический состав и FAULTED prefix.

Godot 4.7.2: import/startup PASS, вся матрица headless/render закрыта.
Исходные full `test_reports/demo-599600f6fe0b4a4a9e211f4fd3ffad32/` и render
`test_reports/demo-33c32610384c40488a5447ba3acc588d/` остановились на старых
ожиданиях K2: F5 и маркеры тыла. Историческая сцена теперь проверяется явно,
а реальный ProjectSettings.main_scene — в K10. Остальная матрица завершена
адресно в `test_reports/core-reactions-20260926/final-ui/`, без повторения ядра.
`final-delta/` проверяет исправления режима/осмотра и полные бои;
`final-presentation/` — последнюю локализацию остановки Оппортунистом.
`verification.json` сопоставляет все 58 headless и 58 render записей с логами,
различия manifests объяснены; актуальный код совпадает с финальным manifest.

Core 9440/0, codec 35/0, K10 323/0, UI 45/0 headless и 49/0 render,
K4 UI 75/0 и 80/0. Новых diagnostics нет; core diagnostics совпали с предыдущим
этапом: occupied-cell/47 ObjectDB/18 resources. Полные партии через штатные
команды/BT завершены: победа активного игрока на раунде 8, поражение пассивного
на 5; итог сериализуется, очередь завершена. Четыре новых PNG осмотрены.
Независимый game_reviewer: APPROVE core/UI и финальных ограниченных поправок.
Ведущий подтвердил интеграцию и матрицу. Плейтест пользователя остаётся открытым.

Диагностический CPU-прогон без параллельных Godot tests: в новом K10 медиана
трёх начальных samples — refresh 58.67 мс, attack preview 134.16 мс; в текущем
старом K9 — 55.31 и 125.95 мс. Сценарии различаются; это единичный замер,
не контролируемый before/after и не FPS. Быстрый пунктир K4 сохранён;
полные синхронные прогнозы остаются. Подробности/проверки/ревью/ограничения:
`test_reports/core-reactions-20260926/`. Прежний HANDOFF — точный
[архив](CODEX_HANDOFF.history-20260926.md), SHA256
`7b542f0c38d11931422557783169a52f458c151c4e6c94ba5b333d093ac6918e`.
Далее один общий бой K10; весь backlog не запускается и ядро не объявляется
завершённым. Новый чат сейчас не обязателен.

## K4: немедленный маршрут до точного прогноза — 2026-09-25

Base main `029e2462d2d9ab756e7a5ac216caafa0bc679449`, чистый старт.
Пользователь подтвердил улучшение скорости после PERF и отметил задержку пути.
Причина: UI скрывал маршрут до завершения полного MoveForecast, включая
ожидание 60 мс. Теперь доступный маршрут path_to сразу виден пунктиром;
готовый результат заменяет его пройденным участком, отказ/отмена очищают.
Точное поведение — [ATTACK_FORECAST §K4](ATTACK_FORECAST.md#k4--прогноз-движения).
Core, очередь, свежий live-клик и изоляция worker прежние.

На трёх клетках геометрия линии была готова лишь через 144.9–157.4 мс,
теперь в обработчике мыши за 1.3–3.0 мс. Полный прогноз по-прежнему занимает
примерно 145–152 мс в этом замере; это не FPS или замер кадровой плавности.
Скрипт, before/after логи, ревью и отчёт — `test_reports/path-hover-20260925/`.

Godot 4.7.2 import/startup/full/render PASS. Full:
`test_reports/demo-89679ac9e7ce40c78361fb115c679f5f/`; render:
`test_reports/demo-f02810eeac7c42dfa9b3b8b0168e18b1/`.
Core 9440/0, K4 UI 75/0 и 80/0. Новых diagnostics нет; прежние core
occupied-cell/47 ObjectDB/18 resources сохранены. Независимый reviewer: APPROVE.
Осмотрены `move-route-pending.png` (пунктир до worker) и
`move-forecast-interrupted.png` (реальное завершение маршрута на смертельных шипах).
Пользовательская приёмка новой линии/общей плавности и полного K8/K9 открыта.
Без push; новый чат не нужен. Прежний HANDOFF — точный
[архив](CODEX_HANDOFF.history-20260925-6.md), SHA256
`88959a6ec5a4fca2d439779c27c1a813fced85f79ed819f138a3e7a8b9474899`.

## K9: исправление общей стоимости снимков — 2026-09-25

Base main `a00a609e00586a6256a2fe2f1b2413b46e3e72cd`, чистый старт, без push.
Отзыв пользователя: игра тормозит при наведении, действиях и ходе врагов.
Общий горячий путь — многократная обработка полного снимка боя.
Raw validator больше не строит пути/сортировки на успехе; исходный walker
сохраняет точный отказ. UnitState shallow-копирует только корень schema6,
восстанавливает только HP_MAX после полной проверки StatsBag и один раз
валидирует итоговый armor/control DTO. Формулы и runtime guards сохранены.

Godot 4.7.2 import/startup/full/render PASS. Full:
`test_reports/demo-0d7f7c64c08b47818a0190d82f6f5571/`; render:
`test_reports/demo-715f274940654c39a3d412eb266274ff/`.
Core 9440/0; parity walker 239/0, unit snapshot 61/0; K9 81/0,
UI 24/0 и 28/0, summon composition 45/0. Новых diagnostics в этих прогонах нет;
прежние core occupied-cell/47 ObjectDB/18 resources сохранены.
PNG `core-forecast` и `batch-summon-forecast` осмотрены.
Независимый game_reviewer дал APPROVE фиксированному production diff;
ведущий проверил HP codec, отказ/raw graph и неизменность результатов боя.

Воспроизводимый runner — `tools/demo/profile_core_battle.gd`, порядок — TESTING.
Пять чередующихся запусков каждой версии с одинаковой CPU affinity дали медианы:
начальное обновление панели 103.9 → 75.5 мс, тяжёлый прогноз атаки
211.9 → 155.4 мс, реальная атака 115.4 → 104.1 мс.
Подробные значения — benchmark.json; времена зависят от нагрузки,
отдельные максимумы не улучшились. Состояния/RNG/counters всех партий совпали.
Замеры, логи, сравнение baseline, ревью и manifests —
`test_reports/k9-performance-20260925/`. Время CPU не объявляется FPS
или полной приёмкой плавности; тяжёлые синхронные прогнозы остаются.
Один общий пользовательский бой K8/K9 остаётся сценарием ручной приёмки.
Прежний HANDOFF сохранён точным [архивом](CODEX_HANDOFF.history-20260925-5.md),
SHA256 `09615adb66d73d72d27be6cbb77f12c57d284f078c3d716135f3bb98584559bf`.

## K9: крупный боевой пакет вместо микросрезов — 2026-09-25

Base main `1a127c5d5c3416289f6f8f9bdc87876a42af3f80`, чистый старт, без push.
Прежний HANDOFF сохранён точным [архивом](CODEX_HANDOFF.history-20260925-4.md).
Пользователь поручил группировать близкие механики, выполнять общую проверку
и давать один крупный плейтест; новый чат только при реальной необходимости.

[CORE_BATTLE_BATCH_K9](CORE_BATTLE_BATCH_K9.md): расстановка перед основным K2,
печать в составе брони/кровотечения/среды и общего лимита с поднятием тела,
прогноз восстановления брони настоящей командой. Добавлен восьмой слот;
Enter старта не срабатывает второй раз на отпускании кнопки. Старые формулы,
цены, длительности, M1/D5 nullable control, D4 и frozen сохранены.
CORE_READINESS перегруппирован по зависимостям, повторные описания K3–K8
заменены указателями на владельцев; уникальные границы K1/K2 сохранены.

Godot 4.7.2 import/startup/full/render PASS. Full:
`test_reports/demo-3dfc72b8f53641c0bbcd440ccdd72f7f/`; render:
`test_reports/demo-a88aeac54a8341a38d517dea1452a003/`.
Core 9440/0; K9 81/0, UI 24/0 и 28/0; summon composition 44/0 в общих
копиях и 45/0 после усиления изоляции DTO/occupancy/live counters.
Последнее усиление проверено адресно; production-код совпадает с обоими manifests,
единственная последующая содержательная разница tests — этот runner.
Новых diagnostics нет; прежние core occupied-cell / 47 ObjectDB / 18 resources
сохраняются. Четыре новых PNG осмотрены. Два размещения автоматизированно
проходят бой до исхода; пользовательская приёмка этим не подменяется.

Независимый game_reviewer дал APPROVE K9 и ранее не прошедшему независимое
ревью K8; после усиления двух тестовых assertions APPROVE подтверждён.
Ведущий проверил admission/снимки/границы хода и manifest parity.
Отчёт — `test_reports/core-batch-20260925/` (review, verification, visual review,
manifest audit, context sizes, completion). CORE_READINESS: 24080 → 18280
символов LF; это размер текста, не измерение токенов. Входные правила/вопросы/
неполная приёмка сохранены; рост PROJECT_CONTEXT в пределах ориентира.
K8/K9 ждут одного общего пользовательского боя. Дальнейшие пакеты имеют
открытые правила; весь будущий backlog не объявлен готовым.

## K8: наложение пут и направление карты комнат — 2026-09-25

Исходный base main `3a99cc4698088c49ea117260e390b918c95f7b12`, чистый старт.
Пользователь подтвердил карту выбора следующих комнат и поручил продолжить ядро.
Направление карты закреплено отдельным `11a2f95` в DESIGN_DIRECTION U14/§7;
карта не реализована, D4 остаётся линейным прототипом.

K8 добавляет Опутывающий удар и слот 7 в K2, включая реальный прогноз и ввод.
Правила наложения/повтора/истечения и порядок относительно толчка/реакций —
[ENTANGLE_ATTACK_K8](ENTANGLE_ATTACK_K8.md), статус — [CORE_READINESS §K8](CORE_READINESS.md#k8--наложение-пут-ударом).
Прежние атаки, формулы, цены, ControlState и snapshot-схемы сохранены.

Godot 4.7.2 import/startup/full/render PASS. Full:
`test_reports/demo-0752ffe1c42f4e84a8431518c4646d01/`; render:
`test_reports/demo-1f68d2f5040847cbb30321388f140f10/` — оба exit 0.
Core 9440/0, K2 session 196/0, K2 UI 53/0 headless и 58/0 render;
K8 42/0, новый UI 22/0 headless и 25/0 render. Три новых PNG осмотрены,
финальные файлы побайтно совпали с адресным render-прогоном.
Все 427 программных файлов совпадают с обоими manifests. Новых diagnostics нет;
старые occupied-cell/47 ObjectDB/18 resources совпали с K7.

Scout выполнил адресный поиск; coder написал внутреннюю команду и runner;
ведущий интегрировал очередь/прогноз/UI, исправил fixtures и выполнил проверки.
Запуск game_reviewer отклонён инструментом: `agent thread limit reached`.
Вместо независимого ревью ведущий выполнил самостоятельное по 22-файловому
manifest; блокирующих замечаний не найдено. Независимого APPROVE нет.
Diff/ссылки/архив/объём проверены; отчёт: `test_reports/k8-entangle-20260925/`.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260925-3.md), SHA256
`325f08df25886a35fc2998a7ebfafe17c21b0abf633dda2d6e02fb8c13409019`.
K8 ждёт пользовательского плейтеста; ядро не завершено. Push не выполнялся.

## K7: пользовательская приёмка — 2026-09-25

Base main `919c2949f61cf00a1d1919aa8e92330df238a260`, чистый старт.
Пользователь подтвердил: «K7 ок». Статус и границы приёмки обновлены в
[CORE_READINESS §K7](CORE_READINESS.md#k7--пробивание-в-общем-бою-ядра).
Код и будущие правила не менялись; следующий механизм не запускался.
Проверки этапа: diff, ссылки, точность архива и объём входных документов;
Godot не запускался. Отчёт — `test_reports/k7-acceptance-20260925/`.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260925-2.md).
Прежние ограничения ядра сохранены; далее обсуждение дизайна. Push не выполнялся.

## Уточнение дизайна танка, скрытой атаки и цикла забега — 2026-09-25

Base main `b41242b4f52d38163b392ed62f68630b8b659e3a`, чистый старт.
После сообщения о тестировании K7 пользователь обсудил дальнейшую концепцию;
само сообщение не содержит отдельной оценки результата K7.
Подтверждённые направления и открытые вопросы обновлены в
[DESIGN_DIRECTION §2/§6](DESIGN_DIRECTION.md); будущие правила танка и скрытой
атаки — [TACTICAL_DESIGN_NEXT §3/§8](TACTICAL_DESIGN_NEXT.md).
Код, текущий C1/D4, числа и очередь боя не менялись; новые механики не запускались.
Для текста проверены diff, ссылки, объём входных документов и точность архива.
Godot повторно не запускался, технические результаты K7 остаются датированными
предыдущим этапом. Отчёт — `test_reports/design-defense-sneak-20260925/`.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260925.md), SHA256
`dc6633af11279728b4191d37d04a06519d19ec4beb53524db6be08f3696d86a7`.
Следующий срез не выбран; прежние границы приёмки ядра сохранены. Push не выполнялся.

## K7: пробивание в общем бою ядра — 2026-09-24

Base main `68f8d3a64cd0839aab78c4beaaa5c5f850719266`, чистый старт после приёмки K6.
По поручению продолжить ядро выбран перенос существующего клинка M4 в K2.
Бор получает каталоговый предмет через штатную экипировку до начала боя;
база оружия 0 + предмет 4 сохраняют прежний итог 4. Пробивание 50 приходит
от активной вещи. Контракт — [M4 §K7](ARMOR_PIERCING_M4.md#k7--клинок-в-общем-бою-ядра),
состав/остаток — [CORE_READINESS §K7](CORE_READINESS.md#k7--пробивание-в-общем-бою-ядра).
Команды, очередь, формулы, цены, схемы и профиль D4 не менялись.

Godot 4.7.2: full `test_reports/demo-48c9a71a7b7b45f8855573abdd944177/`, render
`test_reports/demo-a5302c7deadd475b9c728b320e322bf7/` — exit 0; import/startup
и все runner PASS. Core 9440/0, сессия K2/K7 196/0, UI headless 53/0,
render 58/0; M4 79/0 и расчёт 15/0, K1 атаки 77/0 и ходы 40/0.
Пять PNG осмотрены. Legacy core diagnostics совпадают с K6: occupied-cell,
47 ObjectDB/18 resources; новых diagnostics нет. Все 421 программный файл
совпали с обоими manifests прогонов.

Scout нашёл точку сборки до запрета equip; кодер выполнил hook/клинок/сессию,
ведущий — ввод/PNG/контракты, аудит источника stats, очереди, forecast и restore.
Проверены один экземпляр, отсутствие накопления, независимость вложенных
определений, полный preview/live, иммунитет/D3 gate и отказ/FAULTED prefix.
Независимое ревью фиксированного результата — APPROVE, блокирующих замечаний нет;
все 10 проверенных файлов совпали с review manifest.
Отчёт/manifest/аудит/PNG — `test_reports/k7-m4-combination-20260924/`.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260924-16.md), SHA256
`2fac3747069051cc2e127bfaa1489c9845d35a58380d9a1c6d0933a3c1040177`.

K7 ждёт плейтеста: Бор → Щит (15 HP, шипы, иммунитет); после reset Бор E5 →
Дозорный F5 (5 HP, два тика кровотечения). K5/K6 приняты; задержка K4 отложена,
плавность не принята. Ядро не завершено; прежние ограничения приёмки сохранены.
Данный срез не переносит профиль/маршрут D4 в K2. Push не выполнялся.

## K6: пользовательская приёмка — 2026-09-24

На main `68f8d3a64cd0839aab78c4beaaa5c5f850719266`, при чистом дереве,
после инструкции F5 → наведение «2 Защита» → клик пользователь ответил
«Ок едем дальше». Плейтест K6 принят, поручено продолжить ядро.
Отзыв не заявляет проверки всех переходов приложения или завершения ядра.
K5 принят; задержка K4 отложена, плавность не принята. K3 только «Пока ок»,
повтор UI K2 не заявлен; прежняя неполная приёмка C1/D3/D4/D5 сохранена.
Технические свидетельства K6 — раздел ниже и `test_reports/k6-guard-forecast-20260924/`.

## K6: прогноз охранной стойки — 2026-09-24

Base main `0a89bdf3abb4fbd06992709877bc76f5775be23c`, чистый старт после приёмки K5.
По поручению «И едем дальше» ведущий выбрал прогноз существующей GuardCommand.
API/DTO/изоляция/ввод — [ATTACK_FORECAST §K6](ATTACK_FORECAST.md#k6--прогноз-охранной-стойки),
состав и остаток — [CORE_READINESS §K6](CORE_READINESS.md#k6--прогноз-охранной-стойки).
Наведение на слот 2 показывает расход/остатки и стойку до/после либо отказ.
Клик/клавиша 2 исполняют свежую команду; цена, длительность, защитные формулы,
очередь и save/codec сохраняют прежние правила. Будущие действия не моделируются.

Godot 4.7.2: full `test_reports/demo-934a1128e4044a788116e31e79b2ec7a/`, render
`test_reports/demo-4cf08ab5545946acae822de7b2788390/` — exit 0; import/startup
и все runner PASS. Core 9440/0, K6 55/0, UI headless 42/0 и render 46/0;
K5 100/0, K4 520/0, M3 forecast 658/0, AttackForecast 166/0. Четыре K6 PNG осмотрены.
Legacy core diagnostics совпали с K5: occupied-cell/47 ObjectDB/18 resources;
новых diagnostics нет. Все 416 программных файлов совпали с manifests прогонов.

Scout нашёл UI входы; кодер выполнил core/session/runner, ведущий — UI/ввод,
интеграцию и аудит очереди/прогноза/restore. Добавлен реальный terminal сценарий:
стойка уже оплачена, лимит очереди останавливает ArmorEndBattle cleanup;
forecast/live совпадают по prefix, готовых units нет, UI показывает отказ.
Независимое ревью фиксированного результата — APPROVE, блокирующих замечаний нет;
все 15 проверенных файлов совпали с review manifest.
Отчёт/manifest/аудит/четыре PNG — `test_reports/k6-guard-forecast-20260924/`.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260924-15.md), SHA256
`e8aec3c4eb0ed9097404fe0fd1cbdcbd066d18c7ceb964e0f4e0e0eec9d3486b`.
K6 ждёт плейтеста; K5 принят, K4 задержка отложена. Ядро не завершено,
прежние пробелы/ограничения приёмки сохранены. Push не выполнялся.

## K5: пользовательская приёмка — 2026-09-24

Base main `bf4a790bdb863a677a4457c0de34f9074ee22ab5`, чистое дерево.
После инструкции проверить прогноз на A4, отсутствие расхода до клика,
совпадение исполнения, отказ на B4, Esc и прокрутку пользователь ответил
«Все ок». Плейтест K5 принят; отдельных измерений задержки и проверки всех
переходов приложения этот отзыв не содержит. Следом поручено: «И едем дальше».
Состояние готовности обновлено в [CORE_READINESS §K5](CORE_READINESS.md#k5--прогноз-поднятия-тела).
Задержка K4 остаётся отложенной; прежние пробелы ядра и неполная приёмка сохранены.
Изменена только документация; diff, ссылки, размер входных файлов и точность
архива проверены, Godot и прежние тесты не повторялись.
Отчёт — `test_reports/k5-playtest-20260924/`; технические свидетельства K5 —
`test_reports/k5-raise-forecast-20260924/`.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260924-14.md), SHA256
`96c558f0a801323657cc35675b1a449e4dc927b29eb6c159cdfef1a91f43983f`.
Push не выполнялся.

## K5: прогноз поднятия тела — 2026-09-24

Base main `46eff23b94c077938357bb991df1dc11fee6e3bf`, чистый старт. Пользователь
сообщил, что заметная задержка пути K4 осталась, отложил её и поручил продолжить.
Ведущий выбрал прогноз существующего поднятия D5. Плавность K4 не принята.
Результат и границы — [ATTACK_FORECAST §K5](ATTACK_FORECAST.md#k5--прогноз-поднятия-тела)
и [CORE_READINESS §K5](CORE_READINESS.md#k5--прогноз-поднятия-тела).
Настоящий RaiseCorpseCommand исполняется на изолированной копии, отдельный DTO
показывает расход/тело/нового pending помощника; клик создаёт свежую команду.
Прежние API, D5/M1/M3, формулы, цены и save/codec сохранены.

Godot 4.7.2: full `test_reports/demo-6c623683cb3744e3801b8bc08ebfd2ef/` и render
`test_reports/demo-29dcd11140c449abae7588a922f359c0/` — exit 0, import/startup и
все runner PASS. Core 9440/0, K5 100/0, UI K5 headless 28/0 и render 32/0;
K4 520/0, UI K4 65/0 и 69/0, M3 forecast 658/0, AttackForecast 166/0.
Legacy core сохранил occupied-cell/47 ObjectDB/18 resources; новых diagnostics нет.
Четыре K5 PNG осмотрены. Проверены D5/K2 preview/live, изоляция/RNG/ID/admission,
min-ID тела, отказы, restore/cleanup, terminal FAULTED prefix; UI cache/refresh,
свежий клик, смены режимов/фазы/сценария, reset/выход и прокрутка.

Кодер выполнил core/session и адресный runner; ведущий — UI, интеграцию и
критический аудит затронутых границ очереди/прогноза/восстановления.
Независимое ревью фиксированного патча — APPROVE, блокирующих замечаний нет.
Отчёт, manifests, ревью и четыре PNG — `test_reports/k5-raise-forecast-20260924/`.
Прежняя передача сохранена побайтно в [архиве](CODEX_HANDOFF.history-20260924-13.md),
SHA256 `cb3371f2a6c096d63d48fc2b914a575b9f92bd120ae78ce3713a88767a8ba44b`.
K5 ждёт плейтеста; ядро не завершено, прежние пробелы/неполная приёмка сохранены.
Общий runtime статусов/прогноз всех действий и цепочки не добавлены. Push не выполнялся.

## K4: отзыв о задержке hover — 2026-09-24

Base main `8667b81e38d666519a5fbd020a497ac7ae198190`, чистый старт. Пользователь
сообщил о подтормаживании тайлов. Изолированное измерение Godot 4.7.2 показало
~107 мс обработки hover; главный расход — snapshot/restore и настоящий submit,
а не поиск пути. UI теперь объединяет быстрые hover, через 60 мс готовит
изолированный пакет и передаёт один расчёт worker. Устаревшие поколения
отбрасываются; клик свежий, pending не показывает готовый путь/HP. Лёгкое
обновление визуалов сохраняет узлы и доступность. Поведение/владение —
[ATTACK_FORECAST §K4](ATTACK_FORECAST.md#k4--прогноз-движения), ARCHITECTURE.

Full `test_reports/demo-4c42ba6544b24671a8475898c5773360/` и render
`test_reports/demo-87e2b3a12e0f490dbbaa34b414dc53f9/`: exit 0, import/startup
и все runner PASS; core 9440/0, K4 520/0, AttackForecast 166/0,
UI headless 65/0, render 69/0. Четыре PNG осмотрены. Legacy core сохранил
occupied-cell/47 ObjectDB/18 resources; non-legacy без новых ошибок/leaks.
Дополнены worker parity/изоляция/закрытие, ввод во время расчёта и отбрасывание
stale при refresh без revision, клике, reset/режиме/фазе/сценарии/выходе.
Прогноз остаётся настоящим исполнением, с полными DTO и FAULTED prefix.

Game_scout исследовал dispatch; game_coder выполнил визуалы и worker-тесты;
ведущий — main/worker границу и интеграцию. Независимое ревью фиксированных
14 файлов — APPROVE, без блокирующих замечаний; критический аудит изоляции и
lifecycle выполнен ведущим. Реальные worker проверены на Windows/Godot 4.7.2,
не заявлена приёмка других платформ или длительного плейтеста.

Input callback после исправления ~1 мс; начальный capture всё ещё ~17 мс,
результат приходит позже. Это не измерение общего frame time/60 FPS. Отчёт,
логи/профиль, manifests, ревью и итоговая сверка — `test_reports/k4-hover-perf-20260924/`.
Точная прежняя передача — [архив](CODEX_HANDOFF.history-20260924-12.md), SHA256
`622a1de391ec9aa45c9b3a87ea6cf79214c61bf6dedc25ac0aeac734452310a3`.
K4 ждёт повторного плейтеста; прежние границы K2/C1/D3/D4/D5 и незавершённость
ядра сохранены. Правила/цены/save/очередь/frozen не менялись. Push не выполнялся.

## K4: прогноз движения — 2026-09-24

Base main `ae6c2bab1e590c839835fb774e4963283f5caf88`, входное дерево чистое.
После K3 пользователь сообщил «Пока ок»; это ограниченный отзыв, без заявления
полной граничной приёмки. Следующий предложенный срез движения поручен «Давай».
Реализован MoveForecast для настоящего MoveCommand на общей изолированной копии.
APPLIED/INTERRUPTED показывают фактические клетку/путь/ресурсы/последствия,
FAULTED оставляет диагностический prefix без готового результата. Hover не меняет
live, клик заново ищет путь; AttackForecast/M3, правила/цены/формулы/codec сохранены.
Владельцы — ATTACK_FORECAST §K4, CORE_READINESS §K4, ARCHITECTURE.

Game_scout адресно нашёл UI/test точки; game_coder выполнил ограниченный core API,
ведущий — session/UI, проверки, контракт и критическую интеграцию forecast/queue/save.
Независимый game_reviewer — APPROVE на 18 записанных файлах; их hashes после
финальных прогонов совпали. На момент ревью full/render ещё выполнялись,
их окончательный результат проверил ведущий. Прежний HANDOFF — точный
[архив](CODEX_HANDOFF.history-20260924-11.md), SHA256 исходной рабочей копии совпал.

Godot 4.7.2, full `test_reports/demo-db8e21c38f9841a28d7c539ac968fdcd/`
и render `test_reports/demo-1ce0365af7b5488e9218340afcce6617/`: exit 0,
import/startup и все runner PASS. Core 9440/0; K4 465/0;
UI headless 25/0, render 29/0; AttackForecast 166/0. Старые diagnostics core
(occupied-cell/47 ObjectDB/18 resources) точно совпали с K3; non-legacy без новых
ошибок/leaks. Проверено совпадение 206 исходников scripts/tests/scenes/tools
(без UID) каждого прогона с финальными; UID новых тестов сгенерированы отдельно.

Полные snapshots/events/steps/RNG/counters/admission, repeated isolation,
транзит/падение/шипы/предметная реакция, отказы/INTERRUPTED/FAULTED prefix,
terminal cleanup, pending/готовый custom M1 helper и restore/DTO проверены.
Ввод проверяет hovering/scrolling/инвалидацию, осмотр/режимы/фазу/reset, смену
K2 → полигон во время ИИ, реальные клики движения и падения. Осмотрены четыре
PNG: шипы, прерванный смертельный путь, отказ по бюджету, падение в полигоне.
Техническая приёмка не заменяет пользовательский плейтест K4 и всего ядра.

Отчёт, manifest ревью, сверка исходников, объёма/ссылок и prompt —
`test_reports/k4-movement-20260924/`. Прежние пробелы K2/C1/D3/D4/D5 сохранены.
Прогноз поднятия, новые правила падения/цепей и следующий механизм не запускались.
Push/sidebar tasks/расписаний не было.

## K3: прогноз лечения и призыва — 2026-09-24

Base main `4cc1dfaf27fc4a96de58efa25f6ceefef59ab67f`, входное дерево чистое.
По поручению «Продолжай» реализован ItemUseForecast для двух прежних M3-команд.
ForecastSimulation разделяет изоляцию с AttackForecast, сохраняя его API;
новый помощник представлен before=null и after с identity/owner/pending.
Фазовые gates чистые, live-клик создаёт свежую команду; броня по-прежнему
запрещает печать, лечение проверено также в K2. Правила/формулы/codec v1–v6
не менялись. Владельцы API и границ — ATTACK_FORECAST/M3/CORE_READINESS.
Game_coder выполнил ограниченный UI/runner, ведущий — core/session, механические
проверки и интеграцию. Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260924-10.md).

Full `test_reports/demo-6113553ff71a4557a245c4f39dbdc408/` и финальный render
`test_reports/demo-cbbd43a2f123412ab5610abfb76ee592/` завершились exit 0, все runner PASS.
Core 9440/0; K3 mechanical 658/0; AttackForecast 166/0. Прежние diagnostics
legacy core: occupied-cell/47 ObjectDB/18 resources; новых ошибок/leaks в non-legacy нет.
После full изменились только BattleDemo и его новый UI runner: PNG выявили
вытеснение action bar совместно видимыми журналом/прогнозом, исправлены также
переходы hover. Финальный render проверил все non-core runner на исправленном UI;
сравнение 396 игровых исходников и точные manifests — в отчёте этапа.

Независимое ревью исходного фиксированного результата не нашло runtime-блокеров,
но потребовало перенести capture K2 до очистки прогноза. Исправлен только порядок
снимка в тесте; финальные адресные headless 25/0 и render 29/0 без ошибок/leaks.
Ведущий осмотрел четыре финальных PNG: лечение обычного боя/K2, прогноз печати и
фактический помощник. Реальный ввод проверяет отказ/отмену/очистки, границы панели
и смену K2 → полигон во время ИИ с закрытием старой и неизменностью новой сессии.
Финальный game_reviewer — APPROVE после сверки узкой правки и логов.

Отчёт, финальные PNG/логи и source/review manifests —
`test_reports/k3-implementation-20260924/`. Технические проверки не являются
ручной приёмкой K3 или всех границ ядра; прежние ограничения K2/C1/D3/D4/D5
сохранены в CORE_READINESS. Следующий механизм не запущен; push/sidebar tasks/
расписаний не было. Diff/ссылки/объём/точность архива проверены перед коммитом.

## Предложение K3: прогноз применений M3 — 2026-09-24

Base main `ce6c233ceebe05f970dd40a08bdb7a4a676d4676`; HEAD совпал, дерево чистое.
По CORE_READINESS и DESIGN_DIRECTION §7 предложен ограниченный прогноз лечения
и призыва существующими командами M3. Пакет и критерии — CORE_READINESS §K3;
это не поручение реализации. Адресно сверены AttackForecast, ItemUseAction,
BattleTacticalSession и команды предметов: новое появление требует расширения
результата, запрет печати при броне сохраняется. Правила игры/код не менялись.
Прежний HANDOFF сохранён точным [архивом](CODEX_HANDOFF.history-20260924-9.md).
Diff, ссылки, объём входных документов и точность архива проверены;
отчёт — `test_reports/k3-proposal-20260924/`. Godot/игровые тесты и независимое
ревью не запускались: этап документальный. Прежние PASS и ручная приёмка
не расширены. Push/sidebar tasks/расписаний не было.

## Плейтест K2: тыл и возврат в движение — 2026-09-24

Base main `985ea1935e8ef8621da58f5edff55bc9ba48f4f0`, входное дерево чистое.
Пользователь подтвердил прогноз/урон спины и «в остальном всё ок», попросив
вернуть маркер тыла и после выбора союзника, отказа по цели или применения
действия включать движение. Маркер теперь виден в K2 обеим командам и помощнику
без ControlState; прежний C1 сохранён, остальные режимы не включены.
BattleDemo сбрасывает выбор способности/прогноз, сохраняя остатки. Отказ сообщает
причину, не тратит ресурсы и не перемещает тем же кликом. Правило не зависит
от вида оплаты; production-команд расхода bonus пока нет. Core/session,
формулы, цены и схемы не менялись. Управление закреплено в TACTICAL_BATTLE,
владельцы — ARCHITECTURE/C1, границы пользовательской приёмки — CORE_READINESS.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260924-8.md).

Import/startup, full `test_reports/demo-c6af3aeb217c450884d6e6472248eb80/`
и render `test_reports/demo-1440b7391b164184ad25e299312f0bac/` PASS (exit 0).
Core 9440/0; battle 270/0 и 291/0; K2 UI 43/0 и 46/0; C1 26/0 и 33/0.
Прежние occupied-cell/47 ObjectDB/18 resources в legacy core; новых leaks нет.
Первый адресный battle 269/1 выявил старое ожидание сохранения режима призыва
после отказа; финальные полные прогоны включают исправленное ожидание.
Осмотрены PNG core-forecast, core-result и battle-18-summon-targeting:
видны стрелки, движение после атаки и отказ призыва. Обе изолированные копии
совпали с 387 игровыми исходниками; отчёт, manifests, diff ревью и проверка
точности архива/объёма — `test_reports/k2-input-20260924/` (ignored).
Независимый game_reviewer — APPROVE. Ручная оценка самих правок не объявлена выполненной.
Новый механизм не запускался; push/sidebar tasks/расписаний не было.

## Чистка демонстраций — 2026-09-24

Base main `31db9037bfe110435809ef6c3a95b9f824cbaa41`, ожидаемый HEAD совпал,
входное дерево чистое. По поручению пользователя основной вход F5 переведён
на K2; туда же возвращают D4 и эксперимент инициативы. Кнопки отдельных
D2/D3/D5/C1 удалены, сцены побайтово перенесены в `tests/fixtures/demo/`.
Сессии сохранены как зависимости K2/D4 и регрессии. Удалены неиспользуемая
старая сцена сетки и восемь debug-скриптов с UID; LegacyItemDemoSink сохранён
для тестов. Полигон, обычный бой, D4 и инициатива имеют уникальные возможности
и оставлены. Core, правила, схемы и сессии не изменены. Архив передачи —
[CODEX_HANDOFF.history-20260924-7.md](CODEX_HANDOFF.history-20260924-7.md).

Game_scout проверил зависимости; game_coder перенёс fixtures и очистил общий UI;
ведущий обновил запуск/возвраты, удалил старую витрину и обновил документацию.
Import/startup PASS. Full: `test_reports/demo-7b287f725a334fbf9e8d3e2a39a8d4ad/`;
render: `test_reports/demo-60364d75bc01417cb06caab2f2fda369/`. Оба исходных
прогона завершились единственным FAIL устаревшего ожидания возврата инициативы
в BattleTacticalSession. После исправления ожидания финальный runner проверен
адресно: headless 29/0, render 35/0. Игровой код после прогонов не менялся.
Финальный C1 восстанавливает явный assert типа fixture и проверку выхода:
адресно headless 26/0, render 33/0. Остальные runner PASS, K2 UI 29/0 и 32/0.
Core 9440/0; прежние occupied-cell/47 ObjectDB/18 resources при выходе,
новых diagnostics/leaks в non-legacy runner нет. Render дал 77 PNG;
ведущий осмотрел core-start.png с очищенным меню. Это не ручной плейтест.

Отчёт `test_reports/demo-cleanup-20260924/` хранит финальные адресные логи,
review-manifest, сверку исходников full/render (различаются только два
адресно перепроверенных runner), проверки ссылок/точности архива и fixtures.
Независимый game_reviewer — APPROVE. Frozen документы и история не переписывались.
Следующий шаг — плейтест K2 по F5 либо отдельное поручение нового среза.
Неполная приёмка и границы K2 прежние; push/sidebar tasks/расписаний не было.

## D3 — накопление длительности кровотечения — 2026-09-24

Base main `8507669e35ab6dfe5ddb7b9bb5e31649b1d74880`, ожидаемый HEAD совпал,
входное дерево чистое. Пользователь заметил отсутствие сложения и уточнил:
каждое успешное наложение добавляет 2 тика к остатку; raw тика остаётся 4.
Прежний HANDOFF сохранён точным [архивом](CODEX_HANDOFF.history-20260924-6.md).
Обновлены [D3](BLEEDING_D3.md), архитектурное описание, карта готовности и TESTING.
Ведущий изменил runtime/очередь и механические проверки; game_scout адресно
проверил UI/исходное правило D0, game_coder обновил UI и тест реального ввода.

Apply прибавляет срок, queue проверяет точное +2, UI показывает итог.
Сохраняются gate/иммунитет/последний источник, raw tick, естественная защита,
очередь и 1 main. BleedingState выбирает минимальную схему: v1 при 0..2,
v2 при 3+; apply/tick обрабатывают переходы в обе стороны. Старые M1 bytes
сохранены; оболочки Unit/ItemSimulation не менялись. Переполнение int64
возвращает FAULTED без изменения статуса после уже исполненного hit.

Адресные import/snapshot/bleeding/K2/UI PASS; свидетельства и superseded прогоны —
`test_reports/bleeding-stack-20260924/runs.json`.
Import/startup/full PASS: `test_reports/demo-c53fa0bf7e9148999628ce8a2f39f95e/`.
Render PASS: `test_reports/demo-70a72627480747848e0d0ef012f5e44a/`.
Snapshot 45/0, bleeding 319/0, K2 session 164/0, M1 214/0; D3 UI 24/0
headless и 30/0 render. Core 9440/0. Legacy diagnostics сверены с прогоном K2:
прежние occupied-cell, 47 ObjectDB/18 resources при выходе; новых leaks нет.
Получены 77 PNG; осмотрен `bleeding-06-stacked.png` с читаемым прогнозом 2 → 4.
Независимый game_reviewer (gpt-6-sol/high) — APPROVE фиксированных 14 SHA256.
Reviewer не запускал Godot и не осматривал PNG; это выполнил ведущий.

Проверены повторные наложения 0 → 2 → 4 → 6, сложение после тика/другим
источником, полный срок с постоянным уроном, отказы, snapshot v1/v2 и изоляция,
preview/live state/events/steps/RNG/counters, FAULTED prefix и граница K2.
Проверены diff, сохранность legacy bytes, точный архив, локальные ссылки,
объём входных документов и совпадение review/full/render источников.
Отчёт: `test_reports/bleeding-stack-20260924/`. Это не пользовательский плейтест
и не приёмка всего ядра. Следующий шаг — плейтест K2 или отдельное поручение
следующего среза; новый срез автоматически не запускался. Без push/sidebar tasks/расписаний.

## K2 — игровой сценарий C1/D3/D5 — 2026-09-24

Base main `b25fbfd174f03ea6f924c6eab3a1e7522b764023`, ожидаемый HEAD совпал,
входное дерево чистое. Пользователь поручил реализацию отдельным «продолжай».
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260924-5.md).
[K2](CORE_READINESS.md#k2--общий-игровой-сценарий-c1d3d5) реализован:
`BattleCoreCombinationSession`, сцена и вход «Сочетания ядра», новые runner
production-сессии и реального ввода. Ведущий собрал сессию/механические проверки,
game_coder (gpt-6-luna/medium) — UI/сцену/input runner. Core-команды, формулы,
схемы, прежние демо и D4-профиль не менялись; M4/экипировка D4 не переносились.

Import/startup/full PASS: `test_reports/demo-4233b9b581534902bbb3be84bb74abd1/`.
Render PASS: `test_reports/demo-04ad4da9b43e4cd38f794015ea61a30f/`.
K2 session 142/0 в обоих прогонах, UI 24/0 headless и 27/0 render; core 9440/0.
Неожиданных errors/leaks в non-legacy runner нет. Legacy core сохраняет прежние
occupied-cell diagnostic и 47 ObjectDB/18 resources при выходе.
Получены 76 PNG; осмотрены три K2 кадра старт/прогноз/результат, не весь набор.
Независимый game_reviewer (gpt-6-sol/high) — APPROVE фиксированных 12 SHA256;
собственных прогонов reviewer не выполнял, финальный full проверил ведущий.
Смена сценария во время ИИ отдельно не покрыта; reset во время ИИ проверен.

Отчёт `test_reports/k2-20260924/` содержит hashes/review, сверку manifests,
проверку документов и completion/next-chat-prompt. Проверены diff, точный архив,
локальные ссылки/anchors, объём входных документов и сохранность ограничений.
K2 закрывает указанную интеграционную границу, но не ручную приёмку C1/D3/D4/D5
и не всё ядро. Следующий шаг — пользовательский плейтест K2 либо отдельный выбор
следующего ограниченного среза. Push/sidebar tasks/расписаний не было.

## Предложение K2 — общий игровой сценарий C1+D3/D5 — 2026-09-24

Base main `da7e18abc6d2945ccdf024add9740f650920e20c`, HEAD совпал с ожидаемым,
входное дерево чистое. Прежний HANDOFF — точный
[архив](CODEX_HANDOFF.history-20260924-4.md). По остатку карты и §7 предложен
[пакет K2](CORE_READINESS.md#k2--предложен-общий-игровой-сценарий-c1d3d5):
игровая композиция существующих C1/D3/D5 с явной границей командных ходов.
Проверены владельцы сессий, UI factory, helper admission и fixture K1.
Отсутствие общей сессии не объявляется production-дефектом. Реализация K2
не поручена/не запущена; приёмка и остальные пробелы ядра остаются открытыми.

Изменена только документация. Проверены diff, точность архива, локальные
ссылки/разделы, объём входных документов и сохранность ограничений;
код/ассеты/frozen не менялись. Godot и отдельное ревью для этого этапа
не требовались и не запускались; старые результаты K1 не выдаются за новые.
Отчёт адресной сверки и проверок — `test_reports/k2-proposal-20260924/` (ignored).
Без push/sidebar tasks/расписаний.

## K1 — совместная атака C1/M4/D3/D5 — 2026-09-24

Base main `fee09ac4197b62a4b22bff964665bc2decbd0051`, входное дерево чистое.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260924-3.md).
Добавлены `test_core_combinations.gd`, `test_core_combination_turns.gd` и общий
fixture; оба runner включены в launcher full/render. Покрытие и граница
тестовой композиции — [CORE_READINESS](CORE_READINESS.md#k1--совместное-исполнение-атаки).
Игровой код, формулы и схемы не менялись. Production-дефектов в этой области
не найдено; отсутствие общего игрового сценария не объявляется багом демо.

Scout проверил адресно адаптеры хода, кодер подготовил атаки; ведущий подтвердил
capabilities/capture/restore, реализовал flow/AI и усилил конечные assertions.
Первый тест смертельного случая ошибочно убивал цель прямым hit; источник смерти
и реальные события сверены, fixture исправлен: прямой hit оставляет 4 HP,
шипы убивают. Это исправление теста, не ослабление validation или механики.
Адресные прогоны финальных runner: 77/0 и 40/0. Независимый game_reviewer
(gpt-6-sol/high) — APPROVE на фиксированных SHA256, без самостоятельного прогона.

Финальные import/startup/full PASS:
`test_reports/demo-de2d715a11504b25b87960a48914b897/`;
render PASS: `test_reports/demo-ede4e7289d2246949a23bf9fdac76ef2/`.
Core 9440/0; новые runner 77/0 и 40/0 в обоих режимах; неожиданных ошибок/leaks нет.
Legacy core exit прежний: 47 ObjectDB / 18 resources. Получены 73 PNG;
визуально осмотрены четыре кадра C1/M4/D3/D5, не весь набор и не ручной плейтест.
Manifest обоих прогонов совпадает с рассмотренными SHA256 тестов/fixture/launcher.
Проверены diff, точность архива, 184 локальные ссылки/8 anchors, объём входных
документов, сохранность ограничений и неизменность production/frozen. HANDOFF
2335 символов с LF вместо 2468; остальные входные документы не выросли.
В HISTORY исправлен прежний якорь §7 без изменения исторических свидетельств.
Отчёт с hashes, ревью и проверками документов — `test_reports/k1-20260924/`.
K1 не закрывает пользовательскую приёмку C1/D3/D4/D5 и не завершает ядро.
Следующий срез и новые механики автоматически не запускались; push не выполнялся.

## Карта готовности ядра и выбор K1 — 2026-09-24

Вход main `ad789a00ae9aba34c2aa52af899ffb96bef32ceb`, дерево чистое.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260924-2.md).
[CORE_READINESS](CORE_READINESS.md) разделяет реализованные механики, найденные
проверки сочетаний, частичную ручную приёмку и согласованный будущий дизайн.
Адресный scout проверил код сценариев и тесты C1/M4/D3/D5; ведущий — маршруты,
предметные определения, stat validation, snapshot и текущую шкалу падения.
Найдены отдельные пары; общий тест C1+M4+D3+D5 в этой области поиска не найден.
Это пробел свидетельств, а не установленный дефект. Выбран тестовый срез K1
с ограниченным набором сценариев; он не запускался. Исправлены устаревшие
справочные записи M3/M4 и stat IDs. Формулы/код/контракты поведения прежние.
Проверены diff, точность архива, ссылки/разделы, объём входных документов,
сохранность ограничений и отсутствие изменений кода/frozen.
Godot не запускался; отдельное ревью не требовалось для документационного этапа.
Отчёт/адресные свидетельства: `test_reports/core-readiness-20260924/` (ignored).
Неполная приёмка C1/D3/D4/D5 сохранена; ядро завершённым не объявлено.

## Приоритет ядра и порядок этапов — 2026-09-24

Вход main `32f3168c43688fa7c3966f6b86fda27d12504e07`, дерево чистое.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260924-1.md).
По M4 пользователь подтвердил совпадение результата удара с прогнозом;
понятность оценил с оговоркой, её доработку отложил к UX/UI после ядра.
Уточнение приоритета: сначала корректные и расширяемые механики ядра;
порядок следующих этапов и условие начала баланса закреплены в
[DESIGN_DIRECTION §7](DESIGN_DIRECTION.md#7-порядок-разработки-и-задание-астре).
Ожидание приёмки баланса/UX исключено из текущего статуса M4; это не объявляет
всё ядро или все граничные сценарии принятыми. Исправлена устаревшая отметка
«M4 остаётся предложением» в каталоге расширяемости. Новые механики не запускались.
Только документы: diff, точность архива, ссылки, объём и сохранность правил
проверены; Godot и отдельное ревью не повторялись.
Отчёт: `test_reports/core-priorities-20260924/` (ignored).

## Приёмка прокрутки прогноза — 2026-09-24

Вход main `b2101a4058cd815809f8fbe72857e15005abb369`, HEAD/status совпали,
дерево чистое. Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260924.md).
На вопрос об удобстве колеса над целью в A, сохранении цели и начале нового
прогноза сверху пользователь ответил: «Проверил — удобно, замечаний нет».
Замечание к чтению панели закрыто; это не полная приёмка M4/C1 и не проверка
других размеров окна. Следующий срез не выбран и не запущен.
Код и контракт поведения не менялись. Проверены diff, точность архива,
ссылки и объём входных документов; Godot и отдельное ревью не повторялись.
Отчёт: `test_reports/forecast-scroll-acceptance-20260924/` (ignored).
Прежние технические проверки и запуск игры — в двух разделах ниже.

## Подготовка плейтеста прокрутки прогноза — 2026-09-23

Вход main `66f8d04fce1ec6f62d61b9d45421a0e2c25af12e`, HEAD/status совпали с передачей.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260923-9.md).
Запущен `python tools/demo/isolate.py`: import PASS, процесс игры запущен,
в стартовом play.log ошибок нет. Manifest, изолированный профиль и логи:
`test_reports/demo-db20fb19d5bc4da4b9da54be7305e1bd/`.
Код не менялся; full/render и независимое ревью повторно не проводились.
Проверка физической мышью, размеров окна и удобства остаётся пользовательской;
полная приёмка M4 открыта, следующий срез не выбран.

## Прокрутка диагностического прогноза — 2026-09-23

Base main `d6804131bcad5d70aeb5f171e664c4b681a4b436`, вход чистый.
Отзыв плейтеста M4: удар работает, общая оценка положительная; длинный прогноз
трудно читать, поскольку при уходе с цели он очищается до достижения панели.
Направление боевого представления уточнено в [DESIGN_DIRECTION §2](DESIGN_DIRECTION.md#2-последняя-концепция-пользователя).
Добавлено колесо над текущей целью в A, подсказка и сброс прокрутки для нового
прогноза. Изменяется только UI; расчёт, сохранения, цена атаки и реальные
обозначения на фигурах прежние. Контракт — [ATTACK_FORECAST](ATTACK_FORECAST.md).
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260923-8.md).

Import/startup/full PASS: `test_reports/demo-28d8cef5b4dd4882a9de6f7d2b1d157a/`;
render PASS: `test_reports/demo-453ad6dd5cdf4bb9b8399c3de6e7f7dd/`.
Core 9440/0; боевой UI 252/0 и 273/0; D4 UI 56/0 и 66/0.
Адресный import/D4 также PASS. Настоящий ввод проверяет колесо вверх/вниз,
factor/границы, сохранение цели/forecast/state/RNG/counters/receipt/resources,
новую цель/режим, штатную прокрутку панели и клик с ценой 1 main.
Две первоначальные неудачи были ошибочными предпосылками runner (native factor=0
и предположение, что два шага обязательно достигают низа); финальные копии
сверены с текущими исходниками. Известные legacy core exit diagnostics прежние:
47 ObjectDB / 18 resources; у остальных runner новых ошибок/leaks нет.

Осмотрены PNG начала и конца прогноза с сохранённой целью, подсказка помещается
при 1280×850. Другие размеры и пользовательское удобство этим не подтверждены.
Новый игровой запуск для пользователя не выполнялся; прежняя изолированная
копия игры не обновляется автоматически. Полная приёмка M4 остаётся открыта.
Кодер выполнил UI/runner; ведущий уточнил проверки и выполнил интеграцию.
Независимый game_reviewer — APPROVE: 5/5 hashes фиксированного результата,
код и сценарии проверены; Godot и физическую мышь reviewer не запускал.
Архив побайтно сохранён, ссылки/объём входных документов и запреты проверены.
Отчёты, manifests, validation, doc-audit и итог этапа:
`test_reports/forecast-scroll-20260923/` (ignored).

## Подготовка пользовательского плейтеста M4 — 2026-09-23

Вход main `ca5ab66140ff3bbbbb268491921a4a20af4ff181`, HEAD/status совпали с передачей.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260923-7.md).
Запущен `python tools/demo/isolate.py`: import PASS, процесс игры запущен,
в стартовом play.log ошибок нет. Свежий изолированный профиль, manifest и логи —
`test_reports/demo-dc832904d06f4034ab7d1bf9024b7b47/`; прежний save не затронут.
Код не менялся; full/render и независимое ревью повторно не проводились.
Баланс/удобство M4 не приняты; следующий срез не выбран и не запущен.

## Пробивание оружием M4 — 2026-09-23

Base main `7dadc2614164a80d103422c5e75b78056a438ff8`, вход чистый.
Пользователь принял и поручил пробивание 50%; реализован [контракт M4](ARMOR_PIERCING_M4.md).
Физическая база после C1 делится на standard/hp_only_natural; extras и D0 floor
сохранены. Append-only stat ID 11, единая raw-проверка ID, предметный модификатор,
повторный допуск команды и Guard для наличия/отсутствия свойства. Один клинок
на складе нового D4; прежние виды/старые профили и snapshot schemas не меняются.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260923-6.md).

Import/startup/full PASS: `test_reports/demo-fba97aaadb394ac2b99bc74f87dd5561/`;
render PASS: `test_reports/demo-006a84cd4f13496a9204c2e78089fe26/`.
Core 9440/0, M4 calculation 15/0, integration 79/0, боевой UI 252/0 и 273/0.
D4 UI 44/0 и 52/0 в широких прогонах; после добавления проверки настоящей
прокрутки адресный повтор финального runner: headless 46/0, render 55/0.
PNG осмотрены на 1280×850: надетый клинок, прогноз HP 32→27 и отдельные строки
physical 5→armor5, bypass 5→HP5, fire10→armor10. Другие размеры не проверялись.
Core сохраняет прежние intentional occupied-cell / 47 ObjectDB / 18 resources
при выходе; у остальных runner новых ошибок/leaks нет.

В каждой широкой копии сверены 397 source-файлов. Единственное последующее
изменение — UI runner, его финальный исходник/hash и отдельные логи сохранены.
Оригинальные копии совпадают с manifests; новый UID integration runner создан
импортом. Независимый game_reviewer — APPROVE по review-manifest-v2.json,
27/27 hashes, diff/контракт/отчёты/PNG проверены; Godot сам не запускал.
Кодер выполнил ограниченный расчёт/runner, ведущий — stat/сохранения/боевую
интеграцию/UI и проверки preview/live, RNG/ID, FAULTED prefix.
Архив побайтно совпадает с HANDOFF в base; объём/ссылки/правила проверены.
Отчёты, manifests, validation, doc-audit, review и completion:
`test_reports/armor-piercing-m4-20260923/` (ignored).
Пользовательская приёмка баланса/удобства M4 открыта; следующий новый эффект
не выбран. Командный бой и отдельное сравнение ходов сохранены.

## Общее применение предметов M3 — 2026-09-23

Base main `add9f573b24d211a13dbd3d6f8466b4c516b4320`, вход чистый.
По отзыву пользователя выбор очередности отложен, начата последовательная
доработка ядра; направление/отзыв — [DESIGN_DIRECTION §7](DESIGN_DIRECTION.md#7-порядок-разработки-и-задание-астре).
Реализован [M3](ITEM_USE_M3.md): производный ItemUseAction, общий factory и
доступность через прежние команды; session/BT/UI используют описание. Цена,
заряды и параметры показываются из данных, число лечения не зашито в tooltip.
use_* остаются сериализованным источником; schemas v1–v6/D4, pending/refill,
исходы, два режима и правила флакона/печати сохранены. Новых эффектов/предметов нет.
Прежний HANDOFF — точный [архив](CODEX_HANDOFF.history-20260923-5.md).

Import/startup/full PASS: `test_reports/demo-cdb61acdd416412680ccab92b8c58e4d/`;
render PASS: `test_reports/demo-8fd63ed17667463f80d6c735b89dea21/`.
Core 9440/0; M3 27/0, healing 106/0, summon 137/0, M1 214/0;
боевой UI 252/0 headless и 273/0 render; полные summaries — в validation.json.
Known legacy exit diagnostics core: 47 ObjectDB / 18 resources; в остальных
runner ошибок/leaks нет. Сверены все 394 файла исходников в каждой копии.
Осмотрены три PNG: фактические +7 HP, выбор клетки печати и custom helper 24 HP;
цена/заряды/подсказки помещаются при 1280×850. Другие размеры и пользовательский
плейтест удобства этим не подтверждены. Независимое game_reviewer ревью — APPROVE
на review-manifest.json (14 файлов); reviewer сверил hashes и код/контракт/отчёты,
Godot самостоятельно не запускал. FAULTED prefix проверяется прежними healing/summon
runner; отдельного нового fault-сценария через factory в M3 нет.
Архив побайтно совпадает с прежним HANDOFF/base blob; входные документы в
ориентирах WORKFLOW. Рост §7 обоснован новым отзывом, решением отложить порядок
ходов и первым этапом ядра; прежние оговорки приёмки и ограничения сохранены.
Отчёты, review/source manifests, документационный аудит и итоговый SHA/status:
`test_reports/m3-item-use-20260923/`. Кодер реализовал ограниченный новый тип/runner,
ведущий интегрировал команды/UI/BT и проверил сохранения, preview/live и детерминизм.

## Сравнение порядка ходов — 2026-09-23

Base main `9c2bae60d57f35fb2529e2925b44717230257f7c`, вход чистый.
По прямому поручению пользователя сделан отдельный [прототип сравнения](INITIATIVE_COMPARISON.md)
с одинаковой сценой в командном и индивидуальном режимах. Порядок по INITIATIVE,
фиксированный состав раунда, собственный refill/стойка, пропуск погибших,
новые помощники со следующего раунда. UI показывает очередь и активного участника;
переключение/reset закрывают прежний бой. Core и основной командный flow не менялись.
Предыдущий HANDOFF — точный [архив](CODEX_HANDOFF.history-20260923-4.md).

Аудит game_scout: общие числовые модификаторы работают, общего runtime временных
статусов нет; границы уточнены в ARCHITECTURE. Пример пут не меняет контракт C1.
По C1 пользователь пока не сообщил замечаний; новую механику C2 не заказывал.
Import/startup/full PASS: `test_reports/demo-bde2c729641c4fe29bdeffcac930f9d5/`;
render PASS: `test_reports/demo-88edcdf22493435fab69ae12b8da83fb/`, 70 PNG.
Core 9440/0; новая session 33/0, UI 29/0 headless и 35/0 render. Шесть PNG
сравнения осмотрены; ввод/scroll/preview/live и fit 1280×850 проверены.
Известные legacy exit diagnostics core: 47 ObjectDB / 18 resources; у остальных
runner ошибок/leaks нет. Для обеих копий совпали 384 файла кода/сцен/тестов/tools.
Независимое game_reviewer ревью — APPROVE на review-manifest.json;
плейтест темпа, другие разрешения и сохранение посреди боя им не подтверждались.
Документы: 194 локальные ссылки, объём входных файлов в ориентирах WORKFLOW;
архив побайтно совпадает с предыдущим HANDOFF и его Git blob.
Отчёты, manifests, проверка архива/документов и итоговый SHA/status:
`test_reports/initiative-compare-20260923/`. Пользовательский выбор темпа открыт.

## Сокращение контекста моделей — 2026-09-23

Base main `f827a59653c04fcf68628c9c5a84cd27ec0b6cdc`, вход чистый; только документация.
Удалены повторы правил/контрактов из входных файлов и хроника из DESIGN_DIRECTION §7.
Исходный §7 сохранён в Git на base; прежний HANDOFF — точный
[архив Git blob](CODEX_HANDOFF.history-20260923-3.md). Контракты, Q1–Q6, frozen и роли
не менялись. WORKFLOW задаёт владельцев, адресное чтение, ориентиры размера и проверку роста.
Четыре входных файла: 17417 → 13539 символов (−22,27%); вместе с §7:
23523 → 15611 (−33,64%), при нормализации LF. Это объём текста, не токены/лимиты.
Сохранены все 26 направлений индекса; проверены 52 локальные ссылки.
Аудит маршрутов — game_scout; итоговая проверка diff/ссылок/сохранности правил — ведущий.
Godot не запускался: игровые файлы не изменены. Метрики и проверки —
`test_reports/context-audit-20260923/`; итоговый SHA/status — completion и Git.
Пользователь тестирует C1; приёмка не объявлена завершённой.

## C1 — команда GPT-6, крит и удар в спину — 2026-09-23

Вход main `4329a48963fd64da2eade2417c52c7f4a3f25afa`, чистый. Команда обновлена
отдельным `c172c7c`: Astra/high, Luna 6 low/medium, Sol 6/high; короткие пакеты,
один кодер, независимое ревью. Экономия не объявляется измеренной.
Выбран и реализован [C1](CRITICAL_BACKSTAB_C1.md): спина +50% B, условный крит
×2 по оглушённой/опутанной цели, путы удваивают порог и снимаются фактическим
push-сдвигом. Отдельный сценарий, состояния заданы при старте; источников нет.
Предыдущая передача — точный [архив Git blob](CODEX_HANDOFF.history-20260923-2.md).

Full/import/startup PASS: `test_reports/demo-45be6296d8274da9a721f34cec21f406/`.
Render PASS: `test_reports/demo-5cec5ab34b4d4c91869b9bcee40cd36d/`, 64 PNG.
Core 9440/0; известные legacy diagnostics: 47 ObjectDB / 18 resources при exit,
не перенесены в допуски новых runner. C1 92/0 в full/render; после добавления
проверки настоящего помощника адресный C1 96/0. UI 27/0 headless, 34/0 render.
После замены ID на имя в журнале повторён адресный final UI/render 34/0.
Все не-legacy runner без ошибок/leaks; PNG/input/scroll проверены ведущим.
Точные составы/логи/ревью/commit — `test_reports/critical-backstab-20260923/`.
Независимое ревью — APPROVE на review-manifest.json (374 файла);
итоговый SHA/status — completion и текущий HANDOFF.
Пользовательский плейтест C1 остаётся следующим шагом.

## D5 — название «Шипы» и отзыв пользователя — 2026-09-23

Base main `663dfb923e652a728e9ee289f8417bfd778603a3`, вход чистый.
Пользователь потестировал D5: «вроде работает»; единственное замечание —
пока называть опасность шипами, поскольку нынешний вход на клетку наносит урон,
а от огня ожидается отдельный эффект горения. Переименованы пользовательские
подписи поля, подсказок, журнала и прогноза; обновлено существующее UI-ожидание.
Тип урона fire, число 8, расчёт защиты, правила поднятия, события, снимки и D4
сохранены. Горение не реализовано. Отзыв не означает отдельного подтверждения
каждого граничного ручного сценария. Следующий срез не выбран; список планов
собран из DESIGN_DIRECTION, TACTICAL_DESIGN_NEXT и MODULARITY_PLAN.
Прежняя передача — точный [архив](CODEX_HANDOFF.history-20260923.md),
байты совпадают с исходным Git blob; проверка в `test_reports/d5-spikes-20260923/`.
Import/startup/render-check PASS: D5 state23/0, integration168/0, UI29/0;
57 PNG, ключевые подписи/input/scroll проверены. Final render:
`test_reports/demo-c3eaf52cb9264952a6444cbced193149/`; 187 исходников совпали с manifest.
Только строки и документация: diff проверен ведущим, full core и отдельное
ревью не требовались. Итоговый commit — completion в каталоге этого этапа.

## M1 — определение помощника — 2026-09-22

Base main `12e996f74c73a127ebd54d8ae1a0772a85923639`. Реализован
[контракт M1](SUMMON_DEFINITION_M1.md): типизированный Resource, изоляция
печати/restore/getters, неизменный default и полный нестандартный DTO v6.
Вариант проверен без нового игрового предмета; UI читает HP определения.
Legacy v1–v5 canonical bytes, pending/refill, forecast/live и D5 сохранены.
Поднятый помощник не оставляет тела; профиль D4 и armor capability печати не менялись.

Final import/startup/full/render PASS: M1 214/0 и render215/0, summon137/0,
summon_snapshot55/0, core9440/0; D5 state23/0, integration168/0, UI23/0/render29/0.
Прежние core diagnostics: occupied-cell, 47 ObjectDB, 18 resources; новых нет.
57 PNG; осмотрены ключевые кадры призыва, варианта и D5, input/scroll PASS.
Ревью V3 APPROVE после исправления проверки точного класса и сохранения
raw-invalid > unsupported; обе границы защищены регрессиями с подклассами.
Код совпадает с final manifests; Git blobs учитывают LF-фильтр .gitattributes.

Full: `test_reports/demo-8a4a5df593ec49458173f47d800622a9/`;
render: `test_reports/demo-56978dc24e6344adbc68cbfaf47747c3/`.
Review, manifests, verification, PNG comparison, completion и next-chat-prompt:
`test_reports/m1-20260922/`. Прежний HANDOFF — точный
[архив](CODEX_HANDOFF.history-20260922-6.md), равный исходному Git blob.
Ручная приёмка D5 остаётся отложенной; следующий этап не выбран.


## Перепроверка D5 и выбор M1 — 2026-09-22

Base main `2fb3bcef92286807128f3427badc2bae92e39e2a`. Пользователь отложил ручную
приёмку, поручил самостоятельную перепроверку и выбрал следующим M1 — определение
помощника. Уточнил: поднятый из тела помощник после смерти тела не оставляет.
Прежняя передача сохранена точным [снимком](CODEX_HANDOFF.history-20260922-5.md);
равенство рабочих байтов и Git blob проверено. Игровой код не менялся.
К существующей проверке убийства поднятого помощника обычной атакой добавлены
реальный вход в огонь после refill и смерть от bleeding tick: один died, нет
corpse_created/записи тела, есть processed_deaths, occupancy освобождена.
Повторная смерть отклоняется без мутации; decode/instantiate/recapture сохраняют
состояние после смерти. Контракт — [ENVIRONMENT_D5](ENVIRONMENT_D5.md).
Финальные import/startup/full PASS:
`test_reports/demo-55c5315d835448c4a5ce3089210ff63f/`.
D5 state23/0, integration168/0, UI23/0; core9440/0. Только прежние occupied-cell,
47 ObjectDB/18 resources diagnostics. Render PASS, D5 UI29/0:
`test_reports/demo-0fcb4fb1d5774e6e8307300130dbbce7/`.
Шесть PNG побайтно совпали с осмотренными в предварительном render; настоящие
клавиши/клики/hover/scroll проверены UI runner. Manifest кода/тестов обоих финальных
прогонов совпал с рабочими файлами. Дополнительный probe через session API — 89/0:
активная партия выиграла за 5 раундов, пассивная проиграла за 4; в обеих поднятый
помощник погиб без тела, terminal snapshot/reset/armor cleanup прошли.
Независимое статическое ревью фиксированного test diff — APPROVE, блокеров нет;
отдельных новых preview/live пар для fire-entry/bleeding нет, сохранено прежнее
покрытие прогноза атаки. Ведущий проверил очередь, summon registry и roundtrip.
Это автоматические партии, не ручной плейтест. Отчёты, probe, manifest и передача:
`test_reports/d5-recheck-20260922/`. Ручная приёмка D5 остаётся открытой и по
решению пользователя не блокирует выбранный M1. M1 пока не реализован; новый чат
должен адаптировать старый пакет к ItemSimulation/Unit v5 и общему созданию
помощника для печати, поднятия тела и исходного D5 fixture.

## Первый срез D5: опасная клетка и поднятие помощника — 2026-09-22

Base main `1c2a6fed8f527881d541803e448084dbc1d71cdc`; пользователь выбрал D5 и
опасную клетку с поднятием помощника из трупа. Прежняя передача сохранена точным
[снимком](CODEX_HANDOFF.history-20260922-4.md), равенство рабочих байтов и Git blob проверено.
Контракт — [ENVIRONMENT_D5](ENVIRONMENT_D5.md). Огонь B2/F3 наносит 8 fire при
входе/толчке через D2; отдельные тела учитывают сторону/вид и расходуются поднятием.
За 1 main создаётся новый помощник 16 HP, ожидающий следующего хода команды.
Тело A4 позволяет попробовать действие сразу. Нет распространения/тиков/сжигания тел.
Среда включается только в D5; ItemSimulation v5 сохраняет формы v1–v4, Unit/Board
codecs и профиль D4 не менялись. Прогноз и реальная команда используют одну очередь.
Также исправлена финализация брони при завершении боя смертью в прерванном пути.
Import/startup, адресные проверки и full PASS:
`test_reports/demo-38ba4f9de0c74187bc611a8c3df03f24/`.
D5 state23/0, integration144/0, UI23/0; core9440/0, прежние 47 ObjectDB/18 resources
и occupied-cell diagnostics. Новых ошибок нет. Final render PASS:
`test_reports/demo-c264706bf650486ea18c7fa8cb80fc12/`, D5 UI29/0.
После full изменены только ширина/шрифт маркеров; финальный render проверяет итоговый код.
Шесть D5 PNG осмотрены; настоящие меню/клавиши/hover/клик/scroll проверены.
Независимое статическое ревью фиксированного manifest — APPROVE, без блокеров;
ведущий проверил критические контракты, preview/live, RNG, admission/refill и callback faults.
Отчёты, manifest, verification, review, архивная проверка и итоговый SHA:
`test_reports/d5-20260922/`. Ревьюер отдельно Godot/PNG не запускал; техническая
проверка не является ручной приёмкой пользователя. Следующий шаг — плейтест D5.
D2 принят, D3 частично, D4 — подтверждён только перенос экипировки.

## Проверка переноса экипировки D4 — 2026-09-22

Base main `d11af89abfe0904fe732c09762d425320040c0e3`; прежняя передача сохранена
точным [снимком](CODEX_HANDOFF.history-20260922-3.md), равенство Git blob проверено.
Пользователь сообщил, что вещи не влияют на бой, затем уточнил, что нажимал
«К отдельным боям», и подтвердил: «в целом перенос работает».
Проверена копия профиля из `test_reports/demo-76f8ab72f5c641d6aeaed2435d5b9580/`;
исходный профиль не менялся. В нём hub/run0: Астра носит кирасу/наручи (100 брони),
Бор — меч (4 урона оружия), Рей без экипировки. Настоящий клик «Отправиться»
переносит эти значения. В контролируемом ударе меч повышает физический урон 6→10;
броня принимает 20 урона при сохранении 32 HP, без неё остаётся 12 HP.
Диагностический runner: 25/0, импорт PASS, три PNG и ввод/прокрутка осмотрены.
Артефакты: `test_reports/d4-equipment-20260922/` (probe.log, project/tests/d4_probe.gd,
profile-preparation.png, profile-battle.png, profile-battle-stats.png).
Захват окна через computer-use дважды отказал с SetIsBorderRequired/0x80004002;
осмотр выполнен по PNG настоящей сцены в SubViewport. Production-код не менялся;
full/render suite повторно не запускались. Изменены только инструкции/статус приёмки.
Полная ручная приёмка D4 не заявлена; следующий этап уточняется отдельно.

## Первый цикл D4 — 2026-09-22

Base main `a70662e81a0c2ccae14cec33c7c08696ca41c72e`; прежняя передача сохранена
точным [снимком](CODEX_HANDOFF.history-20260922-2.md). Пользователь поручил D4:
пассивные склад/рюкзак, сбор после боя и случайная половина потерь всех
неотправленных вещей, включая надетые. Прежнее правило возврата заменено.
Пакет/границы — [EXPEDITION_D4](EXPEDITION_D4.md). Первый цикл: экипировка → два
боя с комнатой отправки → результат → хаб/ремонт. Сохранение границ и начала боя.
Full `test_reports/demo-c48314a8a88c4044b3ad41e296611595/` PASS: D4 domain20/0,
integration122/0, UI38/0; core9440/0, прежние occupied-cell/47 ObjectDB/18 resources.
Render `test_reports/demo-95fb2f8d3b16449bb53bc32e50ec5bf7/` PASS, D4 UI46/0.
Восемь PNG D4 и прежнее меню осмотрены, настоящий input/scroll проверен.
Активная автоматическая партия выиграла оба боя, пассивная проиграла первый.
Результат ревью и итоговый SHA — `test_reports/d4-20260922/`; пользовательский
плейтест D4 пока не проведён. Метакомната, выбор состава, полная экономика,
D5/M1/M2b/M3–M4 и графика остаются вне среза.

## Крайние случаи D3 — 2026-09-22

Base main `afd7b1a0fd2cce2bd417a82bfc766c159b42595d`; точная прежняя передача —
[снимок](CODEX_HANDOFF.history-20260922.md). Пользователь подтвердил выбор через M
и первый тик Стража (HP19, один тик, F6), затем поручил ведущему проверить края
и продолжить реализацию. Полная ручная приёмка D3 не заявляется.
Вопрос об индивидуальных ходах по инициативе оставлен только информационным.
В tests/test_bleeding.gd добавлены сценарии смены источника refresh, сохранения
активного статуса при armor-only HP-gate и DEFEAT от тика до refill игрока.
Production-код и числа сценария не менялись. Import/startup, snapshot36/0,
mechanics239/0, renderUI22/0 PASS. Пять PNG осмотрены, input/scroll проверены.
Render: `test_reports/demo-f36673f767f4401b9df1df98e2d0dba1/`.
Full `test_reports/demo-e39ca974f39e44c0b88bb575c9bfa644/` PASS: D3 UI17/0, core9440/0;
прежние occupied-cell/47 ObjectDB/18 resources, новых ошибок нет.
Независимое ревью фиксированного test/docs diff — APPROVE; аудит ведущего завершён.
Отчёт: `test_reports/bleeding-d3-edges-20260922/`; наблюдения пользователя и маршрут —
`test_reports/d3-playtest-51f1b9ab221e41818fa0b8ea64c19998/`.
Следующее направление уточняется (D4 либо отложенное управление действием).


## Пользовательский плейтест D3: подпись перка — 2026-09-21

Base `b2537aedac1d570fd854438c63d415940fa40311`, main. Прежняя передача —
точный [снимок](CODEX_HANDOFF.history-20260921-20.md).
Пользователь подтвердил иммунитет Щита и сравнение обычной атаки/руны по полной
броне Дозорного: прогноз и результат совпали. Уточнено: наложение обычно требует
HP-урона нужного типа; обход даёт специальный перк/способность. По разрешению
пользователя ведущий оставил руну и явно подписал перк в карточках своих
персонажей, слоте, режиме и прогнозе. Механика, цена, карта и числа не менялись.
Отложенное пожелание пользователя («но потом»): ясность выбранного действия и
возможное переключение к движению при клике не по цели атаки. Работа над ним не начата.
Import/startup, snapshot36/0, mechanics195/0, D3 render22/0 PASS; render
`test_reports/demo-cfc5248a860f48c094449b4cd39fb501/` PASS, armor UI66/0.
Full `test_reports/demo-31a9514a56d14d37941ff7ed30dd3a31/` PASS; D3 UI17/0, core9440/0.
Core: прежние occupied-cell/47 ObjectDB/18 resources, новых ошибок нет.
PNG/input/scroll проверены; независимое ревью — APPROVE, аудит ведущего завершён.
Отчёт: `test_reports/bleeding-d3-playtest-20260921/` (observations, verification,
review-scope, review, screenshots, completion, next-chat-prompt).
Пользовательская приёмка успешного обычного наложения, refresh, тиков обеих команд,
истечения и переключения остаётся открытой; D3 целиком ещё не принят.

## D3 — кровотечение, 2026-09-21

Base `40390758de168c498d9d3e4c70b1130668611ac0`; итоговый SHA — completion отчёта.
Точная предыдущая передача: [CODEX_HANDOFF.history-20260921-19](CODEX_HANDOFF.history-20260921-19.md).
Пакет и реализация: [BLEEDING_D3](BLEEDING_D3.md). Gross physical HP-gate,
явный bypass с иммунитетом, два тика, refresh, Unit5/ItemSimulation4,
mandatory spatial → состояние → optional item reactions, реальный forecast/UI.
Import/startup, snapshot36/0, mechanics195/0, UI17/0 и render22/0; пять PNG осмотрены.
Full `test_reports/demo-54cb90c263724c49875e19f841240694/`, render
`test_reports/demo-c6ab65992baa45d58666e71b4840c09c/` PASS. Core9440/0,
прежние occupied-cell/47 ObjectDB/18 resources. После final UI placement —
адресный render22/0 и armorUI56/0. Три полные партии D3 без отказов команд.
Отчёт/ревью/манифест/финальные PNG: `test_reports/bleeding-d3-20260921/`.
Пользовательский плейтест D3 ещё не выполнен; D4/D5/графика не начинались.

Архив не входит в обязательное чтение. Он хранит причины старых решений,
исходные спецификации и результаты на конкретных версиях. Статусы внутри
снимков не применяются к текущему HEAD; не восстанавливать старый dirty overlay.

## Первая редакторская архивация — 2026-09-20

Исходный HEAD: `dcac6da4afb0d3583db79409c8f2fe1f06593968`.
Каждый снимок ниже содержит короткую архивную пометку и весь исходный файл
точным suffix. Снимки расположены рядом с активными docs для сохранения
относительных ссылок. Предыдущую редакцию цели ссылки смотреть в этом списке
или через `git show <исходный HEAD>:<путь>`, а не считать активный файл старой версией.
Это заменяет накопление всей истории внутри CODEX_HANDOFF.

| Исходный документ | Снимок |
|---|---|
| `AGENTS.md` | [Архив](../AGENTS.history-20260920.md) |
| `docs/ACTION_PANEL_GUARD.md` | [Архив](ACTION_PANEL_GUARD.history-20260920.md) |
| `docs/ARCHITECTURE.md` | [Архив](ARCHITECTURE.history-20260920.md) |
| `docs/ATTACK_FORECAST.md` | [Архив](ATTACK_FORECAST.history-20260920.md) |
| `docs/AUDIT.md` | [Архив](AUDIT.history-20260920.md) |
| `docs/CODEX_HANDOFF.md` | [Архив](CODEX_HANDOFF.history-20260920.md) |
| `docs/CODEX_WORKFLOW.md` | [Архив](CODEX_WORKFLOW.history-20260920.md) |
| `docs/COMMAND_ACTION_QUEUE_CONTRACT.md` | [Архив](COMMAND_ACTION_QUEUE_CONTRACT.history-20260920.md) |
| `docs/DECISIONS.md` | [Архив](DECISIONS.history-20260920.md) |
| `docs/DEMO_SANDBOX.md` | [Архив](DEMO_SANDBOX.history-20260920.md) |
| `docs/DESIGN_DIRECTION.md` | [Архив](DESIGN_DIRECTION.history-20260920.md) |
| `docs/HEALING_ITEM.md` | [Архив](HEALING_ITEM.history-20260920.md) |
| `docs/MECHANICS_REQUIREMENTS.md` | [Архив](MECHANICS_REQUIREMENTS.history-20260920.md) |
| `docs/MODULARITY_PLAN.md` | [Архив](MODULARITY_PLAN.history-20260920.md) |
| `docs/PROJECT_CONTEXT.md` | [Архив](PROJECT_CONTEXT.history-20260920.md) |
| `docs/REPOSITORY_STATE.md` | [Архив](REPOSITORY_STATE.history-20260920.md) |
| `docs/SUMMON_ITEM.md` | [Архив](SUMMON_ITEM.history-20260920.md) |
| `docs/TACTICAL_BATTLE.md` | [Архив](TACTICAL_BATTLE.history-20260920.md) |
| `docs/TACTICAL_DESIGN_NEXT.md` | [Архив](TACTICAL_DESIGN_NEXT.history-20260920.md) |
| `docs/TESTING.md` | [Архив](TESTING.history-20260920.md) |

Карточки [modules](modules/) сохранены на прежних путях с явной исторической
пометкой. Аудит старых дефектов — [AUDIT](AUDIT.md); точные Pxx пакеты
находятся через [контракт исполнения](COMMAND_ACTION_QUEUE_CONTRACT.md).
Все Pxx TASK/DEPENDENCIES/REVIEW, включая §4.5 P08 r3, сохранены без изменений.

## Последняя игровая приёмка (историческая)

Игровой HEAD: `f0f379f6178b8948266aee36c833f83fe4706494`.
Core 9440/0 с известными legacy diagnostics 47 ObjectDB/18 resources;
summon 137/0, summon_snapshot 55/0, healing 106/0, guard 219/0, forecast 166/0;
headless demo 138/0, battle 247/0; render demo 143/0, battle 267/0.
Import/startup, source parity и clean-clone headless PASS; APPROVE v1, 31/31 SHA256.
Эти counts не доказывают проверки новой концепции или будущего изменения.

Источники: раздел «отдельная печать призыва» в
[HANDOFF history](CODEX_HANDOFF.history-20260920.md), локальные
`test_reports/summon-item-20260915/completion.json` и `clean-clone.json`.
Точные пути игровых логов/PNG находятся в том же архиве. Отчёты ignored,
в другом клоне могут отсутствовать; команды воспроизведения — [TESTING](TESTING.md).
Предыдущая оценка дизайна: `test_reports/design-direction-20260920/`, APPROVE v2
только документации. Текущая реорганизация: `test_reports/docs-refactor-20260920/`.

## Проект D0 — 2026-09-20

Base `82a984e45500334ea344365edcad980d5835a2b7`, только документация.
Предыдущая короткая передача сохранена целиком в
[снимке](CODEX_HANDOFF.history-20260920-2.md).
Подготовлен [проект контракта](ARMOR_DAMAGE_D0.md); принятые в обсуждении ответы
записаны в DESIGN_DIRECTION. Расчётные проверки/ревью этого текста:
`test_reports/armor-damage-d0-20260920/` (ignored), не игровая приёмка.

## Уточнение сопротивлений D0 — 2026-09-20

Base `95c48a60c1513d8268905744d448c423b9c970c9`, только документация.
Предыдущая короткая передача сохранена целиком в
[снимке](CODEX_HANDOFF.history-20260920-3.md).
Последний ответ пользователя заменил прежний порядок Q4: броневая ветвь проходит
сумму сопротивлений, естественная защита срабатывает один раз, остаток переходит
в HP без повторного уменьшения. Обновлены D0 и DESIGN_DIRECTION.
Числовые проверки и результат ревью —
`test_reports/armor-damage-d0-resistance-20260920/` (ignored).
Обсуждение D0 продолжается; игровой код и его проверки не менялись.

## Потолок суммы сопротивлений D0 — 2026-09-20

Base `a30ee97352f1b28731bebf17d075ddbaa69e6efa`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-4.md).
Пользователь принял потолок суммы сопротивлений броневой ветви 100% с возможностью
полной блокировки без расхода брони. Диапазоны отдельных сопротивлений ещё открыты.
Числовые проверки (35 случаев), diff/ссылки и архив —
`test_reports/armor-damage-d0-cap-20260920/` (ignored), проверка ведущим.
Обсуждение D0 продолжается; реализация не запускалась.

## Округление дробного входа D0 — 2026-09-20

Base `062b24fa1945dd7faf26f6af25e5f835ecddcde4`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-5.md).
Пользователь принял один floor по объединённому типу/политике после применимых
модификаторов подготовки урона, перед разделением на броню и HP. Дроби сохраняются
в промежуточных операциях; слабый удар под стойкой может дать нулевой урон A/HP.
Числовые проверки (38 случаев), diff/ссылки и архив —
`test_reports/armor-damage-d0-quantization-20260920/` (ignored), проверка ведущим.
Обсуждение D0 продолжается; реализация не запускалась.

## Лимит 75% и восстановление HP в D0 — 2026-09-20

Base `0a9216db3f8e0aba84c236a9ee3a97d995916e1a`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-6.md).
Пользователь заменил hard cap=100% стандартным лимитом 75% итоговой защиты каждой
ветви, с повышением перками и возможностью >100% ради лечения HP. Броневая ветвь
тоже восстанавливает HP. Также принято пропорциональное распределение брони между
повреждающими типами, с остаточными единицами по дробным частям/постоянному порядку.
Округление восстановления и смешанное повреждение/лечение ещё не согласованы.
Числовые проверки (41 случай), diff/ссылки, архив и независимое ревью —
`test_reports/armor-damage-d0-overresist-20260920/` (ignored).
Обсуждение D0 продолжается; реализация не запускалась.

## Округление восстановления HP в D0 — 2026-09-20

Base `0d9d848f7a105a1fc5f8a5db109d810ddbc1f30a`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-7.md).
Пользователь принял floor положительной величины лечения каждой ветви без
обязательного минимума 1 HP. Дроби разных ветвей перед floor не складываются.
Числовые проверки (45 случаев), diff/ссылки и архив —
`test_reports/armor-damage-d0-heal-rounding-20260920/` (ignored), проверка ведущим.
Смешанный результат повреждения/лечения ещё открыт; игровой код не менялся.

## Единый итог HP попадания в D0 — 2026-09-20

Base `ed9485f609f37b5eda8134cee97d8cad44e3b2a6`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-8.md).
Пользователь принял суммирование HP-урона/лечения одного попадания и одно итоговое
изменение HP с ограничением 0..HPmax, со смертью по этому результату. Промежуточные
overkill/HPmax-clamp не применяются. События и критерий U2 ещё открыты.
Числовые проверки (54 случая), diff/ссылки, архив и независимое ревью —
`test_reports/armor-damage-d0-net-hp-20260920/` (ignored).
Это проект правила; реализация не запускалась.

## Допуск состояния по повреждающей части D0 — 2026-09-20

Base `7165c42fa4ef6480fe9ece32bc85f847dfb60056`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-9.md).
Пользователь выбрал допуск кровотечения по физической HP-части после защиты,
даже если огонь того же попадания лечит и итоговое HP не уменьшается.
Повреждающие части и единый итог HP учитываются отдельно; существующие события
HP не переименовываются молча. События/реакции предметов ещё открыты.
Числовые проверки (60 случаев), diff/ссылки, архив и независимое ревью —
`test_reports/armor-damage-d0-status-gate-20260920/` (ignored).
Привязка других конкретных состояний остаётся D3; игровой код не менялся.

## Отрицательные сопротивления в D0 — 2026-09-20

Base `7d065c2844ca1a58d7b2c9af224749799f550c51`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-10.md).
Пользователь принял отрицательные сопротивления как уязвимость: -25% дают
25 урона из 20 единиц ветви. Сумма защит применяется только к броневой ветви;
усиленный остаток идёт в HP без повторной уязвимости. Нижний предел ещё открыт.
66 числовых случаев, diff/ссылки, точность архива и неизменность прочих файлов —
`test_reports/armor-damage-d0-vulnerability-20260920/` (ignored).
Малое уточнение проверено ведущим без отдельного ревьюера по AGENTS.
Обсуждение продолжается; игровой код, ассеты и тесты не менялись, Godot не запускался.

## Уязвимости без нижнего предела в D0 — 2026-09-20

Base `a103ca606cfdd3697a8019f56059d336fc912202`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-11.md).
Пользователь выбрал отсутствие нижней границы сопротивлений. При эффективных
-150% ветвь в 20 единиц наносит 50 урона, при -300% — 80. Остальные правила сохранены.
71 числовой случай, diff/ссылки, точность архива и неизменность прочих файлов —
`test_reports/armor-damage-d0-unbounded-vulnerability-20260920/` (ignored).
Малое уточнение проверено ведущим без отдельного ревьюера по AGENTS.
Обсуждение D0 продолжается; реализация не запускалась, Godot не запускался.

## Максимум сопротивлений только от перков в D0 — 2026-09-20

Base `f2236908a56ec1ae56c06e508b07e2a2edd77fdd`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-12.md).
Пользователь выбрал максимум только от перков без отдельного абсолютного потолка;
базовый лимит 75% сохраняется. Повышенный лимит сам не добавляет сопротивление.
74 числовых случая, diff/ссылки, точность архива и неизменность прочих файлов —
`test_reports/armor-damage-d0-perk-ceiling-20260920/` (ignored).
Малое уточнение проверено ведущим без отдельного ревьюера по AGENTS.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Снятие и замена брони только вне боя в D0 — 2026-09-20

Base `55c7d30751e4770b5c5b3520634851333d6320d4`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-13.md).
Частичный ответ Q6: снимать и менять броню можно только вне боя. Изменение max,
текущая броня при замене, ремонт и восстановление между боями остаются открытыми.
Diff/ссылки, точность архива и неизменность прочих файлов —
`test_reports/armor-damage-d0-equipment-timing-20260920/` (ignored).
Арифметика не менялась; прежние 74 числовых случая не запускались повторно.
Малое уточнение проверено ведущим без отдельного ревьюера по AGENTS.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Повреждения брони сохраняются до ремонта в D0 — 2026-09-20

Base `e9d0c2811247f38d5402f1f6d9b8e182673b843f`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-14.md).
Следующий ответ Q6: повреждения брони сохраняются между боями до ремонта;
само завершение боя не восстанавливает броню. Условия ремонта ещё открыты.
Diff/ссылки, точность архива и неизменность прочих файлов —
`test_reports/armor-damage-d0-repair-persistence-20260920/` (ignored).
Арифметика не менялась; прежние 74 числовых случая не запускались повторно.
Малое уточнение проверено ведущим без отдельного ревьюера по AGENTS.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Заклинания и ремонт брони между уровнями в D0 — 2026-09-20

Base `3cf2c858af43df8a18437cd7f6746a35d8936076`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-15.md).
Пользователь уточнил Q6: броню восстанавливают заклинания, в том числе в бою;
между уровнями доступен ремонт на экране персонажей. Цена/объём пока не выбраны.
Автоматического восстановления после боя нет; сопротивление >100% лечит HP.
Diff/ссылки, точность архива и неизменность прочих файлов —
`test_reports/armor-damage-d0-restoration-sources-20260920/` (ignored).
Арифметика не менялась; прежние 74 числовых случая не запускались повторно.
Малое уточнение проверено ведущим без отдельного ревьюера по AGENTS.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Ресурс ремонта и предложения о расходе брони от предметов D0 — 2026-09-20

Base `63c9811ce8ba2068e7d8b93a9c761d644e508105`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-16.md).
U: ремонт между уровнями требует ресурса; вид и количество ещё не выбраны.
U, уточнение: отдельного параметра прочности нет, исходить из количества брони предмета.
По запросу пользователя §4.1 D0 содержит предложения P об общей полосе из вкладов A_i,
учёте оставшихся единиц a_i, расходе по A_i с ограничением a_i/перераспределением
и сохранении остатков при смене экипировки. Эти предложения ещё не приняты.
7 сценариев и 42 перестановки, таблица, недостаток округления слабых ударов,
diff/ссылки, точность архива и независимое ревью —
`test_reports/armor-damage-d0-item-wear-proposal-20260920/` (ignored).
Прежние 74 случая формул попадания не менялись и не запускались повторно.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Случайное распределение расхода брони D0 — 2026-09-20

Base `9633009185768619629a44a6bd1dca11c3736091`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-17.md).
U: расход по предметам распределяется случайно. Детерминированная пропорция по A_i
не выбрана; принятая пропорция между типами урона сохраняется.
Следующим ответом принят один случайный предмет на попадание; при нехватке остаток
получает следующий случайный предмет, исчерпанные исключаются. Затем приняты веса A_i,
количество брони от предмета, с нормированием среди оставшихся кандидатов.
Хранение остатков ещё открыто. 4 исхода и их вероятности, diff/ссылки/точность архива —
`test_reports/armor-damage-d0-random-allocation-20260920/` (ignored).
Уточнение проверено ведущим; прежние 74 случая не запускались повторно.
Предыдущие 7/42 проверки относятся к невыбранному варианту, не к новой случайной политике.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Сопротивления при исчерпанной броне предмета D0 — 2026-09-20

Base `fd9c8db2bf0570e1515eecf9eee7c04b229a9fe3`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-18.md).
U: сопротивления надетого предмета продолжают работать при исчерпанной броне.
Предмет исключён из случайного расхода, но остаётся источником сопротивлений.
Разделение rA/rH сохраняется; прочие свойства при нулевом остатке ещё открыты.
Diff/ссылки/точность архива — `test_reports/armor-damage-d0-exhausted-resistance-20260920/`
(ignored). Уточнение проверено ведущим; арифметика и вероятности не менялись,
прежние числовые проверки не запускались повторно. Реализация и Godot не запускались.

## Сложение сопротивлений предметов D0 — 2026-09-20

Base `1960b66512ea0163b736b05b75f5fcf4931dbc17`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260920-19.md).
U: сопротивления надетых предметов складываются по каждому типу в rA, включая
предметы с исчерпанным запасом брони. Cap применяется к итоговой защите ветви,
не к отдельным предметам. Естественное rH остаётся отдельным значением.
4 примера, включая отрицательные вклады и итоговый cap, diff/ссылки/точность архива —
`test_reports/armor-damage-d0-item-resistance-sum-20260920/` (ignored).
Уточнение проверено ведущим; прежние проверки попаданий и вероятностей не повторялись.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Максимум брони надетого комплекта D0 — 2026-09-21

Base `4b097da840d4efab6b3b91e4e4a29c1549c52155`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921.md).
U/Q6: максимум равен сумме вкладов надетых предметов и не уменьшается при расходе
их запаса. При исчерпании кирасы из комплекта 60+25+15 остаётся 40/100, p=0.2.
3 примера общей полосы и p, diff/ссылки/точность архива —
`test_reports/armor-damage-d0-equipped-maximum-20260921/` (ignored).
Уточнение проверено ведущим; прежние проверки попаданий и вероятностей не повторялись.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Сохранение брони экземпляра при переодевании D0 — 2026-09-21

Base `7f61cdf8dc3d19f8919b15bbe7d8fc808122d965`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-2.md).
U/Q6: остаток закреплён за экземпляром и сохраняется при снятии/повторном надевании.
Кираса 6/60 не восстанавливается от переодевания; суммы персонажа учитывают надетые вещи.
3 состояния, diff/ссылки/точность архива —
`test_reports/armor-damage-d0-item-armor-persistence-20260921/` (ignored).
Уточнение проверено ведущим; прежние проверки попаданий и вероятностей не повторялись.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Распределение восстановления брони заклинанием D0 — 2026-09-21

Base `02f8e9ef7819af536bb320a55282736ff87c898d`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-3.md).
U/Q6: обычное заклинание распределяет восстановление между надетыми предметами
пропорционально недостающей броне: недостача 30/10/0, восстановление 20 → 15/5/0.
Округление долей и избыток восстановления открыты. Арифметика примера, diff,
ссылки/точность архива — `test_reports/armor-damage-d0-spell-distribution-20260921/` (ignored).
Уточнение проверено ведущим; прежние проверки попаданий и вероятностей не повторялись.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Округление восстановления брони заклинанием D0 — 2026-09-21

Base `97034beae86be1eb3ae7644332fac4a0403717fe`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-4.md).
U/Q6: floor долей восстановления; оставшиеся единицы — по наибольшим дробным частям,
при равенстве — постоянный порядок предметов. Недостача 30/10, восстановление 3 → 2/1.
Арифметика долей и равенства, diff, ссылки/точность архива —
`test_reports/armor-damage-d0-spell-rounding-20260921/` (ignored).
Уточнение проверено ведущим; прежние проверки попаданий и вероятностей не повторялись.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Временный избыток восстановления брони D0 — 2026-09-21

Base `ffa533f8fce51862e0cd29952ac44b3e3658e8a3`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-5.md).
U/Q6: избыток сохраняется сверх обычного максимума и исчезает после боя,
если в перке не указано другое. 35/40 + 20 → 55/40 → 40/40 без расхода и особого перка.
Прежний предложенный верхний предел Acurr<=Amax снят; учёт и расход избытка открыты.
Пример/формула p, diff, ссылки/точность архива —
`test_reports/armor-damage-d0-overarmor-20260921/` (ignored).
Стоимость при малой недостаче и запрет применения при целой броне не приняты.
Проверки ведущего прошли; независимое ревью дополнения APPROVE.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Первоочередной расход временного избытка брони D0 — 2026-09-21

Base `e8e00e709f58232427eddbaf76d1010c0d64b0db`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-6.md).
U/Q6: сначала расходуется временный избыток; остаток списывается с предметов
по принятому случайному правилу. 55/40 − 18 → 37/40, из них расход избытка 15 и предметов 3.
3 случая расхода, diff, ссылки/точность архива —
`test_reports/armor-damage-d0-overarmor-spending-20260921/` (ignored).
Уточнение проверено ведущим; прежние проверки попаданий и вероятностей не повторялись.
Обсуждение D0 продолжается; реализация и Godot не запускались.

## Заклинание при полностью восстановленной броне в бою D0 — 2026-09-21

Base `9c9f0b78d6a5c27ad903b30823b0bf3cb3b7c426`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-7.md).
U/Q6: в бою применение при полном обычном запасе разрешено, весь объём становится
временным избытком: 40/40 + 20 → 60/40. При нулевой недостаче доли не вычисляются.
Пример, diff, ссылки/точность архива —
`test_reports/armor-damage-d0-full-armor-cast-20260921/` (ignored).
Уточнение проверено ведущим; повторное накопление, предел и стоимость ещё открыты.
Прежние проверки попаданий/вероятностей не повторялись; реализация и Godot не запускались.
Обсуждение D0 продолжается.

## Накопление временного избытка брони без предела D0 — 2026-09-21

Base `9bfcbdf0ef886f850d3e655628ec1ae0a97ce2db`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-8.md).
U/Q6: избыток от повторных применений складывается с оставшимся без верхнего предела.
Три применения по 20 без расхода: 40/40 → 60/40 → 80/40 → 100/40; Amax остаётся 40.
Арифметика накопления/остатка, diff, ссылки/точность архива —
`test_reports/armor-damage-d0-unbounded-overarmor-20260921/` (ignored).
Уточнение проверено ведущим; создание вне боя и стоимость ещё открыты.
Прежние проверки попаданий/вероятностей не повторялись; реализация и Godot не запускались.
Обсуждение D0 продолжается.

## Создание временного избытка вне боя пока отложено D0 — 2026-09-21

Base `d31b231582fa9efe3ed71afda2017a18bfb9afa6`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-9.md).
U/Q6: вне боя временный избыток пока не создаётся; возможность отложена для будущего обсуждения.
Обычное восстановление вне боя сохраняется; обработка превышения недостачи ещё открыта.
Diff, ссылки/точность архива —
`test_reports/armor-damage-d0-no-outside-overarmor-20260921/` (ignored).
Уточнение проверено ведущим; числовые правила не менялись, арифметика не повторялась.
Прежние проверки попаданий/вероятностей не повторялись; реализация и Godot не запускались.
Обсуждение D0 продолжается.

## Получение временной брони при Amax=0 в бою D0 — 2026-09-21

Base `e86c2936d80b0643ff61fa955d7c8f334379ebb0`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-10.md).
U/Q6: в бою временную броню можно получить при Amax=0; без прежнего запаса заклинание
на 20 даёт 20 временных единиц, обычный максимум остаётся 0. Расчёт попадания ещё открыт.
Пример получения, diff, ссылки/точность архива —
`test_reports/armor-damage-d0-zero-maximum-cast-20260921/` (ignored).
Уточнение проверено ведущим; примеры отсутствия брони явно исключают временный запас.
Прежние проверки попаданий/вероятностей не повторялись; реализация и Godot не запускались.
Обсуждение D0 продолжается.

## Попадание по временной броне при Amax=0 D0 — 2026-09-21

Base `60772ce921add5a6b273558cfbd3bf32451d3749`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-11.md).
U/Q6: при Amax=0 p=0, если до попадания есть временная броня, иначе p=1.
Одна доля до всего попадания, прежние защиты/перенос остатка; деления на ноль нет.
Без сопротивлений: 20 временных + D=30 → расход 20 и 10 HP-урона.
5 случаев попадания, diff, ссылки/точность архива —
`test_reports/armor-damage-d0-zero-maximum-hit-20260921/` (ignored).
Проверки ведущего прошли; независимое ревью дополнения APPROVE.
Прежние проверки попаданий/вероятностей не повторялись; реализация и Godot не запускались.
Обсуждение D0 продолжается.

## Временная броня как общий запас персонажа D0 — 2026-09-21

Base `1287e919a3d870c177235267df221599e8f8e1a5`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-12.md).
U/Q6: временная броня принадлежит персонажу, по предметам не распределяется.
Обычные остатки остаются на экземплярах вещей: Acurr=sum(a_i)+E, Amax=sum(A_i) надетого комплекта.
Diff, ссылки/точность архива — `test_reports/armor-damage-d0-character-overarmor-20260921/` (ignored).
Уточнение проверено ведущим; техническая схема хранения/источников ещё открыта.
Прежние числовые проверки не повторялись; реализация и Godot не запускались.
Обсуждение D0 продолжается.

## Свойства надетого предмета при нулевой броне D0 — 2026-09-21

Base `56186661624f9752e83a3b4735b3c4ee0362dd66`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-13.md).
U/Q6: остальные свойства надетого предмета, включая бонусы к характеристикам и способности,
продолжают работать при a_i=0; явные условия эффектов, зависящие от остатка брони, сохраняют силу.
Diff, ссылки/точность архива — `test_reports/armor-damage-d0-item-properties-at-zero-20260921/` (ignored).
Уточнение проверено ведущим; числовые правила не менялись и прежние проверки не повторялись.
Реализация и Godot не запускались. Обсуждение D0 продолжается.

## Закрытие D0 по поручению ведущему — 2026-09-21

Base `569836696505f3dcbfabaaa4b6b086059f658b5b`, только документация.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-14.md).
Пользователь принял общий ресурс ремонта с оплатой фактического восстановления и поручил
ведущему закрыть остаток самостоятельно, обращаться только при противоречиях.
D0 завершён как дизайн: решения A/§9 закрывают границу hit/защиты, лимиты перков,
ключи/RNG/учёт E, ремонт/стоимость каста, события/состояния/последствия.
Новая броня не реализована; D1–D5/M1–M4 не запущены, остальные предложения вне брони не приняты.
Проверки новых решений, diff/ссылки/точность архива и независимое ревью —
`test_reports/armor-damage-d0-final-20260921/` (ignored): 29 примеров PASS,
89 ссылок/89 прежних числовых строк/373 прочих tracked-файла и точный архив проверены.
Независимое ревью APPROVE после уточнения нулевого расхода RNG при покрытии временной бронёй.
Прежние числовые проверки не повторялись. Godot не запускался.

## Выделение прежней формулы D1 — 2026-09-21

Base `f17b7d9bda9ccc5633bbca8650a57b564413fcb0`, main; отдельное поручение «продолжай».
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-15.md).
[D1/M2a](ATTACK_DAMAGE_D1.md) выделяет AttackDamageCalculation и стадии прямого удара;
AttackCommand сохраняет исполнение, BalancePushRules получает прежнюю raw-базу.
Новая броня D0 не реализована, D2 и прочие направления не начаты.
Отчёт `test_reports/armor-damage-d1-20260921/`: 5880 арифметических сочетаний,
23555 проверок helper и 57 полных сценариев против base (502 проверки) PASS.
Full `test_reports/demo-d4851352a76847d4b9f83e0c8110630c/`: import/startup,
адресные runner, core 9440/0, demo/battle PASS. Render
`test_reports/demo-032ec8be9276476db2170312c3dc288f/`: все runner PASS,
demo 143/0, battle 267/0, input/scrolling SubViewport и осмотр PNG.
Core diagnostics совпали с base, включая 47 ObjectDB/18 resources при выходе.
Независимое ревью фиксированного diff — APPROVE; verification.json/review.md/completion.json
в отчёте. Пользовательский плейтест открыт.

## Первый срез новой брони D2 — 2026-09-21

Base `5f688c4f7354a79072311d3690440d3b48ace3ba`, main; отдельное «продолжай».
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-16.md).
[D2](ARMOR_DAMAGE_D2.md): отдельный бой physical/fire с расходом E/a_i,
двумя ветвями сопротивлений, единым итогом HP и объяснением настоящего forecast.
Снимки Unit/ItemSimulation v4, восстановление и queued истечение E; legacy D1 сохранён.
Полный прогон `test_reports/demo-1e07a554c46a4f51b71417ce07ec7815/` и render
`test_reports/demo-ff573d7aa2824de99220682c9209f36c/` PASS: import/startup,
расчёт68, snapshot35, integration263, recovery26, armor UI16, core9440,
demo143/battle267 — без failures. D1 helper23555 и57traces/502 assertions PASS.
Input/scroll в SubViewport и PNG проверены. Core diagnostics совпали с D1:
intentional occupied-cell error, 47 ObjectDB/18 resources при выходе.
Ревью revised diff — APPROVE после исправления гибридных snapshot-версий,
допуска восстановления и последовательной admission цепи падений/item-heal.
Manifest подтверждает совпадение кода с обоими финальными прогонами.
Свидетельства, manifests, review/verification/completion/next-chat-prompt:
`test_reports/armor-damage-d2-20260921/` (ignored).
Плейтест открыт; D3–D5/M1/M2b/M3–M4 и графика не запущены.

## Технический плейтест D2 — 2026-09-21

Base `02f077446c8dfe2bb8008edc58860c45e8437888`, main. По «продолжай»
проверен текущий броневой сценарий; новый этап D3 не запускался.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-17.md).
Исправлено вводящее в заблуждение описание печати: в осмотре брони призыв
явно недоступен. Armor UI runner дополнен исходной картой, полным parity прогноза,
вводом/ходом ИИ/reset/scrolling и партиями через session API до обоих исходов.
Активный игрок побеждает на раунде 3; восстановление и пропуск — поражение на раунде 4.
В обоих случаях выжившая команда имеет полное HP: сценарий выделяет толчки/пропасти,
это не приёмка баланса. Числа/карта/ядро D2 не менялись.

Full `test_reports/demo-02bd85b5d64147f883fc70922c655a9e/` и render
`test_reports/demo-d1eb790d01054f558dcee5d0fe829fde/` PASS, import/startup PASS.
Armor UI 56/0 headless и 66/0 render; 10 PNG осмотрены. Core 9440/0,
прежние occupied-cell/47 ObjectDB/18 resources. Отчёт и независимое ревью:
`test_reports/armor-playtest-20260921/` (ignored), verification/review/completion.
Desktop capture дважды отказал с SetIsBorderRequired / 0x80004002; ввод проверен
в SubViewport. Пользовательская оценка удобства/баланса остаётся открытой.
Следующее изменение механик, включая D3, требует отдельного поручения.

## Пользовательский плейтест брони и проход союзников — 2026-09-21

Base `e9e1f939a29ea137a9ef48f8edc0f2feb95cd5e1`, main.
Прежняя передача — точный [снимок](CODEX_HANDOFF.history-20260921-18.md).
Пользователь сообщил: «По тесту брони ок». Пожелания: выбор союзного персонажа
сразу включает движение; союзники могут проходить через друг друга, не огибая.
Успешный выбор уже вызывает `set_attack_mode(false)` в BattleDemo, снимает
призыв/осмотр; исправлена двусмысленная инструкция про M в TACTICAL_BATTLE,
оба правила закреплены в TACTICAL_DESIGN_NEXT §1. Отдельным уточнением поручено
сейчас реализовать проход союзников и подготовить промпт следующего чата.
[Проход союзников](ALLY_TRANSIT.md) реализован для spatial_move_v1: путь и range
различают транзит и остановку, команда оплачивает сегмент до свободной клетки
без совместной occupancy; BT не обрывает путь внутри цепочки союзников.
Падение требует свободного места приземления; legacy/push/карта/числа не менялись.
Устранены устаревшие строки ARCHITECTURE/контракта очереди, отрицавшие готовый D2.
Import/startup и адресный runner PASS, 36/0; full/render PASS:
`test_reports/demo-c93aac8075ea4d1a828a40a20609921e/`,
`test_reports/demo-25c1211680ff4e6bac81527c4b41ba9c/`.
Core 9440/0, прежние occupied-cell/47 ObjectDB/18 resources; transit render 38/0,
два новых PNG осмотрены. Независимое ревью APPROVE после усиления проверки
минимальной цены transit-события и теста сохранения prefix при callback геометрии.
Сверка manifests, ревью и completion —
`test_reports/ally-transit-20260921/` (ignored). D3 в этом чате не начинался.

## Как добавлять историю

Не менять старый снимок. При завершении следующего этапа сохранить прежний
короткий HANDOFF новым `CODEX_HANDOFF.history-<дата>[-N].md` и добавить здесь ссылку.
Полные логи и manifests остаются в отдельных отчётах; активные документы содержат
обновлённые факты и ссылки вместо копий журналов. Правило — [CODEX_WORKFLOW](CODEX_WORKFLOW.md).
