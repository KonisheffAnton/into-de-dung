"""Ten native UI endpoint studies; original N08 dots and approved actors stay exact."""
from pathlib import Path
import importlib.util
import hashlib
import html
import json
import math
import xml.etree.ElementTree as ET
from PIL import Image,ImageDraw,ImageFont,ImageChops

ROOT=Path(__file__).resolve().parent
SOURCE=ROOT.parent/'movement-arrow-styles-20261125'
spec=importlib.util.spec_from_file_location('arrow_base',SOURCE/'build_gallery.py')
base_module=importlib.util.module_from_spec(spec);spec.loader.exec_module(base_module)
CROP=(260,285,780,555)
TIP_BOX=(614,412,660,454)
EDIT_BOX=(606,410,661,455)
P,D=base_module.at(base_module.LENGTH)
SHADOW='#403b34';GOLD='#cca568';LIGHT='#e6c786';DARK='#98733f'
STYLES=[
 ('Маленькое остриё','Прежняя идея, меньше масса и мягче край'),
 ('Открытый уголок','Пустой центр, один тонкий указатель'),
 ('Капля','Округлый хвост продолжает ритм точек'),
 ('Гранёный ромб','Две грани вместо плоской заливки'),
 ('Два уголка','Небольшое повторение направления'),
 ('Три бусины','Наконечник собран из самих точек'),
 ('Тонкое перо','Узкий силуэт с одним светлым ребром'),
 ('Два лепестка','Раздельные тёплая и тёмная грани'),
 ('Кольцо с носиком','Круглая цель и крошечное остриё'),
 ('Ромб с бусиной','Тонкий контур вокруг последнего огонька'),
]
def font(size):return ImageFont.truetype('C:/Windows/Fonts/arial.ttf',size)
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def equal(a,b):return not any(c.getbbox() for c in ImageChops.difference(a,b).split())

def tip(index):
    t=base_module.Drawing()
    def q(points):return [(round(x),round(y)) for x,y in base_module.transform(P,D,points)]
    def poly(points,color,outline=True):t.poly(q(points),color,SHADOW if outline else None,1)
    def line(points,color=GOLD,width=1):t.line(q(points),color,width)
    def dot(point,r,color):t.dot(q([point])[0],r,color)
    if index==0:
        poly([(4,0),(-10,-5),(-6,0),(-10,5)],GOLD)
        poly([(3,0),(-9,-4),(-6,0)],LIGHT,False)
        line([(-6,0),(-9,4)],DARK)
    elif index==1:
        line([(-5,-4),(2,0),(-5,4)],SHADOW,3)
        line([(-5,-4),(2,0),(-5,4)],GOLD,1)
        dot((2,0),0,LIGHT)
    elif index==2:
        poly([(4,0),(-1,-4),(-5,-4),(-7,-1),(-5,3),(-1,3)],DARK)
        poly([(3,0),(-1,-3),(-4,-3),(-5,-1),(-2,1)],GOLD,False)
        line([(-4,-2),(-2,-2)],LIGHT)
    elif index==3:
        poly([(5,0),(-4,-5),(-11,0),(-4,5)],DARK)
        poly([(4,0),(-4,-4),(-10,0),(-4,0)],GOLD,False)
        line([(-9,0),(-4,-3)],LIGHT)
    elif index==4:
        for offset,color in [(-6,DARK),(0,GOLD)]:
            line([(-3+offset,-3),(2+offset,0),(-3+offset,3)],SHADOW,3)
            line([(-3+offset,-3),(2+offset,0),(-3+offset,3)],color,1)
        dot((2,0),0,LIGHT)
    elif index==5:
        for point in [(-4,-4),(-4,4),(2,0)]:
            dot(point,2,SHADOW);dot(point,1,GOLD)
        dot((2,0),0,LIGHT)
    elif index==6:
        poly([(4,0),(-9,-2),(-5,0),(-9,2)],DARK)
        line([(-8,-1),(3,0)],GOLD,1)
        line([(-4,-1),(1,0)],LIGHT,1)
    elif index==7:
        poly([(3,0),(-7,-5),(-4,-1)],GOLD)
        poly([(3,0),(-7,5),(-4,1)],DARK)
        line([(-6,-4),(-1,-1)],LIGHT)
    elif index==8:
        ring=[(-3+4*math.cos(a*math.tau/12),4*math.sin(a*math.tau/12)) for a in range(13)]
        line(ring,SHADOW,3);line(ring,GOLD,1)
        poly([(4,0),(0,-2),(0,2)],GOLD)
        dot((-4,-3),0,LIGHT)
    else:
        diamond=[(4,0),(-3,-5),(-9,0),(-3,5),(4,0)]
        line(diamond,SHADOW,2);line(diamond,DARK,1)
        dot((-3,0),2,SHADOW);dot((-3,0),1,GOLD)
        line([(-3,-4),(3,0)],GOLD,1)
    return t

