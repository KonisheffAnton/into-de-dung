"""Native UI drawing study; no game resources or provider pixels are modified."""
from pathlib import Path
import base64
import hashlib
import html
import json
import math
import shutil
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT / 'approved-board.png'
POINTS = [(320, 400), (384, 432), (448, 464), (512, 496), (576, 464), (640, 432)]
CROP = (260, 285, 780, 555)
STYLES = [
 ('Тактическая', 'Тонкая слоновая кость, чёткое остриё', 'Неподвижная; мягкий пульс цели', '#eee3c2'),
 ('Шевроны', 'Частые золотые указатели направления', 'Бегущая волна яркости к цели', '#f1ca7e'),
 ('Следопыт', 'Парные следы сапог и конечная стрелка', 'Последовательное появление следов', '#ece0be'),
 ('Рунная тропа', 'Бирюзовые знаки на каждой клетке', 'Руны загораются по очереди', '#80e4d6'),
 ('Эфирный поток', 'Широкая световая лента с разрывами', 'Свет движется внутри ленты', '#71e8dc'),
 ('Картограф', 'Пунктир, узлы и компас на конце', 'Пунктир медленно течёт к цели', '#dfbd8e'),
 ('Железная цепь', 'Стальные звенья и тяжёлое остриё', 'Один блик проходит по металлу', '#b8c6d1'),
 ('Светлячки', 'Янтарные огоньки и ясный наконечник', 'Мягкая волна без вспышек', '#ffcb70'),
 ('Двойной контур', 'Две направляющие, полая стрелка', 'Световой импульс между линиями', '#e7e8da'),
 ('Походное знамя', 'Бордовая лента с золотым кантом', 'Едва заметная волна по канту', '#dfb56e'),
]
FONT = 'C:/Windows/Fonts/arial.ttf'
def font(size): return ImageFont.truetype(FONT, size)
def pstr(points): return ' '.join(f'{x:.2f},{y:.2f}' for x,y in points)
def transform(center, direction, points):
    x,y=center; u,v=direction
    return [(x+a*u-b*v,y+a*v+b*u) for a,b in points]
def at(distance):
    for a,b in zip(POINTS,POINTS[1:]):
        length=math.dist(a,b)
        if distance <= length:
            u,v=(b[0]-a[0])/length,(b[1]-a[1])/length
            return (a[0]+u*distance,a[1]+v*distance),(u,v)
        distance-=length
    a,b=POINTS[-2:]; length=math.dist(a,b)
    return b,((b[0]-a[0])/length,(b[1]-a[1])/length)
LENGTH=sum(math.dist(a,b) for a,b in zip(POINTS,POINTS[1:]))

class Drawing:
    def __init__(self):
        self.image=Image.new('RGBA',(1280,720)); self.draw=ImageDraw.Draw(self.image); self.svg=[]
    def line(self,points,color,width=2):
        self.draw.line(points,fill=color,width=width,joint='curve')
        self.svg.append(f'<polyline points="{pstr(points)}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linejoin="round"/>')
    def poly(self,points,color,outline=None,width=1):
        self.draw.polygon(points,fill=color)
        self.svg.append(f'<polygon points="{pstr(points)}" fill="{color or "none"}"/>')
        if outline: self.line(points+[points[0]],outline,width)
    def dot(self,p,r,color):
        x,y=p; self.draw.ellipse((x-r,y-r,x+r,y+r),fill=color)
        self.svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{r}" fill="{color}"/>')
    def head(self,color,size=18,hollow=False):
        p,d=at(LENGTH)
        points=transform(p,d,[(5,0),(-size,-size*.65),(-size*.65,0),(-size,size*.65)])
        self.poly(points,'#19252c','#19252c',4)
        if hollow:self.line(points+[points[0]],color,2)
        else:self.poly(points,color)

