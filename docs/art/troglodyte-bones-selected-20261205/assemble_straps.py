"""Reproduce final weapon attachments from the saved PixelLab output; no API."""
from pathlib import Path
import hashlib
import json
from PIL import Image, ImageChops

R = Path(__file__).resolve().parent
raw_path = R / 'pixellab/bone-straps-1/raw.png'
raw = Image.open(raw_path).convert('RGBA')
assert raw.size == (512, 512)
plan = json.loads((R / 'straps-plan.json').read_text(encoding='utf-8'))
(R / 'equipped').mkdir(exist_ok=True)
rows = []
for entry in plan['edits']:
    name = entry['name']
    source_path = R / 'results' / f'{name}.png'
    src = Image.open(source_path).convert('RGBA')
    original = Image.open(R / 'sources' / f'{name}.png').convert('RGBA')
    mask = Image.open(R / entry['mask']).convert('L')
    assert set(mask.tobytes()) <= {0, 255}
    x, y = entry['cell_offset']
    patch = raw.crop((x, y, x + 256, y + 256))
    result = Image.composite(patch, src, mask)
    changed = [(x, y) for y in range(256) for x in range(256)
               if src.getpixel((x, y)) != result.getpixel((x, y))]
    assert changed and all(mask.getpixel(p) == 255 for p in changed)
    for rect in entry['protected_boxes']:
        x1, y1, x2, y2 = rect
        box = (x1, y1, x2 + 1, y2 + 1)
        assert src.crop(box).tobytes() == result.crop(box).tobytes()
        assert original.crop(box).tobytes() == result.crop(box).tobytes()
    # Both editing stages are weapon-only; preserve all other RGBA exactly.
    combined_mask = mask
    if name != 'A1':
        shape_mask = Image.open(R / 'model' / f'{name}-weapon-mask.png').convert('L')
        combined_mask = ImageChops.lighter(mask, shape_mask)
    assert all(combined_mask.getpixel((x, y)) == 255
               for y in range(256) for x in range(256)
               if original.getpixel((x, y)) != result.getpixel((x, y)))
    result_path = R / 'equipped' / f'{name}.png'
    result.save(result_path)
    rows.append({
        'variant': name,
        'changed_pixels_from_shape_stage': len(changed),
        'mask': entry['mask'],
        'outside_straps_mask_rgba_exact': True,
        'outside_combined_weapon_masks_rgba_exact_to_original': True,
        'protected_boxes_rgba_exact_to_original': True,
        'baseline_sha256': hashlib.sha256(source_path.read_bytes()).hexdigest(),
        'mask_sha256': hashlib.sha256((R / entry['mask']).read_bytes()).hexdigest(),
        'result_sha256': hashlib.sha256(result_path.read_bytes()).hexdigest(),
        'alpha_bbox': result.getchannel('A').getbbox(),
    })
proof = {
    'job_id': '4bca2bf2-641c-43b4-b3a1-4c6b28a20a65',
    'provider_image': 'image (raw.png)',
    'raw_sha256': hashlib.sha256(raw_path.read_bytes()).hexdigest(),
    'final_directory': 'equipped',
    'intermediate_directory': 'results',
    'results': rows,
    'method': 'Only binary-mask pixels copied from PixelLab. No scaling, pose or hand edits.',
}
(R / 'straps-validation.json').write_bytes(
    (json.dumps(proof, indent=2) + '\n').encode('utf-8'))
print(json.dumps(proof, indent=2))
