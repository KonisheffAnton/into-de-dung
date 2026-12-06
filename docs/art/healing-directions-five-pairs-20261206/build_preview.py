"""Build static provider comparisons for five healing effect concepts."""

from __future__ import annotations

import hashlib
import html
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
BRIEFS = json.loads((ROOT / "briefs.json").read_text(encoding="utf-8"))
HERO_PATH = REPO / "assets/art_presets/approved/character_skins_v1/red_bastion/still.png"
PREVIEWS = ROOT / "previews"
PANEL = 192
FOOT = (96, 164)
EFFECT_FOOTPRINT = (100, 130)


def source_path(provider: str, index: int) -> Path:
    if provider == "ImageGen":
        return ROOT / "imagegen" / f"G{index:02}.png"
    return ROOT / "pixellab" / f"PL{index:02}" / "image.png"


def digest(path: Path) -> str | None:
    return hashlib.sha256(path.read_bytes()).hexdigest() if path.is_file() else None


def alpha_bounds(image: Image.Image) -> tuple[int, int, int, int] | None:
    alpha = image.convert("RGBA").getchannel("A")
    return alpha.point(lambda value: 255 if value > 8 else 0).getbbox()


def load_font(size: int) -> ImageFont.ImageFont:
    try:
        return ImageFont.truetype("arial.ttf", size)
    except OSError:
        return ImageFont.load_default()


def contain_effect(source: Image.Image) -> Image.Image | None:
    bounds = alpha_bounds(source)
    if bounds is None:
        return None
    effect = source.convert("RGBA").crop(bounds)
    effect.thumbnail(EFFECT_FOOTPRINT, Image.Resampling.NEAREST)
    return effect


