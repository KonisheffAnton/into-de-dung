# Передача — 2026-11-25: десять значков атаки на маршруте

D:/Games/into-de-dung; main; base f0f4756; поверх art-only df8e4924.
По U сначала нарисованы [A01–A10](art/movement-attack-marker-ten-20261125/README.md):
значок у конца N08, когда после подхода предполагается атака. Native GPU-макеты,
утверждённые short_cape/red_bastion, наземное кольцо и масштаб сохранены.
Поле1:1, детали×3; галерея/33PNG/два исходника/manifest у пакета.
Ровное поле — отдельный DTO показа, не проверка исполнимости подхода.
Это P: выбор U и внедрение открыты; runtime не подключён. Анимации нет.
Для интеграции нужен реальный intent BattleClickAttack, обычное движение
не обещает атаку. Прерванный подход тоже не должен её обещать.

Godot4.7.2 isolated GPU render PASS, без script/engine errors; PNG/10 уникальных
деталей/ссылки/diff PASS. Ведущий и независимый visual review APPROVE для сравнения.
A02 похож наA01, A03 мелок; A07/A08/A09 могут иметь неоднозначную семантику.
Full/core/F5/Editor/DPI/performance/условие автоатаки здесь не проверялись.
Код/сцены/игровые ассеты не менялись. Imagegen/PixelLab/API0; push нет.
Логи: test_reports/movement-attack-marker-ten-20261125/.
Следующее — выбор U, не начинать внедрение/новую серию автоматически.

Параллельные [Б01](art/hub-e01-alternate-20261125/README.md) и
[H01–H13](art/hub-all-screens-e01-20261125/README.md) ждут U; thin отклонён,
четыре героя/цифры — арт-fixtures, не механики. Прежний045df42:
[маршрут без задержки](art/movement-route-immediate-20261125/README.md).
Приёмка отклика/попаданий/смерти/HP/рунного шрифта12 открыта.
HEAD/status сверить; чужое не reset/stage/commit, логи/копии не удалять.
Утверждённые модели/масштаб сохранять; original-reference/палитра/45 клипов
ОТЛОЖЕНЫ. H2–H5 не начинать; инициативы нет, лимит команды Q,
каталоги1–3 не мигрировать. Сохранить core/preview/queue/RNG/save/frozen,
5 классов, PLAYER вправо/ENEMY влево, возврат атаки/броню/2:1↔4:3.
Один isolated runner; без root import/служб/драйверов/фокуса ОС/sidebar/расписаний.
main_menu.tscn и battlefield-reference-03-20261017 не трогать;
trog-grounding-check-20261122 не удалять.

[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261125-22.md); [HISTORY](HISTORY.md).
После этапа: проверки, Conventional Commit своего, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат/следующий срез автоматически не начинать.
