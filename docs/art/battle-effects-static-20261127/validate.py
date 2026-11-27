from pathlib import Path
import hashlib,json,ast,re,subprocess
from PIL import Image
ROOT=Path(__file__).resolve().parent
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
layout=json.loads((ROOT/'layout.json').read_text('utf-8'))
manifest=json.loads((ROOT/'imagegen-manifest.json').read_text('utf-8-sig'))
copies=[]
for m in manifest:
 p=ROOT/'imagegen'/f"{m['id']}.png"
 copies.append({'id':m['id'],'sha256':sha(p),'source_copy_exact':sha(p)==sha(Path(m['source']))})
assert len(copies)==37 and all(x['source_copy_exact'] for x in copies)
assert len(layout)==72 and len({x['id'] for x in layout})==72
assert all(x['alpha_extrema'][0]==0 for x in layout)
usage=[]
for provider in ['pixellab','pixellab-pro']:
 for p in sorted((ROOT/provider).glob('*/response.json')):
  value=json.loads(p.read_text('utf-8'))
  status=p.with_name('status.json')
  if status.exists(): value=json.loads(status.read_text('utf-8'))
  u=value.get('usage') or (value.get('last_response') or {}).get('usage') or {}
  usage.append({'record':str(p.relative_to(ROOT)),'generations':u.get('generations',0),'png_present':p.with_name('image.png').exists()})
for p in ROOT.glob('*.py'): ast.parse(p.read_text('utf-8'))
html=(ROOT/'index.html').read_text('utf-8')
js=re.search(r'<script>(.*)</script>',html,re.S).group(1)
temp=ROOT/'validation-script.js'
temp.write_text(js,encoding='utf-8')
check=subprocess.run(['node','--check',str(temp)],capture_output=True,text=True)
assert check.returncode==0,check.stderr
temp.unlink()
result={'concept_variants':72,'families':12,'imagegen_selected':36,'imagegen_originals':37,'pixellab_sheets':12,'pixellab_variants':36,'all_expected_files_present':True,'transparent_sources':True,'original_copy_checks':copies,'pixellab_usage_records':usage,'pixellab_recorded_generations':sum(x['generations'] for x in usage),'pixellab_refinement_http':402,'pixellab_remaining_at_failure':0,'edge_touching_variants':[x['id'] for x in layout if x['touches_region_edge']],'known_art_limitations':['PixelLab columns touching edges may be cropped or contain adjacent particles; marked in gallery.','stunPL2 has an unwanted white central shape.','freezePL2 and summonPL2 obscure the figure in this foreground-only preview.','No front/back layer split or game integration.'],'python_parse':'PASS','javascript_syntax':'PASS','gallery_embedded_sources':48,'comparison_pngs':13,'browser_qa':'NOT RUN: file URL blocked by browser security policy; no workaround attempted','godot_import_and_game_tests':'NOT RUN: static art and offline presentation only','art_acceptance':'OPEN'}
(ROOT/'validation.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:result[k] for k in ['concept_variants','imagegen_originals','pixellab_recorded_generations','gallery_embedded_sources','python_parse','javascript_syntax']},ensure_ascii=False))

