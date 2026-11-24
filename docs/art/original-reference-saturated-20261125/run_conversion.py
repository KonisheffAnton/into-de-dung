"""Запускает автономный Godot-конвертер только в существующей изолированной копии."""
from pathlib import Path
import argparse, json, os, shutil, subprocess

ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[2]
RUN=REPO/'test_reports/demo-af2fb65c609a4f0ba092ac98af420c2f'
PROJECT=RUN/'project'
REPORT=REPO/'test_reports/original-reference-saturated-20261125'
GODOT=Path('D:/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe')

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--models-only',action='store_true')
    parser.add_argument('--sheet-only',action='store_true')
    args=parser.parse_args()
    assert PROJECT.resolve().is_relative_to((REPO/'test_reports').resolve()) and (PROJECT/'project.godot').is_file()
    REPORT.mkdir(parents=True,exist_ok=True)
    assert not (args.models_only and args.sheet_only)
    shutil.copyfile(ROOT/('recolor_sheet.gd' if args.sheet_only else 'build_palette.gd'),PROJECT/'tools/demo/convert_reference_palette.gd')
    env=os.environ.copy();env['APPDATA']=str(RUN/'profile')
    command=[str(GODOT),'--headless','--path',str(PROJECT),'--script','res://tools/demo/convert_reference_palette.gd','--','--job='+str(REPORT/'job.json')]
    if args.models_only:command+=['--models-only']
    if args.sheet_only:command+=['--package='+str(ROOT)]
    startup=subprocess.STARTUPINFO();startup.dwFlags|=subprocess.STARTF_USESHOWWINDOW;startup.wShowWindow=0
    log_path=REPORT/('sheet-conversion.log' if args.sheet_only else 'models-conversion.log' if args.models_only else 'conversion.log')
    with log_path.open('w',encoding='utf-8') as log:
        result=subprocess.run(command,env=env,startupinfo=startup,creationflags=subprocess.CREATE_NO_WINDOW,stdout=log,stderr=subprocess.STDOUT,timeout=600)
    text=log_path.read_text(encoding='utf-8')
    print(text)
    assert result.returncode==0 and not any(x in text for x in ('SCRIPT ERROR:','Parse Error:','ERROR:'))
    if args.sheet_only:
        assert (ROOT/'lower-row-palette.png').is_file()
        return
    conversion=json.loads((ROOT/'conversion.json').read_text(encoding='utf-8'))
    assert conversion['images_written']==(5 if args.models_only else 1490)
    if not args.models_only:
        shutil.copyfile(REPORT/'manifest-prepared.json',ROOT/'manifest.json')

if __name__=='__main__':main()
