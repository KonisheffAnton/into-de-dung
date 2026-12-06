"""Remove only the independently identified detached alpha artifacts from final inpaint copies."""
from pathlib import Path
from io import BytesIO
import json,hashlib,shutil
from PIL import Image,ImageDraw
R=Path(__file__).resolve().parent
read=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
sha=lambda b:hashlib.sha256(b).hexdigest()
write=lambda p,d:p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8',newline='\n')
expected={'A1-dig':{15:15,28:5,29:4},'B3-death':{29:1,30:4}}
for key,counts in expected.items():
 src=R/'refined'/key;dst=R/'final'/key;(dst/'frames').mkdir(parents=True,exist_ok=True)
 meta=read(src/'clip.json');frames=[];hashes=[];records=[];proof=[]
 for i in range(33):
  b=(src/'frames'/f'{i:02}.png').read_bytes();im=Image.open(BytesIO(b)).convert('RGBA');old=im.tobytes();px=im.load();pts={(x,y) for y in range(256) for x in range(256) if px[x,y][3]};small=[]
  while pts:
   p=pts.pop();q=[p];c=[p]
   while q:
    x,y=q.pop()
    for dx in [-1,0,1]:
     for dy in [-1,0,1]:
      n=x+dx,y+dy
      if n in pts:pts.remove(n);q.append(n);c.append(n)
   if len(c)<=16:small+=c
  assert len(small)==counts.get(i,0),(key,i,len(small),counts.get(i,0))
  for x,y in small:px[x,y]=(*px[x,y][:3],0)
  new=im.tobytes();selected=set(small)
  for j in range(256*256):
   off=j*4;assert new[off:off+3]==old[off:off+3]
   if (j%256,j//256) not in selected:assert new[off:off+4]==old[off:off+4]
  if small:
   out=BytesIO();im.save(out,format='PNG');b=out.getvalue()
  (dst/'frames'/f'{i:02}.png').write_bytes(b);frames.append(im);hashes.append(sha(b))
  rec=dict(meta['frames'][i]);rec.update(png_sha256=sha(b),rgba_sha256=sha(new),source_file=f'refined/{key}/frames/{i:02}.png',alpha_bbox=list(im.getchannel('A').getbbox()));records.append(rec)
  proof.append({'frame':i,'removed_alpha_pixels':len(small),'points':sorted(small),'all_rgb_exact':True,'other_alpha_exact':True,'source_png_sha256':sha((src/'frames'/f'{i:02}.png').read_bytes()),'output_png_sha256':sha(b)})
 atlas=Image.new('RGBA',(2048,1280));contact=Image.new('RGB',(2048,1400),(42,43,50));draw=ImageDraw.Draw(contact)
 for i,im in enumerate(frames):
  x=i%8*256;y=i//8*256;atlas.paste(im,(x,y));contact.paste(im,(x,i//8*280+24),im);draw.text((x+4,i//8*280+4),f'{key} frame {i}',fill='white')
 atlas.save(dst/'spritesheet.png');contact.save(dst/'contact.png');frames[0].save(dst/'animation.webp',save_all=True,append_images=frames[1:],duration=meta['durations_ms'],loop=0,lossless=True,method=1)
 meta['frames']=records;meta['final_alpha_cleanup']=proof;meta['signature']=sha((''.join(hashes)+json.dumps(meta['durations_ms'],separators=(',',':'))).encode());write(dst/'clip.json',meta)
 shutil.copyfile(src/'pixel-verification.json',dst/'inpaint-pixel-verification.json')
 write(dst/'pixel-verification.json',{'all_rgb_exact':True,'other_alpha_exact':True,'removed_alpha_pixels':sum(counts.values()),'no_detached_components_le16':True,'frames':proof})
 print(key,'removed',sum(counts.values()),'isolated alpha pixels; all RGB and other alpha exact')
