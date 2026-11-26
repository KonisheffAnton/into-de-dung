# Передача — 2026-11-26: металл и шрифты хаба

D:/Games/into-de-dung; main; base e6589ed7f17b3629e7a16d32763a6122a13cd98d.
По отзыву U кожаные кнопки R04 заменены матовой сталью: HubMetalStyleBox рисует
контуры геометрией, без растянутого PNG. Hover различим; pressed темнее,
пластина/текст на2px ниже, hit area прежняя. Карточки/рамки/idle/native drag прежние.
Кнопки/вкладки/крупные заголовки — №12 «Рунный читаемый», мелкий текст — Play.
Исходные TTF/боевой шрифт не менялись. Область: dashboard/модули/BasePage/Back;
общий parent hero_hub и его заголовки, карта данжа/маршрут/бой/меню не менялись.
[Пакет, сравнение, GPU-кадры](art/hub-metal-buttons-20261126/README.md).
Владельцы: [HUB_SCENES_V1](HUB_SCENES_V1.md), [ART_DIRECTION](ART_DIRECTION.md).

Import/startup PASS. Основной снимок: states/fonts100, approved303, authoring307,
dashboard95, sections848, deck7117 PASS. После ревью исправлены заголовки
BasePage/колоды: повтор authoring307/dashboard96/deck7117 PASS.
Независимое review APPROVE; 27 runtime/test файлов совпадают с конечной копией.
Layout1024/1280/1920 и canvas-scale1080p/1440p/4K осмотрены.
[Проверки](art/hub-metal-buttons-20261126/verification.json);
конечные логи test_reports/demo-6edbfc06ef544ac7bf672e37b3c88a60/.
Full/core, ручные F5/Editor/DPI и арт-приёмка U открыты.
Своё — в локальном Conventional Commit; перед продолжением сверить HEAD/status.
Push нет. Следующий шаг — отзыв U; новый срез автоматически не начинать.

U02 остаётся отдельной боевой пробой; прежняя передача ниже.
Original-reference/палитра/45 клипов ОТЛОЖЕНЫ; облики/масштаб сохранить.
Лимит команды Q; инициативы нет; H2–H5/каталоги1–3 не начинать.
Ручная приёмка движения/попаданий/смерти/HP/рунного шрифта в бою ещё открыта.
Core/preview/queue/RNG/save/frozen не трогать; main_menu.tscn и
battlefield-reference-03-20261017 сохранить; trog-grounding-check-20261122 не удалять.
Чужое не reset/stage/commit. Копии/логи сохранять; один isolated runner,
без root import/служб/драйверов/фокуса ОС/sidebar/расписаний.

[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261126-5.md); [HISTORY](HISTORY.md).
Завершение: проверки, локальный Conventional Commit своего, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат и следующий срез автоматически не начинать.
