from pathlib import Path
import base64,hashlib,json,os,urllib.request,time
from PIL import Image
ROOT=Path(__file__).resolve().parent
if (ROOT/'PL01/refined-receipt.json').exists(): raise RuntimeError('Historical trial complete; refusing duplicate POST')
TOKEN=os.environ.pop('TASK_PIXELLAB_TOKEN')
BASE='https://api.pixellab.ai/v2'

def request(method,path,payload=None):
 raw=None if payload is None else json.dumps(payload).encode()
 req=urllib.request.Request(BASE+path,data=raw,method=method,headers={'Authorization':'Bearer '+TOKEN,'Content-Type':'application/json'})
 with urllib.request.urlopen(req,timeout=180) as r:return json.load(r)

ref=ROOT/'reference-PL01.png'
d=ROOT/'PL01'
d.mkdir(exist_ok=True)
image=Image.open(ref)
payload={'image':{'type':'base64','base64':base64.b64encode(ref.read_bytes()).decode(),'format':'png'},'description':'Redraw this single bent UI arrow as a compact gold-chevron trail. Preserve its exact route silhouette, bend, and endpoint. No scenery or extra paths. Transparent background.','width':248,'height':96,'no_background':True,'seed':202611251}
(d/'refined-request.json').write_text(json.dumps({'endpoint':'/edit-image-pixen','payload':payload},ensure_ascii=False,indent=2),encoding='utf-8')
r=request('POST','/edit-image-pixen',payload)
(d/'refined-receipt.json').write_text(json.dumps({k:r.get(k) for k in ('background_job_id','status','usage') if k in r},indent=2),encoding='utf-8')
job=r.get('background_job_id')
if not job: raise RuntimeError('No job id; inspect refined receipt before any further action')
for attempt in range(36):
 time.sleep(5)
 s=request('GET','/background-jobs/'+job)
 result=s.get('last_response') or {}
 imgs=result.get('images',[])
 if result.get('image'):imgs=[result['image']]
 if s.get('status')=='completed' and imgs:
  raw=imgs[0].get('base64','')
  if not raw: raise RuntimeError('Completed response has no embedded image')
  out=d/'refined.png';out.write_bytes(base64.b64decode(raw.split(',')[-1]))
  im=Image.open(out)
  receipt={'background_job_id':job,'status':s.get('status'),'usage':s.get('usage') or result.get('billing_usage'),'saved_image':'refined.png','sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'dimensions':list(im.size),'mode':im.mode}
  (d/'refined-receipt.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2),encoding='utf-8')
  print(json.dumps(receipt,ensure_ascii=False));break
 if s.get('status') in ('failed','error'):
  (d/'refined-receipt.json').write_text(json.dumps({'background_job_id':job,'status':s.get('status'),'error':s.get('error'),'usage':s.get('usage')},ensure_ascii=False,indent=2),encoding='utf-8')
  raise RuntimeError('Edit job failed; do not retry automatically')
else: raise RuntimeError('Polling limit reached; resume polling existing job only')
