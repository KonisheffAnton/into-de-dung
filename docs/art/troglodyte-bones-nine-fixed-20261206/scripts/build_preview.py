from pathlib import Path
import hashlib, json, shutil

R = Path(__file__).resolve().parent
P = Path('D:/Games/into-de-dung')
OLD = P / 'docs/art/troglodyte-bones-whole-nine-20261206'
FIXED = P / 'docs/art/troglodyte-a1-mouth-fix-20261206/after'
V = R / 'preview'
TASK = json.loads((R / 'task.json').read_text(encoding='utf-8'))
sha = lambda path: hashlib.sha256(path.read_bytes()).hexdigest()

def write_json(path: Path, value: object) -> None:
    path.write_bytes((json.dumps(value, ensure_ascii=False, indent=2) + '\n').encode('utf-8'))

def copy_exact(source: Path, relative: str, records: list[dict[str, str]]) -> str:
    output = V / relative
    output.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, output)
    source_hash = sha(source)
    assert sha(output) == source_hash, f'Copied file differs: {source}'
    records.append({'source': str(source), 'copy': relative, 'sha256': source_hash})
    return relative

# Защищённые runtime-ассеты и исходные клипы должны оставаться неизменными,
# чтобы галерея показывала ровно выбранные источники.
for relative, expected in TASK['runtime_protected'].items():
    assert sha(P / relative) == expected, f'Protected runtime hash mismatch: {relative}'
for relative, expected in TASK['protected_clip_files'].items():
    assert sha(P / relative) == expected, f'Protected clip hash mismatch: {relative}'

V.mkdir(parents=True, exist_ok=True)
records: list[dict[str, str]] = []
data = {
    'frame_size': 256,
    'columns': 8,
    'anchor': [128, 200],
    'zoom': 2.5,
    'geometry': {
        'native_tile_width': 128,
        'native_tile_heights': {'2:1': 64, '4:3': 96},
        'native_depth': 64,
        'actor_scales': {'troglodyte': 0.3, 'warrior': 0.4},
    },
    'textures': {}, 'ordinary': {}, 'groups': [],
}
for name in ['floor', 'masonry']:
    data['textures'][name] = copy_exact(
        OLD / 'preview' / 'assets' / f'{name}.png', f'assets/{name}.png', records)
data['warrior'] = {
    'atlas': copy_exact(OLD / 'preview/assets/warrior.png', 'assets/warrior.png', records),
    'frame_count': 1, 'columns': 1, 'durations_ms': [1000],
}
labels = {'idle': 'Ожидание', 'death': 'Смерть', 'dig': 'Копание'}
old_manifest = json.loads((OLD / 'preview/manifest.json').read_text(encoding='utf-8'))
for action in ['idle', 'death', 'dig']:
    ordinary = old_manifest['ordinary'][action]
    atlas = copy_exact(OLD / 'preview' / ordinary['atlas'], f'assets/ordinary/{action}.png', records)
    durations = ordinary['durations_ms']
    assert len(durations) == 33, f'Ordinary frame count mismatch: {action}'
    data['ordinary'][action] = {
        'atlas': atlas, 'frame_count': 33, 'columns': 8, 'durations_ms': durations,
    }
    group = {
        'id': f'match-{action}', 'model': 'all', 'action': action,
        'label': labels[action] + ' · цельные анимации', 'variants': [],
    }
    for model in ['A1', 'B3', 'C1']:
        key = f'{model}-{action}'
        source_dir = FIXED if key == 'A1-dig' else OLD / 'clips' / key
        meta = json.loads((source_dir / 'clip.json').read_text(encoding='utf-8'))
        assert len(meta['durations_ms']) == 33, f'Expected 33 frames: {key}'
        if key != 'A1-dig':
            record = next(item for item in TASK['clips'] if item['key'] == key)
            assert meta['durations_ms'] == record['durations_ms'], f'Duration mismatch: {key}'
        atlas = copy_exact(source_dir / 'spritesheet.png', f'assets/candidates/{key}.png', records)
        group['variants'].append({
            'key': key, 'model': model, 'atlas': atlas,
            'frame_count': 33, 'columns': 8, 'durations_ms': meta['durations_ms'],
        })
    data['groups'].append(group)
assert len(records) == 15, f'Expected 15 exact PNG copies, got {len(records)}'
write_json(V / 'manifest.json', data)
(V / 'data.js').write_bytes(('window.TILE_DATA = ' + json.dumps(data, ensure_ascii=False) + ';\n').encode('utf-8'))
write_json(V / 'sources.json', records)
print('PASS: 9 clips, 3 rows, 15 exact PNG copies, 33 frames per clip, protected hashes verified.')