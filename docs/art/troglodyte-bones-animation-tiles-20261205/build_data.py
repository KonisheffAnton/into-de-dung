"""Copy final presentation atlases verbatim; validate all 891 selected cells."""
import hashlib, json, shutil, subprocess
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent
REPO = Path('D:/Games/into-de-dung')
SOURCE = REPO / 'docs/art/troglodyte-bones-animation-27-20261205'
REPORT = REPO / 'test_reports/troglodyte-bones-animation-tiles-20261205'
REPORT.mkdir(parents=True, exist_ok=True)
sha = lambda b: hashlib.sha256(b).hexdigest()
def write_json(path, value):
    path.write_bytes((json.dumps(value, ensure_ascii=False, indent=2)+'\n').encode('utf-8'))
prior = json.loads((SOURCE/'task.json').read_text(encoding='utf-8'))
if not (REPORT/'handoff-before.md').exists():
    shutil.copyfile(REPO/'docs/CODEX_HANDOFF.md', REPORT/'handoff-before.md')
    write_json(REPORT/'baseline.json', {
        'head': subprocess.check_output(['git','rev-parse','HEAD'],cwd=REPO,text=True).strip(),
        'status': subprocess.check_output(['git','status','--porcelain'],cwd=REPO,text=True),
        'runtime_protected': prior['runtime_protected'],
    })
for path, digest in prior['runtime_protected'].items():
    assert sha((REPO/path).read_bytes()) == digest, path
records = []
def copy_asset(src, dest):
    src = REPO/src
    target = ROOT/dest
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(src, target)
    digest = sha(src.read_bytes())
    assert sha(target.read_bytes()) == digest
    records.append({'source':src.relative_to(REPO).as_posix(),'copy':dest,
                    'sha256':digest,'size':list(Image.open(target).size)})
    return dest
data = {'frame_size':256,'columns':8,'anchor':[128,200],'zoom':2.5,
        'geometry':{'native_tile_width':128,'native_tile_heights':{'2:1':64,'4:3':96},
                    'native_depth':64,'actor_scales':{'troglodyte':0.3,'warrior':0.4}},
        'textures':{},'ordinary':{},'groups':[]}
for name in ['floor','masonry']:
    data['textures'][name] = copy_asset(f'assets/art_presets/trials/dungeon_room_v2/{name}.png',f'assets/{name}.png')
data['warrior'] = {'atlas':copy_asset('assets/art_presets/approved/character_skins_v1/red_bastion/still.png','assets/warrior.png'),
                   'frame_count':1,'columns':1,'durations_ms':[1000]}
for action, runtime in [('idle','idle'),('death','death'),('dig','buff')]:
    data['ordinary'][action] = {'atlas':copy_asset(f'assets/art_presets/approved/character_skins_v1/sick_hobgoblin/{runtime}.png',f'assets/ordinary/{action}.png'),
                                'frame_count':33,'columns':8,'durations_ms':prior['ordinary_clips'][runtime]['durations_ms']}
labels = {'A1':'кость','B3':'кость и броня','C1':'кость, броня и шлем'}
actions = {'idle':'Ожидание','death':'Смерть','dig':'Копание'}
checked = []
for model in labels:
    for action in actions:
        group = {'id':f'{model}-{action}','model':model,'action':action,
                 'label':f'{model} — {labels[model]} · {actions[action]}','variants':[]}
        for variant in range(1,4):
            key = f'{model}-{action}-{variant}'
            meta = json.loads((SOURCE/'clips'/key/'clip.json').read_text(encoding='utf-8'))
            atlas = copy_asset(f'docs/art/troglodyte-bones-animation-27-20261205/clips/{key}/spritesheet.png',f'assets/candidates/{key}.png')
            im = Image.open(ROOT/atlas).convert('RGBA')
            assert im.size == (2048,1280)
            actual = [sha(im.crop(((i%8)*256,(i//8)*256,(i%8+1)*256,(i//8+1)*256)).tobytes()) for i in range(33)]
            assert actual == meta['presentation_frame_sha256'], key
            assert meta['durations_ms'] == data['ordinary'][action]['durations_ms'], key
            group['variants'].append({'key':key,'atlas':atlas,'frame_count':33,'columns':8,'durations_ms':meta['durations_ms']})
            checked.append({'key':key,'cells':33,'rgba_parity':True,'durations_ms':meta['durations_ms'],'provider_key':meta['provider_key']})
        data['groups'].append(group)
write_json(ROOT/'manifest.json',data)
(ROOT/'data.js').write_bytes(('window.TILE_DATA = '+json.dumps(data,ensure_ascii=False)+';\n').encode('utf-8'))
write_json(ROOT/'sources.json',{'base':'113aa6793a2458f48dd4442275a1b1b79a2a035a','assets':records,'clips':checked,
    'runtime_protected':prior['runtime_protected'],'source_atlases_unchanged':True,
    'candidate_cells_verified':891,'new_generations':0,'raw_frames_used':False})
print('33 source assets copied exactly; 891 presentation cells and all timings verified.')
