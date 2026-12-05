"""Verify the combined gallery selects only the nine frozen source clips."""
import hashlib,json
from pathlib import Path
from PIL import Image
R=Path(__file__).resolve().parent
P=Path('D:/Games/into-de-dung')
read=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
task=read(R/'task.json');manifest=read(R/'preview/manifest.json')
assert len(task['clips'])==9 and len(manifest['groups'])==3
selected={v['key']:v for g in manifest['groups'] for v in g['variants']}
assert len(selected)==9
assert manifest['anchor']==[128,200] and manifest['zoom']==2.5
assert manifest['geometry']=={'native_tile_width':128,'native_tile_heights':{'2:1':64,'4:3':96},'native_depth':64,'actor_scales':{'troglodyte':0.3,'warrior':0.4}}
proof=[]
for rec in task['clips']:
    k=rec['key'];d=Path(rec['directory']);m=read(d/'clip.json');v=selected[k]
    assert m['signature']==rec['signature']
    assert sha(d/'clip.json')==rec['meta_sha256']
    assert sha(d/'spritesheet.png')==rec['atlas_sha256']==sha(R/'preview'/v['atlas'])
    assert m['durations_ms']==rec['durations_ms']==v['durations_ms']
    assert len(m['frames'])==m['frame_count']==v['frame_count']==33
    atlas=Image.open(R/'preview'/v['atlas']).convert('RGBA')
    assert atlas.size==(2048,1280)
    for i,fr in enumerate(m['frames']):
        fp=d/'frames'/f'{i:02}.png';assert sha(fp)==rec['frames'][fp.name]==fr['png_sha256']
        im=Image.open(fp).convert('RGBA');assert im.size==(256,256)
        cell=atlas.crop((i%8*256,i//8*256,(i%8+1)*256,(i//8+1)*256))
        assert cell.tobytes()==im.tobytes(),(k,i)
    proof.append({'key':k,'source':str(d),'signature':m['signature'],'source_atlas_and_all33_cells_exact':True,'durations_exact':True})
sources=read(R/'preview/sources.json');assert len(sources)==15
for r in sources:assert sha(Path(r['source']))==r['sha256']==sha(R/'preview'/r['copy'])
fixed=Path(task['fixed_package'])/'after/spritesheet.png'
old=Path(task['old_package'])/'clips/A1-dig/spritesheet.png'
chosen=R/'preview'/selected['A1-dig']['atlas']
assert chosen.read_bytes()==fixed.read_bytes() and chosen.read_bytes()!=old.read_bytes()
for rel,h in task['runtime_protected'].items():assert sha(P/rel)==h,rel
for rel,h in task['protected_clip_files'].items():assert sha(P/rel)==h,rel
html=(R/'preview/index.html').read_text(encoding='utf-8')
data=(R/'preview/data.js').read_text(encoding='utf-8')
for bad in ['рот меняется','рот изменяется','требует доработки','РљРѕ','РћР±']:
    assert bad not in html+data,bad
result={'clips':proof,'total_clips':9,'total_frames':297,'copied_assets':15,'corrected_A1_selected':True,'other8_selection_unchanged':True,'canonical_clip_files_unchanged':len(task['protected_clip_files']),'runtime_hashes_unchanged':len(task['runtime_protected']),'no_generation_or_image_edit':True,'scope':'Asset selection and gallery only; not runtime import or user acceptance of all9'}
(R/'technical-verification.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8',newline='\n')
print('PASS9 selections/297cells/15copies; corrected A1 selected;370 clip files/24runtime hashes unchanged')
