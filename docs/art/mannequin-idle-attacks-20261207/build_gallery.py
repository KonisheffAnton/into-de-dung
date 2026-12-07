"""Package exact whole PNG frames into atlases and standalone animated previews."""
import base64
import hashlib
import json
import shutil
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT.parent / 'mannequin-loadouts-20261207'
REPO = ROOT.parents[2]
manifest = json.loads((SOURCE/'manifest.json').read_text(encoding='utf-8'))
validation = {item['id']:item for item in json.loads((ROOT/'frame-validation.json').read_text(encoding='utf-8'))}
selection = json.loads((ROOT/'selection.json').read_text(encoding='utf-8')) if (ROOT/'selection.json').exists() else {}
assets = ROOT/'assets'; assets.mkdir(exist_ok=True)
sha = lambda b:hashlib.sha256(b).hexdigest()
uri = lambda p:'data:image/png;base64,'+base64.b64encode(p.read_bytes()).decode()
write_json = lambda path,data:path.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
items, checks, all_frames = [], [], {}
for source_item in manifest['items']:
    key = source_item['id']
    reference = assets/f'{key}-reference.png'
    shutil.copyfile(SOURCE/source_item['imagePath'],reference)
    item = {k:source_item[k] for k in ['id','label','group','anchor','scale']}
    item.update({'referenceImage':uri(reference),'referencePath':reference.relative_to(ROOT).as_posix(),'clips':{}})
    for mode in ['idle','attack']:
        clip_id = selection.get(f'{key}-{mode}',f'{key}-{mode}')
        info = validation[clip_id]
        paths = sorted((ROOT/'base'/clip_id).glob('*.png'))
        assert len(paths)==info['frames'] and info['unique_rgba']>1,clip_id
        frames = [Image.open(p).convert('RGBA') for p in paths]
        assert frames[0].tobytes()==Image.open(reference).convert('RGBA').tobytes()
        atlas = Image.new('RGBA',(8*256,((len(frames)+7)//8)*256))
        for index,frame in enumerate(frames):
            atlas.paste(frame,((index%8)*256,(index//8)*256))
        target = assets/f'{key}-{mode}.png'; atlas.save(target)
        for index,frame in enumerate(frames):
            canonical = info['frame_sources'][index]
            cell = atlas.crop(((canonical%8)*256,(canonical//8)*256,(canonical%8+1)*256,(canonical//8+1)*256))
            assert cell.tobytes()==frame.tobytes(),(clip_id,index,'atlas mismatch')
        item['clips'][mode]={'image':uri(target),'imagePath':target.relative_to(ROOT).as_posix(),
                            'clipId':clip_id,'frameCount':len(frames),'columns':8,'frameWidth':256,'frameHeight':256,
                            'frameMs':100,'frameSources':info['frame_sources'],'bounds':[x['bounds'] for x in info['records']]}
        all_frames[(key,mode)]=frames
        checks.append({'loadout':key,'mode':mode,'clip_id':clip_id,'frames':len(frames),'unique_rgba':info['unique_rgba'],
                       'atlas_rgba_exact':True,'first_frame_exact':True,'min_margin':info['min_margin'],
                       'last_frame_equals_first':info['last_frame_equals_first'],'atlas_sha256':sha(target.read_bytes()),
                       'reused_previous_attack':bool(info.get('reuse'))})
    items.append(item)
for key in ['floor','masonry']:
    shutil.copyfile(SOURCE/'assets'/f'{key}.png',assets/f'{key}.png')
data={'tile':{'floor':uri(assets/'floor.png'),'masonry':uri(assets/'masonry.png'),'nativeWidth':128},'items':items,'slots':manifest['slots']}
(ROOT/'animation-data.js').write_text('window.ANIMATION_DATA = '+json.dumps(data,ensure_ascii=False)+';\n',encoding='utf-8')
small_items=[]
for item in items:
    small={k:v for k,v in item.items() if k not in ['referenceImage','clips']}
    small['clips']={mode:{k:v for k,v in clip.items() if k!='image'} for mode,clip in item['clips'].items()}
    small_items.append(small)
write_json(ROOT/'manifest.json',{'items':small_items,'slots':manifest['slots'],'tile':{'nativeWidth':128}})
write_json(ROOT/'validation.json',{'loadouts':16,'clips':32,'checks':checks,'atlas_frames_verified':sum(x['frames'] for x in checks),'walking_created':False,'runtime_integration':False})

# Overview is a contact-sheet animation of whole frames, without local body deformation.
font=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',18)
small=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',14)
media_checks=[]
for mode,title in [('idle','Ожидание'),('attack','Атаки')]:
    count=max(len(all_frames[(item['id'],mode)]) for item in items)
    timeline=[]
    for time in range(count):
        sheet=Image.new('RGB',(1024,1300),'#292c33'); draw=ImageDraw.Draw(sheet)
        draw.text((18,10),f'{title} · 16 вариантов оружия',font=font,fill='#f0dfc2')
        draw.text((18,37),'Без ходьбы и внедрения в игру',font=small,fill='#d5c9b8')
        for index,item in enumerate(items):
            x,y=index%4*256,index//4*310+60
            draw.text((x+8,y+7),item['label'],font=font,fill='#f0dfc2')
            frames=all_frames[(item['id'],mode)]; frame=frames[time%len(frames)]
            sheet.paste(frame,(x,y+48),frame)
        timeline.append(sheet)
    webp=ROOT/f'all-{mode}.webp'
    timeline[0].save(webp,save_all=True,append_images=timeline[1:],duration=100,loop=0,lossless=True,method=4)
    palette=Image.new('RGB',(1024,1300*len(timeline)))
    for index,frame in enumerate(timeline): palette.paste(frame,(0,1300*index))
    palette=palette.quantize(colors=256,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
    gif_frames=[frame.quantize(palette=palette,dither=Image.Dither.NONE) for frame in timeline]
    gif=ROOT/f'all-{mode}.gif'; gif_frames[0].save(gif,save_all=True,append_images=gif_frames[1:],duration=100,loop=0,optimize=False,disposal=1)
    timeline[0].save(ROOT/f'all-{mode}-still.png')
    for path,expected in [(webp,timeline),(gif,[frame.convert('RGB') for frame in gif_frames])]:
        decoded=Image.open(path); exposed=[]
        for index in range(decoded.n_frames):
            decoded.seek(index); frame=decoded.convert('RGB'); duration=decoded.info.get('duration',100)
            assert duration%100==0,(path.name,index,duration)
            exposed.extend([frame.copy()]*(duration//100))
        assert len(exposed)==len(expected),(path.name,len(exposed),len(expected))
        assert all(a.tobytes()==b.tobytes() for a,b in zip(exposed,expected)),path.name
        media_checks.append({'path':path.name,'exposures':len(exposed),'duration_ms':len(exposed)*100,'exact_to_encoded_timeline':True,'lossless':path.suffix=='.webp'})
write_json(ROOT/'media-validation.json',media_checks)
print(json.dumps({'clips':len(checks),'frames':sum(x['frames'] for x in checks),'media':media_checks}))
