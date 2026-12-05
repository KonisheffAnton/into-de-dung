from pathlib import Path
import hashlib,json,shutil
from PIL import Image,ImageChops
R=Path(__file__).resolve().parent
(R/'results').mkdir(exist_ok=True)
(R/'inspection').mkdir(exist_ok=True)
raw_path=R/'pixellab/bone-shape-pair-1/raw.png';raw=Image.open(raw_path).convert('RGBA');assert raw.size==(512,512)
settings=json.loads((R/'selection.json').read_text(encoding='utf-8'));rows=[]
for row,name in enumerate(['B3','C1']):
 src=Image.open(R/'sources'/f'{name}.png').convert('RGBA');mask=Image.open(R/'model'/f'{name}-weapon-mask.png').convert('L');patch=raw.crop((0,row*256,256,(row+1)*256))
 result=Image.composite(patch,src,mask)
 changed=[(x,y) for y in range(256) for x in range(256) if src.getpixel((x,y))!=result.getpixel((x,y))]
 assert changed and all(mask.getpixel(p)==255 for p in changed)
 hands=settings['protected_hand_foot_boxes'][name]
 for rect in hands:
  x1,y1,x2,y2=rect;assert src.crop((x1,y1,x2+1,y2+1)).tobytes()==result.crop((x1,y1,x2+1,y2+1)).tobytes()
 head=(76,40,149,109) if name=='B3' else (60,30,181,112)
 assert src.crop(head).tobytes()==result.crop(head).tobytes()
 result.save(R/'results'/f'{name}.png')
 diff=Image.new('RGBA',(256,256));pixels=diff.load()
 for x,y in changed:pixels[x,y]=(255,40,50,180)
 base=src.copy();base=Image.alpha_composite(base,diff);base.resize((768,768),Image.Resampling.NEAREST).save(R/'inspection'/f'{name}-diff.png')
 rows.append({'variant':name,'changed_pixels':len(changed),'mask':f'model/{name}-weapon-mask.png','mask_sha256':hashlib.sha256((R/'model'/f'{name}-weapon-mask.png').read_bytes()).hexdigest(),'result_sha256':hashlib.sha256((R/'results'/f'{name}.png').read_bytes()).hexdigest(),'outside_mask_rgba_exact':True,'protected_hands_feet_exact':True,'protected_face_helmet_exact':True,'alpha_bbox':result.getchannel('A').getbbox()})
shutil.copyfile(R/'sources/A1.png',R/'results/A1.png')
proof={'job_id':'f1e3b00e-2f80-4af6-a1de-bb6bee6dc748','provider_image':'image (raw.png), not quantized_image','raw_sha256':hashlib.sha256(raw_path.read_bytes()).hexdigest(),'A1_byte_exact':(R/'results/A1.png').read_bytes()==(R/'sources/A1.png').read_bytes(),'results':rows,'method':'Only masked weapon pixels copied from PixelLab; all outside-mask RGBA exactly restored from selected originals; no rescale/translation/rotation.'}
(R/'validation.json').write_bytes((json.dumps(proof,indent=2)+'\n').encode())
print(json.dumps(proof,indent=2))
