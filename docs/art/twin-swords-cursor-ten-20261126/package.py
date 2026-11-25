"""Build the local gallery and verify existing native renders; no image edits."""
from pathlib import Path
import hashlib
import html
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
data=json.loads((HERE/'render.json').read_text('utf-8'))
assert data['count']==10
cards=[]
cursors=[]
for i,(name,note) in enumerate(zip(data['names'],data['notes']),1):
    stem=f'T{i:02d}'
    with Image.open(HERE/'variants'/f'{stem}-cursor.png') as im:
        assert im.size==(64,64)
        alpha=im.convert('RGBA').getchannel('A')
        box=alpha.getbbox()
        assert box is not None and box[0]>0 and box[1]>0 and box[2]<64 and box[3]<64,(stem,box)
        assert alpha.getextrema()==(0,255)
        cursors.append({'id':stem,'name':name,'note':note,'hotspot_png':[12,12],'bounds':list(box),'alpha_sha256':hashlib.sha256(alpha.tobytes()).hexdigest()})
    cards.append(f'<article><h2>{i:02d} · {html.escape(name)}</h2><div><a href="variants/{stem}-full.png"><img width="500" height="240" src="variants/{stem}-game.png" alt="{html.escape(name)} на поле 1:1"></a><img width="170" height="170" src="variants/{stem}-detail.png" alt="{html.escape(name)}: ×3"></div><p>{html.escape(note)}</p><a href="variants/{stem}-cursor.png">PNG курсора 64×64, прозрачный фон</a></article>')
assert len({c['alpha_sha256'] for c in cursors})==10
assert data['cursor_png_hotspot']==[12,12] and data['route_end_cell']==[6,3] and not data['runtime_integration']
for stem in [f'T{i:02d}' for i in range(1,11)]:
    with Image.open(HERE/'variants'/f'{stem}-cursor.png') as im:
        colors={pixel[:3] for pixel in im.convert('RGBA').get_flattened_data() if pixel[3]>0}
        assert colors <= {(255,247,226),(39,38,34)}, (stem, colors)
page='''<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Два меча на стрелке</title><style>body{margin:24px;background:#171d20;color:#dfe6e5;font-family:Arial,sans-serif}h1{color:#f4e5c7}h2{font-size:22px;color:#edce92}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(700px,1fr));gap:20px}article{padding:14px;background:#242c2f}article div{display:flex;align-items:center;gap:12px}img{image-rendering:pixelated}a{color:#edce92}p{color:#b7c1c3}@media(max-width:740px){main{display:block}article{margin-bottom:20px;overflow:auto}}</style><h1>Два меча прямо на стрелке</h1><p>Два меча поверх стрелки, в её цветах. Дорожка доходит до врага.</p><p>Поле 1:1 · курсор ×3 · предложения без внедрения</p><p><a href="choices.png">Все10 крупно</a> · <a href="README.md">Описание</a></p><main>'''+''.join(cards)+'</main></html>'
import re
for target in re.findall(r'(?:href|src)="([^"]+)"',page):
    assert (HERE/target).is_file(),target
(HERE/'index.html').write_text(page,encoding='utf-8', newline='\n')
files={}
for path in sorted(HERE.rglob('*')):
    if not path.is_file() or path.name in ['validation.json','manifest.json']: continue
    info={'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
    if path.suffix=='.png':
        with Image.open(path) as image:
            info['size']=list(image.size)
            image.verify()
    files[path.relative_to(HERE).as_posix()]=info
assert sum(name.endswith('.png') for name in files)==44
(HERE/'manifest.json').write_text(json.dumps({'cursors':cursors,'png_count':44,'files':files},ensure_ascii=False,indent=2)+'\n',encoding='utf-8', newline='\n')
print('PASS: 44 PNGs, 10 unique cursor silhouettes, alpha and bounds, gallery generated.')
