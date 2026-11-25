"""Package actual GPU captures; WebP keeps colors, GIF is a shared-palette preview."""
from pathlib import Path
import hashlib,json,shutil
import numpy as np
from PIL import Image,ImageDraw,ImageFont

ROOT=Path(__file__).resolve().parent

def read(p):return json.loads(p.read_text(encoding='utf-8'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()

def validate_timeline(path,expected,durations,exact):
    starts=np.cumsum([0]+durations).tolist()
    now=0;frames=0;worst=0;error_sum=0;sample_count=0
    with Image.open(path) as animation:
        for index in range(animation.n_frames):
            animation.seek(index);actual=np.asarray(animation.convert('RGB'))
            duration=int(animation.info['duration'])
            end=now+duration
            for source in range(len(expected)):
                if starts[source]>=end or starts[source+1]<=now:continue
                diff=np.abs(actual.astype(np.int16)-np.asarray(expected[source]).astype(np.int16))
                worst=max(worst,int(diff.max()));error_sum+=int(diff.sum());sample_count+=diff.size
                if exact:assert not diff.any(),(path,index,source,'RGB changed')
            now=end;frames+=1
        assert animation.size==(1280,720) and now==starts[-1] and animation.info.get('loop')==0
    return {'encoded_frames':frames,'duration_ms':now,'decoded_rgb_max_error':worst,
            'decoded_rgb_mean_absolute_error':error_sum/sample_count,'looped_preview':True,
            'sha256':sha(path),'bytes':path.stat().st_size}

def main():
    manifest=read(ROOT/'manifest.json');capture=read(ROOT/'capture.json')
    groups={g['key']:g for g in capture['groups']}
    out=ROOT/'renders';out.mkdir(exist_ok=True)
    # One palette for all nine GIFs: unchanged terrain cannot flicker from frame quantization.
    samples=[Image.open(ROOT/manifest['background']).convert('RGB')]
    for group in capture['groups']:
        for index in [0,8,16,24,32]:
            samples.append(Image.open(group['frames'][index]['path']).convert('RGB').crop((240,270,920,450)))
    atlas=Image.new('RGB',(1280,720+180*(len(samples)-1)),(35,38,48))
    atlas.paste(samples[0],(0,0))
    for i,sample in enumerate(samples[1:]):atlas.paste(sample,(0,720+180*i))
    palette=atlas.quantize(colors=256,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
    font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',18)
    report={'groups':[],'webp_lossless':True,'gif_shared_palette':True,
            'gif_palette_sha256':hashlib.sha256(bytes(palette.getpalette())).hexdigest(),
            'full_canvas':[1280,720],'filmstrip_crop':[240,270,920,450],
            'source':'actual Godot GPU screenshots, not a drawn reconstruction'}
    for group in manifest['groups']:
        captured=groups[group['key']]
        frames=[]
        for row in captured['frames']:
            assert sha(Path(row['path']))==row['sha256']
            frames.append(Image.open(row['path']).convert('RGB'))
        durations=[int(x) for x in group['durations_ms']]
        assert durations==[int(x) for x in captured['durations_ms']]
        frames[0].save(ROOT/group['webp'],format='WEBP',save_all=True,append_images=frames[1:],
                       duration=durations,loop=0,lossless=True,quality=100,method=4,exact=True)
        indexed=[f.quantize(palette=palette,dither=Image.Dither.NONE) for f in frames]
        indexed[0].save(ROOT/group['gif'],format='GIF',save_all=True,append_images=indexed[1:],
                        duration=durations,loop=0,disposal=1,optimize=False)
        shutil.copyfile(captured['frames'][0]['path'],ROOT/group['poster'])
        strip=Image.new('RGB',(704,1120),(23,28,39));draw=ImageDraw.Draw(strip)
        draw.text((12,8),group['key']+' / GPU / 0.6 scale',fill='white',font=font)
        for row,index in enumerate([0,8,16,24,32]):
            y=40+row*216
            draw.text((12,y),'Frame '+str(index)+' / '+str(sum(durations[:index]))+' ms',fill='#b3c2d7',font=font)
            strip.paste(frames[index].crop((240,270,920,450)),(12,y+25))
        strip.save(ROOT/group['filmstrip'])
        result={'key':group['key'],'input_frames':len(frames),
                'webp':validate_timeline(ROOT/group['webp'],frames,durations,True),
                'gif':validate_timeline(ROOT/group['gif'],frames,durations,False)}
        report['groups'].append(result)
        print('PASS',group['key'],result['webp']['encoded_frames'],'lossless frames',flush=True)
    (ROOT/'media-checks.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')

if __name__=='__main__':main()
