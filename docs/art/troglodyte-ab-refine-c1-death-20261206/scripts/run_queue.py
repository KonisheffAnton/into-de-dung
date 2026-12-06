"""Finite recoverable transfer queue. Maximum three active jobs, no POST retry."""
import json,subprocess,time
from pathlib import Path
R=Path(__file__).resolve().parent
def read(p):return json.loads(p.read_text(encoding='utf-8-sig')) if p.exists() else {}
def call(action,key,endpoint):
    p=subprocess.run(['pwsh','-NoProfile','-File',str(R/'invoke-pixellab.ps1'),'-Action',action,'-Variant',key,'-Endpoint',endpoint],
       capture_output=True,text=True,encoding='utf-8',errors='replace',timeout=65,creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0))
    if action=='Submit' or p.returncode:print(p.stdout.strip(),flush=True)
    return p.returncode
previous=None
while True:
    jobs=read(R/'jobs.json');control=read(R/'queue-control.json');enabled=control.get('enabled',[])
    endpoints={row.get('provider_key',row['key']):row['endpoint'] for row in jobs}
    groups={k:[] for k in ['completed','active','ready','held','failed','blocked']}
    for row in jobs:
        key=row.get('provider_key',row['key']);d=R/'pixellab'/key;job=read(d/'job-latest.json');admission=read(d/'admission.json')
        if job.get('status')=='completed':category='completed'
        elif job.get('status') in ['failed','cancelled']:category='failed'
        elif admission.get('background_job_id'):category='active'
        elif (d/'submit-started.json').exists():category='blocked'
        elif enabled=='all' or key in enabled:category='ready'
        else:category='held'
        groups[category].append(key)
    (R/'batch-status.json').write_bytes((json.dumps(groups,indent=2)+'\n').encode())
    compact={k:len(v) for k,v in groups.items()}
    if compact!=previous:print('QUEUE',json.dumps(compact),flush=True);previous=compact
    if groups['blocked'] or groups['failed']:raise SystemExit('Stop: failed/uncertain submission; inspect saved receipt, never auto-repeat.')
    if len(groups['completed'])==len(jobs):print('DONE',flush=True);break
    assert len(groups['active'])<=3
    for key in groups['ready'][:3-len(groups['active'])]:
        if call('Submit',key,endpoints[key]):raise SystemExit('Submission failed/uncertain; never auto-repeat.')
        groups['active'].append(key)
    for key in groups['active']:call('Poll',key,endpoints[key])
    time.sleep(20)
