"""Validate artifact counts, exact composition, transparent layers and local links."""
from pathlib import Path
from html.parser import HTMLParser
import hashlib
import json
import math
import xml.etree.ElementTree as ET
from PIL import Image, ImageChops, ImageDraw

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
    capture=json.loads((ROOT/'capture-approved.json').read_text(encoding='utf-8'))
    assert capture['result']=='PASS' and not capture['failures']
    expected={'fighter':('red_bastion',.8),'shieldbearer':('watch_shield',.8),'archer':('silver_ranger',.72),'mage':('star_hood',.8),'rogue':('short_cape',.72)}
    assert len(capture['units'])==5
    background=Image.open(ROOT/'background-only.png').convert('RGBA')
    original_background=Image.open(ROOT.parents[2]/capture['background_source']).convert('RGBA')
    assert not any(c.getbbox() for c in ImageChops.difference(background,original_background).split())
    occupied=Image.new('L',source.size);mask_draw=ImageDraw.Draw(occupied)
    for unit in capture['units']:
        skin,scale=expected[unit['class_id']]
        assert unit['skin_id']==unit['default_skin_id']==skin
        assert abs(unit['get_unit_art_scale']-scale)<.00001
        assert unit['texture_scale']==.5 and unit['visible']
        assert unit['texture_source_path'].startswith('res://assets/art_presets/approved/character_skins_v1/'+skin+'/')
        t=unit['texture_transform_global'];x,y=t['origin'];sx=t['x'][0]*256;sy=t['y'][1]*256
        assert (t['x'][0]<0)==(skin=='red_bastion')
        mask_draw.rectangle((math.floor(min(x,x+sx))-1,math.floor(min(y,y+sy))-1,math.ceil(max(x,x+sx))+1,math.ceil(max(y,y+sy))+1),fill=255)
    for channel in ImageChops.difference(source,background).split():
        assert ImageChops.multiply(channel,ImageChops.invert(occupied)).getbbox() is None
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
    result={'native':checks,'distinct_native_overlays':len(hashes),'local_html_links':len(links.paths),'missing_links':missing,'provider_images':providers,'approved_models':capture['units'],'background_gpu_exact':True,'outside_character_canvases_unchanged':True,'runtime_files_verified':capture['runtime_files_verified'],'runtime_changed_by_this_task':False,'godot_tests':'isolated GPU capture PASS; no full/core/F5','acceptance':'user likes N08 and PL08; final version, animation and integration remain open'}
    (ROOT/'validation.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
    print('PASS:10 native overlays; exact compositions; SVG XML; local HTML links;10 provider images')

if __name__=='__main__':main()
