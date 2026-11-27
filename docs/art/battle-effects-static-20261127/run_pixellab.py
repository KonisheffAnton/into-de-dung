"""Authorized static VFX concepts; preserves provider originals and never retries a paid POST."""
from pathlib import Path
import base64, concurrent.futures, hashlib, json, os, sys, time, urllib.request, urllib.error
ROOT=Path(__file__).resolve().parent
OUT=ROOT/'pixellab'
OUT.mkdir(exist_ok=True)
BRIEF=json.loads((ROOT/'briefs.json').read_text('utf-8'))
TOKEN=os.environ.pop('TASK_PIXELLAB_TOKEN')
API='https://api.pixellab.ai/v2'
def save(path,value):
    path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
def request(method,endpoint,payload=None):
    data=None if payload is None else json.dumps(payload).encode()
    req=urllib.request.Request(API+endpoint,data=data,method=method,headers={'Authorization':'Bearer '+TOKEN,'Content-Type':'application/json'})
    with urllib.request.urlopen(req,timeout=180) as response: return json.load(response)
def compact(value):
    if isinstance(value,dict): return {k:({'omitted_base64_chars':len(v)} if k=='base64' and isinstance(v,str) else compact(v)) for k,v in value.items()}
    if isinstance(value,list): return [compact(v) for v in value]
    return value
def extract(value,directory):
    result=value.get('last_response') or value
    images=result.get('images',[])
    if result.get('image'): images=[result['image']]
    for i,item in enumerate(images):
        data=item.get('base64','') if isinstance(item,dict) else item
        if not data: continue
        raw=base64.b64decode(data.split(',')[-1])
        assert raw.startswith(b'\x89PNG\r\n\x1a\n')
        target=directory/('image.png' if i==0 else f'image-{i}.png')
        if target.exists(): assert target.read_bytes()==raw
        else: target.write_bytes(raw)
def run(spec):
    family,idx,description=spec
    name=family+'-PL'+str(idx+1)
    directory=OUT/name
    directory.mkdir(exist_ok=True)
    if (directory/'image.png').exists(): return name+' ready'
    try:
        if (directory/'response.json').exists():
            value=json.loads((directory/'response.json').read_text('utf-8'))
        else:
            if (directory/'attempt.json').exists(): return name+' unresolved prior attempt; no retry'
            payload={'description':BRIEF['common']+description,'image_size':{'width':128,'height':128},'no_background':True,'outline':'selective outline','detail':'medium detail','enhance_prompt':False,'seed':202611270+idx}
            save(directory/'request.json',{'endpoint':'/create-image-pixen','payload':payload})
            save(directory/'attempt.json',{'started_unix':time.time(),'automatic_retry':False})
            value=request('POST','/create-image-pixen',payload)
            save(directory/'response.json',compact(value))
            extract(value,directory)
        job=value.get('background_job_id')
        for attempt in range(90):
            if (directory/'image.png').exists(): return name+' ready'
            if not job: return name+' no image/job; inspect response'
            time.sleep(20)
            value=request('GET','/background-jobs/'+job)
            save(directory/'status.json',compact(value))
            if value.get('status')=='completed':
                extract(value,directory)
            elif value.get('status') in ['failed','cancelled']: return name+' '+value['status']
        return name+' still pending'
    except urllib.error.HTTPError as error:
        detail=error.read().decode('utf-8',errors='replace').replace(TOKEN,'[REDACTED]')
        save(directory/'error.json',{'http_status':error.code,'detail':detail[:4000]})
        return name+' HTTP '+str(error.code)
    except Exception as error:
        save(directory/'error.json',{'type':type(error).__name__,'message':str(error).replace(TOKEN,'[REDACTED]')[:1000]})
        return name+' '+type(error).__name__
if __name__=='__main__':
    save(OUT/('balance-'+str(int(time.time()))+'.json'),request('GET','/balance'))
    tasks=[(f['id'],i,d) for f in BRIEF['families'] for i,d in enumerate(f['variants'])]
    if '--probe' in sys.argv: tasks=tasks[:1]
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        for result in pool.map(run,tasks): print(result,flush=True)

