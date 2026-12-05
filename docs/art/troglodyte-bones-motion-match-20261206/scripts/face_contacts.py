"""Enlarge matching source/output face regions for eye-state inspection."""
import json,math
from pathlib import Path
from PIL import Image,ImageDraw
R=Path(__file__).resolve().parent
for path in (R/'clips').glob('*/clip.json'):
    dest=path.parent;meta=json.loads(path.read_text(encoding='utf-8'));cache=dest/'face-contact-signature.json'
    if cache.exists() and json.loads(cache.read_text())['signature']==meta['signature']:continue
    out=Image.new('RGB',(2016,9*234),(42,43,50));draw=ImageDraw.Draw(out)
    for i in range(33):
        src=Image.open(R/'references'/meta['action']/f'{i:02}.png').convert('RGBA');pixels=src.load();points=[]
        for y in range(256):
            for x in range(256):
                red,g,b,a=pixels[x,y]
                if red>235 and g>225 and b>150 and a>128:points.append((x,y))
        if points:cx=sum(x for x,y in points)/len(points);cy=sum(y for x,y in points)/len(points)
        else:cx,cy=(105,100) if meta['action']=='idle' else (80,185)
        left=max(0,min(172,round(cx)-42));top=max(0,min(186,round(cy)-46));box=(left,top,left+84,top+70)
        pair=[src,Image.open(dest/'frames'/f'{i:02}.png').convert('RGBA')]
        x=i%4*504;y=i//4*234
        draw.text((x+4,y+2),f'{i}: ordinary | {meta["key"]}',fill='white')
        for n,im in enumerate(pair):
            face=im.crop(box).resize((252,210),Image.Resampling.NEAREST);out.paste(face,(x+n*252,y+24),face)
    out.save(dest/'face-contact.png');cache.write_bytes((json.dumps({'signature':meta['signature']})+'\n').encode())
    print(meta['key'],flush=True)
