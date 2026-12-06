"""Package the reviewed standalone result; keep provider payloads external."""
from pathlib import Path
import hashlib,json,shutil
R=Path(__file__).resolve().parent
P=Path('D:/Games/into-de-dung')
D=P/'docs/art/troglodyte-ab-refine-c1-death-20261206'
T=P/'test_reports/troglodyte-ab-refine-c1-death-20261206'
read=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
write=lambda p,d:p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8',newline='\n')
def cp(a,b):
 b.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(a,b)
 assert hashlib.sha256(a.read_bytes()).digest()==hashlib.sha256(b.read_bytes()).digest()
def main():
 assert read(R/'technical-verification.json')['status']=='PASS'
 assert read(R/'preview/browser-checks.json')['projection_return']
 assert len(read(R/'preview/media-checks.json'))==6
 assert read(R/'final-review.json')['verdict'].startswith('APPROVE')
 assert not D.exists(), 'Do not overwrite an existing package'
 D.mkdir(parents=True)
 for folder in ['sources','empty','death-targets','c1-eye-masks','a1-dig-cleanup-masks']:
  if (R/folder).exists():shutil.copytree(R/folder,D/folder)
 for key in ['A1-idle','A1-death','A1-dig','B3-idle','B3-death','B3-dig','C1-death']:
  d=R/('final' if key in ['A1-dig','B3-death'] else 'clips')/key
  shutil.copytree(d,D/'clips'/key)
 for n in ['index.html','manifest.json','data.js','sources.json','browser-checks.json','media-checks.json','gallery.png']:
  cp(R/'preview'/n,D/'preview'/n)
 for folder in ['assets','media','stills']:
  shutil.copytree(R/'preview'/folder,D/'preview'/folder)
 for p in R.glob('*.py'):cp(p,D/'scripts'/p.name)
 cp(R/'capture_browser.mjs',D/'scripts/capture_browser.mjs')
 for n in ['task.json','initial-audit.json','jobs.json','request-summary.json','provenance.json','technical-verification.json','c1-eye-plan.json','a1-dig-cleanup-plan.json','final-review.json','balance-before.json','balance-after.json','batch-status.json','c1-eyes-before-after.png']:
  if (R/n).exists():cp(R/n,D/n)
 write(D/'raw-location.json',{'external_artifacts':str(R),'reports':str(T),'raw_requests_responses':str(R/'pixellab'),'reproduce':'Run the recorded scripts from external_artifacts; archived scripts are evidence, and raw provider payloads stay external.','accepted_C1_idle_dig':'../troglodyte-bones-whole-nine-20261206/clips','previous_A1_mouth_fix':'../troglodyte-a1-mouth-fix-20261206/after'})
 cp(R/'subset-review.json',D/'subset-review.json')
 cp(R/'README.md',D/'README.md')
 write(D/'package-sha256.json',{p.relative_to(D).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(D.rglob('*')) if p.is_file()})
 print('Packaged',D)
if __name__=='__main__':main()
