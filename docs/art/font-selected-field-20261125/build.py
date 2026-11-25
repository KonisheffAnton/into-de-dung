"""Сравнение готовых рисунков букв на неизменном GPU-снимке поля."""
from pathlib import Path
import hashlib
import json
import shutil

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[2]
SHEETS=ROOT.parent/'font-twenty-pixellab-20261125'
BOARD=ROOT.parent/'movement-arrow-styles-20261125/approved-board.png'
ORDER=['04','05','06','19','13','11','12']
NAMES={'04':'Широкий тяжёлый','05':'Мягкий квадрат','06':'Рубленые углы','19':'Сверхчитаемый','13':'Комикс','11':'Каменная резьба','12':'Рунный читаемый'}
FONT=str(REPO/'assets/ui/combat_fonts/combat_letters.ttf')
COLORS={'damage':(243,234,215),'critical':(242,155,155),'heal':(101,223,204),'block':(141,202,255),'miss':(210,217,229)}


def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()


def bounds(mask):
    ys,xs=np.where(mask)
    return (int(xs.min()),int(ys.min()),int(xs.max())+1,int(ys.max())+1)


def row_after(mask,start):
    active=np.sum(mask,axis=1)>8
    first=next(y for y in range(start,len(active)) if active[y])
    last=first
    for y in range(first+1,len(active)):
        if active[y]:last=y
        elif y-last>=3:break
    return first,last+1


def split_words(mask,n):
    occupied=np.any(mask,axis=0)
    xs=np.where(occupied)[0]
    gaps=[]
    for a,b in zip(xs[:-1],xs[1:]):
        if b-a>1:gaps.append((int(b-a-1),int(a),int(b)))
    cuts=sorted(sorted(gaps,reverse=True)[:n-1],key=lambda g:g[1])
    starts=[int(xs[0])]+[b for _,a,b in cuts]
    ends=[a+1 for _,a,b in cuts]+[int(xs[-1])+1]
    return list(zip(starts,ends))


def extract(im,box):
    # Вычитается только ровный фон; форму штрихов задаёт исходный PixelLab PNG.
    rgb=np.asarray(im.convert('RGB')).astype(np.float64)
    x0,y0,x1,y1=box
    crop=rgb[y0:y1,x0:x1]
    bg=np.median(np.concatenate([rgb[max(0,y0-2):y0].reshape(-1,3),rgb[y1:min(512,y1+2)].reshape(-1,3)]),axis=0)
    fg=np.percentile(crop.reshape(-1,3),98,axis=0)
    vector=fg-bg
    alpha=np.clip(np.sum((crop-bg)*vector,axis=2)/max(1,float(np.sum(vector*vector))),0,1)
    alpha[alpha<0.15]=0
    alpha=np.round(alpha*255).astype('uint8')
    # Точная светлая область отсекает только пустой фон вокруг выбранной строки.
    rect=bounds(alpha>0)
    return Image.fromarray(alpha).crop(rect)


def scaled(mask,height):
    return mask.resize((round(mask.width*height/mask.height),height),Image.Resampling.NEAREST)


def number_mask(text,height,digits,operators,gap):
    parts=[]
    for character in text:
        if character in digits:parts.append(scaled(digits[character],height))
        else:
            op,reference_height=operators[character]
            factor=height/reference_height
            parts.append(op.resize((max(1,round(op.width*factor)),max(1,round(op.height*factor))),Image.Resampling.NEAREST))
    spacing=max(1,round(gap*height))
    out=Image.new('L',(sum(p.width for p in parts)+spacing*(len(parts)-1),height))
    x=0
    for part in parts:
        out.paste(part,(x,round((height-part.height)/2)));x+=part.width+spacing
    return out


