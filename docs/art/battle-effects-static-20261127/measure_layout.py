"""Read-only PNG measurements and layout manifest for static comparison rendering."""
from pathlib import Path
import hashlib,json
from PIL import Image
import build_gallery
ROOT=Path(__file__).resolve().parent
styles={'heal':(64,70),'freeze':(64,70),'shield':(64,70),'stun':(38,20),'entangle':(64,38),'bleed':(48,48),'burn':(60,58),'poison':(58,62),'acid':(58,48),'wet':(50,58),'summon':(65,70),'raise':(65,70)}
result=[]
for record in build_gallery.records():
    path=ROOT/record['source']
    with Image.open(path) as image:
        image.load()
        width,height=image.size
        x0=0 if record['provider']=='G' else round((record['variant']-1)*width/3)
        x1=width if record['provider']=='G' else round(record['variant']*width/3)
        region=image.convert('RGBA').crop((x0,0,x1,height))
        alpha=region.getchannel('A')
        bbox=alpha.point(lambda value:255 if value>8 else 0).getbbox()
        assert bbox,record['id']
        a,b,c,d=bbox
        mw,mh=styles[record['family']]
        if record['family']=='freeze' and record['variant']==1: mw,mh=32,30
        if record['family']=='shield' and record['variant']==3: mw,mh=64,30
        scale=min(mw/(c-a),mh/(d-b)); w=(c-a)*scale; h=(d-b)*scale
        y=40 if record['family']=='stun' else 108-h
        result.append({**record,'size':[width,height],'src':[x0+a,b,c-a,d-b],'dst':[80-w/2,y,w,h],'alpha_extrema':alpha.getextrema(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'touches_region_edge':a==0 or b==0 or c==x1-x0 or d==height})
(ROOT/'layout.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('Measured',len(result),'variants; alpha and bounds recorded without changing originals')

