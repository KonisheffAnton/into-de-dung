"""Compare immutable before/after GPU captures without scaling or repainting them."""
from __future__ import annotations

import argparse
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
CROP = (450, 255, 750, 445)
WIDTH = CROP[2] - CROP[0]


def build(before: Path, after: Path) -> None:
    audit = json.loads((after / 'capture.json').read_text(encoding='utf-8'))
    assert audit['failed_checks'] == 0 and audit['pixel_exact_projection_return']
    font = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 20)
    durations = [83] * 32 + [600]
    speed = audit['animation_speed']
    for projection in ('2x1', '4x3'):
        frames = []
        for i in range(33):
            canvas = Image.new('RGB', (WIDTH * 2, 235), '#171c24')
            draw = ImageDraw.Draw(canvas)
            for column, (label, folder) in enumerate((('До очистки', before), ('После очистки', after))):
                image = Image.open(folder / f'{projection}-buff-{i:02}.png').convert('RGB')
                canvas.paste(image.crop(CROP), (column * WIDTH, 45))
                draw.text((column * WIDTH + 20, 12), label, font=font, fill='#ecedef')
            frames.append(canvas)
        cumulative = 0.0
        previous = 0
        times = []
        gif_times = []
        gif_previous = 0
        for duration in durations:
            cumulative += duration / speed
            boundary = round(cumulative)
            times.append(boundary - previous)
            previous = boundary
            gif_boundary = round(cumulative / 10) * 10
            gif_times.append(gif_boundary - gif_previous)
            gif_previous = gif_boundary
        frames[0].save(HERE / f'dig-{projection}.webp', save_all=True,
                       append_images=frames[1:], duration=times, loop=0, lossless=True)
        sheet = Image.new('RGB', (WIDTH * 2, 235 * len(frames)))
        for i, frame in enumerate(frames):
            sheet.paste(frame, (0, i * 235))
        palette = sheet.quantize(colors=256)
        indexed = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]
        indexed[0].save(HERE / f'dig-{projection}.gif', save_all=True,
                        append_images=indexed[1:], duration=gif_times, loop=0, optimize=True)
        frames[13].save(HERE / f'dig-{projection}-frame13.png')
    print('PASS: before/after GPU crops; lossless WebP and fixed-palette GIF.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('before', type=Path)
    parser.add_argument('after', type=Path)
    args = parser.parse_args()
    build(args.before, args.after)
