# Передача — 2026-11-29: баланс v0.9, 15 карт

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакетаf060008b. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

S20: mage-neutral-v09/9, 15 прежних ID без ReturnLife; V1 совместим.
Колода9 требует Unit9 + CardEffects schema4; V1 требует Unit0/schema3.
Независимые fire imbue слои, +2 каждый ordinary-hit после крита базы,
expiry end s+2; уникальные source_card_id. LightStep выбранному живому
союзнику, once/team turn, без обязательного host; общий tempmove/expiry.
Нить3 огня без крита; прочие числа15карт по каталогу9. Helpers classless9:
HP5/A2 или6/3, armor0/M3/B3/I1/R2, next-own-turn. Путы/Оглушение не требуют
стихий/крови/брони; optional ControlState создаётся guarded writer.
Production factory/profile/UI V1, пользовательский save не тронут.

Import/catalog75/cards542/edges290/optional372 PASS; настоящие snapshot,
checked clone, ActionForecastWorker/live, RNG/counters/allocator parity.
17-file review APPROVE. Models36/legacycards314/host114/return421/temp305/
core9428 PASS; после локальных admission fixes повторены затронутые пути,
включая legacycards314. stage20-*-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. F5/production не проверены.

Далее profile9/миграция/новые герои/выбор улучшений, production factory,
экономика/respec/UI, полный бой/3policy. HeroProgression direct codec уже
есть, профиль schema7 отвергает direct; Store принимает только hero-hub-v7.
Нужны сохранённая случайная активка, архив старых attrs/perk, перенос уровня/
доли XP, L−1 новых выборов и побайтный backup исходного save. Не переключать
чтение/запись до проверенной миграции. Pending вопросов нет.
Scout combat_map уточняет factory/UI; progression_map дал карту владельцев.
Вне S20 незакоммиченного не ожидается.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Core/save разрешены; frozen/Q1–Q6 не трогать. D — нарушение, резерв B−D.
Сверить status, чужое сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-7.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