def outlined(mask,color):
    # Диск4px соответствует заданному размеру контура; геометрия сравнения едина.
    padded=Image.new('L',(mask.width+8,mask.height+8));padded.paste(mask,(4,4))
    a=np.asarray(padded);d=np.zeros_like(a)
    for dy in range(-4,5):
        for dx in range(-4,5):
            if dx*dx+dy*dy>16:continue
            shifted=np.zeros_like(a)
            y0=max(0,dy);y1=min(a.shape[0],a.shape[0]+dy)
            x0=max(0,dx);x1=min(a.shape[1],a.shape[1]+dx)
            shifted[y0:y1,x0:x1]=a[y0-dy:y1-dy,x0-dx:x1-dx]
            d=np.maximum(d,shifted)
    out=Image.new('RGBA',padded.size,(20,15,31,0));out.putalpha(Image.fromarray(d))
    ink=Image.new('RGBA',padded.size,(*color,0));ink.putalpha(padded)
    return Image.alpha_composite(out,ink)


def main():
    ROOT.mkdir(parents=True,exist_ok=True)
    for folder in ['fields','overlays','cutouts','details']:(ROOT/folder).mkdir(exist_ok=True)
    # Собственный снимок фиксирует вход: чужая витрина может обновляться параллельно.
    for source,target in [(BOARD,ROOT/'source-board.png'),(BOARD.parent/'capture-approved.json',ROOT/'source-capture.json'),(BOARD.parent/'background-only.png',ROOT/'source-empty.png')]:
        if not target.exists():shutil.copyfile(source,target)
    board=Image.open(ROOT/'source-board.png').convert('RGBA')
    assert board.size==(1280,720)
    empty=Image.open(ROOT/'source-empty.png').convert('RGBA')
    model_mask=np.any(np.asarray(board)!=np.asarray(empty),axis=2)
    manifest={'source_board':str(BOARD.relative_to(REPO)).replace('\\','/'),'source_sha256':sha(ROOT/'source-board.png'),'render':'static compositing of existing GPU field and PixelLab specimen crops; no new Godot capture','order':ORDER,'variants':[],'sizes':[14,20],'outline':4,'colors':COLORS,'source_hashes':{},'all_outside_overlay_exact':True,'model_pixels':int(model_mask.sum()),'text_model_overlap_pixels':0}
    proof=Image.new('RGB',(1200,7*104+50),'#171921');draw=ImageDraw.Draw(proof)
    draw.text((16,8),'Вырезки из PixelLab: −24 / −137 / +32 / КРИТ! / БЛОК / ПРОМАХ',font=ImageFont.truetype(FONT,24),fill='white')
    previews={h:[] for h in [14,20]}
    for i,ident in enumerate(ORDER):
        path=SHEETS/'pixellab'/(ident+'.png');im=Image.open(path).convert('RGB');rgb=np.asarray(im).astype(int)
        receipt=json.loads((SHEETS/'receipts'/(ident+'.json')).read_text(encoding='utf-8'));assert sha(path)==receipt['sha256']
        manifest['source_hashes'][ident]=sha(path)
        gold=(rgb[:,:,0]-rgb[:,:,2]>45)&(rgb[:,:,1]-rgb[:,:,2]>18)&(rgb[:,:,0]>150)&(rgb[:,:,1]>110)
        # Единичные тёплые пиксели в белых строках не должны растянуть область вырезки.
        counts=np.sum(gold,axis=1);peak=int(np.argmax(counts));y0=peak;y1=peak+1
        while y0>0 and counts[y0-1]>=10:y0-=1
        while y1<512 and counts[y1]>=10:y1+=1
        gold_boxes=[(x0,y0,x1,y1) for x0,x1 in split_words(gold[y0:y1],5)]
        white=np.min(rgb,axis=2)>155
        wy0,wy1=row_after(white,y1+2)
        word_boxes=[(x0,wy0,x1,wy1) for x0,x1 in split_words(white[wy0:wy1],4)]
        boxmap={'damage':gold_boxes[1],'critical':gold_boxes[2],'heal':gold_boxes[3],'crit_word':word_boxes[0],'block':word_boxes[1],'miss':word_boxes[2]}
        masks={key:extract(im,box) for key,box in boxmap.items()}
        # Выбранные U цифры были показаны из верхнего ряда: образцы собираем из него.
        ty0,ty1=row_after(white,0)
        digit_spans=split_words(white[ty0:ty1],10)
        assert len(digit_spans)==10
        digits={str(j):extract(im,(x0,ty0,x1,ty1)) for j,(x0,x1) in enumerate(digit_spans)}
        gap=float(np.median([digit_spans[j+1][0]-digit_spans[j][1] for j in range(9)]))/(ty1-ty0)
        operators={}
        for sign,key in [('-', 'damage'),('+','heal')]:
            m=masks[key]; spans=split_words(np.asarray(m)>127,3);x0,x1=spans[0]
            op=m.crop((x0,0,x1,m.height));op=op.crop(op.getbbox());operators[sign]=(op,m.height)
        for character,mask in digits.items():mask.save(ROOT/'cutouts'/f'{ident}-digit-{character}-alpha.png')
        for key,mask in masks.items():mask.save(ROOT/'cutouts'/f'{ident}-{key}-alpha.png')
        px=235;py=i*104+68
        draw.text((16,py),ident+' · '+NAMES[ident],font=ImageFont.truetype(FONT,18),fill='#f4d18a')
        for key in ['damage','critical','heal','crit_word','block','miss']:
            mask=number_mask({'damage':'-24','critical':'-137','heal':'+32'}[key],24,digits,operators,gap) if key in ['damage','critical','heal'] else scaled(masks[key],24)
            ink=Image.new('RGB',mask.size,'white');proof.paste(ink,(px,py),mask);px+=mask.width+28
        variant={'id':ident,'name':NAMES[ident],'boxes':{k:list(v) for k,v in boxmap.items()},'digit_boxes':[[x0,ty0,x1,ty1] for x0,x1 in digit_spans],'numeric_source':'top digit row from original selection','gap_to_height_ratio':gap,'outputs':[]}
        for height in [14,20]:
            overlay=Image.new('RGBA',board.size)
            placements=[('damage',320,324,COLORS['damage']),('block',448,324,COLORS['block']),('crit_word',576,296,COLORS['critical']),('critical',576,324,COLORS['critical']),('heal',704,324,COLORS['heal']),('miss',832,324,COLORS['miss'])]
            boxes=[]
            for key,cx,cy,color in placements:
                mask=number_mask({'damage':'-24','critical':'-137','heal':'+32'}[key],height,digits,operators,gap) if key in ['damage','critical','heal'] else scaled(masks[key],height)
                sprite=outlined(mask,color)
                x=round(cx-sprite.width/2);y=round(cy-sprite.height/2)
                overlay.alpha_composite(sprite,(x,y));boxes.append([key,x,y,sprite.width,sprite.height])
            composed=Image.alpha_composite(board,overlay)
            unchanged=np.asarray(overlay)[:,:,3]==0
            assert np.array_equal(np.asarray(composed)[unchanged],np.asarray(board)[unchanged])
            assert not np.any((~unchanged)&model_mask),'Надпись закрыла персонажа'
            overlay.save(ROOT/'overlays'/f'{ident}-{height}.png')
            composed.convert('RGB').save(ROOT/'fields'/f'{ident}-{height}.png')
            detail=composed.crop((240,270,925,415)).convert('RGB')
            detail.save(ROOT/'details'/f'{ident}-{height}.png')
            previews[height].append((ident,detail))
            variant['outputs'].append({'height':height,'path':f'fields/{ident}-{height}.png','text_boxes':boxes})
        manifest['variants'].append(variant)
    proof.save(ROOT/'crop-proof.png')
    for height,items in previews.items():
        sheet=Image.new('RGB',(725,80+len(items)*184),'#11171e');draw=ImageDraw.Draw(sheet)
        draw.text((20,12),f'Семь вариантов · высота символов {height} px',font=ImageFont.truetype(FONT,27),fill='white')
        draw.text((20,43),'Урон · блок · крит · лечение · промах',font=ImageFont.truetype(FONT,21),fill='#bdc8d4')
        for i,(ident,detail) in enumerate(items):
            y=80+i*184;draw.text((20,y),ident+' · '+NAMES[ident],font=ImageFont.truetype(FONT,23),fill='#f4d18a');sheet.paste(detail,(20,y+29))
        sheet.save(ROOT/f'overview-{height}.png')
    (ROOT/'manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
    print('Built 14 field mockups; background outside overlays byte-exact; source hashes PASS')


if __name__=='__main__':main()