def arrow(index):
    d=Drawing(); color=STYLES[index][3]
    # Same route and endpoint in every native proposal.
    if index==0:
        d.line(POINTS,'#15232c',7);d.line(POINTS,color,3);d.head(color,17)
    elif index==1:
        for dist in range(24,int(LENGTH)-15,25):
            p,v=at(dist);q=transform(p,v,[(-7,-6),(0,0),(-7,6)])
            d.line(q,'#182630',7);d.line(q,color,3)
        d.head(color,19)
    elif index==2:
        for i,dist in enumerate(range(22,int(LENGTH)-20,24)):
            p,v=at(dist);side=5 if i%2 else -5
            sole=transform(p,v,[(-5,side-2),(-5,side+2),(3,side+3),(6,side+1),(6,side-2)])
            d.poly(sole,color,'#263039',2)
            d.line(transform(p,v,[(-8,side-2),(-8,side+2)]),color,3)
        d.head(color,15)
    elif index==3:
        d.line(POINTS,'#254249',2)
        for p in POINTS[1:-1]:
            x,y=p;d.poly([(x,y-9),(x+16,y),(x,y+9),(x-16,y)],'#22373e',color,2)
            d.line([(x-4,y+3),(x,y-4),(x+4,y+3)],color,2)
        d.head(color,20)
    elif index==4:
        d.line(POINTS,'#17333e',15);d.line(POINTS,'#317d86',10);d.line(POINTS,color,4)
        for dist in range(40,int(LENGTH)-20,55):
            p,v=at(dist);d.line(transform(p,v,[(0,-6),(0,6)]),'#17333e',3)
        d.head(color,25)
    elif index==5:
        for dist in range(17,int(LENGTH)-16,17):
            p,v=at(dist);d.line(transform(p,v,[(-5,0),(4,0)]),'#222a31',5)
            d.line(transform(p,v,[(-5,0),(4,0)]),color,2)
        for p in [POINTS[0],POINTS[3]]:d.dot(p,5,'#202c31');d.dot(p,3,color)
        x,y=POINTS[-1];d.poly([(x,y-16),(x+24,y),(x,y+16),(x-24,y)],None,color,1)
        d.head(color,16)
    elif index==6:
        for dist in range(17,int(LENGTH)-20,15):
            p,v=at(dist);q=transform(p,v,[(-7,-3),(-4,-5),(5,-5),(8,-2),(7,3),(4,5),(-5,5),(-8,2)])
            d.line(q+[q[0]],'#18232e',5);d.line(q+[q[0]],color,2)
        d.head(color,22)
    elif index==7:
        d.line(POINTS,'#594936',2)
        for i,dist in enumerate(range(20,int(LENGTH)-18,22)):
            p,v=at(dist);d.dot(p,6,'#463b30');d.dot(p,3,color);d.dot((p[0]-1,p[1]-1),1,'#fff3cf')
        d.head(color,19)
    elif index==8:
        d.line(POINTS,'#18242c',12);d.line(POINTS,color,8);d.line(POINTS,'#263640',4)
        d.head(color,23,True)
    else:
        d.line(POINTS,'#20222b',15);d.line(POINTS,color,11);d.line(POINTS,'#8d3f4b',7)
        for dist in range(28,int(LENGTH)-20,20):
            p,v=at(dist);d.line(transform(p,v,[(-2,0),(2,0)]),'#b56462',2)
        d.head(color,23);d.head('#9f4a50',16)
    return d

