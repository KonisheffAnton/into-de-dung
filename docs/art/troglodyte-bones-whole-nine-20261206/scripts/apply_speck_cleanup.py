"""Clear only exact isolated alpha components; retain every other RGBA pixel."""
import base64,hashlib,json
from pathlib import Path
from PIL import Image,ImageDraw
R=Path(__file__).resolve().parent
read=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
sha=lambda b:hashlib.sha256(b).hexdigest()
def write(p,v):p.write_bytes((json.dumps(v,ensure_ascii=False,indent=2)+'\n').encode())
plan=read(R/'cleanup-plan.json');key=plan['provider_key'];d=R/'pixellab'/key;status=read(R/'export-status.json');job=read(d/'job-latest.json') if(d/'job-latest.json').exists() else {}
if job.get('status')!='completed':
 status['completed']=[k for k in status['completed'] if k!='B3-death'];status['status']='processing';write(R/'export-status.json',status);print('B3death held for transparent-background cleanup');raise SystemExit(0)
image=job['last_response']['image'];raw=base64.b64decode(image['base64'].split(',')[-1]);(d/'output.png').write_bytes(raw);generated=Image.open(d/'output.png').convert('RGBA');assert generated.size==(512,512)
# The provider attempt failed (411/413 requested pixels remained opaque).
# Do not apply its redrawn output: deterministic alpha-only export cleanup is exact.
failed_points=0
for patch in plan['patches']:
 left,top,_,_=patch['source_crop'];gx,gy,_,_=patch['generated_crop']
 for x,y in patch['points']:failed_points+=generated.getpixel((gx+x-left,gy+y-top))[3]!=0
assert failed_points==411
clip=R/'clips/B3-death';meta=read(clip/'clip.json');outdir=R/'cleaned/B3-death';outdir.mkdir(parents=True,exist_ok=True);frames=[];records=[];proof=[];atlas=Image.new('RGBA',(2048,1280));contact=Image.new('RGB',(2048,1400),(42,43,50));draw=ImageDraw.Draw(contact)
for i in range(33):
 srcpath=R/'pixellab'/plan['motion_provider_key']/'raw'/f'{i:02}.png';src=Image.open(srcpath).convert('RGBA');corrected=src.copy();mask=Image.new('L',(256,256));count=0
 for patch in plan['patches']:
  if patch['frame']!=i:continue
  left,top,_,_=patch['source_crop'];gx,gy,_,_=patch['generated_crop']
  for x,y in patch['points']:
   corrected.putpixel((x,y),(*src.getpixel((x,y))[:3],0));mask.putpixel((x,y),255);count+=1
 assert Image.composite(corrected,src,mask.point(lambda p:255-p)).tobytes()==src.tobytes()
 assert Image.composite(corrected,Image.new('RGBA',(256,256)),mask).getchannel('A').getbbox() is None
 out=outdir/f'{i:02}.png'
 if count:corrected.save(out)
 else:out.write_bytes(srcpath.read_bytes())
 data=out.read_bytes();(clip/'frames'/f'{i:02}.png').write_bytes(data);frames.append(corrected);atlas.paste(corrected,(i%8*256,i//8*256));contact.paste(corrected,(i%8*256,i//8*280+24),corrected);draw.text((i%8*256+4,i//8*280+4),f'B3-death frame {i}',fill='white')
 a=corrected.getchannel('A');edges=sum(a.crop(box).getbbox() is not None for box in [(0,0,256,1),(0,255,256,256),(0,0,1,256),(255,0,256,256)])
 records.append({'frame':i,'source_frame':i,'source_file':out.relative_to(R).as_posix(),'raw_source_file':srcpath.relative_to(R).as_posix(),'png_sha256':sha(data),'rgba_sha256':sha(corrected.tobytes()),'alpha_bbox':a.getbbox(),'edges_with_alpha':edges,'background_pixels_cleared':count})
 proof.append({'frame':i,'removed_isolated_pixels':count,'outside_mask_rgba_exact':True,'raw_rgba_sha256':sha(src.tobytes()),'selected_rgba_sha256':sha(corrected.tobytes())})
atlas.save(clip/'spritesheet.png');contact.save(clip/'contact.png');frames[0].save(clip/'animation.webp',save_all=True,append_images=frames[1:],duration=meta['durations_ms'],loop=0,lossless=True,method=1)
meta['frames']=records;meta['signature']=sha((''.join(x['png_sha256'] for x in records)+json.dumps(meta['durations_ms'],separators=(',',':'))).encode());meta['background_cleanup']={'method':'deterministic alpha-only export cleanup','rejected_cleanup_job_id':job['id'],'pixels_removed':plan['selected_pixels'],'scope':'isolated alpha components only; all body/face/equipment and frame order/timing unchanged'};write(clip/'clip.json',meta)
write(R/'cleanup-verification.json',{'method':plan['method'],'total_removed_pixels':plan['selected_pixels'],'provider_erased_all_requested_points':False,'provider_output_applied':False,'failed_provider_points':failed_points,'alpha_only_cleanup':True,'body_face_weapon_equipment_outside_mask_exact':True,'frames':proof,'rejected_cleanup_job_id':job['id'],'motion_job_id':meta['job_id']})
if 'B3-death' not in status['completed']:status['completed'].append('B3-death')
status['status']='completed' if len(status['completed'])==9 else 'processing';write(R/'export-status.json',status);print('B3death cleanup PASS:',plan['selected_pixels'],'isolated pixels, all other RGBA exact.')
