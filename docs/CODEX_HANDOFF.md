# Передача — 2026-11-29: баланс v0.9, модели миграции

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета22dce8ff. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

S21: direct HeroProgression сохраняет random_active из пула класса;
отдельный RNG не меняет предложения параметров. Чистый reset сохраняет
XP/приём, очищает выборы и даёт новое предложение из saved RNG.
HeroV09Migration переносит ID/имя/уровень/долю XP (floor0.1XP), warrior→fighter,
полный новый HP, L−1 новых выборов; возвращает старую запись для архива.
MageDeckProfile schema3/catalog9 и pure migration: удалить ReturnLife,
заполнить base10/max2 прежними defaults, сохранить ID/host/glow и журнал замен.
Profile7 отвергает direct/catalog9. Production factory/profile/UI V1;
пользовательский save не тронут. Runtime классов/15карт/intrinsicgear уже готов.

Import/hero444/deck27/direct47/rules310/legacyprogression287/hub98/deck7108
PASS; 6-file review APPROVE. stage21-*-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. Это модели, не миграция файла.
Production/F5 впереди.

Далее profile9+Store exact backup+новые герои/выбор улучшений, production
factory/UI, экономика/respec/итоги/полный бой3policy. Старый активный поход/бой
завершать по прежним правилам; миграция при hub, expedition=null, отчёт закрыт.
_commit пишет candidate до публикации; _pending_save повторяет тот же candidate.
.bak сейчас временный и удаляется; нужен отдельный долговременный backup.
MainMenu: temp=true/deck_mode=true; protected scene сохранять. Factory ещё
не ставит Unit9/RECOVERY/ClassState/intrinsicgear/deck9. UI не имеет support/
effect wrappers и выбора двух целей серии. Scout карты у combat_map и
progression_map; точные пути в их сообщениях. Pending вопросов нет.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешены; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-8.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
