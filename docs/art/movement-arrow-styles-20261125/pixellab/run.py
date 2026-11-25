from pathlib import Path
import base64, json, os, urllib.request
ROOT=Path(__file__).resolve().parent
TOKEN=os.environ.pop('TASK_PIXELLAB_TOKEN')
BASE='https://api.pixellab.ai/v2'
styles=[
('PL01','thin ivory tactical route line','Thin clean ivory route stroke with a narrow dark purple outline. The line starts near the bottom-left, crosses several diamond-shaped isometric floor tiles diagonally toward the upper-right, makes exactly one clear angular bend near the middle, then ends toward upper-right with a large unmistakable ivory arrowhead. Minimal, precise tactical overlay.'),
('PL02','repeated compact gold chevrons','A trail of compact separate warm gold chevron marks, regularly spaced along an isometric diagonal route from bottom-left across several floor tiles, with exactly one direction bend near middle. Finish with a larger unmistakable gold arrowhead pointing upper-right. Dark edge pixels for readability.'),
('PL03','alternating ivory boot footprints','Alternating left and right small ivory boot sole footprints follow an isometric path from bottom-left across several floor tiles, exactly one bend near middle, ending at upper-right with a large clear ivory arrowhead. Footprints are simple pixel clusters, distinct from the arrowhead.'),
('PL04','cyan rune-stone stepping marks','Small separated cyan-blue rune stone marks like flat magical stepping glyphs trace a route from bottom-left over several isometric tiles, exactly one bend, then point upper-right into a large unmistakable cyan arrowhead. Restrained fantasy pixel art, no emitted glow haze.'),
('PL05','segmented turquoise energy ribbon','Flowing turquoise energy ribbon formed from crisp short separated pixel segments with occasional dark gaps, following a route from bottom-left across isometric tiles and making exactly one angular bend near center, finishing upper-right with a strong unmistakable arrowhead. Restrained, no blurry glow.'),
('PL06','parchment cartographer dotted trail','Pale parchment-ink dotted cartographic trail with tiny deliberate pixel dots, from bottom-left across several isometric ground tiles, one clear bend near center, then ending upper-right with a large distinct ink arrowhead. Muted sepia and ivory, clean overlay.'),
('PL07','iron chain with silver arrowhead','A narrow dark iron chain with crisp silver highlights follows a diagonal isometric path from bottom-left across several floor tiles, makes exactly one bend, and ends upper-right at a large unmistakable forged silver arrowhead. Links small enough to remain functional UI.'),
('PL08','warm amber bead light trail','A sequence of small warm amber light beads, individually crisp and separated, traces a route from bottom-left across several isometric tiles, exactly one bend near middle, ending at an unmistakable larger amber arrowhead upper-right. Pixel art, subtle restrained lights.'),
('PL09','parallel ivory rails hollow arrow','Two slim parallel ivory rails trace an isometric movement route from bottom-left across several tiles and turn once near center. Finish at upper-right with a large hollow outlined arrowhead formed by the two rails, unmistakable direction. Dark edging, precise minimal tactical UI.'),
('PL10','red woven banner with gold edging','A narrow red woven banner strip, with visible crisp gold edging and small alternating weave pixels, follows a route from bottom-left across several isometric tiles, makes one bend near center and ends upper-right in a large unmistakable red-and-gold arrowhead. Flat functional overlay.'),
]
common=('Single isolated movement-path UI overlay asset for a dark fantasy isometric pixel-art tactics game. Transparent background. Composition fills most of a 200x200 canvas. Show a 2:1 isometric ground-plane diagram matching 128x64 tiles: begin near lower-left, ascend right along the isometric diagonal (+64,-32) across several tile positions, make exactly one bend near the middle, then turn down-right along the other tile diagonal (+64,+32). The final arrowhead points down-right at the destination. Route needs unmistakable arrowhead at the destination. Clean crisp pixels, limited palette, restrained fantasy, readable at small UI scale. NO characters, hands, text, labels, numerals, icons, full scene, full tile grid, floor texture, frame, border, shadow, or background. Keep every route pixel fully opaque, outside fully transparent. ')
for i,(name,title,desc) in enumerate(styles):
 d=ROOT/name; d.mkdir(exist_ok=True)
 if (d/'request.json').exists() or (d/'response.json').exists(): continue
 payload={'description':common+title+'. '+desc+' Required actual board geometry: 128x64 (2:1) isometric tiles, travel first up-right (+64,-32) for several tiles then make one bend and travel down-right (+64,+32), ending with arrowhead pointing down-right.','image_size':{'width':200,'height':200},'no_background':True,'seed':202611250+i}
 req={'endpoint':'/create-image-pixflux','payload':payload}
 (d/'request.json').write_text(json.dumps(req,ensure_ascii=False,indent=2),encoding='utf-8')
 raw=json.dumps(payload).encode()
 http=urllib.request.Request(BASE+'/create-image-pixflux',data=raw,method='POST',headers={'Authorization':'Bearer '+TOKEN,'Content-Type':'application/json'})
 try:
  with urllib.request.urlopen(http,timeout=180) as response: result=json.load(response)
 except Exception as exc:
  (d/'uncertain.json').write_text(json.dumps({'error_type':type(exc).__name__,'message':str(exc)},indent=2),encoding='utf-8')
  raise
 (d/'response.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
 im=result.get('image',{}).get('base64','')
 if im:
  (d/'image.png').write_bytes(base64.b64decode(im.split(',')[-1]))
 print(json.dumps({'id':name,'file': 'image.png' if im else None,'usage':result.get('usage')}),flush=True)