def save_native():
    board=Image.open(SOURCE).convert('RGBA');shutil.copyfile(SOURCE,ROOT/'board.png')
    folder=ROOT/'native';folder.mkdir(exist_ok=True)
    overview=Image.new('RGB',(1080,1740),'#111b24');od=ImageDraw.Draw(overview)
    manifest=[]
    for i,(name,desc,motion,color) in enumerate(STYLES):
        art=arrow(i);code=f'N{i+1:02}'
        art.image.save(folder/f'{code}-overlay.png')
        (folder/f'{code}.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="720" viewBox="0 0 1280 720">'+''.join(art.svg)+'</svg>',encoding='utf-8')
        preview=Image.alpha_composite(board,art.image)
        preview.save(folder/f'{code}-field.png')
        preview.crop(CROP).save(folder/f'{code}-detail.png')
        x=(i%2)*540;y=(i//2)*348
        od.text((x+10,y+8),f'{code}  {name}',font=font(21),fill=color)
        overview.paste(preview.crop(CROP).convert('RGB'),(x+10,y+42))
        od.text((x+10,y+320),desc,font=font(15),fill='#c4ced8')
        manifest.append(dict(id=code,name=name,description=desc,motion_proposal=motion,source='native-ui-primitives',field=f'native/{code}-field.png',overlay=f'native/{code}-overlay.png',svg=f'native/{code}.svg'))
    overview.save(ROOT/'native-overview.jpg',quality=95)
    baseline=Drawing();baseline.line(POINTS,'#202c31',5);baseline.line(POINTS,'#d3ad6a',3)
    p,v=at(LENGTH);baseline.line(transform(p,v,[(-7,2),(0,0),(-7,-2)]),'#ecc577',2)
    Image.alpha_composite(board,baseline.image).save(ROOT/'current-style-reconstruction.png')
    (ROOT/'native-manifest.json').write_text(json.dumps({'source':str(SOURCE),'source_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(),'projection':'2:1; tile128x64; zoom100%','route_screen':POINTS,'variants':manifest},ensure_ascii=False,indent=2),encoding='utf-8')

def itb_study():
    # A new explanatory UI diagram, not an extracted proprietary sprite.
    im=Image.new('RGB',(1100,730),'#111b24');d=ImageDraw.Draw(im)
    d.text((28,22),'INTO THE BREACH — перемещение',font=font(29),fill='#e8efde')
    d.text((28,66),'Слева — игровой кадр. Справа — схематическая перерисовка.',font=font(18),fill='#bac6c9')
    source=Image.open(ROOT/'references/itb-movement.png').convert('RGB')
    im.paste(source,(15,115))
    def cell(x,y):return (846+(x-y)*37,175+(x+y)*22)
    for y in range(6):
        for x in range(6):
            xx,yy=cell(x,y);active=(1<=x<=4 and 1<=y<=4)
            d.polygon([(xx,yy-22),(xx+37,yy),(xx,yy+22),(xx-37,yy)],fill='#497642' if active else '#4e6050',outline='#608457' if active else '#3a4e43')
    points=[cell(4,2),cell(3,2),cell(2,2),cell(2,3),cell(2,4)]
    d.line(points,fill='#25452b',width=12,joint='curve');d.line(points,fill='#65f741',width=6,joint='curve')
    a,b=points[-2:];ln=math.dist(a,b);v=((b[0]-a[0])/ln,(b[1]-a[1])/ln)
    q=transform(b,v,[(5,0),(-17,-9),(-17,9)])
    d.polygon(q,fill='#65f741',outline='#25452b')
    x,y=points[0];d.rectangle((x-10,y-19,x+10,y+2),fill='#bac1a4',outline='#203329',width=3)
    d.text((650,470),'Яркая зелёная ломаная',font=font(22),fill='#8af770')
    d.text((650,506),'Тёмный край + ясное направление',font=font(18),fill='#d9e2d3')
    d.text((650,538),'Зелёная область доступных клеток',font=font(18),fill='#d9e2d3')
    d.text((28,594),'Перерисовка передаёт визуальный принцип; это не точная копия исходного спрайта.',font=font(19),fill='#d4d6c8')
    d.text((28,632),'Источник кадра: MyerByte, Into the Breach, 23.06.2018, GIF 4, кадр 0.',font=font(17),fill='#9eafbb')
    d.text((28,662),'Игра и оригинальная графика: Subset Games. Отдельно от десяти новых вариантов.',font=font(17),fill='#9eafbb')
    im.save(ROOT/'into-the-breach-study.png')

def gallery():
    cards=[];pixel_overview=Image.new('RGB',(1080,1740),'#111b24');pd=ImageDraw.Draw(pixel_overview)
    board=Image.open(ROOT/'board.png').convert('RGBA')
    previews=ROOT/'provider-field';previews.mkdir(exist_ok=True)
    for i,(name,desc,motion,color) in enumerate(STYLES):
        code=f'N{i+1:02}';pl=f'PL{i+1:02}';path=ROOT/f'pixellab/{pl}/refined.png'
        refined=path.exists()
        if not refined:path=ROOT/f'pixellab/{pl}/image.png'
        pixel=''
        if path.exists():
            raw=Image.open(path).convert('RGBA')
            x=i%2*540;y=i//2*348
            pd.text((x+10,y+8),f'{pl}  {name}',font=font(21),fill=color)
            if refined:
                assert raw.size==(248,96)
                layer=Image.new('RGBA',board.size);layer.paste(raw.resize((375,145),Image.Resampling.NEAREST),(295,375))
                field=Image.alpha_composite(board,layer);field.save(previews/f'{pl}.png')
                field.crop(CROP).save(previews/f'{pl}-detail.png')
                pixel_overview.paste(field.crop(CROP).convert('RGB'),(x+10,y+42))
                pixel=f'<a href="provider-field/{pl}.png"><img src="provider-field/{pl}-detail.png" alt="{pl}: рисунок PixelLab на поле"></a><a href="pixellab/{pl}/refined.png">Исходный PNG</a>'
            else:
                pixel=f'<img class="pixel" src="pixellab/{pl}/image.png" alt="{pl}">'
                raw.thumbnail((480,270),Image.Resampling.NEAREST)
                pixel_overview.paste(raw,(x+30+(480-raw.width)//2,y+44+(270-raw.height)//2),raw)
            pd.text((x+10,y+320),'PixelLab по форме N · без ручной ретуши',font=font(15),fill='#c4ced8')
        cards.append(f'<section><h2>{i+1:02}. {name}</h2><p>{desc}</p><div class="pair"><figure><a href="native/{code}-field.png"><img src="native/{code}-detail.png" alt="{code}: на поле"></a><figcaption>{code} · точный UI-макет на поле · <a href="native/{code}.svg">SVG</a></figcaption></figure><figure>{pixel}<figcaption>{pl} · интерпретация PixelLab по форме {code}</figcaption></figure></div><p class="muted">Идея анимации: {motion.lower()}. В этом пакете — статичный макет.</p></section>')
    pixel_overview.save(ROOT/'pixellab-overview.jpg',quality=95)
    focus=Image.new('RGB',(1080,360),'#111b24');fd=ImageDraw.Draw(focus)
    for column,(label,path) in enumerate([
        ('N08 · Мой вариант',ROOT/'native/N08-detail.png'),
        ('PL08 · PixelLab',ROOT/'provider-field/PL08-detail.png')]):
        x=column*540
        fd.text((x+10,12),label,font=font(23),fill='#ffcb70')
        focus.paste(Image.open(path).convert('RGB'),(x+10,50))
    fd.text((10,333),'Утверждённые игровые модели · исходные стрелки без изменений · масштаб поля 100%',font=font(16),fill='#bac8d2')
    focus.save(ROOT/'dots-08-approved.png')
    page='''<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>10 стилей маршрута — intoDeDung</title><style>body{margin:0;background:#101922;color:#e8e5d9;font:17px Arial,sans-serif}main{max-width:1280px;margin:auto;padding:30px}h1{font-size:38px}h2{color:#e9c78d}.muted,figcaption{color:#b4c2cd}section{border-top:1px solid #435260;padding:24px 0}a{color:#8ddedb}.pair{display:grid;grid-template-columns:1fr 1fr;gap:18px}figure{margin:0;background:#172530;padding:12px}img{display:block;max-width:100%;height:auto;margin:auto}.pixel{image-rendering:pixelated;min-width:256px}figcaption{padding:12px 0}.hero{max-width:1100px}@media(max-width:760px){.pair{grid-template-columns:1fr}} </style><main><h1>Маршрут персонажа · 10 направлений</h1><p>Десять точных UI-макетов + десять оригинальных рисунков PixelLab. Ничего не внедрено в игру.</p><p>Макеты используют один маршрут и настоящий рендер поля от 25.11.2026 (2:1, тайл 128×64). Фигуры — действующие утверждённые игровые модели; отложенная палитровая проба исключена. PixelLab получил те же стилистические задания и готовые формы маршрута как образцы. Его исходные PNG показаны без ручной ретуши, с одинаковой привязкой к полю.</p><p>Пользователю понравились оба восьмых варианта с точками: <a href="dots-08-approved.png">N08 и PL08 рядом на утверждённых моделях</a>. Внедрение и анимация пока не выбраны.</p><p>Для сравнения читаемости: <a href="native-overview.jpg">все UI-макеты</a> · <a href="pixellab-overview.jpg">весь PixelLab</a> · <a href="current-style-reconstruction.png">реконструкция нынешней стрелки</a>.</p>'''+''.join(cards)+'''<section><h2>Отдельно: Into the Breach</h2><img class="hero" src="into-the-breach-study.png" alt="Игровой кадр и схематическая перерисовка маршрута Into the Breach"><p>Это исследование визуального принципа, а не точный извлечённый ассет. <a href="https://www.myerbyte.com/mb-blog/2018/6/10/into-the-breach">Источник игрового GIF</a>.</p></section></main></html>'''
    (ROOT/'index.html').write_text(page,encoding='utf-8')

if __name__=='__main__':
    save_native();itb_study();gallery()
    print('Built 10 native proposals, PixelLab gallery, separate ITB study.')
