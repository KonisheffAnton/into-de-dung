"""Reproduce the empty-hand inputs from saved PixelLab patches; no API."""
from pathlib import Path
import argparse, hashlib, io, json
from PIL import Image, ImageChops
R=Path(__file__).resolve().parent
parser=argparse.ArgumentParser();parser.add_argument('--write',action='store_true');args=parser.parse_args()
plan=json.loads((R/'empty-plan.json').read_text(encoding='utf-8'))
raw=Image.open(R/'pixellab/prepare-empty/raw.png').convert('RGBA')
images={};masks={};sources={}
for entry in plan['edits']:
 n=entry['name'];sources[n]=Image.open(R/'sources'/f'{n}.png').convert('RGBA')
 mask=Image.open(R/entry['mask']).convert('L');x,y=entry['offset']
 images[n]=Image.composite(raw.crop((x,y,x+256,y+256)),sources[n],mask);masks[n]=mask
raw=Image.open(R/'pixellab/prepare-empty-edgefix/raw.png').convert('RGBA')
for n,x in [('B3',0),('C1',256)]:
 mask=Image.open(R/'model'/f'{n}-edgefix-mask.png').convert('L')
 images[n]=Image.composite(raw.crop((x,0,x+256,256)),images[n],mask)
 masks[n]=ImageChops.lighter(masks[n],mask)
raw=Image.open(R/'pixellab/prepare-empty-foot-final/raw.png').convert('RGBA')
mask=Image.open(R/'model/footfinal-mask.png').convert('L').crop((0,0,256,256))
images['C1']=Image.composite(raw.crop((0,0,256,256)),images['C1'],mask)
masks['C1']=ImageChops.lighter(masks['C1'],mask)
faces={'A1':(60,40,180,118),'B3':(76,39,155,111),'C1':(60,30,181,112)}
rows=[]
for n,image in images.items():
 source=sources[n];mask=masks[n]
 assert source.crop(faces[n]).tobytes()==image.crop(faces[n]).tobytes()
 assert all(mask.getpixel((x,y))==255 for y in range(256) for x in range(256)
            if source.getpixel((x,y))!=image.getpixel((x,y)))
 buf=io.BytesIO();image.save(buf,format='PNG');data=buf.getvalue()
 path=R/'empty'/f'{n}.png'
 if args.write:path.write_bytes(data)
 assert path.read_bytes()==data, n
 rows.append({'model':n,'sha256':hashlib.sha256(data).hexdigest(),
              'face_eyes_roi_exact_to_selected_still':True,'outside_edit_masks_exact':True})
print(json.dumps({'empty_inputs_reproduce_byte_exact':True,'models':rows},indent=2))
