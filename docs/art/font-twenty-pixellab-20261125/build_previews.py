"""Сборка неизменённых листов PixelLab и малых числовых образцов для сравнения."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[2]
REPORT=REPO/'test_reports/font-twenty-pixellab-20261125'
FONT=str(REPO/'assets/ui/combat_fonts/combat_letters.ttf')


def font(size): return ImageFont.truetype(FONT,size)


def digit_crop(im, source_id=None):
    # Провайдер добавил HUD над образцом18; нужна именно строка цифр, а не иконки.
    if source_id=='18':
        box=(96,99,217,114)
        return im.crop(box),box
    # Расширенный поиск учитывает рамку провайдера; исходный лист не меняется.
    rgb=im.convert('RGB')
    rows=[]
    for y in range(180):
        count=sum(1 for r,g,b in [rgb.getpixel((x,y)) for x in range(im.width)] if min(r,g,b)>145)
        rows.append(count>=6)
    first=next(y for y,occupied in enumerate(rows) if occupied)
    last=first
    for y in range(first+1,180):
        if rows[y]: last=y
        elif y-last>=4: break
    points=[(x,y) for y in range(first,last+1) for x in range(im.width) if min(rgb.getpixel((x,y)))>145]
    left=min(p[0] for p in points); right=max(p[0] for p in points)+1
    box=(left,first,right,last+1)
    return im.crop(box),box


def main():
    variants=json.loads((ROOT/'briefs.json').read_text(encoding='utf-8'))['variants']
    validation=[]
    for start in (0,10):
        canvas=Image.new('RGB',(1440,1640),'#10151c')
        draw=ImageDraw.Draw(canvas)
        draw.text((24,12),f'PixelLab · варианты {start+1:02}–{start+10:02}',font=font(30),fill='#ffffff')
        draw.text((24,48),'Полные листы: 50%. Цифры справа: высота 14 / 20 / 24 px.',font=font(23),fill='#b6c6d4')
        for local,v in enumerate(variants[start:start+10]):
            x=20+(local%2)*710; y=90+(local//2)*308
            draw.rounded_rectangle((x,y,x+694,y+292),radius=8,fill='#202630')
            draw.text((x+10,y+7),v['id']+' · '+v['name'],font=font(24),fill='#f4d18a')
            source_id=v.get('selected_source',v['id'])
            src=ROOT/'pixellab'/(source_id+'.png')
            im=Image.open(src).convert('RGB')
            if im.size!=(512,512): raise ValueError(f'{src}: {im.size}')
            canvas.paste(im.resize((256,256),Image.Resampling.NEAREST),(x+8,y+35))
            crop,box=digit_crop(im,source_id)
            for i,h in enumerate((14,20,24)):
                resized=crop.resize((round(crop.width*h/crop.height),h),Image.Resampling.NEAREST)
                if resized.width>410: raise ValueError(f'{v["id"]} digit sample too wide: {resized.width}')
                sy=y+68+i*74
                draw.text((x+276,sy-24),str(h)+' px',font=font(19),fill='#bbc6d4')
                canvas.paste(resized,(x+276,sy))
            receipt=json.loads((ROOT/'receipts'/(source_id+'.json')).read_text(encoding='utf-8'))
            sha=hashlib.sha256(src.read_bytes()).hexdigest()
            if sha!=receipt['sha256']: raise ValueError('Source hash changed '+v['id'])
            validation.append(dict(id=v['id'],source_id=source_id,size=list(im.size),sha256=sha,digit_box=list(box),digit_height=crop.height,usage=receipt.get('usage')))
        canvas.save(ROOT/f'contact-sheet-{start+1:02}-{start+10:02}.png')
    # Независимое ревью должно видеть глифы в исходном разрешении.
    for start in (0,5,10,15):
        canvas=Image.new('RGB',(1560,1104),'#10151c')
        draw=ImageDraw.Draw(canvas)
        for local,v in enumerate(variants[start:start+5]):
            x=(local%3)*520; y=(local//3)*552
            draw.text((x+10,y+3),v['id']+' · '+v['name'],font=font(26),fill='#f4d18a')
            canvas.paste(Image.open(ROOT/'pixellab'/(v.get('selected_source',v['id'])+'.png')).convert('RGB'),(x,y+36))
        canvas.save(ROOT/f'review-{start+1:02}-{start+5:02}.png')
    overview=Image.new('RGB',(1100,1180),'#10151c')
    draw=ImageDraw.Draw(overview)
    draw.text((20,12),'20 вариантов PixelLab · цифры высотой 24 и 14 px',font=font(28),fill='#ffffff')
    for i,v in enumerate(variants):
        x=20+(i//10)*550; y=60+(i%10)*110
        draw.rounded_rectangle((x,y,x+520,y+102),radius=6,fill='#202630')
        draw.text((x+10,y+3),v['id']+' · '+v['name'],font=font(24),fill='#f4d18a')
        sid=v.get('selected_source',v['id'])
        crop,_=digit_crop(Image.open(ROOT/'pixellab'/(sid+'.png')).convert('RGB'),sid)
        for h,dy in ((24,34),(14,73)):
            draw.text((x+10,y+dy),str(h),font=font(18),fill='#bbc6d4')
            overview.paste(crop.resize((round(crop.width*h/crop.height),h),Image.Resampling.NEAREST),(x+48,y+dy))
    overview.save(ROOT/'digits-overview.png')
    (REPORT/'image-validation.json').write_text(json.dumps(validation,ensure_ascii=False,indent=2),encoding='utf-8')
    print('20 selected PNGs/receipt hashes verified; 3 comparisons + 4 full-size review grids')


if __name__=='__main__': main()
