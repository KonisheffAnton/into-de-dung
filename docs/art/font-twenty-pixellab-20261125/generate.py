"""PixelLab font specimen batch; secret stays in memory, requests/receipts persist.

Run `python generate.py prepare`, then `python generate.py generate`.
Generation resumes existing jobs and never resubmits ambiguous POST outcomes.
"""
import argparse
import base64
import concurrent.futures
import hashlib
import json
import subprocess
import time
import urllib.error
import urllib.request
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
REPORT = REPO / 'test_reports/font-twenty-pixellab-20261125'
API = 'https://api.pixellab.ai/v2'
BASE = 'a24d0efc8b6286768c6e4f6d69b636b29731a8d4'
STYLES = [
    ('Чистый пиксель', 'Classic crisp pixel sans, clean one-pixel stair steps, medium bold, open counters. No texture.'),
    ('Квадратный гротеск', 'Square grotesk, wide squared bowls, sturdy straight strokes, compact angular joins. Solid white.'),
    ('Узкий боевой', 'Tall condensed battle sans, narrow but generous inner gaps, forceful bold verticals, clearly narrow proportions.'),
    ('Широкий тяжёлый', 'Very wide heavy display sans, squat broad numerals, huge counters and thick strokes, powerful silhouette.'),
    ('Мягкий квадрат', 'Friendly rounded-square pixel sans, softly stepped corners, even thick stems, gentle but highly readable.'),
    ('Рубленые углы', 'Octagonal chamfered sans, cut 45-degree corners and geometric bowls, sturdy medium bold strokes.'),
    ('Аркада', 'Classic 16-bit arcade lettering with angular block forms, distinctive chunky 2 3 5, flat unshaded white.'),
    ('Тактический моно', 'Compact monospaced tactical readout, equal-width digits, slashed zero, distinct hooked one, squared terminals.'),
    ('Гуманистический', 'Humanist game UI sans, open apertures, asymmetric natural forms, double-storey a, friendly strong lowercase.'),
    ('Книжный брусковый', 'Sturdy slab serif pixel font, short thick rectangular serifs, generous x-height, booklike medieval readability.'),
    ('Каменная резьба', 'Monumental stone-inscription letter shapes, broad wedge serifs, sturdy angular strokes; no stone texture or cracks.'),
    ('Рунный читаемый', 'Restrained runic-inspired angular alphabet, normal readable Latin and Cyrillic glyphs, triangular shoulders; never invent runes.'),
    ('Комикс', 'Bold lively comic lettering, slightly irregular natural rhythm and round heavy strokes, readable lowercase, no balloons.'),
    ('Трафарет', 'Heavy stencil font, exactly one narrow structural cut per closed bowl, large open counters, disciplined upright forms.'),
    ('Аптекарский', 'Antique apothecary serif, compact curved bracketed serifs and old-book rhythm, low stroke contrast for small-size clarity.'),
    ('Чернильный', 'Confident hand-inked upright lettering, subtle calligraphic flared terminals, solid thick strokes, clean readable letters.'),
    ('Рыцарский', 'Readable knightly blackletter-inspired font, restrained broken arches, simplified broad forms, no ornamental spikes or swashes.'),
    ('Геометрический круглый', 'Geometric circular sans, round bowls and nearly circular zero, straight clean terminals, bold consistent strokes.'),
    ('Сверхчитаемый', 'Maximum legibility accessibility sans: very open counters, wide spacing, unique 1 I l and 0 O, separated 3 8 and 5 6.'),
    ('Миниатюрный HUD', 'Minimal low-resolution HUD pixel alphabet, compact 7-to-9-pixel letter design enlarged on this sheet, no tiny decoration, open counters.'),
]
ROWS = [
    (20, 44, '0123456789', '#ffffff'),
    (86, 26, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', '#ffffff'),
    (128, 26, 'abcdefghijklmnopqrstuvwxyz', '#ffffff'),
    (171, 25, 'АБВГДЕЁЖЗИЙКЛМНОПР', '#ffffff'),
    (211, 25, 'СТУФХЦЧШЩЪЫЬЭЮЯ', '#ffffff'),
    (251, 25, 'абвгдеёжзийклмнопр', '#ffffff'),
    (291, 25, 'стуфхцчшщъыьэюя', '#ffffff'),
    (332, 26, '+ − × / = % ! ? . , : ; ( ) [ ]', '#ffffff'),
    (377, 25, '0O  1Il  2Z  5S  6б  8B  Ёё  Йй  Щщ', '#ffffff'),
    (423, 34, '−8   −24   −137   +32   100%', '#ffe5a0'),
    (475, 28, 'КРИТ!   БЛОК   ПРОМАХ   +ЩИТ', '#ffffff'),
    (522, 25, 'ГОРЕНИЕ   ЯД   КРОВОТЕЧЕНИЕ', '#ffffff'),
    (566, 25, 'HP 100/120   БРОНЯ 24   ХОД 3', '#ffffff'),
    (610, 27, 'В БОЙ   ДАЛЕЕ   ОТМЕНА', '#ffffff'),
]


def dump(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding='utf-8')


def prepare():
    ROOT.mkdir(parents=True, exist_ok=True)
    REPORT.mkdir(parents=True, exist_ok=True)
    font_path = REPO / 'assets/ui/combat_fonts/combat_letters.ttf'
    sheet = Image.new('RGB', (688, 688), '#171921')
    draw = ImageDraw.Draw(sheet)
    for y, size, txt, color in ROWS:
        font = ImageFont.truetype(str(font_path), size)
        draw.text((24, y), txt, font=font, fill=color)
    sheet.save(ROOT / 'layout-reference.png')
    variants = [dict(id=f'{i:02}', name=name, style=style) for i, (name, style) in enumerate(STYLES, 1)]
    for v in variants:
        if v['id'] in ('07','15'):
            v['selected_source']=v['id']+'r'
    dump(ROOT / 'briefs.json', dict(base_commit=BASE, provider='PixelLab', endpoint='/generate-image-v2', variants=variants, rows=[r[2] for r in ROWS]))
    protected = ['scenes/demo/main_menu.tscn']
    protected += [str(p.relative_to(REPO)).replace('\\', '/') for p in (REPO / 'docs/art/battlefield-reference-03-20261017').rglob('*') if p.is_file()]
    dump(REPORT / 'protected-before.json', {p:hashlib.sha256((REPO/p).read_bytes()).hexdigest() for p in protected})
    print('Prepared 20 style briefs and exact-text reference', flush=True)


def token():
    code = "$s=[IO.File]::ReadAllText('C:/Users/Aston/.codex/secrets/pixellab.dpapi').Trim()|ConvertTo-SecureString; $c=[pscredential]::new('pixel',$s); [Console]::Write($c.GetNetworkCredential().Password)"
    return subprocess.run(['pwsh', '-NoProfile', '-Command', code], capture_output=True, text=True, check=True).stdout.strip()


def request(path, secret, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(API+path, data=data, headers={'Authorization': 'Bearer '+secret, 'Content-Type':'application/json'})
    with urllib.request.urlopen(req, timeout=150) as response:
        return json.load(response)


def one(v, secret):
    ident = v['id']
    out = ROOT / 'pixellab' / (ident+'.png')
    receipt = ROOT / 'receipts' / (ident+'.json')
    if out.exists() and receipt.exists():
        print(ident+' already completed', flush=True)
        return
    raw = REPORT / ident
    raw.mkdir(parents=True, exist_ok=True)
    post_path = raw/'post.json'
    if post_path.exists():
        post = json.loads(post_path.read_text(encoding='utf-8'))
    else:
        if (raw/'submitting.json').exists():
            raise RuntimeError(ident+' has ambiguous previous POST; do not resubmit')
        exact = '\n'.join(r[2] for r in ROWS)
        prompt = ('Design ONE complete pixel-game typeface specimen sheet. Redraw ALL glyphs in the reference into a new coherent font. '
                  'Preserve its exact 14 rows, spelling, order, baseline positions and plain dark #171921 background. '
                  'The reference only controls text/layout; do NOT copy its font design. STYLE: '+v['style']+
                  ' This is for readable tactical-game damage numbers and UI. Prioritize crisp digits at 14-24 pixel height, generous counters and consistent strokes. '
                  'White single-color glyphs, warm cream damage row. No glow, blur, gradient, grunge, illustrations, borders, heading, extra text, missing letters or clipped strokes. '
                  'Cyrillic is mandatory, not Latin lookalikes. Draw every character including Ё ё Й й Ъ ъ Ы ы Ь ь Э э Ю ю Я я. '
                  'Exact rows top to bottom:\n'+exact)
        if v.get('standalone'):
            prompt = prompt.replace('Redraw ALL glyphs in the reference into a new coherent font. Preserve its exact 14 rows, spelling, order, baseline positions and plain dark #171921 background. The reference only controls text/layout; do NOT copy its font design.',
                                    'Fill the 512x512 canvas with 14 evenly spaced rows of large readable lettering on plain dark #171921. Use the entire canvas, 12px margins. No inset panel or frame. Design a strongly distinctive new font.')
        if len(prompt)>2000:
            raise ValueError('Prompt too long')
        ref = base64.b64encode((ROOT/'layout-reference.png').read_bytes()).decode()
        body = dict(description=prompt, image_size=dict(width=512,height=512), no_background=False,
                    reference_images=[dict(image=dict(type='base64',base64=ref,format='png'),size=dict(width=688,height=688),usage_description='Exact text, order and layout only. Redesign font according to prompt.')])
        if v.get('standalone'):
            body.pop('reference_images')
        # Атомарный claim не даёт двум процессам дважды оплатить один ID.
        with (raw/'submitting.json').open('x',encoding='utf-8') as claim:
            json.dump({'time':time.time()},claim)
        dump(raw/'request.json', body)
        sanitized = dict(body)
        if 'reference_images' in body:
            sanitized['reference_images']=[{'path':'../layout-reference.png','usage_description':body['reference_images'][0]['usage_description']}]
        dump(ROOT/'requests'/(ident+'.json'), sanitized)
        for attempt in range(30):
            try:
                post = request('/generate-image-v2', secret, body)
                break
            except urllib.error.HTTPError as exc:
                (raw/'post-error.txt').write_text(exc.read().decode(errors='replace'),encoding='utf-8')
                # Только явный отказ допускает повтор: сервер не принял задание.
                if exc.code == 429 and attempt < 29:
                    time.sleep(20)
                    continue
                if exc.code == 429:
                    (raw/'submitting.json').rename(raw/f'rejected429-{time.time_ns()}.json')
                raise RuntimeError(f'{ident} POST HTTP {exc.code}') from None
        dump(post_path,post)
        print(ident+' submitted '+post['background_job_id'], flush=True)
    job = post['background_job_id']
    previous = None
    for _ in range(180):
        try:
            state = request('/background-jobs/'+job, secret)
        except (urllib.error.URLError, TimeoutError):
            time.sleep(10)
            continue
        dump(raw/'job.json',state)
        status = state.get('status')
        if status != previous:
            print(ident+' '+str(status), flush=True)
            previous = status
        if status == 'completed':
            last = state['last_response']
            item = last['images'][0]
            if isinstance(item, str):
                data = item
            else:
                data = item.get('base64') or item.get('image')
                if isinstance(data,dict): data=data.get('base64')
            if not isinstance(data,str):
                raise RuntimeError(ident+' unexpected image shape; inspect raw job')
            if data.startswith('data:'): data=data.split(',',1)[1]
            payload = base64.b64decode(data)
            out.parent.mkdir(exist_ok=True)
            out.write_bytes(payload)
            im=Image.open(out); im.verify()
            dump(receipt, dict(id=ident,name=v['name'],job_id=job,status=status,endpoint=API+'/generate-image-v2',usage=state.get('usage'),post_usage=post.get('usage'),sha256=hashlib.sha256(payload).hexdigest(),bytes=len(payload),image=str(out.relative_to(ROOT)).replace('\\','/')))
            print(ident+' saved usage='+json.dumps(state.get('usage')),flush=True)
            return
        if status not in ('processing','pending','queued','finalizing','stalled'):
            raise RuntimeError(ident+' ended '+str(status))
        time.sleep(10)
    raise RuntimeError(ident+' polling deadline; resume by job id')


def generate(ids, workers):
    secret=token()
    dump(REPORT/'balance-before.json',request('/balance',secret))
    spec=json.loads((ROOT/'briefs.json').read_text(encoding='utf-8'))
    variants=[v for v in spec['variants'] if not ids or int(v['id']) in ids]
    with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as pool:
        futures=[pool.submit(one,v,secret) for v in variants]
        for f in concurrent.futures.as_completed(futures): f.result()
    dump(REPORT/'balance-after.json',request('/balance',secret))


if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('mode',choices=['prepare','generate'])
    parser.add_argument('--ids',type=int,nargs='*')
    parser.add_argument('--workers',type=int,choices=range(1,11),default=2)
    args=parser.parse_args()
    if args.mode=='prepare': prepare()
    else: generate(args.ids,args.workers)
