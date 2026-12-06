"""Encode synchronized comparisons, preserving pauses even if encoders merge holds."""
import json,shutil
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
ROOT=Path(__file__).resolve().parent
REPORT=ROOT.parents[2]/'test_reports/mannequin-attacks-refined-20261206'
data=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
font=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',21)
small=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',16)
checks=[]
def verify_timeline(path,expected,durations):
    decoded=[]
    with Image.open(path) as image:
        for i in range(image.n_frames):
            image.seek(i);frame=image.convert('RGB')
            decoded.append((frame,int(image.info['duration'])))
    assert sum(d for _,d in decoded)==sum(durations)
    elapsed=0;index=0;end=decoded[0][1]
    for frame,duration in zip(expected,durations):
        point=elapsed+1
        while point>=end:index+=1;end+=decoded[index][1]
        assert decoded[index][0].tobytes()==frame.convert('RGB').tobytes(),str(path)
        elapsed+=duration
    return len(decoded)
for group in data['groups']:
    count=group['items'][0]['frameCount'];durations=group['items'][0]['durationsMs']
    for slug in ['2x1','4x3']:
        frames=[]
        for i in range(count):
            panels=[Image.open(REPORT/'frames'/f"{group['id']}-{slug}"/f'{c}-{i:03}.png').convert('RGB') for c in range(1,5)]
            assert len({p.size for p in panels})==1
            w,h=panels[0].size;header=64;top=46
            sheet=Image.new('RGB',(w*2,2*(h+header)+top),'#20232a');draw=ImageDraw.Draw(sheet)
            draw.text((14,10),group['label'],font=font,fill='#efdfc0')
            for n,panel in enumerate(panels):
                x=n%2*w;y=n//2*(h+header)+top;item=group['items'][n+1]
                draw.text((x+14,y+8),item['label'],font=font,fill='#efdfc0');draw.text((x+14,y+35),item['note'],font=small,fill='#d1c9bd');sheet.paste(panel,(x,y+header))
            frames.append(sheet)
        palette_source=Image.new('RGB',(frames[0].width,frames[0].height*count))
        for i,f in enumerate(frames):palette_source.paste(f,(0,i*f.height))
        palette=palette_source.quantize(colors=256)
        gifs=[f.quantize(palette=palette,dither=Image.Dither.NONE) for f in frames]
        prefix=f"{group['id']}-four-outfits-{slug}"
        gifs[0].save(ROOT/f'{prefix}.gif',save_all=True,append_images=gifs[1:],duration=durations,loop=0,disposal=2,optimize=False)
        frames[0].save(ROOT/f'{prefix}.webp',save_all=True,append_images=frames[1:],duration=durations,loop=0,lossless=True,exact=True)
        frames[0].save(ROOT/f'{prefix}.png')
        gif_count=verify_timeline(ROOT/f'{prefix}.gif',gifs,durations)
        webp_count=verify_timeline(ROOT/f'{prefix}.webp',frames,durations)
        checks.append({'group':group['id'],'projection':slug,'source_exposures':count,'duration_ms':sum(durations),'encoded_gif_frames':gif_count,'encoded_webp_frames':webp_count,'all_exposures_pixel_verified':True,'four_outfits_synchronized':True})
        shutil.copyfile(REPORT/f"preview-{group['id']}-{slug}.png",ROOT/f"preview-{group['id']}-{slug}.png")
(ROOT/'media-validation.json').write_text(json.dumps(checks,indent=2)+'\n',encoding='utf-8')
print('Four GIF/WebP comparisons: exact exposure timeline and pixels verified.')
