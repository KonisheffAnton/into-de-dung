"""Summarize actual completed animation receipts without credentials/image payloads."""
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parent
RAW=Path('D:/Codex/home/generated_images/mannequin-idle-attacks-20261207')
jobs=[]
for path in sorted(RAW.glob('*-job.json')):
    result=json.loads(path.read_text(encoding='utf-8-sig'))
    if result['status']!='completed':
        continue
    key=path.name.removesuffix('-job.json')
    response=result['last_response']
    is_animation=not key.startswith('mace-head-')
    jobs.append({'id':key,'job_id':result['id'],'status':result['status'],'usage':result['usage'],
                 'frames':len(response['images']) if is_animation else 1,'route':'/characters/animations' if is_animation else '/inpaint-image-pro-flash',
                 'animation_group_id':response.get('animation_group_id'),'animation_id':response.get('animation_id')})
assert len({job['job_id'] for job in jobs})==len(jobs)
balances={}
for when in ['before','after']:
    path=RAW/f'balance-{when}.json'
    if path.exists(): balances[when]=json.loads(path.read_text(encoding='utf-8-sig'))['subscription']['generations']
total=sum(job['usage']['generations'] for job in jobs)
summary={'provider':'PixelLab','raw_receipts':str(RAW),'jobs':jobs,'completed_new_jobs':len(jobs),'new_animation_jobs':sum(j['route']=='/characters/animations' for j in jobs),'frame_correction_jobs':sum(j['route']=='/inpaint-image-pro-flash' for j in jobs),'generations':total,
         'generation_balance':balances,'previous_attacks_reused':['sword','greatsword'],'walking_jobs':0,
         'rate_limit_attempt':{'id':'dual-maces-attack','http_status':429,'reason':'10 concurrent slots occupied; no job admitted',
                               'later_admission_receipt':'dual-maces-attack-admission-retry2.json','generations':0},
         'correction_validation_attempt':{'id':'mace-head-003','http_status':422,'reason':'context_image requires a matching bounding_box; removed context reference before admission','generations':0}}
if set(balances)=={'before','after'}:
    summary['account_balance_delta']=balances['before']-balances['after']
    summary['account_delta_equals_receipt_usage']=summary['account_balance_delta']==total
(ROOT/'usage.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'completed_new_jobs':len(jobs),'generations':total,'walking_jobs':0}))
