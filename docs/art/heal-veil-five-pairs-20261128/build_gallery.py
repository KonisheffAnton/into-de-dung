"""Build the offline healing-veil concept comparison gallery."""

from __future__ import annotations

import base64
import json
from pathlib import Path


ROOT = Path(__file__).resolve().parent
NAMES = ["Мягкая дымка", "Крупные пиксельные пятна", "Живописная завеса", "Облачная пелена", "Световая вуаль"]
FIELD_CROP = {"x": 806, "y": 372, "w": 160, "h": 144, "foot_x": 80, "foot_y": 108}


def encoded(path: Path) -> str | None:
    if not path.is_file():
        return None
    return "data:image/png;base64," + base64.b64encode(path.read_bytes()).decode("ascii")


def build() -> str:
    variants = []
    for index, name in enumerate(NAMES, 1):
        source = f"imagegen/G{index}.png"
        variants.append({"id": f"G{index}", "provider": "ImageGen", "name": name, "source": source, "image": encoded(ROOT / source)})
    for index, name in enumerate(NAMES, 1):
        variants.append({"id": f"PL{index}", "provider": "PixelLab", "name": name, "source": None, "image": None})
    ready = sum(bool(item["image"]) for item in variants if item["provider"] == "ImageGen")
    payload = json.dumps(variants, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    field_data = json.dumps(encoded(ROOT / "references/battlefield.png"))
    crop_data = json.dumps(FIELD_CROP, separators=(",", ":"))
    return f'''<!doctype html>
<html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Исцеление: зелёная пелена · пять пар вариантов</title>
<style>
:root{{color-scheme:dark;--bg:#17191d;--panel:#23262c;--line:#414751;--ink:#f1f3f6;--muted:#aeb5c0;--green:#a8dbaf}}
*{{box-sizing:border-box}}body{{margin:0;background:var(--bg);color:var(--ink);font:14px/1.45 system-ui,sans-serif}}
header{{padding:16px 22px;border-bottom:1px solid var(--line);background:#1d2025}}h1{{font-size:22px;margin:0 0 6px}}p{{margin:4px 0;color:var(--muted)}}
.progress{{color:var(--green);font-weight:700}}main{{padding:18px 22px}}.grid{{display:grid;grid-template-columns:repeat(5,minmax(340px,1fr));gap:12px;overflow-x:auto;align-items:start}}
.card{{background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:12px;min-width:340px}}.title{{display:flex;justify-content:space-between;gap:8px;margin-bottom:4px;font-size:16px;font-weight:700}}.id{{color:var(--green);font-size:12px}}.status{{color:var(--muted);font-size:12px;min-height:20px}}
.label{{color:var(--muted);font-size:11px;margin:9px 0 4px}}.checker{{background-color:#1b1e23;background-image:linear-gradient(45deg,#2b3037 25%,transparent 25%),linear-gradient(-45deg,#2b3037 25%,transparent 25%),linear-gradient(45deg,transparent 75%,#2b3037 75%),linear-gradient(-45deg,transparent 75%,#2b3037 75%);background-size:16px 16px;background-position:0 0,0 8px,8px -8px,-8px 0}}
.source,.field{{position:relative;display:grid;place-items:center;overflow:hidden;border:1px solid #515965;border-radius:4px}}.source{{height:230px}}.source canvas{{width:220px;height:220px;image-rendering:pixelated}}.field{{height:146px;background:#292d33}}.field canvas{{display:block;width:160px;height:144px;image-rendering:pixelated}}.field.scale2{{height:290px}}.field.scale2 canvas{{width:320px;height:288px}}
.missing{{position:absolute;inset:0;display:grid;place-items:center;text-align:center;padding:18px;background:#17191de8;color:#efcd8a}}.controls{{display:flex;gap:12px;align-items:center;flex-wrap:wrap;margin-top:12px}}button{{color:var(--ink);background:#343a43;border:1px solid #555e69;border-radius:5px;padding:7px 10px;cursor:pointer}}a{{color:#d9c98f}}.source-link{{font-size:11px;display:block;margin-top:6px}}
@media(max-width:900px){{main{{padding:12px}}.grid{{grid-template-columns:repeat(5,340px)}}header{{padding:14px}}}}
</style></head><body>
<header><h1>Исцеление · зелёная пелена и парящие плюсики</h1>
<p class="progress">Прогресс: {ready} из 10 вариантов · {ready} ImageGen готовы, 5 PixelLab ожидают доступного баланса.</p>
<p>Статические концепты по утверждённому визуальному ориентиру. Это не готовые игровые ассеты и не игровая интеграция.</p>
<p>G1/G4/G5 без уменьшения непрозрачности закрывают героя. Меняется только непрозрачность слоя превью; PNG остаются неизменными.</p>
<p>Поле взято со скриншота при масштабе 85%; это сохранённый кадр, не свежий runtime.</p>
<div class="controls"><label><input id="effect" type="checkbox" checked> Показать эффект на поле</label>
<label>Непрозрачность слоя <input id="opacity" type="range" min="0" max="100" value="45"><output id="opacityLabel">45%</output></label>
<button id="reload">Обновить превью</button><span id="assetCount"></span></div></header>
<main><div class="grid" id="grid"></div></main>
<script>
const DATA={payload};const FIELD={field_data};const CROP={crop_data};
const fieldImage=new Image();if(FIELD)fieldImage.src=FIELD;
function missing(parent,message){{const box=document.createElement('div');box.className='missing';box.textContent=message;parent.append(box)}}
function alphaBounds(img){{
 const c=document.createElement('canvas');c.width=img.naturalWidth;c.height=img.naturalHeight;const x=c.getContext('2d',{{willReadFrequently:true}});x.drawImage(img,0,0);
 const p=x.getImageData(0,0,c.width,c.height).data;let l=c.width,t=c.height,r=-1,b=-1;
 for(let y=0;y<c.height;y++)for(let z=0;z<c.width;z++)if(p[(y*c.width+z)*4+3]>8){{l=Math.min(l,z);t=Math.min(t,y);r=Math.max(r,z);b=Math.max(b,y)}}
 return r<0?null:{{x:l,y:t,w:r-l+1,h:b-t+1}};
}}
function drawField(item,canvas){{
 canvas.width=CROP.w;canvas.height=CROP.h;const ctx=canvas.getContext('2d');if(!fieldImage.complete||!fieldImage.naturalWidth)return;
 ctx.drawImage(fieldImage,CROP.x,CROP.y,CROP.w,CROP.h,0,0,CROP.w,CROP.h);
 if(!document.querySelector('#effect').checked||!item.loadedImage||!item.bounds)return;
 const b=item.bounds,fit=Math.min(70/b.w,80/b.h),w=b.w*fit,h=b.h*fit;ctx.save();ctx.globalAlpha=Number(document.querySelector('#opacity').value)/100;
 ctx.drawImage(item.loadedImage,b.x,b.y,b.w,b.h,CROP.foot_x-w/2,CROP.foot_y-h,w,h);ctx.restore();
}}
function card(item){{
 const el=document.createElement('article');el.className='card';
 el.innerHTML=`<div class="title"><span>${'{'}item.name{'}'}</span><span class="id">${'{'}item.id{'}'}</span></div><div class="status">${'{'}item.provider{'}'}</div><div class="label">Исходник · PNG без изменения прозрачности</div><div class="source checker"><canvas></canvas></div><a class="source-link" target="_blank" rel="noreferrer">Открыть оригинал</a><div class="label field-label" data-scale="1">Поле · слой45% · 1× (160×144)</div><div class="field"><canvas></canvas></div><div class="label field-label" data-scale="2">Поле · слой45% · 2× (320×288)</div><div class="field scale2"><canvas></canvas></div>`;
 const status=el.querySelector('.status'),sourceCanvas=el.querySelector('.source canvas'),sourceLink=el.querySelector('.source-link'),fieldCanvases=el.querySelectorAll('.field canvas');
 if(item.image){{
  const img=new Image();img.onload=()=>{{const bounds=alphaBounds(img),ctx=sourceCanvas.getContext('2d');item.loadedImage=img;item.bounds=bounds;sourceCanvas.width=220;sourceCanvas.height=220;
   if(bounds){{const fit=Math.min(204/bounds.w,204/bounds.h),w=bounds.w*fit,h=bounds.h*fit;ctx.drawImage(img,bounds.x,bounds.y,bounds.w,bounds.h,(220-w)/2,(220-h)/2,w,h)}}
   status.textContent='ImageGen · PNG встроен в HTML';sourceLink.href=item.source;fieldCanvases.forEach(canvas=>drawField(item,canvas))
  }};img.onerror=()=>{{status.textContent='PNG недоступен';missing(el.querySelector('.source'),'Не удалось прочитать встроенное изображение.')}};img.src=item.image;
 }}else{{
  const message=item.provider==='PixelLab'?'PixelLab ожидает новый баланс; генерация остановлена, макет не подставлен.':'PNG ожидается после генерации.';
  status.textContent=item.provider==='PixelLab'?'Ожидает доступного баланса':'PNG ожидается';missing(el.querySelector('.source'),message);sourceLink.remove();fieldCanvases.forEach(canvas=>drawField(item,canvas));
 }}
 return el;
}}
const grid=document.querySelector('#grid');DATA.forEach(item=>grid.append(card(item)));
function redrawFields(){{grid.querySelectorAll('.card').forEach((el,index)=>el.querySelectorAll('.field canvas').forEach(canvas=>drawField(DATA[index],canvas)));document.querySelectorAll('.field-label').forEach(el=>{{const scale=el.dataset.scale;el.textContent=`Поле · слой${'{'}document.querySelector('#opacity').value{'}'}% · ${'{'}scale{'}'}× (${ '{'}scale==='1'?'160×144':'320×288'{'}'})`}})}}
document.querySelector('#effect').addEventListener('change',redrawFields);
document.querySelector('#opacity').addEventListener('input',()=>{{document.querySelector('#opacityLabel').textContent=document.querySelector('#opacity').value+'%';redrawFields()}});
document.querySelector('#reload').addEventListener('click',()=>location.reload());
fieldImage.onload=redrawFields;
document.querySelector('#assetCount').textContent=`ImageGen PNG: ${'{'}DATA.filter(v=>v.provider==='ImageGen'&&v.image).length{'}'} из 5 · PixelLab: 0 из 5 (нет баланса)`;
</script></body></html>'''


if __name__ == "__main__":
    target = ROOT / "index.html"
    target.write_text(build(), encoding="utf-8", newline="\n")
    ready = sum(bool(encoded(ROOT / f"imagegen/G{index}.png")) for index in range(1, 6))
    print(f"Generated {target.name}: {ready}/5 ImageGen; 5 PixelLab placeholders")
