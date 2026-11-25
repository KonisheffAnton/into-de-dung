"""Validate native preview captures and build a local gallery; no image edits."""
from pathlib import Path
import hashlib
import html
import json
import re
from PIL import Image

HERE = Path(__file__).resolve().parent
data = json.loads((HERE / 'render.json').read_text('utf-8'))
assert data['count'] == 10 and data['marker_cell'] == data['route_end_cell'] == [6, 3]
assert data['marker_anchor'] == 'enemy cell floor center'
assert data['marker_layer'] == 'target terrain visual child'
assert data['mouse_cursor_changed'] is False and data['runtime_integration'] is False
assert data['vitals_offset_y_fixture_only'] == -95
markers, cards = [], []
for i, (name, note) in enumerate(zip(data['names'], data['notes']), 1):
    stem = f'U{i:02d}'
    with Image.open(HERE / 'variants' / f'{stem}-marker.png') as im:
        assert im.size == (200, 150) and im.mode == 'RGBA'
        alpha = im.getchannel('A')
        box = alpha.getbbox()
        assert box and 0 < box[0] < box[2] < 200 and 0 < box[1] < box[3] < 150, (stem, box)
        assert alpha.getextrema() == (0, 255)
        markers.append({'id': stem, 'name': name, 'bounds': list(box), 'sha256': hashlib.sha256(im.tobytes()).hexdigest()})
    for suffix, size in [('full', (1280, 850)), ('game', (520, 300)), ('detail', (200, 280))]:
        with Image.open(HERE / 'variants' / f'{stem}-{suffix}.png') as im:
            assert im.size == size, stem
    cards.append(f'<article><h2>{i:02d} · {html.escape(name)}</h2><div><a href="variants/{stem}-full.png"><img width="520" height="300" src="variants/{stem}-game.png" alt="{stem}: маркер под врагом, поле 1:1"></a><img width="200" height="280" src="variants/{stem}-detail.png" alt="{stem}: увеличенная цель ×2"></div><p>{html.escape(note)}</p><a href="variants/{stem}-marker.png">Отдельный маркер ×3, прозрачный фон</a></article>')
assert len({m['sha256'] for m in markers}) == 10
page = '''<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Маркер атаки под врагом</title><style>body{margin:24px;background:#171d20;color:#dfe6e5;font-family:Arial,sans-serif}h1,h2,a{color:#edce92}h2{font-size:22px}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(750px,1fr));gap:20px}article{padding:14px;background:#242c2f}article div{display:flex;align-items:center;gap:12px}img{image-rendering:pixelated}p{line-height:1.5;max-width:1100px}@media(max-width:790px){main{display:block}article{margin-bottom:20px;overflow:auto}}</style><h1>Атака: маркер под врагом</h1><p>Дорожка доходит до клетки цели; кольцо и два меча лежат на тайле под её ногами. Курсор мыши не меняется. Поле 1:1, увеличенная цель ×2.</p><p>Чтобы оценить наземный знак, в этих макетах полоски подняты над фигурами. Это отдельная проба расположения UI: в игре ничего не изменено, новая позиция полосок не утверждена.</p><p><a href="README.md">Описание</a> · <a href="options-01-06.png">01–06</a> · <a href="options-07-10.png">07–10</a></p><main>'''+''.join(cards)+'</main></html>'
for target in re.findall(r'(?:href|src)="([^"]+)"', page):
    assert (HERE / target).is_file(), target
(HERE / 'index.html').write_text(page, encoding='utf-8', newline='\n')
files = {}
for path in sorted(HERE.rglob('*')):
    if not path.is_file() or path.name in ['manifest.json', 'validation.json']:
        continue
    info = {'sha256': hashlib.sha256(path.read_bytes()).hexdigest()}
    if path.suffix == '.png':
        with Image.open(path) as im:
            info['size'] = list(im.size)
            im.verify()
    files[path.relative_to(HERE).as_posix()] = info
assert sum(name.endswith('.png') for name in files) == 43
(HERE / 'manifest.json').write_text(json.dumps({'png_count': 43, 'markers': markers, 'files': files}, ensure_ascii=False, indent=2)+'\n', encoding='utf-8', newline='\n')
print('PASS:43 PNG;10 unique ground markers;alpha/bounds/sizes/links;target anchor;no cursor integration;HUD fixture disclosed.')
