"""Build a synchronized three-action gallery from the nine final clips."""
import hashlib,json,shutil
from pathlib import Path
R=Path(__file__).resolve().parent
P=Path('D:/Games/into-de-dung')
V=R/'preview';V.mkdir(exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,v):p.write_bytes((json.dumps(v,ensure_ascii=False,indent=2)+'\n').encode())
task=json.loads((R/'task.json').read_text(encoding='utf-8'));records=[]
assert len(json.loads((R/'export-status.json').read_text())['completed'])==9,'Wait for all selected clips and corrections'
for path,h in task['runtime_protected'].items():assert sha(P/path)==h,path
def copy(src,dest):
    out=V/dest;out.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,out)
    records.append({'source':str(src),'copy':dest,'sha256':sha(src)});assert sha(out)==sha(src)
    return dest
data={'frame_size':256,'columns':8,'anchor':[128,200],'zoom':2.5,
      'geometry':{'native_tile_width':128,'native_tile_heights':{'2:1':64,'4:3':96},'native_depth':64,'actor_scales':{'troglodyte':0.3,'warrior':0.4}},
      'textures':{},'ordinary':{},'groups':[]}
for name in ['floor','masonry']:
    data['textures'][name]=copy(P/f'assets/art_presets/trials/dungeon_room_v2/{name}.png',f'assets/{name}.png')
data['warrior']={'atlas':copy(P/'assets/art_presets/approved/character_skins_v1/red_bastion/still.png','assets/warrior.png'),'frame_count':1,'columns':1,'durations_ms':[1000]}
labels={'idle':'Ожидание','death':'Смерть','dig':'Копание'}
for action,runtime in [('idle','idle'),('death','death'),('dig','buff')]:
    durations=task['ordinary_clips'][runtime]['durations_ms']
    data['ordinary'][action]={'atlas':copy(R/'references'/action/'atlas.png',f'assets/ordinary/{action}.png'),'frame_count':33,'columns':8,'durations_ms':durations}
    group={'id':f'match-{action}','model':'all','action':action,'label':labels[action]+(' · A1: рот меняется, требует доработки' if action=='dig' else ' · цельные анимации'),'variants':[]}
    for model in ['A1','B3','C1']:
        key=f'{model}-{action}';meta=json.loads((R/'clips'/key/'clip.json').read_text(encoding='utf-8'))
        assert meta['durations_ms']==durations
        group['variants'].append({'key':key,'model':model,'atlas':copy(R/'clips'/key/'spritesheet.png',f'assets/candidates/{key}.png'),
                                  'frame_count':33,'columns':8,'durations_ms':durations})
    data['groups'].append(group)
write(V/'manifest.json',data)
(V/'data.js').write_bytes(('window.TILE_DATA = '+json.dumps(data,ensure_ascii=False)+';\n').encode())
write(V/'sources.json',records)
print('9 clips,3 rows,15 exact PNG copies, same timing and tile geometry.')
