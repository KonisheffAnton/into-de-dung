from pathlib import Path
from PIL import Image
import base64,hashlib,json,os,urllib.request,time,urllib.error,email.utils,datetime
ROOT=Path(__file__).resolve().parent; BASE='https://api.pixellab.ai/v2'; TOKEN=os.environ.pop('TASK_PIXELLAB_TOKEN')
STYLES={
'PL02':'compact repeated warm-gold chevrons, with a distinct larger gold arrowhead',
'PL03':'alternating ivory boot footprints followed by a clearly visible ivory arrowhead',
'PL04':'small separated cyan rune-stone marks and a clearly visible cyan arrowhead',
'PL05':'flowing turquoise ribbon made from crisp separated short pixel segments and a clear arrowhead',
'PL06':'pale parchment-ink dotted trail with a distinct ink arrowhead',
'PL07':'small iron chain links with silver highlights ending in a clear silver arrowhead',
'PL08':'separated warm amber beads ending in a larger clear amber arrowhead',
'PL09':'two slim parallel ivory rails ending in a hollow outlined ivory arrowhead',
'PL10':'narrow red woven banner strip with gold edging ending in a clear red-and-gold arrowhead'}
def request(method,path,payload=None):
 raw=None if payload is None else json.dumps(payload).encode(); req=urllib.request.Request(BASE+path,data=raw,method=method,headers={'Authorization':'Bearer '+TOKEN,'Content-Type':'application/json'})
 return urllib.request.urlopen(req,timeout=180)
def save(p,v):p.write_text(json.dumps(v,ensure_ascii=False,indent=2),encoding='utf-8')
def cooldown(exc):
 h=exc.headers.get('Retry-After') if exc.headers else None
 if not h:return 60
 try:return max(1,int(h))
 except ValueError:
  try:return max(1,int((email.utils.parsedate_to_datetime(h)-datetime.datetime.now(datetime.timezone.utc)).total_seconds()))
  except Exception:return 60
for idx,(name,style) in enumerate(STYLES.items(),2):
 d=ROOT/name; d.mkdir(exist_ok=True)
 if (d/'refined-receipt.json').exists(): continue
 src=ROOT.parent/'native'/f'N{idx:02}-overlay.png'
 crop=Image.open(src).crop((295,375,670,520)).resize((248,96),Image.Resampling.LANCZOS)
 ref=ROOT/f'reference-{name}.png'; crop.save(ref)
 payload={'image':{'type':'base64','base64':base64.b64encode(ref.read_bytes()).decode(),'format':'png'},'description':f'Redraw this single bent UI arrow as {style}. Preserve the exact route shape, bend, direction, and endpoint. No other marks or scenery. Transparent background.','width':248,'height':96,'no_background':True,'seed':202611250+idx}
 save(d/'refined-request.json',{'endpoint':'/edit-image-pixen','payload':payload})
 post_attempts=0
 while True:
  post_attempts+=1
  try:
   with request('POST','/edit-image-pixen',payload) as r: resp=json.load(r)
   break
  except urllib.error.HTTPError as e:
   if e.code!=429:save(d/'refined-receipt.json',{'status':'post_error','http_status':e.code,'message':'POST rejected; inspect before any retry'});raise
   delay=cooldown(e); save(d/'refined-post-rate-limit.json',{'http_status':429,'retry_after_seconds':delay,'attempt':post_attempts,'note':'Explicit rate rejection; same request only will resume after delay'})
   print(json.dumps({'id':name,'rate_limited':True,'retry_after_seconds':delay}),flush=True);time.sleep(delay)
 job=resp.get('background_job_id')
 if not job:save(d/'refined-receipt.json',{'status':'missing_job_id','response_fields':list(resp.keys())});raise RuntimeError('No job id; no automatic retry')
 save(d/'refined-receipt.json',{'background_job_id':job,'status':resp.get('status'),'usage':resp.get('usage'),'http_status':202,'post_attempts':post_attempts})
 for poll in range(36):
  time.sleep(5)
  try:
   with request('GET','/background-jobs/'+job) as r: status=json.load(r)
  except urllib.error.HTTPError as e:
   if e.code!=429:raise
   delay=cooldown(e);print(json.dumps({'id':name,'poll_rate_limited':True,'retry_after_seconds':delay}),flush=True);time.sleep(delay);continue
  last=status.get('last_response') or {}; imgs=last.get('images',[])
  if last.get('image'):imgs=[last['image']]
  if status.get('status')=='completed' and imgs:
   encoded=imgs[0].get('base64','')
   if not encoded:raise RuntimeError('Completed job missing image; resume same job')
   out=d/'refined.png';out.write_bytes(base64.b64decode(encoded.split(',')[-1])); im=Image.open(out)
   receipt={'background_job_id':job,'status':'completed','usage':status.get('usage') or last.get('billing_usage'),'saved_image':out.name,'sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'dimensions':list(im.size),'mode':im.mode,'source_crop':[295,375,670,520],'source_resize':'LANCZOS 248x96; no padding'}
   save(d/'refined-receipt.json',receipt);print(json.dumps({'id':name,**receipt},ensure_ascii=False),flush=True);break
  if status.get('status') in ('failed','error'):
   save(d/'refined-receipt.json',{'background_job_id':job,'status':status.get('status'),'usage':status.get('usage'),'note':'failed; no retry'});print(json.dumps({'id':name,'status':status.get('status')}),flush=True);break
 else:print(json.dumps({'id':name,'status':'still_processing','job':job}),flush=True)
