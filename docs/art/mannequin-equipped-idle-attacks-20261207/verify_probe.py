"""Check preserved prior animations, masked source correction, and task boundary."""
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
REPORT = REPO / 'test_reports/mannequin-equipped-idle-attacks-20261207'
rgba = lambda path: Image.open(path).convert('RGBA')
sha = lambda path: hashlib.sha256(path.read_bytes()).hexdigest()
results = {}
for weapon, package, group_id in [
    ('sword', 'mannequin-neutral-hand-map-20261206', 'neutral'),
    ('greatsword', 'mannequin-attacks-refined-20261206', 'greatsword'),
]:
    prior = ROOT.parent / package
    manifest = json.loads((prior / 'manifest.json').read_text(encoding='utf-8'))
    group = next(group for group in manifest['groups'] if group['id'] == group_id)
    count = 0
    for head in ('h1', 'h2'):
        for armor in ('a1', 'a2'):
            old_id = f'{group_id}-{head}-{armor}'
            item = next(item for item in group['items'] if item['id'] == old_id)
            atlas = rgba(prior / item.get('atlasPath', f'assets/{old_id}.png'))
            for i, index in enumerate(item['frameSources']):
                cell = atlas.crop((index % 8 * 256, index // 8 * 256, index % 8 * 256 + 256, index // 8 * 256 + 256))
                actual = rgba(ROOT / 'composites' / f'{weapon}-{head}-{armor}-attack' / f'{i:03}.png')
                assert cell.tobytes() == actual.tobytes(), (weapon, head, armor, i)
                count += 1
    results[f'{weapon}_prior_rendered_frames_exact'] = count

before = rgba(ROOT / 'ranged-fixes/before/bow.png')
after = rgba(ROOT / 'ranged-fixes/after/bow.png')
mask = Image.open(ROOT / 'ranged-fixes/masks/bow.png').convert('L')
outside = mask.point(lambda value: 0 if value else 255)
assert all(ImageChops.multiply(channel, outside).getbbox() is None for channel in ImageChops.difference(before, after).split())
results['bow_changed_pixels'] = sum(a != b for a, b in zip(before.get_flattened_data(), after.get_flattened_data()))
results['bow_pixels_outside_mask_exact'] = True
assert sha(ROOT / 'ranged-fixes/before/crossbow.png') == sha(ROOT.parent / 'mannequin-loadouts-20261207/assets/crossbow.png')
results['crossbow_unchanged'] = True
baseline = json.loads((REPORT / 'baseline.json').read_text(encoding='utf-8'))
failures = [path for path, digest in baseline['protected'].items() if not (REPO / path).is_file() or sha(REPO / path) != digest]
assert not failures, failures
results['protected_hashes_exact'] = len(baseline['protected'])
(ROOT / 'preservation-validation.json').write_text(json.dumps(results, indent=2) + '\n', encoding='utf-8')
print(json.dumps(results))
