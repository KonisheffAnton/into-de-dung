"""Describes nine five-character field previews from the existing 45 clips."""
from pathlib import Path
import hashlib,json

ROOT=Path(__file__).resolve().parent
SOURCE=ROOT.parent/'original-reference-saturated-20261125'
NAMES={'fighter':'Воин','shieldbearer':'Щитоносец','archer':'Лучница','mage':'Маг','rogue':'Разбойник'}

def read(p):return json.loads(p.read_text(encoding='utf-8'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def main():
    source=read(SOURCE/'manifest.json')
    assert source['complete'] and source['palette_verified'] and len(source['clips'])==45
    clips={c['key']:c for c in source['clips']}
    capture=read(SOURCE/'capture.json')
    placements={p['id']:p for p in capture['figures']}
    prefix='../original-reference-saturated-20261125/'
    groups=[]
    for kind in ['idle','death','ability']:
        for variant in [1,2,3]:
            actors=[];durations=None
            for cid,name in NAMES.items():
                clip=clips[f'{cid}-{kind}-{variant}'];place=placements[cid]
                assert len(clip['frames'])==33
                if durations is None:durations=clip['durations_ms']
                assert durations==clip['durations_ms']
                for f in clip['frames']:assert sha(SOURCE/f['path'])==f['sha256_png']
                actors.append({'id':cid,'name_ru':name,'clip_key':clip['key'],
                               'cell':place['cell'],'anchor':place['anchor'],'origin':place['canvas_origin'],
                               'scale':place['scale'],'input':prefix+clip['input'],
                               'frames':[prefix+f['path'] for f in clip['frames']],
                               'sha256_frames':[f['sha256_png'] for f in clip['frames']],
                               'review_notes':clip.get('review_notes',[])})
            key=f'{kind}-{variant}'
            groups.append({'key':key,'kind':kind,'variant':variant,'durations_ms':durations,
                           'loop':kind=='idle','actors':actors,'webp':f'renders/{key}.webp',
                           'gif':f'renders/{key}.gif','poster':f'renders/{key}-poster.png',
                           'filmstrip':f'renders/{key}-filmstrip.png'})
    result={'version':1,'background':prefix+'field-gpu-empty.png','background_sha256':sha(SOURCE/'field-gpu-empty.png'),
            'canvas':[1280,720],'camera_zoom':1,'tile_size':[128,64],
            'source_manifest_sha256':sha(SOURCE/'manifest.json'),'groups':groups,
            'new_generation':False,'runtime_integration':False,'art_acceptance':'open'}
    (ROOT/'manifest.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('Prepared9 groups,45 source clips,1485 source frames; source hashes PASS')

if __name__=='__main__':main()