def hero_panel(hero: Image.Image, effect: Image.Image | None) -> Image.Image:
    panel = Image.new("RGBA", (PANEL, PANEL), (35, 40, 45, 255))
    hero_copy = hero.convert("RGBA")
    scale = 100 / hero_copy.height
    hero_copy = hero_copy.resize((round(hero_copy.width * scale), 100), Image.Resampling.NEAREST)
    hx = FOOT[0] - hero_copy.width // 2
    hy = FOOT[1] - 100
    panel.alpha_composite(hero_copy, (hx, hy))
    if effect is not None:
        panel.alpha_composite(effect, (FOOT[0] - effect.width // 2, FOOT[1] - effect.height))
    return panel


def source_panel(source: Image.Image | None, label: str) -> Image.Image:
    panel = Image.new("RGBA", (PANEL, PANEL), (35, 40, 45, 255))
    draw = ImageDraw.Draw(panel)
    step = 16
    for y in range(0, PANEL, step):
        for x in range(0, PANEL, step):
            if (x // step + y // step) % 2:
                draw.rectangle((x, y, x + step - 1, y + step - 1), fill=(51, 57, 64, 255))
    if source is not None:
        bounds = alpha_bounds(source)
        if bounds:
            effect = source.convert("RGBA").crop(bounds)
            effect.thumbnail((100, 130), Image.Resampling.NEAREST)
            panel.alpha_composite(effect, (96 - effect.width // 2, 164 - effect.height))
    else:
        draw.multiline_text((96, 96), label, fill=(239, 205, 138), font=load_font(12), anchor="mm", align="center")
    return panel


def contact_sheet(provider: str, variants: list[dict[str, object]], hero: Image.Image) -> None:
    col_width, title_h, panel_h, gap = 250, 58, 192, 12
    sheet = Image.new("RGB", (5 * col_width + 6 * gap, title_h + 3 * (panel_h + 20) + 4 * gap), (25, 28, 33))
    draw = ImageDraw.Draw(sheet)
    title_font, label_font = load_font(15), load_font(12)
    for i, variant in enumerate(variants):
        x = gap + i * (col_width + gap)
        draw.text((x, 6), f"{variant['id']} · {variant['title']}", fill=(242, 244, 246), font=title_font)
        source = variant["image"]
        top = gap + title_h
        sheet.paste(source_panel(source, "Ожидается\nисходник"), (x, top), source_panel(source, "Ожидается\nисходник"))
        draw.text((x, top + panel_h + 3), "Изолированный эффект", fill=(205, 211, 218), font=label_font)
        y = top + panel_h + gap + 20
        bare_hero = hero_panel(hero, None)
        sheet.paste(bare_hero, (x, y), bare_hero)
        draw.text((x, y + panel_h + 3), "Герой без эффекта", fill=(205, 211, 218), font=label_font)
        with_effect = hero_panel(hero, contain_effect(source) if source is not None else None)
        effect_y = y + panel_h + gap + 20
        sheet.paste(with_effect, (x, effect_y), with_effect)
        draw.text((x, effect_y + panel_h + 3), "Герой + эффект · 100%", fill=(205, 211, 218), font=label_font)
    sheet.save(ROOT / f"comparison-{provider.lower()}.png", optimize=True)


def build() -> None:
    PREVIEWS.mkdir(exist_ok=True)
    hero = Image.open(HERO_PATH).convert("RGBA")
    providers: dict[str, list[dict[str, object]]] = {"ImageGen": [], "PixelLab": []}
    manifest: dict[str, object] = {"hero": str(HERO_PATH.relative_to(REPO)).replace("\\", "/"), "variants": []}
    for provider in providers:
        for index, brief in enumerate(BRIEFS["variants"], 1):
            source = source_path(provider, index)
            original_hash = digest(source)
            image = Image.open(source).convert("RGBA") if source.is_file() else None
            variant_id = f"G{index:02}" if provider == "ImageGen" else f"PL{index:02}"
            item = {"provider": provider, "id": variant_id, "title": brief["title"], "source": source, "image": image, "brief": brief}
            providers[provider].append(item)
            manifest["variants"].append({"provider": provider, "id": item["id"], "source": str(source.relative_to(ROOT)).replace("\\", "/"), "status": "ready" if image else "pending", "source_sha256_before": original_hash, "alpha_bounds_gt_8": list(alpha_bounds(image)) if image is not None and alpha_bounds(image) else None})
            if image is not None:
                image.save(PREVIEWS / f"{provider.lower()}-{index:02}.png")
            item["relative"] = str(source.relative_to(ROOT)).replace("\\", "/")

    contact_sheet("ImageGen", providers["ImageGen"], hero)
    contact_sheet("PixelLab", providers["PixelLab"], hero)
    (ROOT / "index.html").write_text(render_html(providers), encoding="utf-8", newline="\n")
    for entry in manifest["variants"]:
        src = ROOT / entry["source"]
        entry["source_sha256_after"] = digest(src)
        entry["source_unchanged_during_build"] = entry["source_sha256_before"] == entry["source_sha256_after"]
    (ROOT / "validation-preview.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
    ready = sum(entry["status"] == "ready" for entry in manifest["variants"])
    pending = len(manifest["variants"]) - ready
    print(f"Generated preview: {ready}/10 ready, {pending}/10 pending; source hashes recorded.")


def render_html(providers: dict[str, list[dict[str, object]]]) -> str:
    cards = []
    for provider, variants in providers.items():
        for item in variants:
            rel = html.escape(str(item["relative"]), quote=True)
            status = "Готово" if item["image"] is not None else "Ожидается исходное изображение; провайдер не подменён"
            cards.append(f'''<article class="card"><h2>{html.escape(str(item['title']))} <small>{html.escape(str(item['id']))} · {provider}</small></h2>
<p>{html.escape(status)}</p><a href="{rel}" target="_blank" rel="noreferrer">Открыть исходный PNG</a>
<div class="checker"><canvas width="192" height="192" data-source="{rel}" data-view="isolated"></canvas></div><p>На герое</p><div class="checker"><canvas width="192" height="192" data-source="{rel}" data-view="hero"></canvas></div></article>''')
    return '''<!doctype html><html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Статические концепты исцеления</title>
<style>body{margin:0;background:#191c20;color:#f1f3f6;font:14px/1.45 system-ui,sans-serif}header{padding:18px;border-bottom:1px solid #454c55}main{padding:16px;display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:14px}.card{background:#24282e;border:1px solid #454c55;padding:12px;border-radius:6px}h1{font-size:22px;margin:0}h2{font-size:16px;margin:0 0 6px}small{display:block;color:#aeb5c0}p{color:#efcd8a;min-height:40px}.checker{width:192px;height:192px;background-color:#202329;background-image:linear-gradient(45deg,#333941 25%,transparent 25%),linear-gradient(-45deg,#333941 25%,transparent 25%),linear-gradient(45deg,transparent 75%,#333941 75%),linear-gradient(-45deg,transparent 75%,#333941 75%);background-size:16px 16px;background-position:0 0,0 8px,8px -8px,-8px 0}.checker canvas{width:192px;height:192px;image-rendering:pixelated}a{color:#d9c98f}.controls{display:flex;gap:18px;align-items:center;flex-wrap:wrap;margin-top:12px}</style>
<header><h1>Исцеление · статическое сравнение 5 × 2</h1><p>Пиксельные PNG показаны без редактирования. Превью кадрирует только альфа-границы с порогом &gt; 8 и масштабирует их для сопоставления.</p><div class="controls"><label><input id="effect" type="checkbox" checked> Эффект поверх героя</label><label>Непрозрачность <input id="opacity" type="range" min="0" max="100" value="70"><output>70%</output></label></div></header><main>''' + "".join(cards) + '''</main><script>
const hero=new Image();hero.src='../../../assets/art_presets/approved/character_skins_v1/red_bastion/still.png';
const images=[];document.querySelectorAll('canvas').forEach(canvas=>{const img=new Image();img.onload=()=>{canvas.dataset.loaded='1';draw(canvas,img)};img.src=canvas.dataset.source;images.push([canvas,img]);});
function draw(canvas,img){const c=canvas.getContext('2d');c.imageSmoothingEnabled=false;c.clearRect(0,0,192,192);if(!img.naturalWidth)return;const temp=document.createElement('canvas');temp.width=img.naturalWidth;temp.height=img.naturalHeight;const t=temp.getContext('2d');t.drawImage(img,0,0);const a=t.getImageData(0,0,temp.width,temp.height).data;let l=temp.width,top=temp.height,r=-1,b=-1;for(let y=0;y<temp.height;y++)for(let x=0;x<temp.width;x++)if(a[(y*temp.width+x)*4+3]>8){l=Math.min(l,x);top=Math.min(top,y);r=Math.max(r,x);b=Math.max(b,y)}if(r<0)return;const w=r-l+1,h=b-top+1,s=Math.min(100/w,130/h),dw=w*s,dh=h*s,dx=96-dw/2,dy=164-dh;c.globalAlpha=1;if(canvas.dataset.view==='hero'&&hero.complete&&hero.naturalWidth){const hs=100/hero.naturalHeight,hw=hero.naturalWidth*hs;c.drawImage(hero,96-hw/2,64,hw,100)}if(canvas.dataset.view==='isolated'||document.querySelector('#effect').checked){c.globalAlpha=canvas.dataset.view==='hero'?Number(document.querySelector('#opacity').value)/100:1;c.drawImage(img,l,top,w,h,dx,dy,dw,dh);c.globalAlpha=1}}
function redraw(){for(const [c,i] of images)draw(c,i);document.querySelector('output').value=document.querySelector('#opacity').value+'%'}document.querySelector('#effect').onchange=redraw;document.querySelector('#opacity').oninput=redraw;hero.onload=redraw;
</script></html>'''


if __name__ == "__main__":
    build()
