"""Compose four outfits from the same provider layers on unchanged idle frames."""
import base64, hashlib, io, json, math, shutil, zipfile
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[2]
SOURCE=REPO/'docs/art/mannequin-base-20261206'
RAW=Path('D:/Codex/home/generated_images/mannequin-equipment-20261206')
sha=lambda b:hashlib.sha256(b).hexdigest()
def write(path,value):path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
def uri(path):return 'data:image/png;base64,'+base64.b64encode(path.read_bytes()).decode()
keys=['h1','h2','a1','a2']
ids={k:json.loads((RAW/f'{k}-admission.json').read_text())['item_id'] for k in keys}
records={};layers={};base=[]
(ROOT/'assets').mkdir(exist_ok=True)
shutil.copyfile(SOURCE/'assets/floor.png',ROOT/'assets/floor.png')
with zipfile.ZipFile(RAW/'outfit-final.zip') as archive:
    meta=json.loads(archive.read('outfit.json'))
    write(ROOT/'outfit.json',meta)
    animation=next(a for a in meta['animations'] if a['animation_group_id']=='ca2e1731-a4e7-422b-a986-0ec46e690170')
    assert animation['directions']['south-east']['frames']==17
    assert set(ids.values())<=set(animation['directions']['south-east']['items_on'])
    suffix=f"animations/{animation['folder']}/south-east"
    for i in range(17):
        blob=archive.read(f'bare/{suffix}/frame_{i:03}.png')
        im=Image.open(io.BytesIO(blob)).convert('RGBA')
        original=Image.open(SOURCE/'frames'/f'{i:03}.png').convert('RGBA')
        assert im.size==(168,208) and im.tobytes()==original.tobytes(), f'Body changed: {i}'
        base.append(im)
    for key,item_id in ids.items():
        item=next(i for i in meta['items'] if i['item_id']==item_id)
        folder=ROOT/'layers'/key;folder.mkdir(parents=True,exist_ok=True)
        layers[key]=[];records[key]=[]
        for i in range(17):
            blob=archive.read(f"{item['folder']}/{suffix}/frame_{i:03}.png")
            (folder/f'{i:03}.png').write_bytes(blob)
            im=Image.open(io.BytesIO(blob)).convert('RGBA');assert im.size==(168,208)
            layers[key].append(im)
            records[key].append({'frame':i,'png_sha256':sha(blob),'rgba_sha256':sha(im.tobytes()),'alpha_bbox':im.getbbox()})
        for direction in meta['directions']:
            path=folder/'rotations'/f'{direction}.png';path.parent.mkdir(exist_ok=True)
            path.write_bytes(archive.read(f"{item['folder']}/rotations/{direction}.png"))

combos=[('h1-a1','H1 + A1','Открытый шлем · серебряный нагрудник','h1','a1'),('h1-a2','H1 + A2','Открытый шлем · кожа и кольчуга','h1','a2'),('h2-a1','H2 + A1','Закрытый шлем · серебряный нагрудник','h2','a1'),('h2-a2','H2 + A2','Закрытый шлем · кожа и кольчуга','h2','a2')]
all_frames={'base':base}
validation=[]
for key,label,note,helmet,armor in combos:
    frames=[]
    for i,body in enumerate(base):
        composed=Image.alpha_composite(Image.alpha_composite(body,layers[armor][i]),layers[helmet][i])
        gear=ImageChops.lighter(layers[armor][i].getchannel('A'),layers[helmet][i].getchannel('A'))
        outside=gear.point(lambda a:0 if a else 255)
        diff=ImageChops.difference(composed,body)
        for ch in diff.split():assert ImageChops.multiply(ch,outside).getbbox() is None
        frames.append(composed)
    all_frames[key]=frames
    validation.append({'combination':key,'helmet':ids[helmet],'armor':ids[armor],'frames':17,'pixels_outside_items_unchanged':True})

items=[]
descriptors=[('base','Без снаряжения','Та же исходная анимация',None,None)]+combos
for key,label,note,helmet,armor in descriptors:
    frames=all_frames[key];atlas=Image.new('RGBA',(168*8,208*3))
    for i,im in enumerate(frames):
        atlas.paste(im,((i%8)*168,(i//8)*208))
        assert atlas.crop(((i%8)*168,(i//8)*208,(i%8+1)*168,(i//8+1)*208)).tobytes()==im.tobytes()
    path=ROOT/'assets'/f'{key}.png';atlas.save(path)
    items.append({'id':key,'label':label,'note':note,'atlas':uri(path),'frameWidth':168,'frameHeight':208,'columns':8,'frameCount':17,'durationsMs':[100]*17,'anchor':[84,174],'scale':.4})
    if key!='base':
        sheet=Image.new('RGB',(168*5,230*4),'#292c33');draw=ImageDraw.Draw(sheet)
        for i,im in enumerate(frames):
            x=i%5*168;y=i//5*230;sheet.paste(im,(x,y+20),im);draw.text((x+4,y+2),str(i),fill='white')
        sheet.save(ROOT/f'{key}-contact.png')
data={'items':items,'tile':{'image':uri(ROOT/'assets/floor.png'),'width':128,'height':96},'subtitle':'Два шлема × два доспеха. Одна и та же анимация тела, отдельные слои предметов. Без внедрения в игру.'}
(ROOT/'preview-data.js').write_text('window.PREVIEW_DATA = '+json.dumps(data,ensure_ascii=False)+';\n',encoding='utf-8')
write(ROOT/'manifest.json',{**data,'items':[{k:v for k,v in x.items() if k!='atlas'} for x in items],'tile':{'width':128,'height':96}})
write(ROOT/'validation.json',{'same_body_all_17_frames_rgba':True,'same_timing_100ms':True,'original_source_unchanged':True,'combinations':validation,'provider_layers':records,'provider_draw_order':meta['draw_order'],'used_draw_order':['bare','top','head'],'integration':False})
write(ROOT/'item-ids.json',ids)
print('17 unchanged body frames; 68 provider layers; 68 combinations; atlas parity verified.')
