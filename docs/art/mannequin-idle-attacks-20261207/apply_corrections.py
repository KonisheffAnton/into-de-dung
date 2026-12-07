"""Select provider-masked mace head fixes; assert every pixel outside mask unchanged."""
import base64
import hashlib
import io
import json
import shutil
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont

ROOT=Path(__file__).resolve().parent
RAW=Path('D:/Codex/home/generated_images/mannequin-idle-attacks-20261207')
sha=lambda b:hashlib.sha256(b).hexdigest()
source=ROOT/'base/mace-attack'; target=ROOT/'base/mace-attack-v2'; target.mkdir(exist_ok=True)
fix=ROOT/'corrections/mace-attack'
mask=Image.open(fix/'head-mask.png').convert('L')
mask_pixels=mask.tobytes()
corrections=[]
for path in source.glob('*.png'): shutil.copyfile(path,target/path.name)
for index in [3,4]:
    job=json.loads((RAW/f'mace-head-{index:03d}-job.json').read_text(encoding='utf-8-sig'))
    assert job['status']=='completed',index
    response=job['last_response']
    encoded=response['image'] if 'image' in response else response['images'][0]
    payload=base64.b64decode(encoded['base64'].split(',')[-1])
    corrected=Image.open(io.BytesIO(payload)).convert('RGBA')
    original=Image.open(source/f'{index:03d}.png').convert('RGBA')
    assert corrected.size==original.size==(256,256)
    before_bytes,after_bytes=original.tobytes(),corrected.tobytes()
    changed=[i for i in range(256*256) if before_bytes[4*i:4*i+4]!=after_bytes[4*i:4*i+4]]
    outside=[i for i in changed if mask_pixels[i]!=255]
    assert changed and not outside,(index,len(changed),len(outside))
    (fix/f'{index:03d}-provider.png').write_bytes(payload)
    (target/f'{index:03d}.png').write_bytes(payload)
    corrections.append({'frame':index,'job_id':job['id'],'usage':job['usage'],'changed_pixels':len(changed),
                        'changed_outside_mask':0,'png_sha256':sha(payload),'source_png_exact':True})
records=[]; canonical={}; frame_sources=[]; frames=[]
for index,path in enumerate(sorted(target.glob('*.png'))):
    frame=Image.open(path).convert('RGBA'); frames.append(frame); bounds=frame.getchannel('A').getbbox(); digest=sha(frame.tobytes())
    canonical.setdefault(digest,index); frame_sources.append(canonical[digest])
    records.append({'index':index,'png_sha256':sha(path.read_bytes()),'rgba_sha256':digest,'bounds':bounds,'margin':min(bounds[0],bounds[1],256-bounds[2],256-bounds[3])})
for index in range(33):
    if index not in [3,4]: assert (source/f'{index:03d}.png').read_bytes()==(target/f'{index:03d}.png').read_bytes()
validation_path=ROOT/'frame-validation.json'; validation=json.loads(validation_path.read_text())
validation=[record for record in validation if record['id']!='mace-attack-v2']
validation.append({'id':'mace-attack-v2','frames':len(frames),'unique_rgba':len(canonical),'first_frame_exact':True,
                   'last_frame_equals_first':frames[-1].tobytes()==frames[0].tobytes(),'min_margin':min(r['margin'] for r in records),
                   'frame_sources':frame_sources,'records':records,'correction_source':'mace-attack','masked_provider_edits':corrections})
validation_path.write_text(json.dumps(validation,indent=2)+'\n')
(fix/'validation.json').write_text(json.dumps({'frames_corrected':[3,4],'all_other_31_png_exact':True,'outside_mask_rgba_exact':True,'corrections':corrections},indent=2)+'\n')
selection_path=ROOT/'selection.json'; selection=json.loads(selection_path.read_text()) if selection_path.exists() else {}
selection['mace-attack']='mace-attack-v2'; selection_path.write_text(json.dumps(selection,indent=2)+'\n')
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',13)
sheet=Image.new('RGB',(1280,948),'#292c33'); draw=ImageDraw.Draw(sheet); draw.text((8,6),'mace-attack-v2 | 33 frames | masked head fixes at 03 and 04',font=font,fill='#eee8dc')
for index,frame in enumerate(frames):
    x,y=index%8*160,index//8*184+28; thumb=frame.resize((160,160),Image.Resampling.NEAREST); sheet.paste(thumb,(x,y),thumb); draw.text((x+5,y+163),f'{index:02d}',font=font,fill='#eee8dc')
sheet.save(ROOT/'contacts/mace-attack-v2.png')
print(json.dumps({'corrected_frames':2,'unmodified_frames':31,'outside_mask_exact':True,'changed_pixels':[r['changed_pixels'] for r in corrections]}))
