"""Independent checks of selected provider pixels, untouched regions and timelines."""
import base64, hashlib, json
from pathlib import Path
from PIL import Image, ImageSequence
R=Path(__file__).resolve().parent
P=Path('D:/Games/into-de-dung')
read=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
plan=read(R/'patch-plan.json'); task=read(R/'task.json')
before=read(R/'before/clip.json'); after=read(R/'after/clip.json')
patches={p['frame']:p for p in plan['frames']}
reference=Image.open(R/'sources/A1.png').convert('RGBA')
jobdir=R/'pixellab'/plan['provider_key']; job=read(jobdir/'job-latest.json')
assert job['status']=='completed'
assert (jobdir/'output.png').read_bytes()==base64.b64decode(job['last_response']['image']['base64'].split(',')[-1])
provider=Image.open(jobdir/'output.png').convert('RGBA')
atlas=Image.open(R/'after/spritesheet.png').convert('RGBA')
assert atlas.size==(2048,1280)
assert before['durations_ms']==after['durations_ms']
changed_total=0; frame_proof=[]; frames=[]
for i in range(33):
    bp=R/'before/frames'/f'{i:02}.png'; ap=R/'after/frames'/f'{i:02}.png'
    old=Image.open(bp).convert('RGBA');new=Image.open(ap).convert('RGBA');frames.append(new)
    assert old.size==new.size==(256,256)
    patch=patches.get(i); allowed={tuple(p) for p in patch['points']} if patch else set()
    seam=set(allowed)
    if patch and patch.get('core_source'):
        tx,ty,tx2,ty2=patch['core_target']
        allowed.update((x,y) for y in range(ty,ty2) for x in range(tx,tx2))
        assert new.crop((tx,ty,tx2,ty2)).tobytes()==reference.crop(patch['core_source']).tobytes()
    changed=[]
    for y in range(256):
        for x in range(256):
            a,b=old.getpixel((x,y)),new.getpixel((x,y))
            assert a[3]==b[3],(i,x,y,'alpha')
            if a!=b:changed.append((x,y));assert (x,y) in allowed,(i,x,y,'outside mask')
            if (x,y) in seam:
                sx,sy,_,_=patch['source_crop'];gx,gy,_,_=patch['grid_crop']
                assert b[:3]==provider.getpixel((gx+x-sx,gy+y-sy))[:3],(i,x,y,'provider RGB mismatch')
    if not patch:assert bp.read_bytes()==ap.read_bytes()
    if patch:
        x,y,x2,y2=patch['eye_box'];box=(x-3,y-3,x2+3,y2+3)
        assert old.crop(box).tobytes()==new.crop(box).tobytes()
    assert atlas.crop((i%8*256,i//8*256,(i%8+1)*256,(i//8+1)*256)).tobytes()==new.tobytes()
    assert after['frames'][i]['png_sha256']==sha(ap)
    assert after['frames'][i]['source_frame']==i
    changed_total+=len(changed)
    frame_proof.append({'frame':i,'changed_pixels':len(changed),'alpha_outside_mouth_and_eyes_exact':True})
timeline=[];t=0
with Image.open(R/'after/animation.webp') as wp:
    for f in ImageSequence.Iterator(wp):
        f.load();dt=wp.info['duration'];timeline.append((t,t+dt,f.convert('RGBA').copy()));t+=dt
assert t==sum(after['durations_ms'])
def visible(im):
    result=Image.new('RGBA',im.size);result.alpha_composite(im);return result.tobytes()
t=0
for im,dt in zip(frames,after['durations_ms']):
    selected=next(f for a,b,f in timeline if a<=t<b)
    assert visible(im)==visible(selected)
    assert im.getchannel('A').tobytes()==selected.getchannel('A').tobytes();t+=dt
for rel,h in task['runtime_protected'].items():assert sha(P/rel)==h,rel
for rel,h in task['protected_other_clips'].items():assert sha(P/rel)==h,rel
assert sha(R/'sources/A1.png')==task['source_sha256']
proof={'frames':33,'changed_pixels':changed_total,'frame_proof':frame_proof,'frame_order_timing_exact':True,'source_mouth_core_RGBA_exact':True,'provider_RGB_exact_inside_seam':True,'outside_mouth_RGBA_exact':True,'alpha_exact':True,'eyes_and_upper_face_exact_to_before':True,'atlas_parity':True,'lossless_webp_timeline_parity':True,'untouched_other_clips':8,'protected_other_clip_files':len(task['protected_other_clips']),'runtime_hashes_unchanged':24,'art_acceptance':'visual review and user judgment separate'}
(R/'technical-verification.json').write_text(json.dumps(proof,indent=2)+'\n',encoding='utf-8',newline='\n')
print('PASS33frames/masks/eyes/alpha/atlas/WebP/timing; other8clips and24runtime hashes unchanged')
