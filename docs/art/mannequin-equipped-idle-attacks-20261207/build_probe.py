"""Preserve provider poses, normalize exact holds, and compose a bounded art trial.

No body deformation or animation synthesis is performed locally. Prior artifacts
are inputs only. The equipment export and provider receipts stay outside Git.
"""
import argparse
import base64
import hashlib
import io
import json
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
RAW = Path('D:/Codex/home/generated_images/mannequin-equipped-idle-attacks-20261207')
OLD = ROOT.parent / 'mannequin-idle-attacks-20261207'
REFINED = ROOT.parent / 'mannequin-attacks-refined-20261206'
NEUTRAL = ROOT.parent / 'mannequin-neutral-hand-map-20261206'
sys.path.insert(0, str(REFINED))
from foreground import restore_foreground
from bow_foreground import arrow_mask

IDS = json.loads((NEUTRAL / 'item-ids.json').read_text(encoding='utf-8'))
WEAPONS = [('sword', 'Меч', 'single'), ('greatsword', 'Двуручный меч', 'twohand'), ('bow', 'Лук', 'ranged')]
GROUPS = {
    'sword-idle': '21dd7be7-0dd0-4fe3-8d08-bc28349f762e',
    'sword-attack': 'ffd2f2a8-f8e4-40e3-b86d-2761617ffc9f',
    'greatsword-idle': '99a6d89d-7925-47b3-ba6f-6d75519549d5',
    'greatsword-attack': '1d8e06d3-7180-4ad5-be7d-dac151b38ce3',
    'bow-idle': '51c4edb4-7850-426c-b7e2-9420e83b797c',
    'bow-attack': 'be18156a-4b05-4fc0-8f4d-6beff3a0ffb7',
}
REUSED = {
    'sword-attack': (NEUTRAL / 'base/neutral', NEUTRAL / 'provider-layers/neutral'),
    'greatsword-attack': (REFINED / 'base/greatsword', REFINED / 'provider-layers/greatsword'),
}
sha = lambda payload: hashlib.sha256(payload).hexdigest()
write_json = lambda path, data: path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
rgba = lambda path: Image.open(path).convert('RGBA')
uri = lambda path: 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode()
FONT = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 15)


def contact(path, frames, title):
    sheet = Image.new('RGB', (8 * 192, 5 * 216 + 28), '#292c33')
    draw = ImageDraw.Draw(sheet)
    draw.text((8, 6), title, font=FONT, fill='white')
    for i, frame in enumerate(frames):
        x, y = i % 8 * 192, i // 8 * 216 + 28
        preview = frame.resize((192, 192), Image.Resampling.NEAREST)
        sheet.paste(preview, (x, y), preview)
        draw.text((x + 5, y + 194), f'{i:02}', font=FONT, fill='white')
    path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(path)


def prepare():
    records = []
    for key, group in GROUPS.items():
        target = ROOT / 'base' / key
        target.mkdir(parents=True, exist_ok=True)
        if key.startswith('bow-'):
            receipt = RAW / f'{key}-v3-job.json'
            if not receipt.exists():
                print(f'Skipping unfinished {key}')
                continue
            job = json.loads(receipt.read_text(encoding='utf-8-sig'))
            if job['status'] != 'completed':
                print(f'Skipping unfinished {key}')
                continue
            payloads = [base64.b64decode(record['base64']) for record in job['last_response']['images']]
            source = f'provider:{job["id"]}'
        else:
            source_dir = REUSED[key][0] if key in REUSED else OLD / 'base' / key
            payloads = [path.read_bytes() for path in sorted(source_dir.glob('*.png'))]
            source = source_dir.relative_to(REPO).as_posix()
        assert len(payloads) == 33, key
        frames, hashes, canonical, frame_sources = [], [], {}, []
        for i, payload in enumerate(payloads):
            (target / f'{i:03}.png').write_bytes(payload)
            frame = rgba(io.BytesIO(payload))
            assert frame.size == (256, 256) and frame.getchannel('A').getbbox(), (key, i)
            digest = sha(frame.tobytes())
            canonical.setdefault(digest, i)
            frame_sources.append(canonical[digest])
            frames.append(frame)
            hashes.append({'frame': i, 'png_sha256': sha(payload), 'rgba_sha256': digest})
        reference = ROOT / 'ranged-fixes/after/bow.png' if key.startswith('bow-') else OLD / 'assets' / f'{key.rsplit("-", 1)[0]}-reference.png'
        assert frames[0].tobytes() == rgba(reference).tobytes(), key
        records.append({'id': key, 'animation_group_id': group, 'source': source, 'frames': 33,
                        'first_frame_exact': True, 'unique_rgba': len(canonical), 'frame_sources': frame_sources, 'records': hashes})
        contact(ROOT / 'contacts/base' / f'{key}.png', frames, key)
    write_json(ROOT / 'base-validation.json', records)
    print(json.dumps({'prepared': len(records), 'frames': len(records) * 33}))


