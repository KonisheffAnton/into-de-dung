# Передача — 2026-11-25: попадание и независимая смерть

D:/Games/into-de-dung; main; base a24d0efc8b6286768c6e4f6d69b636b29731a8d4.
Параллельный docs/art commit999d6aff сохранён.
По U исправлены HP/цифры на контакте, смерть без блокировки управления,
непрерывный переход к трупу и собственная маска полного HP Защитника.
[Отчёт/кадры](art/death-feedback-20261125/README.md); правила —
[BATTLE_PRESENTATION_REWORK](BATTLE_PRESENTATION_REWORK.md),
[CHARACTER_SKINS](CHARACTER_SKINS_V1.md), [UI](BATTLE_EXECUTION_UI.md).
BattleDeathPlayback доигрывает прежний клип; исходные кадры/тайминги не менялись.
Полные after/журнал упорядочены; ранние vitals берутся из after попадания,
позднее лечение не опережается. Своя модель не закрывает свои полосы;
peer-маска сохранена. Возврат/кости/поедание отменяют старую смерть.

Godot4.7.2 import/startup PASS;16 GPU-наборов10983/0, launcher Python37/37.
H1: управление/Guard другой фигуры во время смерти и обычный _process PASS.
GPU-пиксели тела/полного HP проверены, четыре PNG просмотрены.
Ревью кода/тестов APPROVE; архитектуру проверил ведущий.
Логи/manifest: test_reports/death-feedback-20261125, gpu3–gpu6/final-results.json.
Full/core/F5/Editor/OS-DPI/performance и пользовательская приёмка не выполнены.
Следующее — ручная оценка темпа/переходов U; новый срез автоматически не начинать.

Параллельные font-twenty-pixellab/hub-ui-ten-new-styles не включать в этот commit;
актуальный status проверить. Выбор стрелок/палитры/45 клипов остаётся открытым:
[ART_DIRECTION](ART_DIRECTION.md). Новое искусство без поручения не внедрять.
Сохранить core/preview/queue/RNG/save/frozen,5 классов/стороны, броню и2:1↔4:3.
Инициативы нет; лимит команды Q; H2–H5/миграцию каталогов1–3 не начинать.
Один isolated runner; без root import/служб/драйверов/фокуса ОС/sidebar/расписаний.
main_menu.tscn и battlefield-reference-03-20261017 не reset/stage/commit;
trog-grounding-check-20261122 не удалять. Чужое сохранить; push нет.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-5.md); [HISTORY](HISTORY.md).
Завершение: проверки, Conventional Commit своего; короткий HANDOFF,
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения,
проверки и это же правило. Чат автоматически не создавать.
