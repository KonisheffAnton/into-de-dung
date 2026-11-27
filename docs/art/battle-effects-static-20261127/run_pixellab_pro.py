"""Twelve authorized sheets, three static alternatives each; no paid POST retries."""
import concurrent.futures, sys, time
import run_pixellab as engine
engine.OUT=engine.ROOT/('pixellab-pro-v2' if '--refine' in sys.argv else 'pixellab-pro')
engine.OUT.mkdir(exist_ok=True)
original_request=engine.request
def request(method,endpoint,payload=None):
    if method=='POST':
        endpoint='/generate-image-v2'
        payload={k:v for k,v in payload.items() if k in ['description','image_size','no_background','seed']}
        payload['description']=payload['description'].removeprefix(engine.BRIEF['common'])
        payload['image_size']={'width':512,'height':256}
    return original_request(method,endpoint,payload)
engine.request=request
original_save=engine.save
def save(path,value):
    if path.name=='request.json':
        payload={k:v for k,v in value['payload'].items() if k in ['description','image_size','no_background','seed']}
        payload['description']=payload['description'].removeprefix(engine.BRIEF['common'])
        payload['image_size']={'width':512,'height':256}
        value={'endpoint':'/generate-image-v2','payload':payload}
    original_save(path,value)
engine.save=save
engine.save(engine.OUT/('balance-'+str(int(time.time()))+'.json'),request('GET','/balance'))
tasks=[]
for f in engine.BRIEF['families']:
    if '--refine' in sys.argv and f['id'] not in ['freeze','shield','stun']: continue
    if '--refine' in sys.argv and f['id']=='stun':
        f['variants']=['Three small golden stars along a thin dotted oval orbit.','Three separate tiny yellow angular sparks with two small curved gold swirls.','Two thin crossed golden elliptical orbit lines with three round bright beads.']
    description='A wide transparent sprite sheet of exactly THREE DIFFERENT standalone '+f['id']+' magical special effects. Three equal columns; each effect fits entirely within its own 170x256 region with 15px clear margin. Left: '+f['variants'][0]+' Middle: '+f['variants'][1]+' Right: '+f['variants'][2]+' ONLY particles and magical energy shapes, empty central gaps. Clean fantasy pixel art, broad cohesive clusters, sparse particles, crisp edges, limited palette, no noisy dithering. No person, body, character, humanoid, statue, mannequin, floor, tile, pedestal, scenery, UI border, icon badge, text, labels or numbers. Transparent background. THREE distinct design alternatives, NOT animation frames. Keep all three complete without touching their region boundaries.'
    if '--refine' in sys.argv:
        description+=' IMPORTANT SPACING: each of the three designs must be SMALL, maximum120 pixels wide and180 pixels tall. Center at x85,x256,x427. All artwork including particles must stay inside x25-145, x196-316 and x367-487 respectively, y35-220. At least25 pixels of completely empty transparent margin on left and right of each column. Absolutely no facial, head or body shape. Avoid bright opaque filled centers; transparent gaps are essential.'
    tasks.append((f['id'],0,description))
if '--probe' in sys.argv: tasks=tasks[:1]
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
    for result in pool.map(engine.run,tasks): print(result,flush=True)
