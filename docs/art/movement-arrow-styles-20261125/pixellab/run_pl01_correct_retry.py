from pathlib import Path
import base64,hashlib,json,os,urllib.request,time
from PIL import Image
ROOT=Path(__file__).resolve().parent; d=ROOT/'PL01'; TOKEN=ROOT=Path(__file__).resolve().parent; d=ROOT/'PL01'
if (d/'refined-v2-receipt.json').exists() or (d/'refined-receipt.json').exists(): raise RuntimeError('Historical trial complete; refusing duplicate POST')
TOKEN=os.environ.pop('TASK_PIXELLAB_TOKEN'); BASE='https://api.pixellab.ai/v2'
def req(method,path,payload=None):
 raw=None if payload is None else json.dumps(payload).encode(); r=urllib.request.Request(BASE+path,data=raw,method=method,headers={'Authorization':'Bearer '+TOKEN,'Content-Type':'application/json'})
 with urllib.request.urlopen(r,timeout=180) as x:return json.load(x)
ref=ROOT/'reference-PL01.png'; payload={'image':{'type':'base64','base64':base64.b64encode(ref.read_bytes()).decode(),'format':'png'},'description':'Redraw this as a thin ivory-white tactical route line with a narrow dark outline. Preserve the exact bent path and arrowhead. No other marks. Transparent background.','width':248,'height':96,'no_background':True,'seed':202611252}
(d/'refined-v2-request.json').write_text(json.dumps({'endpoint':'/edit-image-pixen','payload':payload},ensure_ascii=False,indent=2),encoding='utf-8')
try: r=req('POST','/edit-image-pixen',payload)
except Exception as e:
 (d/'refined-v2-receipt.json').write_text(json.dumps({'status':'post_error','error_type':type(e).__name__,'message':str(e)},indent=2),encoding='utf-8'); raise
job=r.get('background_job_id')
(d/'refined-v2-receipt.json').write_text(json.dumps({k:r.get(k) for k in ('background_job_id','status','usage') if k in r},indent=2),encoding='utf-8')
if not job: raise RuntimeError('No job id')
for i in range(36):
 time.sleep(5); s=req('GET','/background-jobs/'+job); lr=s.get('last_response') or {}; imgs=lr.get('images',[])
 if lr.get('image'): imgs=[lr['image']]
 if s.get('status')=='completed' and imgs:
  b=imgs[0].get('base64','')
  if not b:raise RuntimeError('Completed without image')
  out=d/'refined-v2.png';out.write_bytes(base64.b64decode(b.split(',')[-1])); im=Image.open(out)
  rec={'background_job_id':job,'status':s.get('status'),'usage':s.get('usage') or lr.get('billing_usage'),'saved_image':out.name,'sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'dimensions':list(im.size),'mode':im.mode}
  (d/'refined-v2-receipt.json').write_text(json.dumps(rec,indent=2),encoding='utf-8'); print(json.dumps(rec));break
 if s.get('status') in ('failed','error'): raise RuntimeError('Job failed; inspect existing receipt')
else:raise RuntimeError('Polling bound reached; resume same job')
