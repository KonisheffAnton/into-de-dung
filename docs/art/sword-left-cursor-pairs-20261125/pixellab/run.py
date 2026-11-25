"""Ten authorized PixelLab sword concepts. No implicit retries of paid POSTs."""
from pathlib import Path
import argparse,base64,hashlib,json,os,time,urllib.request,urllib.error

HERE=Path(__file__).resolve().parent
TOKEN=os.environ.pop('TASK_PIXELLAB_TOKEN')
API='https://api.pixellab.ai/v2'
BRIEF=json.loads((HERE.parent/'briefs.json').read_text('utf-8'))
def save(path,value):path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
def request(method,endpoint,payload=None):
    data=None if payload is None else json.dumps(payload).encode()
    req=urllib.request.Request(API+endpoint,data=data,method=method,headers={'Authorization':'Bearer '+TOKEN,'Content-Type':'application/json'})
    with urllib.request.urlopen(req,timeout=120) as response:return json.load(response)
def compact(value):
    if isinstance(value,dict):return {k:({'omitted_base64_chars':len(v)} if k=='base64' and isinstance(v,str) else compact(v)) for k,v in value.items()}
    if isinstance(value,list):return [compact(v) for v in value]
    return value
def extract(value,directory):
    result=value.get('last_response') or value
    images=result.get('images',[])
    if result.get('image'):images=[result['image']]
    files=[]
    for i,item in enumerate(images):
        data=item.get('base64','') if isinstance(item,dict) else item
        if not data:continue
        raw=base64.b64decode(data.split(',')[-1]);assert raw.startswith(b'\x89PNG\r\n\x1a\n')
        target=directory/('image.png' if i==0 else f'image-{i}.png')
        if target.exists():assert target.read_bytes()==raw,'Do not overwrite a different provider image'
        else:target.write_bytes(raw)
        files.append({'file':target.name,'sha256':hashlib.sha256(raw).hexdigest()})
    return files
def main():
    parser=argparse.ArgumentParser();parser.add_argument('action',choices=['balance','submit','poll']);parser.add_argument('--id',default='all');args=parser.parse_args()
    if args.action=='balance':
        data=request('GET','/balance')
        save(HERE/f'balance-{int(time.time())}.json',data)
        print(json.dumps(data));return
    for i,brief in enumerate(BRIEF['variants'],1):
        name=f'PL{i:02d}'
        if args.id not in ['all',name]:continue
        directory=HERE/name;directory.mkdir(exist_ok=True)
        if args.action=='submit':
            if (directory/'response.json').exists():print(name,'already submitted; skipped',flush=True);continue
            if (directory/'attempt.json').exists():raise RuntimeError('Prior uncertain/failed attempt: inspect before explicit retry: '+name)
            payload={'description':BRIEF['provider_prompt']+brief['description'],'image_size':{'width':32,'height':32},'no_background':True,'outline':'selective outline','detail':'low detail','enhance_prompt':False,'seed':202611250+i}
            save(directory/'request.json',{'endpoint':'/create-image-pixen','payload':payload})
            save(directory/'attempt.json',{'started_unix':time.time(),'automatic_retry':False})
            try:value=request('POST','/create-image-pixen',payload)
            except urllib.error.HTTPError as error:
                detail=error.read().decode('utf-8',errors='replace').replace(TOKEN,'[REDACTED]')
                save(directory/'error.json',{'http_status':error.code,'detail':detail[:4000]});raise RuntimeError(f'{name}: HTTP {error.code}; inspect error.json') from None
            files=extract(value,directory)
            save(directory/'response.json',compact(value))
            print(json.dumps({'id':name,'files':files,'job':value.get('background_job_id'),'usage':value.get('usage')},ensure_ascii=False),flush=True)
        else:
            if (directory/'image.png').exists():print(name,'image ready',flush=True);continue
            if not (directory/'response.json').exists():continue
            receipt=json.loads((directory/'response.json').read_text('utf-8'));job=receipt.get('background_job_id')
            if not job:continue
            value=request('GET','/background-jobs/'+job)
            files=extract(value,directory) if value.get('status')=='completed' else []
            save(directory/'status.json',compact(value))
            print(json.dumps({'id':name,'status':value.get('status'),'files':files,'usage':value.get('usage') or (value.get('last_response') or {}).get('usage')},ensure_ascii=False),flush=True)
if __name__=='__main__':main()
