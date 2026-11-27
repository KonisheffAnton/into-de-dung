"""Build an offline static VFX gallery with original source pixels embedded."""

from __future__ import annotations

import base64
from functools import lru_cache
import html
import json
import mimetypes
from pathlib import Path


ROOT = Path(__file__).resolve().parent
PROJECTION = ROOT.parent / "projection-2x1-runtime-20261122" / "projection-2x1.png"
NAMES_RU = {
    "heal": ("Восходящие листья", "Искры заботы", "Спираль жизни"),
    "freeze": ("Ледяные оковы", "Ледяная оболочка", "Морозная спираль"),
    "shield": ("Защитный купол", "Орбитальные пластины", "Рунный оберег"),
    "stun": ("Звёзды над головой", "Искры удара", "Кружение"),
    "entangle": ("Корни у ног", "Лозовые путы", "Терновая клетка"),
    "bleed": ("Падающие капли", "Рваный след", "Пульс крови"),
    "burn": ("Языки пламени", "Угольный виток", "Жар у плеч"),
    "poison": ("Токсичные завитки", "Ядовитые капли", "Ядовитый дым"),
    "acid": ("Кислотный всплеск", "Шипучая лужа", "Кислотные потёки"),
    "wet": ("Капли воды", "Водяная корона", "Водяные ленты"),
    "summon": ("Печать призыва", "Портал", "Всплеск прибытия"),
    "raise": ("Духи-проводники", "Возвратная спираль", "Лучи возрождения"),
}
CAVEATS = {
    "freezePL3": "Край спирали обрезан исходным листом",
    "shieldPL1": "Тесный край исходного листа",
    "shieldPL3": "Тесный край исходного листа",
    "stunPL2": "Лишнее белое пятно в центре — требует правки",
}
for _edge_id in ('healPL2','healPL3','freezePL1','freezePL2','burnPL1','burnPL2','acidPL1','wetPL1','wetPL2','wetPL3','summonPL3','raisePL1','raisePL2','raisePL3'):
    CAVEATS.setdefault(_edge_id, 'Пиксели у края колонки — нужна доводка')


@lru_cache(maxsize=None)
def data_url(path: Path) -> str | None:
    if not path.is_file():
        return None
    mime = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
    encoded = base64.b64encode(path.read_bytes()).decode("ascii")
    return f"data:{mime};base64,{encoded}"


def records() -> list[dict[str, object]]:
    brief = json.loads((ROOT / "briefs.json").read_text(encoding="utf-8"))
    result: list[dict[str, object]] = []
    for family in brief["families"]:
        family_id = str(family["id"])
        for provider in ("G", "PL"):
            for index, _description in enumerate(family["variants"], start=1):
                image_source = f"imagegen/{family_id}G{index}.png"
                if family_id == "stun" and index == 1:
                    image_source = "imagegen/stunG1v2.png"
                sheet_source = f"pixellab-pro/{family_id}-PL1/image.png"
                variant_id = f"{family_id}G{index}" if provider == "G" else f"{family_id}PL{index}"
                source = image_source if provider == "G" else sheet_source
                result.append({
                    "family": family_id,
                    "title": str(family["title"]),
                    "variant": index,
                    "name": NAMES_RU[family_id][index - 1],
                    "id": variant_id,
                    "source": source,
                    "provider": provider,
                    "caveat": CAVEATS.get(variant_id, ""),
                })
    return result