def main():
    (ROOT/'variants').mkdir(exist_ok=True)
    board=Image.open(SOURCE/'approved-board.png').convert('RGBA')
    original=Image.open(SOURCE/'native/N08-overlay.png').convert('RGBA')
    original_field=Image.open(SOURCE/'native/N08-field.png').convert('RGBA')
    trail=base_module.Drawing()
    trail.line(base_module.POINTS,'#594936',2)
    for dist in range(20,int(base_module.LENGTH)-18,22):
        p,d=base_module.at(dist)
        trail.dot(p,6,'#463b30');trail.dot(p,3,'#ffcb70');trail.dot((p[0]-1,p[1]-1),1,'#fff3cf')
    old=base_module.Drawing();old.head('#ffcb70',19)
    assert equal(Image.alpha_composite(trail.image,old.image),original)
    trail.image.save(ROOT/'unchanged-trail.png')
    source_hashes={str(p.relative_to(SOURCE)):sha(p) for p in [SOURCE/'approved-board.png',SOURCE/'native/N08-overlay.png',SOURCE/'native/N08-field.png']}
    overview=Image.new('RGB',(1080,1935),'#111b24');od=ImageDraw.Draw(overview)
    od.text((12,10),'N08 · 10 маленьких наконечников',font=font(28),fill='#e7c990')
    od.text((12,49),'На поле — масштаб 100%. Справа снизу — наконечник ×3.',font=font(17),fill='#bbc7cf')
    closeups=Image.new('RGB',(1200,710),'#111b24');cd=ImageDraw.Draw(closeups)
    cd.text((14,10),'Силуэты крупнее · все детали ×5',font=font(25),fill='#e7c990')
    cd.text((14,48),'Увеличение только для сравнения формы. Игровой размер — на основном листе.',font=font(16),fill='#bbc7cf')
    old_crop=original_field.crop(TIP_BOX)
    old_crop.resize((230,210),Image.Resampling.NEAREST).save(ROOT/'original-tip-x5.png')
    cards=[];records=[];unique=set()
    outside=Image.new('L',board.size,255);ImageDraw.Draw(outside).rectangle(EDIT_BOX,fill=0)
    old_count=sum(old.image.getchannel('A').histogram()[1:])
    for i,(name,description) in enumerate(STYLES):
        code=f'T{i+1:02}';shape=tip(i)
        layer=Image.alpha_composite(trail.image,shape.image)
        field=Image.alpha_composite(board,layer)
        for channel in ImageChops.difference(field,original_field).split():
            assert ImageChops.multiply(channel,outside).getbbox() is None
        shape.image.save(ROOT/f'variants/{code}-tip.png')
        layer.save(ROOT/f'variants/{code}-overlay.png');field.save(ROOT/f'variants/{code}-field.png')
        field.crop(CROP).save(ROOT/f'variants/{code}-detail.png')
        large=field.crop(TIP_BOX).resize((230,210),Image.Resampling.NEAREST)
        large.save(ROOT/f'variants/{code}-x5.png')
        svg='<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="720" viewBox="0 0 1280 720">'+''.join(shape.svg)+'</svg>'
        (ROOT/f'variants/{code}.svg').write_text(svg,encoding='utf-8');ET.fromstring(svg)
        box=shape.image.getbbox();count=sum(shape.image.getchannel('A').histogram()[1:])
        assert count<old_count and box[2]-box[0]<old.image.getbbox()[2]-old.image.getbbox()[0]
        unique.add(sha(ROOT/f'variants/{code}-tip.png'))
        x=(i%2)*540;y=85+(i//2)*370
        od.text((x+10,y+2),f'{i+1:02} · {name}',font=font(21),fill='#dfc28d')
        overview.paste(field.crop(CROP).convert('RGB'),(x+10,y+34))
        od.text((x+10,y+318),description,font=font(14),fill='#bdc9d1')
        od.text((x+10,y+342),f'{box[2]-box[0]}×{box[3]-box[1]} px · меньше заливки',font=font(14),fill='#8398a6')
        # Narrow close-up does not cover the actual field panel or its caption.
        mini=field.crop((626,424,650,444)).resize((72,60),Image.Resampling.NEAREST)
        overview.paste(mini.convert('RGB'),(x+458,y+307))
        xx=(i%5)*240;yy=90+(i//5)*300
        cd.text((xx+8,yy),f'{i+1:02} · {name}',font=font(17),fill='#dfc28d')
        closeups.paste(large.convert('RGB'),(xx+5,yy+35))
        records.append({'id':code,'name':name,'description':description,'tip_bbox':box,'tip_opaque_pixels':count,'original_tip_opaque_pixels':old_count,'outside_endpoint_exact':True})
        cards.append(f'<section><h2>{i+1:02}. {name}</h2><p>{description}</p><a href="variants/{code}-field.png"><img src="variants/{code}-detail.png" alt="{name} на поле в масштабе100%"></a><details><summary>Увеличить наконечник ×5</summary><img src="variants/{code}-x5.png" alt="{name} крупно"></details></section>')
    assert len(unique)==10
    assert all(sha(SOURCE/p)==value for p,value in source_hashes.items())
    overview.save(ROOT/'overview.png');closeups.save(ROOT/'closeups.png')
    original_field.crop(CROP).save(ROOT/'original-detail.png')
    data={'base_commit':'57f7fc3f4eaf0e0ca1649845c0db0cce44ecb670','source_package':'../movement-arrow-styles-20261125','source_hashes':source_hashes,'only_changed_area':EDIT_BOX,'route_and_approved_models':'pixel exact outside endpoint','original_tip_bbox':old.image.getbbox(),'unique_tips':len(unique),'new_api_calls':0,'variants':records}
    (ROOT/'validation.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf-8')
    page='''<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>N08 — 10 маленьких наконечников</title><style>body{background:#111b24;color:#d8dfdf;font:17px Arial;margin:0}main{max-width:1120px;padding:24px;margin:auto}h1,h2{color:#e4c894}h2{font-size:22px}a{color:#86d7d3}img{max-width:100%;height:auto;image-rendering:pixelated}section{border:1px solid #354552;padding:12px}section>img,section>a>img{width:520px}summary{cursor:pointer;margin-top:12px}.grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:18px}@media(max-width:740px){.grid{grid-template-columns:1fr}}</style><main><h1>N08 · маленькие наконечники</h1><p>Меняется только конец маршрута. Точки и утверждённые модели сохранены. Все варианты меньше исходного; приглушённое золото и небольшие грани убирают ощущение большой плоской плашки.</p><p><a href="overview.png">Все10 на поле</a> · <a href="closeups.png">Все10 крупно</a>. Статичные предложения, без внедрения.</p><details><summary>Исходный большой наконечник</summary><img src="original-detail.png" alt="Исходный N08"><img src="original-tip-x5.png" alt="Исходный наконечник ×5"></details><div class="grid">'''+''.join(cards)+'</div></main></html>'
    (ROOT/'index.html').write_text(page,encoding='utf-8')
    print(json.dumps({'variants':10,'old_tip_bbox':old.image.getbbox(),'old_tip_pixels':old_count,'tip_sizes':[(r['id'],r['tip_bbox'],r['tip_opaque_pixels']) for r in records],'outside_endpoint_exact':True},ensure_ascii=False))

if __name__=='__main__':main()
