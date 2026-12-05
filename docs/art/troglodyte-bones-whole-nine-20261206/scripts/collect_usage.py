"""Collect actual per-job cost, including rejected whole clips."""
import json,hashlib
from pathlib import Path
R=Path(__file__).resolve().parent
read=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
rows=[]
for d in sorted((R/'pixellab').iterdir()):
 if not(d/'admission.json').exists():continue
 j=read(d/'job-latest.json');assert j['status']=='completed',d.name
 r=read(d/'request-sent.json') if(d/'request-sent.json').exists() else read(d/'request.json')
 rows.append({'provider_key':d.name,'job_id':j['id'],'usage':j.get('usage'),'billing_usage':j.get('last_response',{}).get('billing_usage'),'settings':{k:v for k,v in r.items() if k not in ['first_frame','last_frame','inpainting_image','mask_image']},'request_sha256':hashlib.sha256((d/'request.json').read_bytes()).hexdigest()})
used=sum(x['usage'].get('generations',0) for x in rows)
a=read(R/'balance-before.json')['subscription']['generations'];b=read(R/'balance-after.json')['subscription']['generations']
usage={'selected_clips':9,'completed_jobs':len(rows),'confirmed_job_generations':used,'account_balance_before':a,'account_balance_after':b,'account_difference':a-b,'unattributed_account_difference':a-b-used,'note':'Shared account; attribute only saved job billing. All admitted jobs completed.'}
(R/'usage.json').write_bytes((json.dumps(usage,ensure_ascii=False,indent=2)+'\n').encode());p=read(R/'provenance.json');p['all_attempts']=rows;p['generations_used_all_attempts']=used;p['selected_method']='Each selected motion is one complete animate-pixminimax response. B3death has separately verified deterministic alpha-only export cleanup (provider inpaint attempt rejected); all other frames verbatim, all pose order/timing unchanged.';(R/'provenance.json').write_bytes((json.dumps(p,ensure_ascii=False,indent=2)+'\n').encode());print(usage)
