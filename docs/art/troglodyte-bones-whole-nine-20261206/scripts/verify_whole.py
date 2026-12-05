"""Verify verbatim whole-clip outputs and packaging, without art acceptance claims."""
import hashlib,json
from pathlib import Path
from PIL import Image,ImageSequence
R=Path(__file__).resolve().parent;P=Path('D:/Games/into-de-dung')
def read(p):return json.loads(p.read_text(encoding='utf-8-sig'))
sha=lambda b:hashlib.sha256(b).hexdigest()
def rgba_visible(im):
 c=Image.new('RGBA',im.size);c.alpha_composite(im.convert('RGBA'));return c.tobytes()
jobs=read(R/'jobs.json');task=read(R/'task.json');proof=[];warnings=[]
assert len(jobs)==9 and len(read(R/'export-status.json')['completed'])==9
for path,h in task['runtime_protected'].items():assert sha((P/path).read_bytes())==h,path
for rec in task['sources']:assert sha((R/rec['copy']).read_bytes())==rec['sha256']
for j in jobs:
 k=j['key'];d=R/'clips'/k;m=read(d/'clip.json');atlas=Image.open(d/'spritesheet.png').convert('RGBA');assert atlas.size==(2048,1280);assert m['frame_count']==33 and m['durations_ms']==j['durations_ms'];frames=[]
 response=read(R/'pixellab'/j.get('provider_key',k)/'job-latest.json');assert response['status']=='completed';assert m['job_id']==response['id'];assert m['whole_clip_from_one_job']
 for i,rec in enumerate(m['frames']):
  p=d/'frames'/f'{i:02}.png';raw=p.read_bytes();assert raw==(R/rec['source_file']).read_bytes();assert sha(raw)==rec['png_sha256'];im=Image.open(p).convert('RGBA');assert im.size==(256,256);assert sha(im.tobytes())==rec['rgba_sha256'];assert rec['source_frame']==i
  cell=atlas.crop((i%8*256,i//8*256,(i%8+1)*256,(i//8+1)*256));assert cell.tobytes()==im.tobytes();frames.append(im)
  if rec['edges_with_alpha']:warnings.append({'key':k,'frame':i,'warning':'alpha touches edge'})
 with Image.open(d/'animation.webp') as wp:
  timeline=[];t=0
  for f in ImageSequence.Iterator(wp):
   f.load();dt=wp.info['duration'];timeline.append((t,t+dt,f.convert('RGBA').copy()));t+=dt
  assert t==sum(j['durations_ms']);elapsed=0
  for frame,dt in zip(frames,j['durations_ms']):
   decoded=next(f for a,b,f in timeline if a<=elapsed<b);assert rgba_visible(frame)==rgba_visible(decoded);assert frame.getchannel('A').tobytes()==decoded.getchannel('A').tobytes();elapsed+=dt
 first=Image.open(R/j['source']).convert('RGBA');last=Image.open(R/j['last_frame']).convert('RGBA')
 proof.append({'key':k,'single_provider_job':response['id'],'frame_count':33,'selected_png_sequence_exact':True,'background_cleanup':m.get('background_cleanup'),'rgba_atlas_parity':True,'timed_webp_parity':True,'first_rgba_equals_input':frames[0].tobytes()==first.tobytes(),'last_rgba_equals_target':frames[-1].tobytes()==last.tobytes(),'signature':m['signature']})
assert len({x['single_provider_job'] for x in proof})==9
cleanup=read(R/'cleanup-verification.json');assert not cleanup['provider_output_applied'] and cleanup['alpha_only_cleanup'] and cleanup['body_face_weapon_equipment_outside_mask_exact']
plan=read(R/'cleanup-plan.json');total=0
for i in range(33):
 raw=Image.open(R/'pixellab'/plan['motion_provider_key']/'raw'/f'{i:02}.png').convert('RGBA');out=Image.open(R/'clips/B3-death/frames'/f'{i:02}.png').convert('RGBA');points={tuple(p) for patch in plan['patches'] if patch['frame']==i for p in patch['points']}
 remaining={(x,y) for y in range(256) for x in range(256) if raw.getpixel((x,y))[3]>0};small=set()
 while remaining:
  seed=remaining.pop();component={seed};stack=[seed]
  while stack:
   x,y=stack.pop()
   for dx in (-1,0,1):
    for dy in (-1,0,1):
     q=(x+dx,y+dy)
     if q in remaining:remaining.remove(q);component.add(q);stack.append(q)
  if len(component)<32:small.update(component)
 assert small==points,(i,'component mask mismatch')
 for y in range(256):
  for x in range(256):
   a=raw.getpixel((x,y));b=out.getpixel((x,y))
   if (x,y) in points:assert a[3]>0 and b[3]==0 and a[:3]==b[:3];total+=1
   else:assert a==b,(i,x,y,'outside mask changed')
assert total==413
result={'total_clips':9,'total_output_frames':297,'runtime_hashes_unchanged':24,'clips':proof,'warnings':warnings,'claim_limit':'Whole provider motion clips; B3death has separately verified deterministic alpha-only cleanup of detached background pixels. No outfit transfer, frame substitution or pose edits. Temporal equipment and faces require visual review.'}
(R/'technical-verification.json').write_bytes((json.dumps(result,ensure_ascii=False,indent=2)+'\n').encode());print('PASS9 whole clips/297 selected PNG, atlas/WebP timing,24 runtime hashes; edge warnings',len(warnings))
