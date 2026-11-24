"""Reuses the verified battlefield fixture with new PNG inputs in isolation."""
from pathlib import Path
import hashlib, importlib.util, json, os, shutil, subprocess

ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[2]
TEMPLATE=ROOT.parent/'original-reference-field-20261124'
RUN=REPO/'test_reports/demo-af2fb65c609a4f0ba092ac98af420c2f'
PROJECT=RUN/'project'
REPORT=REPO/'test_reports/original-reference-saturated-20261125/field'
GODOT=Path('D:/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe')

def main():
    assert PROJECT.resolve().is_relative_to((REPO/'test_reports').resolve()) and (PROJECT/'project.godot').is_file()
    REPORT.mkdir(parents=True,exist_ok=True)
    names=subprocess.check_output(['git','ls-files','-z','--','scripts','scenes','assets','project.godot'],cwd=REPO).decode().split('\0')
    checked=[]
    for name in filter(None,names):
        if name.endswith('.uid'):continue
        source,copy=REPO/name,PROJECT/name
        assert copy.is_file() and source.read_bytes()==copy.read_bytes(),'Stale runtime: '+name
        checked.append({'path':name,'sha256':hashlib.sha256(source.read_bytes()).hexdigest()})
    shutil.copyfile(TEMPLATE/'capture.gd',PROJECT/'tools/demo/capture_saturated_reference.gd')
    env=os.environ.copy();env['APPDATA']=str(RUN/'profile')
    startup=subprocess.STARTUPINFO();startup.dwFlags|=subprocess.STARTF_USESHOWWINDOW;startup.wShowWindow=0
    command=[str(GODOT),'--path',str(PROJECT),'--screen','0','--script','res://tools/demo/capture_saturated_reference.gd','--',
             '--captures='+str(REPORT),'--models='+str(ROOT/'models')]
    result=subprocess.run(command,env=env,startupinfo=startup,creationflags=subprocess.CREATE_NO_WINDOW,capture_output=True,timeout=180)
    log=(result.stdout+result.stderr).decode('utf-8','replace')
    (REPORT/'capture.log').write_text(log,encoding='utf-8')
    print(log)
    assert result.returncode==0 and not any(s in log for s in ('SCRIPT ERROR:','Parse Error:','ERROR:'))
    (REPORT/'checked-runtime.json').write_text(json.dumps(checked,indent=2),encoding='utf-8')
    for name in ['field-gpu.png','field-gpu-empty.png','capture.json']:shutil.copyfile(REPORT/name,ROOT/name)
    spec=importlib.util.spec_from_file_location('verified_field_pixel_check',TEMPLATE/'check_pixels.py')
    check=importlib.util.module_from_spec(spec);spec.loader.exec_module(check);check.ROOT=ROOT;check.main()
    # Пустое поле/посадка должны совпасть с исходной примеркой побайтно.
    assert (ROOT/'field-gpu-empty.png').read_bytes()==(TEMPLATE/'field-gpu-empty.png').read_bytes()
    old=json.loads((TEMPLATE/'capture.json').read_text(encoding='utf-8'))
    new=json.loads((ROOT/'capture.json').read_text(encoding='utf-8'))
    for a,b in zip(old['figures'],new['figures']):
        for key in ['id','cell','anchor','scale','canvas_origin','canvas_scale','feet_screen']:
            assert a[key]==b[key],key
    (ROOT/'field-checks.json').write_text(json.dumps({'runtime_files_match':len(checked),'empty_field_byte_exact':True,
          'placement_anchor_scale_identical':True,'fixture_sha256':hashlib.sha256((TEMPLATE/'capture.gd').read_bytes()).hexdigest()},indent=2)+'\n',encoding='utf-8')
    print('PASS: original field and placement unchanged')

if __name__=='__main__':main()