def compose():
    records = {record['id']: record for record in json.loads((ROOT / 'base-validation.json').read_text(encoding='utf-8'))}
    assert set(records) == set(GROUPS), 'All six source clips must be ready'
    archive_path = RAW / 'equipment-probe-final.zip'
    with zipfile.ZipFile(archive_path) as archive:
        meta_bytes = archive.read('outfit.json')
        meta = json.loads(meta_bytes)
        assert meta['draw_order'][:2] == ['top', 'head']
        (ROOT / 'outfit.json').write_bytes(meta_bytes)
        provider_items = {item['item_id']: item for item in meta['items']}
        for key, group_id in GROUPS.items():
            for item in ('h1', 'h2', 'a1', 'a2'):
                (ROOT / 'provider-layers' / key / item).mkdir(parents=True, exist_ok=True)
            if key in REUSED:
                for item in ('h1', 'h2', 'a1', 'a2'):
                    for i in range(33):
                        shutil.copyfile(REUSED[key][1] / item / f'{i:03}.png', ROOT / 'provider-layers' / key / item / f'{i:03}.png')
            else:
                animation = next(a for a in meta['animations'] if a['animation_group_id'] == group_id)
                direction = animation['directions']['south-east']
                assert direction['frames'] == 33 and set(IDS.values()).issubset(direction['items_on']), key
                suffix = f'animations/{animation["folder"]}/south-east'
                for i in range(33):
                    body = rgba(ROOT / 'base' / key / f'{i:03}.png')
                    exported = rgba(io.BytesIO(archive.read(f'bare/{suffix}/frame_{i:03}.png')))
                    assert body.tobytes() == exported.tobytes(), (key, i, 'export body differs')
                    for item in ('h1', 'h2', 'a1', 'a2'):
                        payload = archive.read(f'{provider_items[IDS[item]]["folder"]}/{suffix}/frame_{i:03}.png')
                        (ROOT / 'provider-layers' / key / item / f'{i:03}.png').write_bytes(payload)
            subprocess.run([sys.executable, str(REFINED / 'stabilize_layers.py'),
                            '--base-dir', str(ROOT / 'base' / key), '--layers-dir', str(ROOT / 'provider-layers' / key),
                            '--output-dir', str(ROOT / 'layers' / key), '--report', str(ROOT / f'stability-{key}.json')], check=True)

    assets = ROOT / 'assets'
    assets.mkdir(exist_ok=True)
    items, checks, timelines = [], [], {}
    for weapon, label, category in WEAPONS:
        for head in ('h1', 'h2'):
            for armor in ('a1', 'a2'):
                item_id = f'{weapon}-{head}-{armor}'
                reference = assets / f'{item_id}-reference.png'
                shutil.copyfile(ROOT / 'base' / f'{weapon}-idle/000.png', reference)
                item = {'id': item_id, 'label': f'{label} · {head.upper()} + {armor.upper()}', 'group': category,
                        'anchor': [128, 198], 'scale': .4, 'referenceImage': uri(reference),
                        'referencePath': reference.relative_to(ROOT).as_posix(), 'clips': {}}
                for mode in ('idle', 'attack'):
                    clip = f'{weapon}-{mode}'
                    target = ROOT / 'composites' / f'{item_id}-{mode}'
                    target.mkdir(parents=True, exist_ok=True)
                    frames, canonical, sources, bounds = [], {}, [], []
                    for i in range(33):
                        body = rgba(ROOT / 'base' / clip / f'{i:03}.png')
                        top = rgba(ROOT / 'layers' / clip / armor / f'{i:03}.png')
                        helmet = rgba(ROOT / 'layers' / clip / head / f'{i:03}.png')
                        composite = Image.alpha_composite(Image.alpha_composite(body, top), helmet)
                        before = composite.copy()
                        composite, mask = restore_foreground(weapon if mode == 'attack' else '', i, body, composite)
                        if weapon == 'bow' and mode == 'attack':
                            mask = arrow_mask(i, body, ImageChops.lighter(top.getchannel('A'), helmet.getchannel('A')), composite)
                            composite.paste(body, (0, 0), mask)
                            mask_dir = ROOT / 'foreground/bow-attack' / item_id
                            mask_dir.mkdir(parents=True, exist_ok=True)
                            mask.save(mask_dir / f'{i:03}.png')
                        diff = ImageChops.difference(composite, before)
                        outside = mask.point(lambda v: 0 if v else 255)
                        assert all(ImageChops.multiply(ch, outside).getbbox() is None for ch in diff.split())
                        assert all(ImageChops.multiply(ch, mask).getbbox() is None for ch in ImageChops.difference(composite, body).split())
                        occupied = ImageChops.lighter(top.getchannel('A'), helmet.getchannel('A')).point(lambda v: 0 if v else 255)
                        assert all(ImageChops.multiply(ch, occupied).getbbox() is None for ch in ImageChops.difference(body, composite).split()), (item_id, mode, i)
                        composite.save(target / f'{i:03}.png')
                        digest = sha(composite.tobytes())
                        canonical.setdefault(digest, i)
                        sources.append(canonical[digest])
                        bounds.append(composite.getchannel('A').getbbox())
                        frames.append(composite)
                    # Идентичная исходная поза должна давать идентичный одетый кадр.
                    for i, src in enumerate(records[clip]['frame_sources']):
                        assert frames[i].tobytes() == frames[src].tobytes(), (clip, item_id, i, src)
                    atlas = Image.new('RGBA', (2048, 1280))
                    for i, frame in enumerate(frames):
                        atlas.paste(frame, (i % 8 * 256, i // 8 * 256))
                        assert atlas.crop((i % 8 * 256, i // 8 * 256, i % 8 * 256 + 256, i // 8 * 256 + 256)).tobytes() == frame.tobytes()
                    atlas_path = assets / f'{item_id}-{mode}.png'
                    atlas.save(atlas_path)
                    item['clips'][mode] = {'image': uri(atlas_path), 'imagePath': atlas_path.relative_to(ROOT).as_posix(),
                                          'clipId': f'{item_id}-{mode}', 'frameCount': 33, 'columns': 8, 'frameWidth': 256,
                                          'frameHeight': 256, 'frameMs': 100, 'frameSources': sources, 'bounds': bounds}
                    contact(ROOT / 'contacts' / f'{item_id}-{mode}.png', frames, f'{label} {head.upper()} {armor.upper()} / {mode}')
                    timelines[(item_id, mode)] = frames
                    checks.append({'id': item_id, 'mode': mode, 'frames': 33, 'unique_rgba': len(canonical),
                                   'exact_body_holds_preserved': True, 'outside_equipment_unchanged': True,
                                   'source_blade_foreground_preserved': weapon == 'greatsword' and mode == 'attack'})
                items.append(item)
    for key in ('floor', 'masonry'):
        shutil.copyfile(OLD / 'assets' / f'{key}.png', assets / f'{key}.png')
    slots = json.loads((OLD / 'manifest.json').read_text(encoding='utf-8'))['slots']
    data = {'items': items, 'slots': slots, 'tile': {'nativeWidth': 128, 'floor': uri(assets / 'floor.png'), 'masonry': uri(assets / 'masonry.png')}}
    (ROOT / 'animation-data.js').write_text('window.ANIMATION_DATA = ' + json.dumps(data, ensure_ascii=False) + ';\n', encoding='utf-8')
    manifest_items = []
    for item in items:
        clean = {k: v for k, v in item.items() if k not in ('referenceImage', 'clips')}
        clean['clips'] = {mode: {k: v for k, v in clip.items() if k != 'image'} for mode, clip in item['clips'].items()}
        manifest_items.append(clean)
    write_json(ROOT / 'manifest.json', {'items': manifest_items, 'slots': slots, 'tile': {'nativeWidth': 128}, 'scope': 'three_weapon_probe'})
    write_json(ROOT / 'validation.json', {'checks': checks, 'composed_frames': len(checks) * 33, 'walking_created': False, 'runtime_integration': False})
    media(timelines)
    print(json.dumps({'clips': len(checks), 'frames': len(checks) * 33, 'items': len(items)}))


def media(timelines):
    checks = []
    for weapon, label, _ in WEAPONS:
        for mode, title in [('idle', 'Ожидание'), ('attack', 'Атака')]:
            frames = []
            for i in range(33):
                sheet = Image.new('RGB', (1024, 324), '#292c33')
                draw = ImageDraw.Draw(sheet)
                draw.text((12, 8), f'{label} · {title} · четыре комплекта', font=FONT, fill='#eee8dc')
                for n, (head, armor) in enumerate((('h1', 'a1'), ('h1', 'a2'), ('h2', 'a1'), ('h2', 'a2'))):
                    draw.text((n * 256 + 12, 32), f'{head.upper()} + {armor.upper()}', font=FONT, fill='#eee8dc')
                    frame = timelines[(f'{weapon}-{head}-{armor}', mode)][i]
                    sheet.paste(frame, (n * 256, 60), frame)
                frames.append(sheet)
            path = ROOT / f'{weapon}-{mode}.webp'
            frames[0].save(path, save_all=True, append_images=frames[1:], duration=100, loop=0, lossless=True, method=4)
            palette = Image.new('RGB', (1024, 324 * 33))
            for i, frame in enumerate(frames):
                palette.paste(frame, (0, i * 324))
            palette = palette.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
            quantized = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
            gif = ROOT / f'{weapon}-{mode}.gif'
            quantized[0].save(gif, save_all=True, append_images=quantized[1:], duration=100, loop=0, optimize=False, disposal=1)
            frames[0].save(ROOT / f'{weapon}-{mode}-still.png')
            for file, expected in ((path, frames), (gif, [frame.convert('RGB') for frame in quantized])):
                decoded, exposed = Image.open(file), []
                for j in range(decoded.n_frames):
                    decoded.seek(j)
                    frame = decoded.convert('RGB')
                    duration = decoded.info.get('duration', 100)
                    assert duration % 100 == 0
                    exposed.extend([frame.copy()] * (duration // 100))
                assert len(exposed) == 33 and all(a.tobytes() == b.tobytes() for a, b in zip(exposed, expected)), file
                checks.append({'file': file.name, 'exposures': 33, 'duration_ms': 3300, 'exact_encoded_timeline': True})
    write_json(ROOT / 'media-validation.json', checks)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('stage', choices=['prepare', 'compose'])
    args = parser.parse_args()
    prepare() if args.stage == 'prepare' else compose()
