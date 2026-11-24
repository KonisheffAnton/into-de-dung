"""GPU-показ в уже импортированной изолированной копии; root не запускается."""
from pathlib import Path
import hashlib, json, os, shutil, subprocess

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
RUN = REPO / 'test_reports/demo-af2fb65c609a4f0ba092ac98af420c2f'
PROJECT = RUN / 'project'
REPORT = REPO / 'test_reports/original-reference-field-20261124'
GODOT = Path('D:/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe')

def main():
    assert PROJECT.resolve().is_relative_to((REPO / 'test_reports').resolve())
    assert (PROJECT / 'project.godot').is_file()
    REPORT.mkdir(parents=True, exist_ok=True)
    names = subprocess.check_output(['git', 'ls-files', '-z', '--', 'scripts', 'scenes', 'assets', 'project.godot'], cwd=REPO).decode().split('\0')
    checked = []
    for name in filter(None, names):
        if name.endswith('.uid'):
            continue
        source, copy = REPO / name, PROJECT / name
        assert copy.is_file() and source.read_bytes() == copy.read_bytes(), 'Stale runtime copy: ' + name
        checked.append({'path': name, 'sha256': hashlib.sha256(source.read_bytes()).hexdigest()})
    target = PROJECT / 'tools/demo/capture_original_reference.gd'
    shutil.copyfile(ROOT / 'capture.gd', target)
    env = os.environ.copy()
    env['APPDATA'] = str(RUN / 'profile')
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = 0
    cmd = [str(GODOT), '--path', str(PROJECT), '--screen', '0', '--script', 'res://tools/demo/capture_original_reference.gd', '--',
           '--captures=' + str(REPORT), '--models=' + str(ROOT.parent / 'original-reference-animation-20261124/models')]
    result = subprocess.run(cmd, env=env, startupinfo=startup, creationflags=subprocess.CREATE_NO_WINDOW, capture_output=True, timeout=180)
    log = (result.stdout + result.stderr).decode('utf-8', 'replace')
    (REPORT / 'capture.log').write_text(log, encoding='utf-8')
    print(log)
    assert result.returncode == 0 and not any(s in log for s in ('SCRIPT ERROR:', 'Parse Error:', 'ERROR:'))
    (REPORT / 'checked-runtime.json').write_text(json.dumps(checked, indent=2), encoding='utf-8')
    for name in ['field-gpu.png', 'field-gpu-empty.png', 'capture.json']:
        shutil.copyfile(REPORT / name, ROOT / name)
    print('PASS: current runtime files checked:', len(checked))

if __name__ == '__main__':
    main()
