# Передача — 2026-11-28: баланс v0.9, Выносливость Воина

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета72140613. U поручил весь баланс; цель остаётся активной.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Особенности (одна при найме), школы/цены и улучшения вещей отложены.

Готовы модели прогрессии/цен и ранее перечисленные в контракте боевые пакеты.
Новый пакет: Fighter +1 положительного обычного лечения/ремонта до cap;
естественное R и щиты не усиливаются. Ремонт предметов целочисленный даже
при legacy fractional=true, не создаёт grants и сохраняет protection DTO.
Cleave main1/CD1 использует physical_hp для bleed, крит x2 для A и I.
Production factory/profile ещё V1, пользовательские сохранения не тронуты.

Import/fighter348/core9428 PASS, revised11-file независимое ревью APPROVE.
Регрессии repair31/fractional75/armor263/artifacts345 PASS после integer fix;
warrior67/healing112/actions431/recovery49/protection152 до него PASS.
Хеши/область — stage11-reviewed/revised-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4, подробности в контракте.
Первый отказ — ошибочное ожидание I4 вместо критического I8 в тесте.
Ревью выявило дробный ремонт, добавлена проверка2предметов и next-hit.
Отдельные artifact/callback V9 сценарии и Full/GPU/F5 не выполнены.

Уже начат следующий независимый пакет S12: has_moved у Unit9, board writer,
snapshot/clone/guard и классовые бонусы Rogue/Archer/Mage; он НЕ проверен
этим коммитом. Coder v09_recovery владеет только новым class_passives test.
Проверить текущий status, завершить import/регрессию/независимое ревью.
Далее остальные активки/серии, 15карт, профиль/миграция/экономика/UI,
полный бой/три политики. Важное уточнение исходника I§7: Mage fixed FireArrow,
случайные Wet/Freeze/ArmorRestore. Старое краткое резюме путало их местами.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешено менять для всей цели; frozen/Q1–Q6 не трогать.
Чужие изменения сохранять; D — нарушение, резерв B−D.
[Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261128-12.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
