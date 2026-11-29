# Передача — 2026-11-30: холостые шипы и более долгое удержание

D:/Games/into-de-dung; ветка codex/balance-v09.
Base d2d1af0d0986c35ce68a39cd1500a9e25183fd56.

По уточнению U удержание [шипов](ENVIRONMENT_HAZARDS_V1.md) удвоено:
0.90с авторского времени (~0.82с при обычной скорости1.1), втягивание0.10с.
Урон остаётся на выдвижении0.04с. Удержание/втягивание независимы от
очереди показа, возврата управления и следующего действия/хода.
Холостой trap_fired без жертвы уже поддерживался тем же runtime-путём;
теперь проверен настоящий receipt после наступания на плиту и ухода с неё,
включая полное удержание и refresh. Урона/чисел в холостом кадре нет.

Import/startup PASS; GPU hazards_ui128/trap_feedback41 PASS.
Проверены lethal/empty, speed/skip/cancel, refresh/resize/retrigger,
возврат UI и Guard другого союзника при поднятых шипах, естественные часы,
сохранность snapshot/RNG. PNG empty-spikes-long-hold.png осмотрен.
Независимое review APPROVE. Core/queue/RNG/save/frozen не менялись;
491 файл core/main_menu побайтно сохранён. Full/core не повторялся.
Ручная F5/DPI/арт-приёмка нового интервала и прежняя приёмка баланса открыты.

Отчёт/логи/PNG/manifest: test_reports/empty-spike-hold-20261130/REPORT.md.
Один runner, прежняя isolated-копия demo-fac4982c391846419e6ad5d2406fcd63;
исходная provenance и предыдущие проверки — combat-effects-readability-20261130.
Рёв → прыжок → поедание без возврата, усиленная кровь и темп1.1 сохранены:
[TAMED_TROGLODYTE](TAMED_TROGLODYTE_V1.md), [показ](BATTLE_PRESENTATION_V1.md).
После локального коммита файлов задачи вне Git нет; push не делался.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261130-2.md).

Следующий шаг по отдельному поручению: ручная оценка длительности шипов.
Новый механизм автоматически не начинать. Один isolated runner, без root
import/push/sidebar/расписаний; чужое не сбрасывать. В финале/при блокере
предложить новый чат и полный промпт: HEAD, результат, docs/artifacts, остаток,
ограничения, проверки и это же правило передачи. Перед заменой HANDOFF точный
архив и HISTORY; после проверок локальный Conventional Commit.
