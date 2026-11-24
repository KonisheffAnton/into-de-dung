# Передача — 2026-11-24: PL51 и свежий кадр смерти

D:/Games/into-de-dung; main; base51a3db781b130f360e761d2089e64d9b4848f740.
По U PL51 внедрён64×64 NEAREST, без ретуши/сжатия. Свежий труп удерживает
последний кадр смерти своего персонажа; неполный раунд пропускается, после3
полных раундов — кости; нежить сразу bones. [Контракт](ENVIRONMENT_D5.md),
[кадры/пакет](art/pl51-remains-integration-20261124/README.md),
[проверки](../test_reports/pl51-remains-integration-20261124/REPORT.md).
Fresh import/startup+16 targeted suites PASS; новый GPU201/0, launcher37/0.
2190 runtime/test файлов isolated копии exact;1041/1041 пикселей PL51 exact
в2:1/4:3. Независимые code/test/visual review APPROVE. Full/core целиком,
F5/Editor/DPI/ручной zoom/performance не запускались;60FPS не заявлены.
Core/schema не менялись; fallback и два тела на клетке проверены. Точные якоря
двух тел могут перекрываться. Финальная проверка в сессии U отдельно.

Следующий U: количество останков **при наведении**; иконка+цифра внизу справа
пока предложение. [Эскиз](art/remains-count-hover-concept-20261124/README.md)
показан, runtime-счётчик этим этапом не менялся. Дальше отзыв/поручение U,
не начинать UI автоматически. Свои изменения входят в локальный commit;
перед продолжением проверить status, чужие правки не reset/stage/commit.

Прежний82928d3d: [HOST_POSSESSION_V1](HOST_POSSESSION_V1.md) внедрён;
[остаток/приёмка](art/mage-return-implementation-20261124/README.md).
Его прежний full ДО правки209PASS/19FAIL/2TIMEOUT, после не повторён;
баланс/дух/развитие открыты. H2–H5/прочие Q не начинать.
Кнопкиea4a4004, Костяш shell02, warrior-single, полоски/огонёк — приёмка открыта.
Прежние меню/референсы опубликованы по отдельному U; нового push нет.
Сохранить core/preview/queue/RNG/save/frozen,5классов, PLAYER вправо/ENEMY влево,
возврат после атаки, броню,2:1↔4:3. Инициативы нет; команда3/будущий лимит Q.
Каталоги1–3 не мигрировать. Один isolated runner; без root import/служб/
драйверов/фокуса ОС/sidebar/расписаний; push только по новому поручению.
D:/Games/trog-grounding-check-20261122 не удалять.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261124-6.md); [HISTORY](HISTORY.md).
Завершение: проверки, Conventional Commit своего, короткий HANDOFF; прежний
побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат и полный
промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки и это же
правило. Чат автоматически не создавать.
