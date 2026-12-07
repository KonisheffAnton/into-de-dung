"""Preserve whole provider frames and make inspection sheets; no pose editing."""
import base64
import hashlib
import io
import json
import re
import shutil
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
RAW = Path('D:/Codex/home/generated_images/mannequin-idle-attacks-20261207')
SOURCE = ROOT.parent / 'mannequin-loadouts-20261207'
sha = lambda b: hashlib.sha256(b).hexdigest()
font = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 13)
records = []
reuse = {
    'sword-attack': ROOT.parent / 'mannequin-neutral-hand-map-20261206/base/neutral',
    'greatsword-attack': ROOT.parent / 'mannequin-attacks-refined-20261206/base/greatsword',
}
sources = {}
for key, directory in reuse.items():
    sources[key] = {'paths': sorted(directory.glob('*.png')), 'reuse': directory.as_posix()}
for path in sorted(RAW.glob('*-job.json')):
    job = json.loads(path.read_text(encoding='utf-8-sig'))
    if job.get('status') != 'completed':
        continue
    if 'images' not in job.get('last_response', {}):
        continue  # Masked single-frame corrections have their own verifier.
    key = path.name.removesuffix('-job.json')
    if not re.fullmatch(r'(.+)-(idle|attack)(?:-v\d+)?', key):
        continue
    sources[key] = {'images': job['last_response']['images'], 'job_id': job['id'], 'usage': job.get('usage')}
for key, source in sources.items():
    destination = ROOT / 'base' / key
    destination.mkdir(parents=True, exist_ok=True)
    frames, frame_records = [], []
    payloads = [path.read_bytes() for path in source['paths']] if 'paths' in source else [base64.b64decode(record['base64'].split(',')[-1]) for record in source['images']]
    for index, payload in enumerate(payloads):
        frame = Image.open(io.BytesIO(payload)).convert('RGBA')
        assert frame.size == (256, 256), (key, index, frame.size)
        target = destination / f'{index:03d}.png'
        if not target.exists() or target.read_bytes() != payload:
            target.write_bytes(payload)
        bounds = frame.getchannel('A').getbbox()
        assert bounds, (key, index, 'empty frame')
        frame_records.append({'index': index, 'png_sha256': sha(payload), 'rgba_sha256': sha(frame.tobytes()), 'bounds': bounds,
                              'margin': min(bounds[0], bounds[1], 256-bounds[2], 256-bounds[3])})
        frames.append(frame)
    loadout = re.fullmatch(r'(.+)-(idle|attack)(?:-v\d+)?', key).group(1)
    reference = Image.open(SOURCE / 'assets' / f'{loadout}.png').convert('RGBA')
    assert frames[0].tobytes() == reference.tobytes(), (key, 'first frame differs from reference')
    canonical = {}
    frame_sources = []
    for record in frame_records:
        canonical.setdefault(record['rgba_sha256'], record['index'])
        frame_sources.append(canonical[record['rgba_sha256']])
    record = {'id': key, 'frames': len(frames), 'unique_rgba': len(canonical), 'first_frame_exact': True,
              'last_frame_equals_first': frames[-1].tobytes() == frames[0].tobytes(),
              'min_margin': min(x['margin'] for x in frame_records), 'frame_sources': frame_sources,
              'records': frame_records, **{k: v for k, v in source.items() if k not in ['paths', 'images']}}
    records.append(record)
    contact = ROOT / 'contacts' / f'{key}.png'
    contact.parent.mkdir(exist_ok=True)
    sheet = Image.new('RGB', (8*160, ((len(frames)+7)//8)*184+28), '#292c33')
    draw = ImageDraw.Draw(sheet)
    draw.text((8, 6), f'{key} | {len(frames)} frames / {len(canonical)} unique | 100 ms', font=font, fill='#eee8dc')
    for index, frame in enumerate(frames):
        x,y = index%8*160, index//8*184+28
        preview = frame.resize((160,160), Image.Resampling.NEAREST)
        sheet.paste(preview,(x,y),preview)
        draw.text((x+5,y+163),f'{index:02d}',font=font,fill='#eee8dc')
    sheet.save(contact)
    print(json.dumps({k:record[k] for k in ['id','frames','unique_rgba','last_frame_equals_first','min_margin']}))
(ROOT/'frame-validation.json').write_text(json.dumps(records,indent=2)+'\n',encoding='utf-8')
