"""Rebuild the selected masked edits from immutable PixelLab outputs, without API calls."""
from pathlib import Path
import argparse
import hashlib
import io
import json
from PIL import Image, ImageChops, ImageDraw

HERE = Path(__file__).resolve().parent


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def png(image: Image.Image) -> bytes:
    stream = io.BytesIO()
    image.save(stream, format='PNG')
    return stream.getvalue()


def build(check: bool) -> None:
    recipe = json.loads((HERE / 'provenance.json').read_text(encoding='utf-8'))
    source = HERE / recipe['input']
    assert sha(source.read_bytes()) == recipe['input_sha256']
    atlas = Image.open(source).convert('RGBA')
    before = {i: atlas.crop((i % 8 * 256, i // 8 * 256, i % 8 * 256 + 256, i // 8 * 256 + 256)) for i in [5, 6, 7, 8, 13]}
    frames = {i: im.copy() for i, im in before.items()}
    masks = {i: Image.new('L', (256, 256), 0) for i in before}
    for row in recipe['patches']:
        i = row['frame']
        raw_path, mask_path = HERE / row['raw'], HERE / row['mask']
        assert sha(raw_path.read_bytes()) == row['raw_sha256']
        assert sha(mask_path.read_bytes()) == row['mask_sha256']
        generated = Image.open(raw_path).convert('RGBA')
        mask_sheet = Image.open(mask_path).convert('L')
        prior = frames[i]
        if 'restore_original_hand_box' in row:
            reference = Image.open(HERE / row['restore_reference']).convert('RGBA')
            box = tuple(row['restore_original_hand_box'])
            prior.paste(reference.crop(box), box)
            ImageDraw.Draw(masks[i]).rectangle((box[0], box[1], box[2] - 1, box[3] - 1), fill=255)
        assert sha(prior.tobytes()) == row['pre_rgba_sha256']
        size = row['cell_size']
        x, y = row['cell'] % 2 * size, row['cell'] // 2 * size
        patch = prior.copy()
        mask = Image.new('L', (256, 256), 0)
        offset = tuple(row['source_crop'][:2])
        patch.paste(generated.crop((x, y, x + size, y + size)), offset)
        mask.paste(mask_sheet.crop((x, y, x + size, y + size)), offset)
        if row['mode'] == 'rgb':
            patch.putalpha(prior.getchannel('A'))
        result = Image.composite(patch, prior, mask)
        for px, py in row.get('restore_source_pixels', []):
            assert result.getpixel((px, py)) in [(255, 255, 255, 255), (231, 212, 212, 255)]
            result.putpixel((px, py), before[i].getpixel((px, py)))
        assert sha(result.tobytes()) == row['post_rgba_sha256']
        frames[i] = result
        masks[i] = ImageChops.lighter(masks[i], mask)
    outputs = {}
    rows = []
    for i, image in frames.items():
        file, mask_file = f'repairs/{i:03}.png', f'repairs/{i:03}-mask.png'
        floor = 203 if i == 13 else 192
        upper = {5: 141, 6: 143, 7: 145, 8: 146, 13: 165}[i]
        face = (50, 55, 140, upper)
        assert image.crop(face).tobytes() == before[i].crop(face).tobytes()
        assert image.crop((0, floor, 256, 256)).tobytes() == before[i].crop((0, floor, 256, 256)).tobytes()
        for y in range(256):
            for x in range(256):
                assert before[i].getpixel((x, y)) == image.getpixel((x, y)) or masks[i].getpixel((x, y)) == 255
        outputs[file], outputs[mask_file] = png(image), png(masks[i])
        rows.append({'frame': i, 'file': file, 'file_sha256': sha(outputs[file]), 'allowed_mask': mask_file,
                     'before_rgba_sha256': sha(before[i].tobytes()), 'after_rgba_sha256': sha(image.tobytes()),
                     'protected_face_box': face, 'locked_contact_from_y': floor})
    metadata = {'base_commit': recipe['base_commit'], 'frames': rows,
                'provenance': 'provenance.json records selected provider patches and exact source-pixel restorations'}
    outputs['repairs.json'] = (json.dumps(metadata, indent=2) + '\n').encode()
    for name, data in outputs.items():
        path = HERE / name
        if check:
            assert path.read_bytes() == data, name
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
    print('PASS: 5 repairs reproduce selected provider pixels; face/eyes, contact and outside masks exact.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    build(parser.parse_args().check)
