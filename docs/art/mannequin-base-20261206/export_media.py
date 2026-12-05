"""Encode actual browser-rendered frames; artwork and movement are provider output."""
import json, shutil
from pathlib import Path
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parent
REPORT=ROOT.parents[2]/'test_reports/mannequin-base-20261206'
manifest=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
durations=manifest['items'][2]['durationsMs']
checks=[]
for slug in ['2x1','4x3']:
    paths=sorted((REPORT/'frames'/slug).glob('*.png'))
    assert len(paths)==len(durations)
    frames=[Image.open(p).convert('RGB') for p in paths]
    enlarged=[f.resize((f.width*2,f.height*2),Image.Resampling.NEAREST) for f in frames]
    # One shared palette avoids a changing GIF palette on each frame.
    palette_source=Image.new('RGB',(frames[0].width,frames[0].height*len(frames)))
    for i,f in enumerate(frames):palette_source.paste(f,(0,i*f.height))
    palette=palette_source.quantize(colors=256)
    gifs=[f.quantize(palette=palette,dither=Image.Dither.NONE) for f in enlarged]
    gifs[0].save(ROOT/f'idle-{slug}.gif',save_all=True,append_images=gifs[1:],duration=durations,loop=0,disposal=2,optimize=False)
    enlarged[0].save(ROOT/f'idle-{slug}.webp',save_all=True,append_images=enlarged[1:],duration=durations,loop=0,lossless=True,exact=True)
    with Image.open(ROOT/f'idle-{slug}.webp') as check:
        assert check.n_frames==len(frames)
        for i,f in enumerate(enlarged):
            check.seek(i);assert check.convert('RGB').tobytes()==f.tobytes()
    with Image.open(ROOT/f'idle-{slug}.gif') as check:
        assert check.n_frames==len(frames)
        total=0
        for i in range(check.n_frames):check.seek(i);total+=check.info['duration']
        assert total==sum(durations)
    shutil.copyfile(REPORT/f'preview-{slug}.png',ROOT/f'preview-{slug}.png')
    checks.append({'projection':slug,'frames':len(frames),'gif_duration_ms':total,'lossless_webp_matches_browser_pixels':True})
(ROOT/'media-validation.json').write_text(json.dumps(checks,indent=2)+'\n',encoding='utf-8')
sheet=Image.new('RGB',(4*168,2*190),'#292c33');draw=ImageDraw.Draw(sheet)
for i,direction in enumerate(['south','south-east','east','north-east','north','north-west','west','south-west']):
    im=Image.open(ROOT/'rotations'/f'{direction}.png').convert('RGBA');x=i%4*168;y=i//4*190
    sheet.paste(im,(x,y+20),im);draw.text((x+4,y+2),direction,fill='white')
sheet.save(ROOT/'rotations-contact.png')
print('Two GIFs and two lossless WebPs: all frames and timings verified.')
