"""Archive the latest handoff byte-for-byte, then record this completed art stage."""
from pathlib import Path
import hashlib,json,subprocess
R=Path(__file__).resolve().parent
P=Path('D:/Games/into-de-dung');T=P/'test_reports/troglodyte-ab-refine-c1-death-20261206'
D=P/'docs/art/troglodyte-ab-refine-c1-death-20261206'
assert D.exists()
assert json.loads((R/'final-review.json').read_text(encoding='utf-8'))['verdict'].startswith('APPROVE')
head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=P,text=True).strip()
assert head=='a8d8db515a062df35d45d691d2f2dcc55361844c', 'Re-read current state before closeout'
h=P/'docs/CODEX_HANDOFF.md';old=h.read_bytes();base='CODEX_HANDOFF.history-20261206';n=1
while (P/'docs'/f'{base}{"" if n==1 else "-"+str(n)}.md').exists():n+=1
archive=P/'docs'/f'{base}{"" if n==1 else "-"+str(n)}.md'
new=f'''# Передача — 2026-12-06: костяные троглодиты

D:/Games/into-de-dung; codex/balance-v09.
Task base a1bc20c3f050fef062bde1bd8c5beb8ef9b35f71;
commit base {head}.
Итоговый SHA — в ответе и test_reports/troglodyte-ab-refine-c1-death-20261206/completion.json.

По U переработаны6 цельных клипов A1/B3: дыхание, низкий поиск пустыми
руками и последовательное падение. У C1 принятые idle/dig побайтно прежние;
в смерти глаза закрываются с кадра01. [Все9 на плитках рядом с ordinary/Воином](art/troglodyte-ab-refine-c1-death-20261206/README.md).
Только отдельный показ, без внедрения. Лица сохраняют выбранный образ;
копание без кости/земли/брызг, смерть без крови. Масочные правки и точечная
очистка alpha описаны в пакете, исходные генерации сохранены внешне.

PASS:297 ячеек/15 копий,7 исходников/370 прежних файлов/74 C1/24 runtime SHA,
198 адресов2:1/4:3, точный возврат, воспроизведение/фильтры/подписи,
6 lossless WebP, локальность масок и финальная alpha-очистка29 точек.
Независимое ревью одобрило показ. Итоговая арт-приёмка новых A1/B3 и глаз C1
за U; короткое моргание B3 и поздний перекат кости A1 доступны для оценки.
Godot/import/F5/GPU/full не запускались;256² не готовый native64-импорт.
8 jobs завершены,80 generations, баланс1257→1177; активных jobs нет.

Соседний mannequin-attacks-refined-20261206 сохранён (a8d8db5).
После локального commit ожидается чистое дерево, push нет.
Следующий шаг — отзыв U; новые генерации, внедрение и следующий срез
автоматически не начинать. [Точная прежняя передача]({archive.name}), ссылка в HISTORY.

Перед работой читать актуальный HANDOFF и нужные контракты через PROJECT_CONTEXT.
Чужое не сбрасывать; core/preview/queue/RNG/save/frozen сохранять.
Учитывать2:1/4:3 и переключение; для внедрения isolated runner, без root import.
В финале/при блокере предложить новый чат и полный самодостаточный промпт:
HEAD, результат, docs/artifacts, остаток, ограничения, проверки и это же правило.
Перед заменой HANDOFF — точный отдельный архив и HISTORY по CODEX_WORKFLOW;
после проверок локальный Conventional Commit, без push/sidebar/расписаний.
'''
assert len(new)<=2500,len(new)
archive.write_bytes(old);assert archive.read_bytes()==old
h.write_text(new,encoding='utf-8',newline='\n')
history=P/'docs/HISTORY.md';text=history.read_text(encoding='utf-8');first,rest=text.split('\n',1)
entry=f'''
## Доработанные A1/B3 и закрытые глаза C1 — 2026-12-06

Task base a1bc20c3, commit base a8d8db5, codex/balance-v09. По U переделаны
6 цельных клипов A1/B3; принятые C1 idle/dig сохранены, в смерти C1 глаза
закрыты с01. [Все9 клипов на плитках](art/troglodyte-ab-refine-c1-death-20261206/README.md), без внедрения.
Убраны земля/кровь и отделённый alpha-мусор; после независимого ревью
точечно очищены ещё29 alpha-точек, RGB/остальное сохранены.
PASS:297 ячеек,198 адресов2:1/4:3, возврат/управление/медиа,
7 исходников/370 прежних файлов/74 C1/24 runtime SHA, маски и независимое ревью.
8 завершённых jobs/80 generations; активных нет. Арт-приёмка за U;
Godot/import/F5/GPU/full не запускались. Соседний этап манекенов сохранён.
[Прежняя передача побайтно]({archive.name}).
'''
history.write_text(first+'\n'+entry+rest,encoding='utf-8',newline='\n')
report={'task_base':'a1bc20c3f050fef062bde1bd8c5beb8ef9b35f71','commit_base':head,'archive':archive.name,'archive_sha256':hashlib.sha256(old).hexdigest(),'archive_exact':True,'handoff_chars_before':len(old.decode('utf-8-sig').replace('\r\n','\n')),'handoff_chars_after':len(new),'owner_rules_preserved':True,'runtime_changed':False,'foreign_stage_preserved':'a8d8db515a062df35d45d691d2f2dcc55361844c'}
(T/'closeout.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps(report,ensure_ascii=False))
