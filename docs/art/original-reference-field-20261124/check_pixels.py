"""Сверяет GPU-пиксели фигур и неизменность поля за пределами их холстов."""
from pathlib import Path
import json, math
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent

def main():
    data = json.loads((ROOT / 'capture.json').read_text(encoding='utf-8'))
    actual = np.asarray(Image.open(ROOT / 'field-gpu.png').convert('RGBA'))
    empty = np.asarray(Image.open(ROOT / 'field-gpu-empty.png').convert('RGBA'))
    areas = np.zeros(actual.shape[:2], dtype=bool)
    figures = []
    for row in data['figures']:
        source = np.asarray(Image.open(row['source']).convert('RGBA'))
        x, y = row['canvas_origin']
        sx, sy = row['canvas_scale']
        left, top = math.floor(x), math.floor(y)
        right, bottom = math.ceil(x + 256 * sx), math.ceil(y + 256 * sy)
        areas[top:bottom, left:right] = True
        count, mismatches = 0, 0
        for py in range(top, bottom):
            iy = math.floor((py + 0.5 - y) / sy)
            if not 0 <= iy < 256:
                continue
            for px in range(left, right):
                ix = math.floor((px + 0.5 - x) / sx)
                if not 0 <= ix < 256 or source[iy, ix, 3] != 255:
                    continue
                count += 1
                mismatches += int(not np.array_equal(actual[py, px, :3], source[iy, ix, :3]))
        figures.append({'id': row['id'], 'opaque_screen_pixels': count, 'rgb_mismatches': mismatches})
    outside = int(np.count_nonzero(np.any(actual != empty, axis=2) & ~areas))
    result = {'figures': figures, 'changed_pixels_outside_figure_canvases': outside,
              'passed': outside == 0 and all(r['opaque_screen_pixels'] > 0 and r['rgb_mismatches'] == 0 for r in figures)}
    (ROOT / 'pixel-check.json').write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    print(json.dumps(result))
    assert result['passed']

if __name__ == '__main__':
    main()
