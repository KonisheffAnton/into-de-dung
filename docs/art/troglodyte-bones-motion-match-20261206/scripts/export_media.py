"""Encode browser canvas captures without modifying character art."""
import hashlib, json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image, ImageSequence

ROOT=Path(__file__).resolve().parent/'preview'
FRAMES=Path('D:/Games/into-de-dung/test_reports/troglodyte-bones-motion-match-20261206/frames')
data=json.loads((ROOT/'manifest.json').read_text(encoding='utf-8'))
(ROOT/'media').mkdir(exist_ok=True)
def export(job):
    group,projection=job
    key=f'{group["id"]}-{projection}'
    frames=[Image.open(FRAMES/key/f'{i:02}.png').convert('RGB') for i in range(33)]
    durations=group['variants'][0]['durations_ms']
    webp=ROOT/'media'/f'{key}.webp'
    frames[0].save(webp,save_all=True,append_images=frames[1:],duration=durations,loop=0,lossless=True,method=1)
    # GIF stores centiseconds; distribute rounding across the original time line.
    ticks=[0];total=0
    for d in durations:
        total+=d;ticks.append(round(total/10))
    gif_durations=[(b-a)*10 for a,b in zip(ticks,ticks[1:])]
    sample=Image.new('RGB',(frames[0].width,frames[0].height*5))
    for j,i in enumerate([0,8,16,24,32]):sample.paste(frames[i],(0,j*frames[0].height))
    palette=sample.quantize(colors=256,method=Image.Quantize.MEDIANCUT)
    indexed=[im.quantize(palette=palette,dither=Image.Dither.NONE) for im in frames]
    gif=ROOT/'media'/f'{key}.gif'
    indexed[0].save(gif,save_all=True,append_images=indexed[1:],duration=gif_durations,loop=0,optimize=False,disposal=1)
    # Encoders may merge identical frames. Compare the entire timed pixel stream.
    def timelines(path):
        out=[];t=0
        with Image.open(path) as im:
            for f in ImageSequence.Iterator(im):
                f.load();d=im.info.get('duration',0)
                out.append((t,t+d,f.convert('RGB').copy()));t+=d
        return out,t
    decoded,total_webp=timelines(webp)
    assert total_webp==sum(durations),(key,total_webp)
    t=0
    for im,d in zip(frames,durations):
        selected=next(f for a,b,f in decoded if a<=t<b)
        assert im.tobytes()==selected.tobytes(),key
        t+=d
    gif_frames,total_gif=timelines(gif)
    assert total_gif==sum(gif_durations)
    print(key+' exported and lossless pixels verified',flush=True)
    return {'id':key,'source_frame_count':33,'webp_total_ms':total_webp,'gif_total_ms':total_gif,
            'lossless_pixel_timeline':True,'gif_palette_colors':256,
            'sha256':{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in [webp,gif]}}
with ThreadPoolExecutor(max_workers=2) as pool:
    results=list(pool.map(export,[(g,p) for g in data['groups'] for p in ['2x1','4x3']]))
(ROOT/'media-checks.json').write_bytes((json.dumps(results,indent=2)+'\n').encode('utf-8'))
