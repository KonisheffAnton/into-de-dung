"""Apply PixelLab RGB only inside explicit mouth masks; preserve all source alpha."""
import base64, hashlib, json
from pathlib import Path
from PIL import Image, ImageDraw, ImageSequence

R = Path(__file__).resolve().parent
P = Path('D:/Games/into-de-dung')
read = lambda p: json.loads(p.read_text(encoding='utf-8-sig'))
sha = lambda b: hashlib.sha256(b).hexdigest()

def write(p, value):
    p.write_text(json.dumps(value, ensure_ascii=False, indent=2)+'\n', encoding='utf-8', newline='\n')

plan = read(R/'patch-plan.json')
jobdir = R/'pixellab'/plan['provider_key']
job = read(jobdir/'job-latest.json')
assert job['status'] == 'completed'
encoded = job['last_response']['image']['base64']
raw = base64.b64decode(encoded.split(',')[-1])
(jobdir/'output.png').write_bytes(raw)
generated = Image.open(jobdir/'output.png').convert('RGBA')
assert generated.size == (512, 512)
by_frame = {p['frame']: p for p in plan['frames']}
source = Image.open(R/'sources/A1.png').convert('RGBA')
meta = read(R/'before/clip.json')
outdir = R/'after/frames'
outdir.mkdir(parents=True, exist_ok=True)
frames, records, proof = [], [], []
atlas = Image.new('RGBA', (2048, 1280))
contact = Image.new('RGB', (2048, 1400), (42,43,50))
draw = ImageDraw.Draw(contact)
for i in range(33):
    srcpath = R/'before/frames'/f'{i:02}.png'
    before = Image.open(srcpath).convert('RGBA')
    after = before.copy()
    patch = by_frame.get(i)
    points = set()
    if patch:
        sx, sy, _, _ = patch['source_crop']
        gx, gy, _, _ = patch['grid_crop']
        maskpath = R/patch['mask']
        assert sha(maskpath.read_bytes()) == patch['mask_sha256']
        mask = Image.open(maskpath).convert('L')
        points = {tuple(p) for p in patch['points']}
        assert points == {(x,y) for y in range(256) for x in range(256) if mask.getpixel((x,y)) == 255}
        core_source = patch.get('core_source')
        if core_source:
            tx,ty,tx2,ty2 = patch['core_target']
            core = source.crop(core_source)
            assert core.size == (tx2-tx,ty2-ty)
            assert before.crop((tx,ty,tx2,ty2)).getchannel('A').tobytes() == core.getchannel('A').tobytes()
            after.paste(core,(tx,ty))
        for x,y in points:
            rgb = generated.getpixel((gx+x-sx, gy+y-sy))
            assert rgb[3] >= 240, (i,x,y,'provider removed opaque mouth pixel')
            after.putpixel((x,y), (*rgb[:3], before.getpixel((x,y))[3]))
        if core_source:
            points.update((x,y) for y in range(ty,ty2) for x in range(tx,tx2))
            assert after.crop((tx,ty,tx2,ty2)).tobytes() == core.tobytes()
        x,y,x2,y2 = patch['eye_box']
        eye_box = (x-3,y-3,x2+3,y2+3)
        assert before.crop(eye_box).tobytes() == after.crop(eye_box).tobytes()
    assert before.getchannel('A').tobytes() == after.getchannel('A').tobytes()
    changed = 0
    for y in range(256):
        for x in range(256):
            a,b = before.getpixel((x,y)), after.getpixel((x,y))
            if a != b:
                assert (x,y) in points, (i,x,y,'outside mask changed')
                changed += 1
    dest = outdir/f'{i:02}.png'
    if changed: after.save(dest)
    else: dest.write_bytes(srcpath.read_bytes())
    frames.append(after)
    atlas.paste(after, (i%8*256,i//8*256))
    contact.paste(after, (i%8*256,i//8*280+24), after)
    draw.text((i%8*256+4,i//8*280+4), f'A1-dig corrected frame {i}', fill='white')
    records.append({'frame':i,'source_frame':i,'png_sha256':sha(dest.read_bytes()),'rgba_sha256':sha(after.tobytes()),'before_png_sha256':sha(srcpath.read_bytes()),'mouth_pixels_changed':changed})
    proof.append({'frame':i,'changed_pixels':changed,'outside_mask_rgba_exact':True,'alpha_exact':True,'eyes_and_upper_face_exact':True,'unchanged_png_bytes':not changed})
atlas.save(R/'after/spritesheet.png')
contact.save(R/'after/contact.png')
frames[0].save(R/'after/animation.webp', save_all=True, append_images=frames[1:], duration=meta['durations_ms'], loop=0, lossless=True, method=1)
after_meta = {k:meta[k] for k in ['frame_count','frame_size','columns','durations_ms','total_ms'] if k in meta}
after_meta.update({'key':'A1-dig-mouth-fixed','frames':records,'motion_source_signature':meta['signature'],'patch_job_id':job['id'],'method':'Exact source mouth core + PixelLab seam RGB; alpha/outside mouth pixels unchanged','signature':sha((''.join(x['png_sha256'] for x in records)+json.dumps(meta['durations_ms'],separators=(',',':'))).encode())})
write(R/'after/clip.json',after_meta)
task = read(R/'task.json')
for rel,h in task['runtime_protected'].items(): assert sha((P/rel).read_bytes()) == h,rel
for rel,h in task['protected_other_clips'].items(): assert sha((P/rel).read_bytes()) == h,rel
for name,h in task['before_frames'].items(): assert sha((R/'before/frames'/name).read_bytes()) == h,name
assert sha((R/'sources/A1.png').read_bytes()) == task['source_sha256']
write(R/'pixel-verification.json',{'frames':proof,'total_changed_pixels':sum(p['changed_pixels'] for p in proof),'runtime_hashes_unchanged':len(task['runtime_protected']),'other_clip_files_unchanged':len(task['protected_other_clips']),'other_clips_unchanged':8,'source_reference_unchanged':True,'pose_alpha_timing_unchanged':True,'outside_mouth_RGBA_exact':True,'eye_and_upper_face_RGBA_exact_to_before':True,'source_face_note':'Reference expression requires visual review; animated eye/face geometry outside mouth is preserved from the before clip, not asserted equal to the standing reference.'})

# Source / before / after at matching eye anchors for visual comparison.
source = Image.open(R/'sources/A1.png').convert('RGBA').crop((64,65,128,129))
keys = [0,6,8,16,24,29,32]
sheet = Image.new('RGB',(576,len(keys)*216),(42,43,50))
sd = ImageDraw.Draw(sheet)
detail_frames = []
for i in range(33):
    box = by_frame[i]['source_crop'] if i in by_frame else (64,65,128,129)
    old = Image.open(R/'before/frames'/f'{i:02}.png').convert('RGBA').crop(box)
    new = frames[i].crop(box)
    panel = Image.new('RGB',(576,216),(42,43,50))
    pd = ImageDraw.Draw(panel)
    for n,(label,im) in enumerate([('SOURCE',source),('BEFORE',old),('AFTER',new)]):
        pd.text((n*192+4,4),f'{label} / {i:02}',fill='white')
        im = im.resize((192,192),Image.Resampling.NEAREST)
        panel.paste(im,(n*192,24),im)
    detail_frames.append(panel)
    if i in keys: sheet.paste(panel,(0,keys.index(i)*216))
sheet.save(R/'face-comparison.png')
detail_frames[0].save(R/'face-comparison.webp',save_all=True,append_images=detail_frames[1:],duration=meta['durations_ms'],loop=0,lossless=True,method=1)
write(R/'provenance.json',{'job_id':job['id'],'provider_key':plan['provider_key'],'endpoint':'inpaint-v3','request_sha256':sha((jobdir/'request-sent.json').read_bytes()),'output_sha256':sha(raw),'usage':job.get('usage'),'source_clip_signature':meta['signature'],'corrected_signature':after_meta['signature'],'other_motion_unchanged':True})
print('PATCH EXPORTED',after_meta['signature'],'changed pixels',sum(p['changed_pixels'] for p in proof))
