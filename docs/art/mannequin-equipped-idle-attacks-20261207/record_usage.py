"""Summarize receipts without embedded images, credentials, or remote image URLs."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RAW = Path('D:/Codex/home/generated_images/mannequin-equipped-idle-attacks-20261207')
records = []
for path in sorted(RAW.glob('*-admission.json')):
    admission = json.loads(path.read_text(encoding='utf-8-sig'))
    key = path.name.removesuffix('-admission.json')
    job_key = key.replace('-retry', '')
    receipt = RAW / f'{job_key}-job.json'
    job = json.loads(receipt.read_text(encoding='utf-8-sig')) if receipt.exists() else {}
    status = job.get('status', admission.get('status'))
    result = job.get('last_response') or {}
    billed = (result.get('billing_usage') or {}).get('generations')
    basis = 'provider_billing_usage'
    if '-equipment' in key:
        # Родитель составной операции возвращает USD0; стоимость задаёт admission,
        # подтверждают завершённые дочерние слои и разница итогового баланса.
        tasks = result.get('tasks') or []
        assert status != 'completed' or (len(tasks) == 4 and all(task.get('step') == 'Done' for task in tasks))
        billed = admission.get('generations') if status == 'completed' else None
        basis = 'completed_equipment_admission_and_balance'
    elif status == 'failed':
        billed = 0
        basis = 'failed_job_zero_usage'
    records.append({'name': key, 'status': status,
                    'job_id': admission.get('job_id', admission.get('background_job_id', (admission.get('background_job_ids') or [None])[0])),
                    'animation_group_id': admission.get('animation_group_id'),
                    'generations': billed, 'basis': basis,
                    'rejected_art': key in ['bow-idle-v2', 'bow-attack-v2'],
                    'receipt': path.name})
before = json.loads((RAW / 'balance-before.json').read_text())['subscription']['generations']
after_path = RAW / 'balance-after.json'
after = json.loads(after_path.read_text())['subscription']['generations'] if after_path.exists() else None
total = sum(record['generations'] or 0 for record in records)
result = {'before': before, 'after': after, 'generations': total, 'records': records,
          'equipment_estimates_not_charged': 4860,
          'failed_http_429_no_job': ['greatsword-idle-equipment-admission'],
          'imagegen_crossbow_safety_refusal_no_result': True}
if after is not None:
    assert all(record['status'] in ['completed', 'failed'] for record in records), 'Unfinished accepted job'
    assert before - after == total, (before, after, total)
    result['balance_reconciles_exactly'] = True
(ROOT / 'usage.json').write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
print(json.dumps({'total_generations': total, 'before': before, 'after': after, 'jobs': len(records)}))
