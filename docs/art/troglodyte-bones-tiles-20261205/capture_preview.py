"""Capture the local Canvas preview and its projection return with headless Edge."""
from pathlib import Path
import argparse
import hashlib
import json
import subprocess
from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--cache', required=True, type=Path)
    parser.add_argument('--edge', type=Path, default=Path(
        'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'))
    args = parser.parse_args()
    args.cache.mkdir(parents=True, exist_ok=True)
    manifest = json.loads((ROOT / 'sources.json').read_text(encoding='utf-8'))
    for row in manifest['sources'].values():
        assert hashlib.sha256((ROOT / row['copy']).read_bytes()).hexdigest() == row['sha256']
    completed = subprocess.run(['node', str(ROOT / 'capture_browser.mjs'),
                                str(ROOT), str(args.cache), str(args.edge)],
                               capture_output=True, timeout=55,
                               creationflags=getattr(subprocess, 'CREATE_NO_WINDOW', 0))
    (args.cache / 'capture-node.log').write_bytes(completed.stdout + completed.stderr)
    assert completed.returncode == 0, completed.stderr.decode('utf-8', errors='replace')
    browser = json.loads((ROOT / 'browser-capture.json').read_text(encoding='utf-8'))
    assert browser['switchPass'] is True
    states = browser['states']
    for name, height in [('map-2x1.png', 760), ('map-4x3.png', 920), ('switch-check.png', 760)]:
        assert Image.open(ROOT / name).size == (1800, height)
    before = Image.open(ROOT / 'map-2x1.png').convert('RGB')
    returned = Image.open(ROOT / 'switch-check.png').convert('RGB')
    assert ImageChops.difference(before, returned).getbbox() is None
    proof = {'source_sha256_verified': True, 'new_generations': 0,
             'game_modified': False, 'states': states,
             'projection_return_pixels_exact': True,
             'renderer': 'standalone HTML Canvas; headless Edge; not Godot runtime',
             'screenshots': {name: hashlib.sha256((ROOT / name).read_bytes()).hexdigest()
                             for name in ['map-2x1.png', 'map-4x3.png', 'switch-check.png']}}
    (ROOT / 'capture.json').write_bytes((json.dumps(proof, ensure_ascii=False, indent=2) + '\n').encode())
    print(json.dumps({'captures': 3, 'source_hashes': 'PASS', 'pixel_exact_return': True}))


if __name__ == '__main__':
    main()
