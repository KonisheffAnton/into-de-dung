"""Refresh only owned eye-change files in the existing isolated copy and run targeted checks."""
from pathlib import Path
import hashlib,json,os,shutil,subprocess,time

ROOT=Path(__file__).resolve().parents[3]
RUN=ROOT/'test_reports/demo-af2fb65c609a4f0ba092ac98af420c2f'
PROJECT=RUN/'project'
REPORT=ROOT/'test_reports/black-eyes-20261124'
GODOT=Path('D:/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe')
OWNED=['scripts/demo/character_eye_appearance.gd','scripts/demo/character_skin_catalog.gd',
 'scripts/demo/host_glow_appearance.gd','assets/ui/character_eye_pixels.json',
 'tests/test_character_skins.gd','tests/test_mage_archer_skins.gd',
 'tests/test_current_art_zoom.gd','tests/test_host_glow.gd']

def main():
 assert PROJECT.resolve().is_relative_to((ROOT/'test_reports').resolve()) and (PROJECT/'project.godot').is_file()
 REPORT.mkdir(parents=True,exist_ok=True)
 copies=[]
 for name in OWNED:
  source=ROOT/name;target=PROJECT/name;target.parent.mkdir(parents=True,exist_ok=True)
  shutil.copyfile(source,target)
  copies.append({'path':name,'sha256':hashlib.sha256(source.read_bytes()).hexdigest()})
 (REPORT/'refresh-manifest.json').write_text(json.dumps({'original_snapshot':str(RUN/'manifest.json'),'refreshed':copies},indent=2))
 env=os.environ.copy();env['APPDATA']=str(RUN/'profile')
 startup=subprocess.STARTUPINFO();startup.dwFlags|=subprocess.STARTF_USESHOWWINDOW;startup.wShowWindow=0
 checks={}
 for label in ['import','character_skins_hub','character_skins','mage_archer_skins','host_glow','current_art_zoom']:
  command=[str(GODOT),'--path',str(PROJECT)]
  if label=='import':command+=['--headless','--editor','--quit']
  else:command+=['--screen','0','--script',f'tests/test_{label}.gd','--',f'--captures={REPORT/"captures"}']
  started=time.monotonic()
  try:
   result=subprocess.run(command,cwd=PROJECT,env=env,startupinfo=startup,capture_output=True,timeout=240)
   log=result.stdout.decode('utf-8','replace')+'\n'+result.stderr.decode('utf-8','replace')
   (REPORT/f'{label}.log').write_text(log,encoding='utf-8')
   ok=result.returncode==0 and 'SCRIPT ERROR:' not in log and 'Parse Error:' not in log
   checks[label]={'status':'PASS' if ok else 'FAIL','exit_code':result.returncode,'seconds':round(time.monotonic()-started,2)}
  except subprocess.TimeoutExpired as error:
   (REPORT/f'{label}.log').write_bytes((error.stdout or b'')+(error.stderr or b''))
   checks[label]={'status':'TIMEOUT','seconds':round(time.monotonic()-started,2)}
  (REPORT/'checks.json').write_text(json.dumps(checks,indent=2))
  print(label,checks[label],flush=True)
  if label=='import' and checks[label]['status']!='PASS':break
 raise SystemExit(0 if len(checks)==6 and all(v['status']=='PASS' for v in checks.values()) else 1)

if __name__=='__main__':main()
