# Передача — 2026-12-15, видимость линий у полос

D:/Games/into-de-dung, codex/balance-v09. База пакета 029d5c35.
HEAD в test_reports/v09-vitals-clear-20261215/completion.json.

При отдалении линии обходят чужие полосы и прогнозы. В плотной группе
на 10/32 бойцах перекрытия были в 188 из 300 кадров, теперь в 0.
[Поведение](BATTLE_PRESENTATION_REWORK.md), [архитектура](ARCHITECTURE.md),
[кадры и замеры](performance/v09-vitals-clear-20261215.md), [тесты](TESTING.md).
Арт и правила боя без изменений. Своих незавершённых правок нет.

В изоляции import/startup, 12 headless и 12 GPU, 4:3 ↔ 2:1, дробный stretch,
прогнозы, независимое ревью. Рядом с completion.json лежат comparison.html,
summary.json, independent.json, baseline2/, final-release/ и gpu/.
В толпе линии длиннее, полосы чаще смещаются и расчёт дороже.
Поиск ограничен. Ручная оценка открыта. Без нового --full/core,
ручного F5/DPI и выводов о физических задержках и 60 FPS.
Точный ход [старой остановки](TESTING.md#v09-cannibalize-fault) неизвестен.
[Выбор Воина](CODEX_HANDOFF.history-20261212-3.md) отложен. Арт не продолжать.

Новый этап только по команде U. Сохранять чужие правки, core, preview,
очередь реакций, RNG, save, frozen. Godot только в изоляции, обе проекции
и смена. До замены HANDOFF точный архив и ссылка из HISTORY по CODEX_WORKFLOW.
После проверок и независимого ревью локальный Conventional Commit.
Без push/sidebar/расписаний. В конце этапа или при блокере предложить новый
чат и дать в финале полный промпт с HEAD, результатом, docs/artifacts,
остатком, ограничениями, проверками и этим правилом.
