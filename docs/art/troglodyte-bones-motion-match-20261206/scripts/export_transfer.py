"""Decode provider frames and preserve one-to-one source motion/timing mapping."""
import base64,hashlib,json
from pathlib import Path
from PIL import Image,ImageDraw
R=Path(__file__).resolve().parent
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def write(p,v):p.write_bytes((json.dumps(v,ensure_ascii=False,indent=2)+'\n').encode())
def sha(b):return hashlib.sha256(b).hexdigest()
jobs=read(R/'jobs.json');clips=read(R/'clips-plan.json');ready={};receipts=[];patch_ready=set()
patches=read(R/'patches.json') if (R/'patches.json').exists() else []
overrides=read(R/'transfer-overrides.json') if (R/'transfer-overrides.json').exists() else []
completed_job_keys=set()
for job in jobs:
    d=R/'pixellab'/job['key'];p=d/'job-latest.json'
    if not p.exists():continue
    response=read(p)
    if response.get('status')!='completed':continue
    completed_job_keys.add(job['key'])
    last=response['last_response']
    images=last.get('images') or ([last['image']] if 'image' in last else [])
    assert len(images)==job.get('output_slots',len(job['input_indices'])),(job['key'],list(last))
    frame_hashes=[]
    for slot,(image,index) in enumerate(zip(images,job['input_indices'])):
        raw=base64.b64decode(image['base64'].split(',')[-1]);out=d/f'output-{slot}.png';out.write_bytes(raw)
        im=Image.open(out).convert('RGBA');assert im.size==tuple(job.get('output_size',[256,256]))
        if job.get('endpoint')=='inpaint-v3':patch_ready.add(job['key'])
        else:ready[(job['model'],job['action'],index)]=out
        frame_hashes.append(sha(raw))
    receipts.append({'key':job['key'],'endpoint':job.get('endpoint','transfer-outfit-v2'),'job_id':response['id'],'usage':response.get('usage'),
                     'request_sha256':sha((d/'request.json').read_bytes()),'source_indices':job['input_indices'],
                     'output_sha256':frame_hashes})
for override in overrides:
    if override['key'] not in completed_job_keys:continue
    for slot,index in enumerate(override['source_indices']):
        ready[(override['model'],override['action'],index)]=R/'pixellab'/override['key']/f'output-{slot}.png'
patch_proof=[]
for patch in patches:
    if patch['key'] not in patch_ready:continue
    original=Image.open(R/patch['source']).convert('RGBA')
    generated=Image.open(R/'pixellab'/patch['key']/'output-0.png').convert('RGBA')
    if 'generated_crop' in patch:generated=generated.crop(patch['generated_crop'])
    if 'generated_destination' in patch:
        full=original.copy();full.paste(generated,tuple(patch['generated_destination']));generated=full
    mask=Image.open(R/patch['mask']).convert('L')
    corrected=Image.composite(generated,original,mask)
    out=R/patch['corrected'];out.parent.mkdir(exist_ok=True);corrected.save(out)
    assert Image.composite(corrected,original,mask.point(lambda p:255-p)).tobytes()==original.tobytes()
    ready[(patch['model'],patch['action'],patch['source_frame'])]=out
    patch_proof.append({**patch,'outside_mask_rgba_unchanged':True,'corrected_png_sha256':sha(out.read_bytes())})
write(R/'patch-verification.json',patch_proof)
completed=[]
for clip in clips:
    model=clip['model'];action=clip['action'];key=clip['key'];copy=clip['method']=='source_copy'
    if any(p['clip']==key and p['key'] not in patch_ready for p in patches):continue
    if any(p['clip']==key and p['key'] not in completed_job_keys for p in overrides):continue
    if not copy and any((model,action,i) not in ready for i in clip['source_index_by_frame']):continue
    paths=[R/'references'/action/f'{i:02}.png' if copy else ready[(model,action,i)] for i in clip['source_index_by_frame']]
    # Export only when the exact underlying inputs change.
    signature=sha((''.join(sha(p.read_bytes()) for p in paths)+json.dumps(clip['durations_ms'])).encode())
    dest=R/'clips'/key;dest.mkdir(parents=True,exist_ok=True)
    if (dest/'clip.json').exists() and read(dest/'clip.json').get('signature')==signature:
        completed.append(key);continue
    (dest/'frames').mkdir(exist_ok=True)
    atlas=Image.new('RGBA',(2048,1280));frames=[];meta=[]
    contact=Image.new('RGB',(8*256,5*280),(42,43,50));draw=ImageDraw.Draw(contact)
    for n,p in enumerate(paths):
        raw=p.read_bytes();(dest/'frames'/f'{n:02}.png').write_bytes(raw)
        im=Image.open(p).convert('RGBA');atlas.paste(im,(n%8*256,n//8*256));frames.append(im)
        x=n%8*256;y=n//8*280;contact.paste(im,(x,y+24),im)
        draw.text((x+4,y+4),f'{key} frame {n} / source {clip["source_index_by_frame"][n]}',fill='white')
        alpha=im.getchannel('A');bounds=alpha.getbbox()
        edge=sum(alpha.crop(box).getbbox() is not None for box in [(0,0,256,1),(0,255,256,256),(0,0,1,256),(255,0,256,256)])
        meta.append({'frame':n,'source_frame':clip['source_index_by_frame'][n],'source_file':p.relative_to(R).as_posix(),
                     'source_kind':'masked_provider_correction' if 'corrected' in p.parts else ('ordinary_source' if copy else 'provider_transfer'),
                     'png_sha256':sha(raw),'rgba_sha256':sha(im.tobytes()),'alpha_bbox':bounds,'edges_with_alpha':edge})
    atlas.save(dest/'spritesheet.png');contact.save(dest/'contact.png')
    frames[0].save(dest/'animation.webp',save_all=True,append_images=frames[1:],duration=clip['durations_ms'],loop=0,lossless=True,method=1)
    write(dest/'clip.json',{**clip,'signature':signature,'frame_size':[256,256],'columns':8,
          'total_duration_ms':sum(clip['durations_ms']),'frames':meta,'preview_loop':True,
          'motion_generation':False,'input_timing_unchanged':True})
    completed.append(key);print('Exported '+key,flush=True)
write(R/'export-status.json',{'completed':completed,'expected_clips':9,'completed_jobs':len(receipts),'expected_jobs':len(jobs)})
write(R/'provenance.json',{'endpoints':sorted({x['endpoint'] for x in receipts}),'batches':receipts,'completed_jobs':len(receipts),
     'generations_used':sum(x['usage'].get('generations',0) for x in receipts if x['usage']),
     'motion_source':'approved sick_hobgoblin idle/death/buff atlases, unmodified input frames',
     'references':'accepted equipped/A1,B3,C1','A1_dig':'exact ordinary source copy, no equipment to transfer',
     'variant_count_per_model_action':1,'game_integration':False})
print('Ready clips',len(completed),'/9; completed transfer batches',len(receipts),'/',len(jobs),flush=True)
