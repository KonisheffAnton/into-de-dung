"""Present unscaled crops of the GPU captures at the game's actual animation speed."""
from __future__ import annotations

import argparse
import json
import shutil
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
LABELS = {'idle': 'Ожидание', 'buff': 'Копание', 'death': 'Смерть'}
CROP = (400, 255, 800, 445)


def build(captures: Path) -> None:
    metadata = json.loads((captures / 'capture.json').read_text(encoding='utf-8'))
    assert metadata['failed_checks'] == 0 and metadata['pixel_exact_projection_return']
    speed = metadata['animation_speed']
    font = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 20)
    clips = {key: json.loads((HERE / 'sources' / key / 'clip.json').read_text()) for key in LABELS}
    for projection in ('2x1', '4x3'):
        frames = {key: [Image.open(captures / f'{projection}-{key}-{i:02}.png').convert('RGB').crop(CROP)
                        for i in range(33)] for key in LABELS}
        composed = []
        # 50ms preview ticks; source times include the shared production speed.
        for elapsed in range(0, 3600, 50):
            canvas = Image.new('RGB', (1200, 235), '#171c24')
            draw = ImageDraw.Draw(canvas)
            for column, (key, label) in enumerate(LABELS.items()):
                t = elapsed * speed
                if key == 'idle':
                    t %= clips[key]['duration_ms']
                index = 32
                for i, duration in enumerate(clips[key]['durations_ms']):
                    if t < duration:
                        index = i
                        break
                    t -= duration
                canvas.paste(frames[key][index], (400 * column, 45))
                draw.text((400 * column + 20, 12), label, font=font, fill='#ecedef')
            composed.append(canvas)
        # Lossless WebP is the reference; GIF is an indexed convenience preview.
        composed[0].save(HERE / f'animations-{projection}.webp', save_all=True,
                        append_images=composed[1:], duration=50, loop=0, lossless=True)
        palette_sheet = Image.new('RGB', (1200, 235 * len(composed)))
        for i, frame in enumerate(composed):
            palette_sheet.paste(frame, (0, i * 235))
        palette = palette_sheet.quantize(colors=256)
        indexed = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in composed]
        indexed[0].save(HERE / f'animations-{projection}.gif', save_all=True,
                        append_images=indexed[1:], duration=50, loop=0, optimize=True)
        composed[0].save(HERE / f'animations-{projection}-still.png')
        shutil.copy2(captures / f'{projection}-roster.png', HERE / f'roster-{projection}.png')
        shutil.copy2(captures / f'{projection}-idle-00.png', HERE / f'closeup-{projection}.png')
    shutil.copy2(captures / 'capture.json', HERE / 'capture.json')
    print('PASS: unscaled GPU crops; both projections; lossless WebP + indexed GIF previews.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('captures', type=Path)
    build(parser.parse_args().captures)
