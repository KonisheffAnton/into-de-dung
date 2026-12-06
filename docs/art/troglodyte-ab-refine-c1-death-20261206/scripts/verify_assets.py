"""Validate chosen atlases, unmodified game assets, and the narrow C1 eye edit."""
from pathlib import Path
import hashlib,json
from PIL import Image
R=Path(__file__).resolve().parent
P=Path('D:/Games/into-de-dung')
O=P/'docs/art/troglodyte-bones-whole-nine-20261206'
read=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 t=read(R/'task.json');checks={}
 for rel,h in t['sources'].items():assert sha(R/rel)==h,rel
 checks['selected_sources']={'count':len(t['sources']),'exact':True}
 for field in ['runtime_protected','protected_existing_clip_files','accepted_C1_idle_dig']:
  for rel,h in t[field].items():assert sha(P/rel)==h,(field,rel)
  checks[field]={'count':len(t[field]),'exact':True}
 checks['clips']=[]
 for model in ['A1','B3','C1']:
  for action in ['idle','death','dig']:
   key=f'{model}-{action}';d=O/'clips'/key if model=='C1' and action!='death' else R/'clips'/key
   if key in ['A1-dig','B3-death']:d=R/'final'/key
   m=read(d/'clip.json');assert m['frame_count']==33
   assert m['durations_ms']==t['ordinary_durations'][action],key
   sheet=Image.open(d/'spritesheet.png').convert('RGBA');assert sheet.size==(2048,1280)
   edges=0;uniq=set()
   for i in range(33):
    fp=d/'frames'/f'{i:02}.png';f=Image.open(fp).convert('RGBA');assert f.size==(256,256)
    box=(i%8*256,i//8*256,i%8*256+256,i//8*256+256)
    assert f.tobytes()==sheet.crop(box).tobytes(),(key,i,'atlas')
    assert m['frames'][i]['png_sha256']==sha(fp),(key,i,'metadata')
    uniq.add(hashlib.sha256(f.tobytes()).hexdigest())
    for b in [(0,0,256,1),(0,255,256,256),(0,0,1,256),(255,0,256,256)]:edges+=bool(f.getchannel('A').crop(b).getbbox())
   assert edges==0,(key,'clipped')
   checks['clips'].append({'key':key,'source':str(d),'atlas_sha256':sha(d/'spritesheet.png'),'frame_count':33,'unique_rgba_frames':len(uniq),'atlas_exact':True,'durations_exact':True,'edges_with_alpha':edges})
 proof=read(R/'clips/C1-death/pixel-verification.json')
 for field in ['outside_mask_rgba_exact','all_alpha_exact','preserved_frame_bytes_exact','eyes_closed_confirmed']:
  assert proof[field],field
 checks['C1_eyes']={k:proof[k] for k in ['outside_mask_rgba_exact','all_alpha_exact','preserved_frame_bytes_exact','remaining_yellow_total','eyes_closed_confirmed']}
 cleanup={'clips':{key:read(R/'refined'/key/'pixel-verification.json')['clip'] for key in ['A1-dig','B3-death']}}
 checks['AB_cleanup']={}
 for key,proof in cleanup['clips'].items():
  for field in ['outside_mask_rgba_exact','non_target_frame_bytes_exact','source_alpha_outside_mask_exact','provider_pixels_used_at_every_mask_pixel']:assert proof[field],(key,field)
  assert proof['remaining_foreign_pixel_summary']['foreign_material_removed_in_checked_rois'],key
  checks['AB_cleanup'][key]={'outside_mask_rgba_exact':True,'non_target_frame_bytes_exact':True,'remaining_foreign_pixels':proof['remaining_foreign_pixel_summary']['remaining_total']}
 checks['final_alpha_cleanup']={}
 for key in ['A1-dig','B3-death']:
  p=read(R/'final'/key/'pixel-verification.json')
  assert p['all_rgb_exact'] and p['other_alpha_exact'] and p['no_detached_components_le16']
  checks['final_alpha_cleanup'][key]={'removed_alpha_pixels':p['removed_alpha_pixels'],'all_rgb_exact':True,'other_alpha_exact':True}
 for i in range(33):
  f=Image.open(R/'final/B3-death/frames'/f'{i:02}.png').convert('RGBA')
  red=sum(1 for r,g,b,a in f.get_flattened_data() if a and r>90 and r>g*3 and r>b*3)
  assert red==0,('B3 death residual red',i,red)
 checks['status']='PASS';checks['limitations']=['Visual motion and face identity require independent inspection.','No game integration, Godot import or F5 tests; 256px candidates are not native64 imports.']
 (R/'technical-verification.json').write_text(json.dumps(checks,ensure_ascii=False,indent=2)+'\n',encoding='utf-8',newline='\n')
 print('PASS 9 clips / 297 atlas cells; protected runtime and canonical clips exact; C1 eye mask and alpha exact.')
if __name__=='__main__':main()
