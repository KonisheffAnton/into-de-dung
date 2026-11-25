"""Capture approved runtime visuals in a verified existing isolated checkout."""
from pathlib import Path
import hashlib,json,os,shutil,subprocess

PACKAGE=Path(__file__).resolve().parent
REPO=PACKAGE.parents[2]
RUN=REPO/'test_reports/demo-57533e886a6647eeb671a3db87214bf0'
PROJECT=RUN/'project'
REPORT=REPO/'test_reports/movement-arrow-approved-20261125'
GODOT=Path('D:/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe')
BACKGROUND=PACKAGE.parent/'original-reference-saturated-20261125/field-gpu-empty.png'

def main():
    assert PROJECT.resolve().is_relative_to((REPO/'test_reports').resolve())
    assert (PROJECT/'project.godot').is_file()
    REPORT.mkdir(parents=True,exist_ok=True)
    names=subprocess.check_output(['git','ls-files','-z','--','scripts','scenes','assets','project.godot'],cwd=REPO).decode().split('\0')
    checked=[]
    for name in filter(None,names):
        if name.endswith('.uid'):continue
        a,b=REPO/name,PROJECT/name
        assert b.is_file() and a.read_bytes()==b.read_bytes(),'Stale isolated runtime: '+name
        checked.append({'path':name,'sha256':hashlib.sha256(a.read_bytes()).hexdigest()})
    shutil.copyfile(PACKAGE/'capture_approved.gd',PROJECT/'tools/demo/capture_approved_arrows.gd')
    env=os.environ.copy();env['APPDATA']=str(REPORT/'profile')
    startup=subprocess.STARTUPINFO();startup.dwFlags|=subprocess.STARTF_USESHOWWINDOW;startup.wShowWindow=0
    command=[str(GODOT),'--path',str(PROJECT),'--screen','0','--script','res://tools/demo/capture_approved_arrows.gd','--','--output='+str(PACKAGE),'--background='+str(BACKGROUND)]
    if (REPORT/'capture.log').exists():
        attempt=1
        while (REPORT/f'capture-attempt-{attempt}.log').exists():attempt+=1
        shutil.copyfile(REPORT/'capture.log',REPORT/f'capture-attempt-{attempt}.log')
    with (REPORT/'capture.log').open('w',encoding='utf-8') as log:
        result=subprocess.run(command,cwd=PROJECT,env=env,startupinfo=startup,creationflags=subprocess.CREATE_NO_WINDOW,stdout=log,stderr=subprocess.STDOUT,timeout=120)
    log=(REPORT/'capture.log').read_text('utf-8');print(log)
    assert result.returncode==0 and not any(s in log for s in ['SCRIPT ERROR:','Parse Error:','ERROR:'])
    data=json.loads((PACKAGE/'capture-approved.json').read_text('utf-8'))
    data['runtime_files_verified']=len(checked)
    data['background_source']=str(BACKGROUND.relative_to(REPO))
    data['background_source_sha256']=hashlib.sha256(BACKGROUND.read_bytes()).hexdigest()
    (PACKAGE/'capture-approved.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf-8')
    (REPORT/'checked-runtime.json').write_text(json.dumps(checked,indent=2),encoding='utf-8')
    print('Runtime files verified:',len(checked))

if __name__=='__main__':main()
