"""Publish sanitized edit provenance; keep credentials and base64 receipts external."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RAW = Path('D:/Codex/home/generated_images/mannequin-loadouts-20261207')
jobs = []
for path in sorted(RAW.glob('*-job.json')):
    result = json.loads(path.read_text(encoding='utf-8-sig'))
    key = path.name.removesuffix('-job.json')
    request_path = RAW / (key + '-request.json')
    request = json.loads(request_path.read_text(encoding='utf-8-sig'))
    jobs.append({
        'id': key, 'job_id': result['id'], 'status': result['status'],
        'route': '/edit-image-pixen', 'seed': request.get('seed'),
        'description': request['description'], 'usage': result.get('usage'),
    })
assert len({job['job_id'] for job in jobs}) == len(jobs)
assert all(job['status'] == 'completed' for job in jobs)
total = sum(job['usage']['generations'] for job in jobs)
balances = {when: json.loads((RAW / f'balance-{when}.json').read_text(encoding='utf-8-sig'))['subscription']['generations'] for when in ['before', 'after']}
assert balances['before'] - balances['after'] == total
routes = {json.loads(path.read_text(encoding='utf-8-sig'))['route'] for path in RAW.glob('*-started.json')}
assert routes == {'/edit-image-pixen'}
data = {'provider': 'PixelLab', 'raw_receipts': str(RAW), 'jobs': jobs,
        'completed_jobs': len(jobs), 'generations': total,
        'generation_balance': balances, 'admission_routes': sorted(routes),
        'animation_jobs': 0, 'local_failed_preparation': {
            'id': 'dagger', 'reason': 'description exceeded 500 characters; no request body and no admitted job',
            'generations': 0},
        'rejected_revisions': {
            'dual-axes': 'undershirt missing', 'mace': 'head too large for one-handed weapon',
            'mace-v2': 'both weapons removed', 'mace-v3': 'extra detached weapon parts',
            'greatmace': 'head reads as a hammer',
            'crossbow': 'stock and bolt rail unclear'}}
(ROOT / 'usage.json').write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print(json.dumps({'completed_jobs': len(jobs), 'generations': total, 'animation_jobs': 0}))
