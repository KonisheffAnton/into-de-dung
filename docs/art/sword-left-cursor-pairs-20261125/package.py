"""Validate the rendered concepts and build a local gallery; never edits images."""
from pathlib import Path
import hashlib
import html
import json
from PIL import Image

HERE = Path(__file__).resolve().parent
data = json.loads((HERE / 'render.json').read_text('utf-8'))
briefs = json.loads((HERE / 'briefs.json').read_text('utf-8'))['variants']
assert data['count'] == 20 and data['route_end_cell'] == [6, 3]
assert data['cursor_png_hotspot'] == [40, 16] and not data['runtime_integration']
provider_hashes = '''e770269f9cfcd9b6a19c8b5972a4afd637a74b4427a9dbf6cc3d29b4fd7e8026
ef73a0fda13e7747fedb3aceef8d3df731caa236dbc41871ebdd9f4c99ecbef6
1bb0f64d02ec95fed56d6a96e6a0c6daa7a364db8d7dfb42dc4a5aabf807c5ed
1e0c2c40f9ea4ec4118a42860ad75c2bab0ff77808db419ba9df61ba2e3316fe
c32ff47fafd4570ac160502e289fa5f1c4f3d71f5f550e77b9761e2f950116ab
cbdb45a431ca4a82c1371b9672d7680c028445f9683489c9c06a5c03b28713c1
bd0b0e596f6b9f2933864f4ace7559069c47c7e03bedc5a8a31e771c4d1c50a5
f262dc8319ee7ff4a2d6695dec25af857eca19e4ba46526ecaa5415b5c4dd4a5
ec569d29197ae3362447539560340bb14ab8e2d6c1d3a27d545c7e49b1eb3866
ba3219c8f96d63b75a1c355194fd229dada2f68957c1adb9b9b4ff0f0da74b18'''.splitlines()
arrow_hashes = set()
native_hashes = set()
usage = 0
for entry in data['entries']:
    stem = entry['id']
    path = HERE / entry['source']
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    with Image.open(path) as im:
        assert im.size == (32, 32) and im.mode == 'RGBA', stem
        assert im.getchannel('A').getextrema() == (0, 255), stem
    if stem.startswith('PL'):
        assert digest == provider_hashes[int(stem[2:]) - 1], stem
        receipt = json.loads((path.parent / 'response.json').read_text('utf-8'))
        usage += receipt['usage']['generations']
    else:
        native_hashes.add(digest)
    x, y, w, h = entry['draw_rect']
    assert x + w == -5 and 0 < max(w, h) <= 22, stem
    with Image.open(HERE / 'variants' / f'{stem}-cursor.png') as im:
        assert im.size == (64, 64) and im.mode == 'RGBA'
        box = im.getchannel('A').getbbox()
        assert box and 0 < box[0] < box[2] < 64 and 0 < box[1] < box[3] < 64
        arrow_hashes.add(hashlib.sha256(im.crop((39, 0, 64, 64)).tobytes()).hexdigest())
    entry['sha256'] = digest
assert len(native_hashes) == 10 and len(set(provider_hashes)) == 10
assert len(arrow_hashes) == 1 and usage == 10

cards = []
for brief in briefs:
    i = brief['id']
    panels = []
    for family, label in [('N', 'Мой'), ('PL', 'PixelLab')]:
        stem = f'{family}{i:02d}'
        source = f'native/{stem}.png' if family == 'N' else f'pixellab/{stem}/image.png'
        panels.append(f'<section><h3>{label} {stem}</h3><a href="variants/{stem}-full.png"><img width="500" height="240" src="variants/{stem}-game.png" alt="{stem}: поле 1:1"></a><img width="170" height="170" src="variants/{stem}-detail.png" alt="{stem}: курсор ×3"><p><a href="{source}">Меч 32×32</a> · <a href="variants/{stem}-cursor.png">Меч + курсор 64×64</a></p></section>')
    cards.append(f'<article id="pair-{i:02d}"><h2>{i:02d} · {html.escape(brief["name"])}</h2><div class="pair">'+''.join(panels)+'</div></article>')
page = '''<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Меч слева от курсора — 10 пар</title><style>body{margin:24px;background:#171d20;color:#dfe6e5;font-family:Arial,sans-serif}h1,h2,a{color:#edce92}article{padding:16px;margin-bottom:20px;background:#242c2f}.pair{display:flex;gap:30px;flex-wrap:wrap}section{width:680px}section img{vertical-align:middle;image-rendering:pixelated}p{max-width:1100px;line-height:1.5}.choices{width:min(100%,1320px);image-rendering:pixelated}</style><h1>Меч слева от обычного курсора</h1><p>10 моих рисунков и 10 реальных результатов PixelLab по тем же заданиям. Обычная стрелка одинакова во всех двадцати вариантах; меч всегда слева. Поле 1:1, отдельная деталь ×3. Это статичные предложения без внедрения.</p><p>Названия — задания: PL04 смотрит в другую сторону, PL05 заполнен вместо контура; остальные стили PixelLab также могут отличаться. Сырые PNG не ретушированы. <a href="README.md">Описание и ограничения</a></p><img class="choices" src="choices.png" alt="Все десять пар"><main>'''+''.join(cards)+'</main></html>'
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
assert sum(name.endswith('.png') for name in files) == 104
import re
for target in re.findall(r'(?:href|src)="([^"]+)"', page):
    assert (HERE / target).is_file(), target
(HERE / 'manifest.json').write_text(json.dumps({'png_count': 104, 'provider_generations': usage, 'arrow_pixel_identical': True, 'entries': data['entries'], 'files': files}, ensure_ascii=False, indent=2)+'\n', encoding='utf-8', newline='\n')
print('PASS:104 PNG;20 swords;10 unchanged PixelLab raw images;10 generations;identical arrow;left placement;alpha/bounds/gallery links.')
