"""Preserve the two new armed body clips before transferring equipment."""
import io,json,hashlib,zipfile
from pathlib import Path
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parent
RAW=Path('D:/Codex/home/generated_images/mannequin-attacks-20261206')
sha=lambda b:hashlib.sha256(b).hexdigest()
records={}
with zipfile.ZipFile(RAW/'attacks-bare.zip') as z:
    metadata=json.loads(z.read('metadata.json'))
    state=next(s for s in metadata['states'] if s['character']['id']=='46b88ed9-9987-4d27-b906-2110eb463026')
    for key in ['sword','greatsword']:
        names=[name for name in state['frames']['animations'] if key in name.lower() and 'attack' in name.lower() and (key!='sword' or 'greatsword' not in name.lower())]
        assert len(names)==1,(key,names)
        paths=state['frames']['animations'][names[0]]['south-east'];frames=[];rows=[]
        folder=ROOT/'base'/key;folder.mkdir(parents=True,exist_ok=True)
        for i,path in enumerate(paths):
            blob=z.read(path);(folder/f'{i:03}.png').write_bytes(blob)
            im=Image.open(io.BytesIO(blob)).convert('RGBA');frames.append(im)
            rows.append({'frame':i,'png_sha256':sha(blob),'rgba_sha256':sha(im.tobytes()),'size':list(im.size),'bbox':im.getbbox()})
        assert len({im.size for im in frames})==1
        w,h=frames[0].size;pose=Image.open(ROOT/'poses'/f'{key}-image.png').convert('RGBA')
        dx=(w-pose.width)//2;dy=(h-pose.height)//2
        assert frames[0].crop((dx,dy,dx+pose.width,dy+pose.height)).tobytes()==pose.tobytes(),'Check provider first-frame placement'
        records[key]={'animation_group_id':json.loads((RAW/f'{key}-attack-admission.json').read_text())['animation_group_id'],'zip_name':names[0],'frame_count':len(frames),'canvas':[w,h],'anchor':[128+dx,198+dy],'first_pose_rgba_exact_after_padding':True,'padding_offset':[dx,dy],'frames':rows}
        for part in range((len(frames)+14)//15):
            selected=list(enumerate(frames))[part*15:(part+1)*15]
            sheet=Image.new('RGB',(w*5,(h+20)*3),'#292c33');d=ImageDraw.Draw(sheet)
            for j,(i,im) in enumerate(selected):
                x=j%5*w;y=j//5*(h+20);sheet.paste(im,(x,y+20),im);d.text((x+4,y+2),str(i),fill='white')
            sheet.save(ROOT/f'{key}-base-contact-{part+1}.png')
        picks=list(range(0,len(frames),4));sheet=Image.new('RGB',(w*3,(h+20)*((len(picks)+2)//3)),'#292c33');d=ImageDraw.Draw(sheet)
        for j,i in enumerate(picks):
            x=j%3*w;y=j//3*(h+20);sheet.paste(frames[i],(x,y+20),frames[i]);d.text((x+4,y+2),str(i),fill='white')
        sheet.save(ROOT/f'{key}-motion-summary.png')
(ROOT/'base-validation.json').write_text(json.dumps(records,indent=2)+'\n',encoding='utf-8')
print({k:{x:r[x] for x in ['frame_count','canvas','anchor']} for k,r in records.items()})
