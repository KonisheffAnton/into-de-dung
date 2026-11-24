"""Locate approved sclera pixels; preserve source images and store sparse cosmetic coordinates."""
from pathlib import Path
import argparse, json, hashlib
import numpy as np
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[2]
SKINS=ROOT/'assets/art_presets/approved/character_skins_v1'
REPORT=ROOT/'test_reports/black-eyes-probe-20261124'
OUTPUT=ROOT/'assets/ui/character_eye_pixels.json'

def white(a):
 rgb=a[:,:,:3].astype(int)
 return (rgb.min(2)>=175)&(rgb.max(2)-rgb.min(2)<=55)&(rgb.mean(2)>=195)&(a[:,:,3]>=128)

def watch_masks(anchors):
 source=np.array(Image.open(SKINS/'watch_shield/still.png').convert('RGBA'))
 patch=source[71:94,125:158].astype(np.float32)
 masks={};audit=[];cards=[]
 for name in ['still.png','idle.png','idle_secondary.png','buff.png','death.png']:
  atlas=Image.open(SKINS/'watch_shield'/name).convert('RGBA');points=[]
  for i in range(1 if name=='still.png' else 33):
   ax=(i%8)*256 if name!='still.png' else 0;ay=(i//8)*256 if name!='still.png' else 0
   frame=np.array(atlas.crop((ax,ay,ax+256,ay+256)));dx=dy=0;error=0.
   if name=='death.png':
    region=frame[45:205,90:195].astype(np.float32)
    windows=np.lib.stride_tricks.sliding_window_view(region,patch.shape[:2],axis=(0,1)).transpose(0,1,3,4,2)
    errors=np.mean(np.abs(windows-patch),axis=(2,3,4));sy,sx=np.unravel_index(np.argmin(errors),errors.shape)
    dx,dy=int(sx)+90-125,int(sy)+45-71;error=float(errors[sy,sx])
   elif name!='still.png':dx,dy=anchors['watch_shield'][f'{name}@{ax},{ay}']
   left,top,right,bottom=133+dx,80+dy,136+dx,86+dy
   found=[]
   if error<25:
    roi=frame[top:bottom,left:right]
    # Белок Щита дозора кремовый: нейтральный порог Лучницы его пропускает.
    match=(roi[:,:,0]>=220)&(roi[:,:,1]>=185)&(roi[:,:,2]>=120)&(roi[:,:,3]>=128)
    ys,xs=np.where(match);found=[[int(x)+left,int(y)+top] for x,y in zip(xs,ys)]
    # Отдельный кремовый блик кожи рядом с глазом не является склерой.
    pending={tuple(p) for p in found};attached=[]
    while pending:
     start=pending.pop();component={start};queue=[start]
     while queue:
      x,y=queue.pop()
      for near in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
       if near in pending:pending.remove(near);component.add(near);queue.append(near)
     if any(max(frame[y+oy,x+ox,:3])<80 and frame[y+oy,x+ox,3]>=128
            for x,y in component for oy in [-1,0,1] for ox in [-1,0,1]):
      attached.extend([list(p) for p in sorted(component)])
    found=attached
   points.extend([[x+ax,y+ay] for x,y in found])
   audit.append({'atlas':name,'frame':i,'shift':[dx,dy],'face_error':round(error,3),'pixels':found})
   box=(max(0,left-8),max(0,top-9),min(256,right+15),min(256,bottom+11))
   crop=Image.fromarray(frame).crop(box);display=Image.new('RGBA',crop.size,'#404551');display.alpha_composite(crop);draw=ImageDraw.Draw(display)
   for x,y in found:draw.point((x-box[0],y-box[1]),fill='#ff00ff')
   card=Image.new('RGB',(144,122),'#30343e');card.paste(display.resize((108,108),Image.Resampling.NEAREST),(0,14));ImageDraw.Draw(card).text((2,1),f'{name[:4]} {i}: {len(found)}',fill='white');cards.append(card)
  masks[name]=points
 sheet=Image.new('RGB',(144*10,122*((len(cards)+9)//10)),'#30343e')
 for i,card in enumerate(cards):sheet.paste(card,((i%10)*144,(i//10)*122))
 sheet.save(REPORT/'watch-eye-masks.png')
 (REPORT/'watch-eye-pixels-audit.json').write_text(json.dumps(audit,indent=2))
 return masks

def main():
 p=argparse.ArgumentParser();p.add_argument('--check',action='store_true');args=p.parse_args()
 REPORT.mkdir(parents=True,exist_ok=True)
 anchors=json.loads((ROOT/'assets/ui/host_glow_anchors.json').read_text())
 source=np.array(Image.open(SKINS/'silver_ranger/still.png').convert('RGBA'))
 # Смерть не входит в якоря огонька: следим за лицом лишь пока оно узнаваемо.
 patch=source[75:100,126:158].astype(np.float32)
 masks={}; audit=[]; cards=[]; hashes={}
 for name in ['still.png','idle.png','idle_secondary.png','buff.png','death.png']:
  path=SKINS/'silver_ranger'/name;atlas=Image.open(path).convert('RGBA');hashes[name]=hashlib.sha256(path.read_bytes()).hexdigest()
  points=[]
  for i in range(1 if name=='still.png' else 33):
   ax=(i%8)*256 if name!='still.png' else 0; ay=(i//8)*256 if name!='still.png' else 0
   frame=np.array(atlas.crop((ax,ay,ax+256,ay+256)))
   dx,dy=0,0; error=0.
   if name=='death.png':
    region=frame[55:155,90:190].astype(np.float32)
    windows=np.lib.stride_tricks.sliding_window_view(region,patch.shape[:2],axis=(0,1)).transpose(0,1,3,4,2)
    errors=np.mean(np.abs(windows-patch),axis=(2,3,4))
    sy,sx=np.unravel_index(np.argmin(errors),errors.shape)
    dx,dy=int(sx)+90-126,int(sy)+55-75;error=float(errors[sy,sx])
   elif name!='still.png': dx,dy=anchors['silver_ranger'][f'{name}@{ax},{ay}']
   # Узкая область исключает волосы/кожу/металл; закрытые глаза не высветляются.
   left,top,right,bottom=133+dx,84+dy,138+dx,92+dy
   found=[]
   if error<25:
    ys,xs=np.where(white(frame[top:bottom,left:right]))
    found=[[int(x)+left,int(y)+top] for x,y in zip(xs,ys)]
    # Светлая диагональная тетива перекрывает лицо в части ability: её не красим.
    if name=='buff.png' and 10<=i<=21:
     ry,rx=np.where(white(frame[60:125,105:185]))
     sums=rx+105+ry+60
     hist=np.bincount(sums,minlength=512)
     peak=int(np.argmax(hist))
     if hist[peak]>=20:
      found=[[x,y] for x,y in found if abs(x+y-peak)>2]
    points.extend([[x+ax,y+ay] for x,y in found])
   audit.append({'atlas':name,'frame':i,'shift':[dx,dy],'face_error':round(error,3),'pixels':found})
   # Диагностические вырезки с цветной маской, не игровые исходники.
   box=(max(0,left-9),max(0,top-10),min(256,right+14),min(256,bottom+10))
   crop=Image.fromarray(frame).crop(box); display=Image.new('RGBA',crop.size,'#404551');display.alpha_composite(crop)
   draw=ImageDraw.Draw(display)
   for x,y in found: draw.point((x-box[0],y-box[1]),fill='#ff00ff')
   card=Image.new('RGB',(144,122),'#30343e');card.paste(display.resize((108,108),Image.Resampling.NEAREST),(0,14));ImageDraw.Draw(card).text((2,1),f'{name[:4]} {i}: {len(found)}',fill='white');cards.append(card)
  masks[name]=points
 watch=watch_masks(anchors)
 result={'version':1,'color':'0d0d14','skins':{'silver_ranger':masks,'watch_shield':watch}}
 payload=json.dumps(result,indent=2)+'\n'
 if args.check:
  if not OUTPUT.exists() or OUTPUT.read_text()!=payload: raise SystemExit('Eye coordinate map differs')
 else: OUTPUT.write_text(payload,encoding='utf-8')
 (REPORT/'eye-pixels-audit.json').write_text(json.dumps({'source_sha256':hashes,'frames':audit},indent=2))
 sheet=Image.new('RGB',(144*10,122*((len(cards)+9)//10)),'#30343e')
 for i,card in enumerate(cards):sheet.paste(card,((i%10)*144,(i//10)*122))
 sheet.save(REPORT/'all-eye-masks.png')
 print(json.dumps({'silver_ranger':{k:len(v) for k,v in masks.items()},'watch_shield':{k:len(v) for k,v in watch.items()}}))

if __name__=='__main__':main()
