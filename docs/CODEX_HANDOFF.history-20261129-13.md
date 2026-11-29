# Передача — 2026-11-29: баланс v0.9, начало похода

D:/Games/into-de-dung; codex/balance-v09; общий base87d2a199,
base пакета82ea469f. U поручил весь баланс; цель активна.
Решения/остаток — [BALANCE_V09](BALANCE_V09.md), там точный исходник.
Одна особенность, школы/цены и улучшения вещей отложены.

S25: profile9 допускает expedition/run9/checkpoint9. Transitions9:
start/choose/choose_improvement. Start требует носителя/нет pending choices,
считает upkeep выбранного резерва; пустой список оставляет всех дома.
Оплата/ledger/план/RNG/первый checkpoint в одной копии; отказ не меняет source.
Run9 initial_party/paid_reserve(hero_id,level,cost)/upkeep_paid/fallen_ids/shards.
Checkpoint.inputs direct герои/вещи, полный HP/броня, без pending; IDs связаны
с ledger, погибшие запрещены, живые initial обязательны. Перед боем refill.
Unpaidowned дома; без cap5 (5 лишь начальный резерв). V1 сохранён.
Factory явно отказывает9; outcome/service/reward/подкрепление/report9
ещё впереди. UI флаг9 выключен; пользовательский файл не тронут.

Import/roster37/start57/legacyTransitions191/deckExpedition524/profile93/
Store56 PASS; 8-file review APPROVE после standalone membership/itemID fix.
stage25-start/reviewed/members-validation.json в
 test_reports/demo-70e508441424494bbbb426d1f22914e4. F5 впереди.

Далее S26: HeroV09BattleSetup+test от v09_recovery не входит в S25;
import/helper87 PASS stage26-helper-validation. Stats из direct/bases, perks
fixed+savedrandom; root подключает factory. Все units rules9; RECOVERY/main1/
bonus0; archetype+ClassState, ClassV09Kit definitions, intrinsic sets,
AbilityCatalog.build(...,true,true), deck9/effects9. Сохранить geometry/art;
монстры вне таблицы новых классов. Далее исходы/escrow/shard/резервXP/
спецкомнаты, UI/полный бой3policy. Старый поход завершать V1; миграция после
закрытия отчёта, запись до публикации. Не включать9 в UI до связной интеграции.

Один isolated runner; без root import/push/sidebar/расписаний, арт не внедрять.
Frozen/Q1–Q6 не трогать; protected main_menu сохранять. Сверить status, чужое
сохранять. [Прежний HANDOFF побайтно](CODEX_HANDOFF.history-20261129-12.md).
Завершение: проверки, свой локальный Conventional Commit, короткий HANDOFF;
прежний побайтно отдельно + HISTORY. В финале/при блокере предложить новый чат
и полный промпт: HEAD, результат, docs/artifacts, остаток, ограничения, проверки
и это же правило. Чат автоматически не создавать; продолжать разрешённую цель.
