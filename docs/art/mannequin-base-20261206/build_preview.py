"""Package unmodified PixelLab PNGs and a standalone comparison; no game writes."""
import base64, hashlib, io, json, math, zipfile
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
RAW = Path('D:/Codex/home/generated_images/mannequin-base-20261206')
CHARACTER = '46b88ed9-9987-4d27-b906-2110eb463026'
GROUP = 'ca2e1731-a4e7-422b-a986-0ec46e690170'
sha = lambda b: hashlib.sha256(b).hexdigest()
def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
def uri(path):
    return 'data:image/png;base64,'+base64.b64encode(path.read_bytes()).decode()

with zipfile.ZipFile(RAW/'animated-export.zip') as archive:
    metadata = json.loads(archive.read('metadata.json'))
    state = next(s for s in metadata['states'] if s['character']['id'] == CHARACTER)
    candidates = [n for n in archive.namelist() if n.startswith(state['folder']+'/animations/') and '/south-east/' in n and n.endswith('.png')]
    candidates.sort()
    assert candidates, 'No animation frames in export'
    frames = []
    records = []
    (ROOT/'frames').mkdir(exist_ok=True)
    for i, name in enumerate(candidates):
        blob = archive.read(name)
        target = ROOT/'frames'/f'{i:03}.png'
        target.write_bytes(blob)
        frame = Image.open(io.BytesIO(blob)).convert('RGBA')
        frames.append(frame)
        records.append({'file':target.relative_to(ROOT).as_posix(), 'png_sha256':sha(blob), 'rgba_sha256':sha(frame.tobytes()), 'size':list(frame.size), 'bbox':frame.getbbox()})
    write_json(ROOT/'export-metadata.json', metadata)

assert len({im.size for im in frames}) == 1
width,height = frames[0].size
assert (width,height)==(168,208), 'Check provider canvas/pivot before presenting a changed canvas'
reference = Image.open(ROOT/'rotations/south-east.png').convert('RGBA')
assert frames[0].crop((0,20,168,188)).tobytes() == reference.tobytes(), 'Provider padding changed'
columns=8
atlas=Image.new('RGBA',(width*columns,height*math.ceil(len(frames)/columns)))
for i,im in enumerate(frames):
    atlas.paste(im,((i%columns)*width,(i//columns)*height))
    assert atlas.crop(((i%columns)*width,(i//columns)*height,(i%columns+1)*width,(i//columns+1)*height)).tobytes()==im.tobytes()
atlas.save(ROOT/'assets/idle-atlas.png')
durations=[100]*len(frames)  # Explicit preview cadence, not a claim about a returned API timestamp.
frames[0].save(ROOT/'idle-transparent.webp',save_all=True,append_images=frames[1:],duration=durations,loop=0,lossless=True,exact=True)

items=[]
for id,label,note,file,count,cols in [
    ('accepted','Выбранные пропорции','Исходная основа до удаления лица','assets/accepted-base.png',1,1),
    ('faceless','Безликий болванчик','Лысый, без черт лица, в простом белье','rotations/south-east.png',1,1),
    ('idle','Анимация ожидания','PixelLab · лёгкое дыхание · без снаряжения','assets/idle-atlas.png',len(frames),columns),
]:
    items.append({'id':id,'label':label,'note':note,'atlas':uri(ROOT/file),'frameWidth':168,'frameHeight':208 if count>1 else 168,'columns':cols,'frameCount':count,'durationsMs':durations if count>1 else [1000],'anchor':[84,174 if count>1 else 154],'scale':.4})
data={'items':items,'tile':{'image':uri(ROOT/'assets/floor.png'),'width':128,'height':96},'subtitle':'Выбранная основа, безликая версия и анимация. Отдельная проба без внедрения в игру.'}
(ROOT/'preview-data.js').write_text('window.PREVIEW_DATA = '+json.dumps(data,ensure_ascii=False)+';\n',encoding='utf-8')
manifest={**data,'items':[{k:v for k,v in item.items() if k!='atlas'} for item in items],'tile':{'width':128,'height':96}}
write_json(ROOT/'manifest.json',manifest)

contact=Image.new('RGB',(5*168,math.ceil(len(frames)/5)*230),'#292c33')
draw=ImageDraw.Draw(contact)
for i,im in enumerate(frames):
    x=(i%5)*168;y=(i//5)*230
    contact.paste(im,(x,y+20),im);draw.text((x+8,y+4),str(i),fill='white')
contact.save(ROOT/'animation-contact.png')
original=Image.open(ROOT/'assets/accepted-base.png').convert('RGBA')
faceless=Image.open(ROOT/'rotations/south-east.png').convert('RGBA')
write_json(ROOT/'validation.json',{'character_id':CHARACTER,'animation_group_id':GROUP,'frame_count':len(frames),'frames':records,'unique_frames':len({r['rgba_sha256'] for r in records}),'durations_ms':durations,'preview_duration_source':'Explicit 100ms per returned frame','atlas_cell_parity':True,'same_static_alpha':original.getchannel('A').tobytes()==faceless.getchannel('A').tobytes(),'accepted_bbox':original.getbbox(),'faceless_bbox':faceless.getbbox(),'same_first_last_rgba':frames[0].tobytes()==frames[-1].tobytes(),'first_frame_matches_faceless_after_padding':True,'provider_canvas_padding':[0,20,0,20],'integration':False})
print(f'Packaged {len(frames)} provider frames; atlas pixels verified.')
