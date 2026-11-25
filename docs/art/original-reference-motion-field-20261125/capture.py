"""Renders the nine animation groups using the existing isolated game copy."""
from pathlib import Path
import hashlib,json,os,shutil,subprocess

ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[2]
RUN=REPO/'test_reports/demo-af2fb65c609a4f0ba092ac98af420c2f'
PROJECT=RUN/'project'
REPORT=REPO/'test_reports/original-reference-motion-field-20261125'
GODOT=Path('D:/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe')

def main():
    assert PROJECT.resolve().is_relative_to((REPO/'test_reports').resolve()) and (PROJECT/'project.godot').is_file()
    REPORT.mkdir(parents=True,exist_ok=True)
    names=subprocess.check_output(['git','ls-files','-z','--','scripts','scenes','assets','project.godot'],cwd=REPO).decode().split('\0')
    checked=[]
    for name in filter(None,names):
        if name.endswith('.uid'):continue
        a,b=REPO/name,PROJECT/name
        assert b.is_file() and a.read_bytes()==b.read_bytes(),'Stale isolated runtime '+name
        checked.append({'path':name,'sha256':hashlib.sha256(a.read_bytes()).hexdigest()})
    shutil.copyfile(ROOT/'capture_motion.gd',PROJECT/'tools/demo/capture_reference_motion.gd')
    env=os.environ.copy();env['APPDATA']=str(RUN/'profile')
    startup=subprocess.STARTUPINFO();startup.dwFlags|=subprocess.STARTF_USESHOWWINDOW;startup.wShowWindow=0
    command=[str(GODOT),'--path',str(PROJECT),'--screen','0','--script','res://tools/demo/capture_reference_motion.gd','--',
             '--package='+str(ROOT),'--captures='+str(REPORT)]
    with (REPORT/'capture.log').open('w',encoding='utf-8') as log:
        result=subprocess.run(command,env=env,startupinfo=startup,creationflags=subprocess.CREATE_NO_WINDOW,stdout=log,stderr=subprocess.STDOUT,timeout=300)
    log=(REPORT/'capture.log').read_text(encoding='utf-8')
    print(log)
    assert result.returncode==0 and not any(x in log for x in ['SCRIPT ERROR:','Parse Error:','ERROR:'])
    report=json.loads((REPORT/'capture.json').read_text(encoding='utf-8'))
    assert not report['failed_checks'] and report['snapshot_unchanged']
    assert len(report['groups'])==9 and sum(len(g['frames']) for g in report['groups'])==297
    assert (REPORT/'field-empty.png').read_bytes()==(ROOT.parent/'original-reference-saturated-20261125/field-gpu-empty.png').read_bytes()
    (REPORT/'checked-runtime.json').write_text(json.dumps(checked,indent=2),encoding='utf-8')
    shutil.copyfile(REPORT/'capture.json',ROOT/'capture.json')
    print('PASS:297 GPU frames; unchanged field/runtime/state; checked runtime files',len(checked))

if __name__=='__main__':main()
