"""Validate artifact counts, exact composition, transparent layers and local links."""
from pathlib import Path
from html.parser import HTMLParser
import hashlib
import json
import xml.etree.ElementTree as ET
from PIL import Image, ImageChops

ROOT=Path(__file__).resolve().parent

class Links(HTMLParser):
    def __init__(self): super().__init__(); self.paths=[]
    def handle_starttag(self,tag,attrs):
        for key,value in attrs:
            if key in ('href','src') and value and not value.startswith(('http:','https:','#','data:')):
                self.paths.append(value)

def main():
    manifest=json.loads((ROOT/'native-manifest.json').read_text(encoding='utf-8'))
    source=Image.open(ROOT/'board.png').convert('RGBA')
    assert hashlib.sha256((ROOT/'board.png').read_bytes()).hexdigest()==manifest['source_sha256']
    assert len(manifest['variants'])==10
    checks=[];hashes=set()
    for variant in manifest['variants']:
        overlay_path=ROOT/variant['overlay'];overlay=Image.open(overlay_path).convert('RGBA')
        actual=Image.open(ROOT/variant['field']).convert('RGBA')
        assert overlay.size==actual.size==source.size==(1280,720)
        assert {i for i,count in enumerate(overlay.getchannel('A').histogram()) if count}=={0,255}
        assert not any(channel.getbbox() for channel in ImageChops.difference(actual,Image.alpha_composite(source,overlay)).split())
        for channel in ImageChops.difference(actual,source).split():
            outside=ImageChops.multiply(channel,ImageChops.invert(overlay.getchannel('A')))
            assert outside.getbbox() is None
        ET.parse(ROOT/variant['svg']);hashes.add(hashlib.sha256(overlay_path.read_bytes()).hexdigest())
        checks.append({'id':variant['id'],'exact_composition':True,'outside_overlay_unchanged':True,'svg_xml':True})
    assert len(hashes)==10
    links=Links();links.feed((ROOT/'index.html').read_text(encoding='utf-8'))
    missing=[path for path in links.paths if not (ROOT/path).is_file()]
    assert not missing,missing
    providers=[]
    for n in range(1,11):
        folder=ROOT/f'pixellab/PL{n:02}'
        path=folder/'refined.png'
        assert path.is_file(),path
        im=Image.open(path).convert('RGBA');assert im.size==(248,96)
        receipt=json.loads((folder/'refined-receipt.json').read_text(encoding='utf-8'))
        assert receipt['status']=='completed'
        assert receipt['sha256']==hashlib.sha256(path.read_bytes()).hexdigest()
        layer=Image.new('RGBA',source.size)
        layer.paste(im.resize((375,145),Image.Resampling.NEAREST),(295,375))
        field=Image.open(ROOT/f'provider-field/PL{n:02}.png').convert('RGBA')
        assert not any(c.getbbox() for c in ImageChops.difference(field,Image.alpha_composite(source,layer)).split())
        providers.append({'id':f'PL{n:02}','file':str(path.relative_to(ROOT)),'sha256':hashlib.sha256(path.read_bytes()).hexdigest()})
    result={'native':checks,'distinct_native_overlays':len(hashes),'local_html_links':len(links.paths),'missing_links':missing,'provider_images':providers,'visual_review_native':'APPROVE; all10, detailed N03/N04/N07/N10; ITB study included','runtime_changed_by_this_task':False,'godot_tests':'not run; static artifact study','acceptance':'user selection remains open'}
    (ROOT/'validation.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
    print('PASS:10 native overlays; exact compositions; SVG XML; local HTML links;10 provider images')

if __name__=='__main__':main()