def build() -> str:
    data = records()
    if len(data) != 72 or len({item["id"] for item in data}) != 72:
        raise ValueError("Ожидаются 72 уникальных варианта: 12 семейств × 6.")
    brief = json.loads((ROOT / "briefs.json").read_text(encoding="utf-8"))
    families = [{"id": item["id"], "title": item["title"]} for item in brief["families"]]
    assets = {str(item["source"]): data_url(ROOT / str(item["source"])) for item in data}
    family_options = "".join(
        f'<option value="{html.escape(str(item["id"]))}">{html.escape(str(item["title"]))}</option>'
        for item in families
    )
    payload = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    assets_payload = json.dumps(assets, ensure_ascii=False, separators=(",", ":"))
    field_data = data_url(PROJECTION)
    payload_families = json.dumps(families, ensure_ascii=False, separators=(",", ":"))
    return f'''<!doctype html>
<html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Статические боевые эффекты — сравнение</title>
<style>
:root{{color-scheme:dark;--bg:#17191d;--panel:#23262c;--line:#3c424b;--muted:#aab1bd;--ink:#f0f2f5;--accent:#d2b87b}}
*{{box-sizing:border-box}}body{{margin:0;background:var(--bg);color:var(--ink);font:14px/1.4 system-ui,sans-serif}}
header{{position:sticky;top:0;z-index:4;background:#1c1f24f2;border-bottom:1px solid var(--line);padding:14px 20px;backdrop-filter:blur(8px)}}
h1{{font-size:20px;margin:0 0 8px}}.intro{{color:var(--muted);margin:0 0 12px}}.controls{{display:flex;gap:14px;align-items:center;flex-wrap:wrap}}
label{{display:flex;gap:7px;align-items:center}}select,button{{background:#30353d;color:var(--ink);border:1px solid #515965;border-radius:5px;padding:6px 9px}}button{{cursor:pointer}}
#status{{margin-left:auto;color:var(--muted)}}main{{padding:16px 20px 32px}}.family{{margin:0 0 22px}}.family h2{{font-size:17px;color:var(--accent);margin:0 0 8px}}
.grid{{display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:9px}}.card{{min-width:0;background:var(--panel);border:1px solid var(--line);border-radius:7px;padding:8px}}
.heading{{display:flex;justify-content:space-between;font-weight:700;margin-bottom:3px}}.heading small{{color:var(--accent);font-size:12px}}.desc{{height:30px;color:var(--muted);font-size:11px;overflow:hidden;margin-bottom:4px}}.caveat{{color:#efc980;font-size:10px;min-height:14px}}
.checker{{background-color:#17191d;background-image:linear-gradient(45deg,#282c32 25%,transparent 25%),linear-gradient(-45deg,#282c32 25%,transparent 25%),linear-gradient(45deg,transparent 75%,#282c32 75%),linear-gradient(-45deg,transparent 75%,#282c32 75%);background-size:16px 16px;background-position:0 0,0 8px,8px -8px,-8px 0}}
.source-box,.field-box{{position:relative;border:1px solid #454b54}}.source-box{{height:174px;display:grid;place-items:center}}.source-box canvas{{width:160px;height:160px;image-rendering:pixelated}}
.field-box{{width:162px;height:146px;background:#25282d;margin:auto}}.field-box canvas{{display:block;width:160px;height:144px;image-rendering:pixelated}}.views{{display:grid;grid-template-columns:1fr;gap:6px}}.view{{min-width:0}}.view b{{display:block;font-size:10px;color:var(--muted);font-weight:500;margin:3px 1px}}
body.scale-2 .grid{{grid-template-columns:repeat(auto-fit,minmax(340px,1fr))}}body.scale-2 .field-box{{width:322px;height:290px}}body.scale-2 .field-box canvas{{width:320px;height:288px}}
.details{{display:flex;justify-content:space-between;align-items:center;font-size:10px;color:var(--muted);margin-top:6px}}a{{color:#d9c58e}}.missing{{position:absolute;inset:0;display:grid;place-items:center;text-align:center;padding:12px;color:#ffd17c;background:#17191ddd;font-size:12px}}
body.hide-effect .effect-view{{display:none}}.source-only .field-view{{display:none}}body.source-only .grid{{grid-template-columns:repeat(auto-fit,minmax(190px,1fr))}}.source-only .source-view{{grid-column:1/-1}}
@media(max-width:650px){{header{{position:static}}main{{padding:12px}}}}
</style></head><body>
<header><h1>Боевые эффекты · статические варианты</h1><p class="intro">Статичные концепты; не готовые игровые ассеты. PixelLab: уточняющие генерации остановлены при нулевом остатке.</p><p class="intro">Сравнение исходника с наложением на поле. Скриншот и VFX сохраняют пропорции; масштаб 1× / 2× меняет оба слоя вместе.</p>
<div class="controls"><label>Семейство <select id="family"><option value="all">Все 12</option>{family_options}</select></label>
<label>Масштаб поля <select id="scale"><option value="1">1×</option><option value="2">2×</option></select></label>
<label><input id="effect" type="checkbox" checked> Эффект</label><label><input id="sourceOnly" type="checkbox"> Только исходники</label>
<button id="reload">Обновить страницу</button><span id="status">Готово</span></div></header>
<main id="gallery"></main>
<script>
const DATA={payload};
const ASSETS={assets_payload};
const FIELD={json.dumps(field_data)};
const families={payload_families};
const FIELD_CROP={{x:806,y:372,w:160,h:144,footX:80,footY:108}};
const STYLE={{
 heal:{{w:64,h:70,anchor:'foot'}},freeze:{{w:64,h:70,anchor:'foot'}},shield:{{w:64,h:70,anchor:'foot'}},stun:{{w:38,h:20,anchor:'center',y:40}},
 entangle:{{w:64,h:38,anchor:'foot'}},bleed:{{w:48,h:48,anchor:'foot'}},burn:{{w:60,h:58,anchor:'foot'}},poison:{{w:58,h:62,anchor:'foot'}},
 acid:{{w:58,h:48,anchor:'foot'}},wet:{{w:50,h:58,anchor:'foot'}},summon:{{w:65,h:70,anchor:'foot'}},raise:{{w:65,h:70,anchor:'foot'}}
}};
const gallery=document.querySelector('#gallery');
function missing(parent,message){{const box=document.createElement('div');box.className='missing';box.textContent=message;parent.append(box)}}
function dimensions(item){{
 const img=new Image(),source=ASSETS[item.source];
 if(!source)return Promise.reject(new Error('missing'));
 img.src=source;
 return new Promise((resolve,reject)=>{{img.onload=()=>{{
  const sx=item.provider==='G'?0:Math.round((item.variant-1)*img.naturalWidth/3);
  const end=item.provider==='G'?img.naturalWidth:Math.round(item.variant*img.naturalWidth/3),sw=end-sx;
  const probe=document.createElement('canvas');probe.width=Math.ceil(sw);probe.height=img.naturalHeight;
  const ctx=probe.getContext('2d',{{willReadFrequently:true}});ctx.drawImage(img,sx,0,sw,img.naturalHeight,0,0,probe.width,probe.height);
  const pixels=ctx.getImageData(0,0,probe.width,probe.height).data;let minX=probe.width,minY=probe.height,maxX=-1,maxY=-1;
  for(let y=0;y<probe.height;y++)for(let x=0;x<probe.width;x++)if(pixels[(y*probe.width+x)*4+3]>8){{minX=Math.min(minX,x);minY=Math.min(minY,y);maxX=Math.max(maxX,x);maxY=Math.max(maxY,y)}}
  resolve({{img,sx,sw,bbox:maxX<0?null:{{x:minX,y:minY,w:maxX-minX+1,h:maxY-minY+1}}}});
 }};img.onerror=()=>reject(new Error('load'))}});
}}
function drawSource(item,canvas){{
 const ctx=canvas.getContext('2d');canvas.width=160;canvas.height=160;
 dimensions(item).then(source=>{{if(!source.bbox)return;const b=source.bbox,pad=8,fit=Math.min((160-pad*2)/b.w,(160-pad*2)/b.h),w=b.w*fit,h=b.h*fit;ctx.drawImage(source.img,source.sx+b.x, b.y,b.w,b.h,(160-w)/2,(160-h)/2,w,h)}}).catch(()=>missing(canvas.parentElement,'PNG пока не готов. Пересоберите галерею после генерации.'));
}}
function drawField(item,canvas){{
 const ctx=canvas.getContext('2d');canvas.width=FIELD_CROP.w;canvas.height=FIELD_CROP.h;
 const field=new Image();field.onload=()=>{{ctx.drawImage(field,FIELD_CROP.x,FIELD_CROP.y,FIELD_CROP.w,FIELD_CROP.h,0,0,FIELD_CROP.w,FIELD_CROP.h);
  if(!document.querySelector('#effect').checked)return;
  dimensions(item).then(source=>{{if(!source.bbox)return;const b=source.bbox,style={{...STYLE[item.family]}};
   if(item.family==='freeze'&&item.variant===1){{style.w=32;style.h=30}}
   if(item.family==='freeze'&&item.variant===2){{style.w=64;style.h=70}}
   if(item.family==='shield'&&item.variant===3){{style.w=64;style.h=30}}
   const fit=Math.min(style.w/b.w,style.h/b.h),w=b.w*fit,h=b.h*fit,x=FIELD_CROP.footX-w/2;
   const y=style.anchor==='center'?style.y:FIELD_CROP.footY-h;
   ctx.drawImage(source.img,source.sx+b.x,b.y,b.w,b.h,x,y,w,h);
  }}).catch(()=>{{}});
 }};field.onerror=()=>missing(canvas.parentElement,'Встроенный скриншот поля недоступен.');field.src=FIELD;
}}
function card(item){{
 const el=document.createElement('article');el.className='card';el.dataset.family=item.family;
 const provider=item.provider==='G'?`ImageGen ${'{'}item.id.slice(-2){'}'}`:`PixelLab ${'{'}item.id.slice(-3){'}'}`;
 const label=item.provider==='G'?'Исходный PNG':`Лист PixelLab · фрагмент ${'{'}item.variant{'}'}`;
 el.innerHTML=`<div class="heading"><span>${'{'}provider{'}'}</span><small>${'{'}item.id{'}'}</small></div><div class="desc">${'{'}item.name{'}'}</div><div class="caveat">${'{'}item.caveat{'}'}</div><div class="views"><div class="view source-view"><b>Исходник · прозрачность</b><div class="source-box checker"><canvas></canvas></div></div><div class="view field-view"><b class="scale-label">Поле · 1×</b><div class="field-box"><canvas></canvas></div></div></div><div class="details"><span>${'{'}label{'}'}</span><a href="${'{'}item.source{'}'}" target="_blank" rel="noreferrer">Открыть оригинал</a></div>`;
 drawSource(item,el.querySelector('.source-box canvas'));drawField(item,el.querySelector('.field-box canvas'));return el;
}}
for(const family of families){{const section=document.createElement('section');section.className='family';section.dataset.family=family.id;section.innerHTML=`<h2>${'{'}family.title{'}'}</h2><div class="grid"></div>`;for(const item of DATA.filter(v=>v.family===family.id))section.querySelector('.grid').append(card(item));gallery.append(section)}}
function refresh(){{const family=document.querySelector('#family').value;document.querySelectorAll('.family').forEach(el=>el.hidden=family!=='all'&&el.dataset.family!==family);document.body.classList.toggle('scale-2',document.querySelector('#scale').value==='2');document.body.classList.toggle('hide-effect',!document.querySelector('#effect').checked);document.body.classList.toggle('source-only',document.querySelector('#sourceOnly').checked);document.querySelectorAll('.scale-label').forEach(el=>el.textContent='Поле · '+document.querySelector('#scale').value+'×');document.querySelectorAll('.card').forEach(el=>{{const item=DATA.find(v=>v.id===el.querySelector('small').textContent);drawField(item,el.querySelector('.field-box canvas'))}})}}
for(const id of ['family','scale','effect','sourceOnly'])document.querySelector('#'+id).addEventListener('change',refresh);
document.querySelector('#reload').addEventListener('click',()=>location.reload());
document.querySelector('#status').textContent=`72 вариантов · встроено PNG/листов: ${'{'}Object.values(ASSETS).filter(Boolean).length{'}'} из ${'{'}Object.keys(ASSETS).length{'}'}, поле: ${'{'}FIELD?'встроено':'нет'{'}'}`;
</script></body></html>'''


if __name__ == "__main__":
    target = ROOT / "index.html"
    target.write_text(build(), encoding="utf-8", newline="\n")
    source_paths = {str(item["source"]) for item in records()}
    embedded = sum(data_url(ROOT / source) is not None for source in source_paths)
    print(f"Generated {target.name}: 72 variants; {embedded}/{len(source_paths)} source assets embedded")
