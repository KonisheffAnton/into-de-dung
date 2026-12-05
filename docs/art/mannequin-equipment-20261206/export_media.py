"""Encode synchronized browser canvases into a labelled four-outfit comparison."""
import json,shutil
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
ROOT=Path(__file__).resolve().parent
REPORT=ROOT.parents[2]/'test_reports/mannequin-equipment-20261206'
data=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
durations=data['items'][0]['durationsMs'];checks=[]
font=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',21)
small=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',16)
for slug in ['2x1','4x3']:
    frames=[]
    for i in range(17):
        panels=[Image.open(REPORT/'frames'/slug/f'{c}-{i:03}.png').convert('RGB') for c in range(1,5)]
        assert len({p.size for p in panels})==1
        w,h=panels[0].size;header=64
        sheet=Image.new('RGB',(2*w,2*(h+header)),'#20232a');draw=ImageDraw.Draw(sheet)
        for n,panel in enumerate(panels):
            x=n%2*w;y=n//2*(h+header);item=data['items'][n+1]
            draw.text((x+14,y+8),item['label'],font=font,fill='#efdfc0')
            draw.text((x+14,y+35),item['note'],font=small,fill='#d1c9bd')
            sheet.paste(panel,(x,y+header))
        frames.append(sheet)
    palette_source=Image.new('RGB',(frames[0].width,frames[0].height*17))
    for i,f in enumerate(frames):palette_source.paste(f,(0,i*f.height))
    palette=palette_source.quantize(colors=256)
    gifs=[f.quantize(palette=palette,dither=Image.Dither.NONE) for f in frames]
    gifs[0].save(ROOT/f'four-outfits-{slug}.gif',save_all=True,append_images=gifs[1:],duration=durations,loop=0,disposal=2,optimize=False)
    frames[0].save(ROOT/f'four-outfits-{slug}.webp',save_all=True,append_images=frames[1:],duration=durations,loop=0,lossless=True,exact=True)
    frames[0].save(ROOT/f'four-outfits-{slug}.png')
    with Image.open(ROOT/f'four-outfits-{slug}.webp') as im:
        assert im.n_frames==17
        for i,f in enumerate(frames):im.seek(i);assert im.convert('RGB').tobytes()==f.tobytes()
    with Image.open(ROOT/f'four-outfits-{slug}.gif') as im:
        assert im.n_frames==17;total=0
        for i in range(17):im.seek(i);total+=im.info['duration']
        assert total==1700
    checks.append({'projection':slug,'frames':17,'duration_ms':1700,'lossless_webp_matches_browser':True,'four_outfits_synchronized':True})
    shutil.copyfile(REPORT/f'preview-{slug}.png',ROOT/f'preview-{slug}.png')
(ROOT/'media-validation.json').write_text(json.dumps(checks,indent=2)+'\n',encoding='utf-8')
print('Four-outfit GIF/WebP in both projections: frame/timing/pixel checks passed.')
