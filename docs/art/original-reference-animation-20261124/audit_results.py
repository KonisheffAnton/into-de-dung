"""Проверяет экспорт без сети; контактные листы служат только для осмотра."""
from __future__ import annotations

import base64
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
JOBS = Path('D:/Codex/home/generated_images/original-reference-animation-20261124/pixellab')
REPORT = ROOT.parents[2] / 'test_reports/original-reference-animation-20261124'


def read(path: Path):
    return json.loads(path.read_text(encoding='utf-8-sig'))


def main():
    manifest = read(ROOT / 'manifest.json')
    rows = [row for row in manifest['clips'] if row['status'] == 'completed']
    REPORT.mkdir(parents=True, exist_ok=True)
    summary = {'completed': len(rows), 'expected': 45, 'raw_frames_checked': 0,
               'raw_png_byte_exact': True, 'gif_timing_checked': 0, 'clips': [],
               'billing_generations': 0, 'billing_usd': 0}
    for row in rows:
        job = read(JOBS / row['key'] / 'job-latest.json')
        admission = read(JOBS / row['key'] / 'admission.json')
        assert job['status'] == 'completed' and job['id'] == admission['background_job_id']
        assert len(row['frames']) == len(job['last_response']['images']) == 33
        for frame, encoded in zip(row['frames'], job['last_response']['images']):
            payload = encoded['base64'].split(',')[-1]
            raw = base64.b64decode(payload, validate=True)
            assert (ROOT / frame['path']).read_bytes() == raw
            assert hashlib.sha256(raw).hexdigest() == frame['sha256_raw_png']
            with Image.open(ROOT / frame['path']) as image:
                assert image.format == 'PNG' and image.size == (256, 256)
            summary['raw_frames_checked'] += 1
        with Image.open(ROOT / row['preview_gif']) as gif:
            total = 0
            assert gif.size == (256, 256) and gif.info.get('loop') == 0
            for index in range(gif.n_frames):
                gif.seek(index)
                total += gif.info['duration']
            assert total == sum(row['durations_ms'])
        summary['gif_timing_checked'] += 1
        usage = job.get('last_response', {}).get('billing_usage', {})
        summary['billing_generations'] += usage.get('generations', 0)
        summary['billing_usd'] += usage.get('usd', 0)
        summary['clips'].append({
            'key': row['key'], 'job_id': row['job_id'],
            'first_alpha_diff': row['first_frame_alpha_differing_pixels'],
            'first_visible_rgba_diff': row['first_frame_visible_rgba_differing_pixels'],
            'edge_frames': [f['index'] for f in row['frames'] if f['touches_canvas_edge']],
            'review_notes': row.get('review_notes', []),
        })
    for class_id in ('fighter', 'shieldbearer', 'archer', 'mage', 'rogue'):
        subset = [r for r in rows if r['id'] == class_id]
        sheet = Image.new('RGB', (1280, max(1, len(subset)) * 282), '#182131')
        draw = ImageDraw.Draw(sheet)
        for index, row in enumerate(subset):
            draw.text((10, index * 282 + 5), row['key'] + ' | frames 0, 8, 16, 24, 32', fill='white')
            with Image.open(ROOT / row['filmstrip']) as film:
                sheet.paste(film.convert('RGB'), (0, index * 282 + 24))
        sheet.save(REPORT / (class_id + '-contact.png'))
    summary['complete'] = manifest['complete'] and len(rows) == 45
    (ROOT / 'audit.json').write_text(json.dumps(summary, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({k:v for k,v in summary.items() if k != 'clips'}))
    print(json.dumps({'edge_clips': [r for r in summary['clips'] if r['edge_frames']],
                      'first_frame_differences': [r for r in summary['clips'] if r['first_alpha_diff'] or r['first_visible_rgba_diff']]}))


if __name__ == '__main__':
    main()
