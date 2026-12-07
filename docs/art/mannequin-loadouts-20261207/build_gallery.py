"""Package exact provider poses and the two existing references for static review."""
import base64
import hashlib
import json
import shutil
from collections import Counter
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
sha = lambda payload: hashlib.sha256(payload).hexdigest()


def uri(path):
    return "data:image/png;base64," + base64.b64encode(path.read_bytes()).decode()


def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


# Selected revisions preserve the undershirt and clarify mace/crossbow silhouettes.
catalog = [
    ("sword", "Одноручный меч", "single", True, "docs/art/mannequin-neutral-hand-map-20261206/poses/neutral-image.png", "Прежняя стойка · свободная рука опущена"),
    ("greatsword", "Двуручный меч", "twohand", True, "docs/art/mannequin-attacks-refined-20261206/poses/greatsword-image.png", "Прежняя стойка · обе руки на рукояти"),
    ("dagger", "Один кинжал", "single", False, "poses/dagger-image.png", "Короткий клинок · свободная рука у бедра"),
    ("dual-daggers", "Два кинжала", "dual", False, "poses/dual-daggers-image.png", "По одному кинжалу в каждой руке"),
    ("greataxe", "Двуручный топор", "twohand", False, "poses/greataxe-image.png", "Длинное древко · хват двумя руками"),
    ("dual-axes", "Два одноручных топора", "dual", False, "poses/dual-axes-v2-image.png", "Два отдельных топора · низкая стойка"),
    ("mace", "Одна булава", "single", False, "poses/mace-v4-image.png", "Компактная булава · свободная рука у бедра"),
    ("dual-maces", "Две булавы", "dual", False, "poses/dual-maces-image.png", "По одной компактной булаве в каждой руке"),
    ("greatmace", "Двуручная булава", "twohand", False, "poses/greatmace-v2-image.png", "Крупное навершие · обе руки на древке"),
    ("bow", "Лук", "ranged", False, "poses/bow-image.png", "Лук, тетива и стрела · подготовленный хват"),
    ("crossbow", "Арбалет", "ranged", False, "poses/crossbow-v2-image.png", "Ложе и поперечные плечи · поддержка второй рукой"),
    ("musket", "Ружьё", "ranged", False, "poses/musket-image.png", "Старинное ружьё · деревянное ложе, длинный ствол"),
    ("shield-sword", "Меч + щит", "shield", False, "poses/shield-sword-image.png", "Меч в правой руке · щит в левой"),
    ("shield-dagger", "Кинжал + щит", "shield", False, "poses/shield-dagger-image.png", "Кинжал в правой руке · щит в левой"),
    ("shield-axe", "Топор + щит", "shield", False, "poses/shield-axe-image.png", "Одноручный топор · щит в левой руке"),
    ("shield-mace", "Булава + щит", "shield", False, "poses/shield-mace-image.png", "Одноручная булава · щит в левой руке"),
]
items, sources, records = [], {}, []
(ROOT / "assets").mkdir(exist_ok=True)
for key, label, group, reference, relative, note in catalog:
    source = (REPO if reference else ROOT) / relative
    payload = source.read_bytes()
    image = Image.open(source).convert("RGBA")
    assert image.size == (256, 256)
    bounds = image.getchannel("A").getbbox()
    assert bounds and min(bounds[:2]) > 0 and max(bounds[2:]) < 256, (key, bounds)
    target = ROOT / "assets" / (key + ".png")
    shutil.copyfile(source, target)
    assert target.read_bytes() == payload
    sources[target.relative_to(ROOT).as_posix()] = {"source": str(source.relative_to(REPO)).replace("\\", "/"), "sha256": sha(payload), "reference": reference}
    items.append({"id": key, "label": label, "group": group, "reference": reference, "image": uri(target), "imagePath": target.relative_to(ROOT).as_posix(), "frameWidth": 256, "frameHeight": 256, "anchor": [128, 198], "scale": .4, "bounds": bounds, "note": note})
    records.append({"id": key, "png_sha256": sha(payload), "rgba_sha256": sha(image.tobytes()), "bounds": bounds, "source_png_exact": True})
assert len({record["rgba_sha256"] for record in records}) == 16
assert Counter(item["group"] for item in items) == {"single": 3, "dual": 3, "twohand": 3, "ranged": 3, "shield": 4}
for key in ["floor", "masonry"]:
    source = REPO / f"assets/art_presets/trials/dungeon_room_v2/{key}.png"
    target = ROOT / "assets" / (key + ".png")
    shutil.copyfile(source, target)
    sources[target.relative_to(ROOT).as_posix()] = {"source": source.relative_to(REPO).as_posix(), "sha256": sha(source.read_bytes())}
slots = [
    {"id": "head", "label": "Голова", "description": "Шлем или головной убор"},
    {"id": "armor", "label": "Броня", "description": "Корпус, рукава и штаны — один предмет"},
    {"id": "gloves", "label": "Перчатки", "description": "Отдельный предмет для кистей"},
    {"id": "boots", "label": "Сапоги", "description": "Отдельный предмет для ступней"},
]
data = {"tile": {"floor": uri(ROOT / "assets/floor.png"), "masonry": uri(ROOT / "assets/masonry.png"), "nativeWidth": 128}, "items": items, "slots": slots}
(ROOT / "loadout-data.js").write_text("window.LOADOUT_DATA = " + json.dumps(data, ensure_ascii=False) + ";\n", encoding="utf-8")
write_json(ROOT / "manifest.json", {**data, "tile": {"nativeWidth": 128}, "items": [{k: v for k, v in item.items() if k != "image"} for item in items]})
write_json(ROOT / "sources.json", sources)
write_json(ROOT / "validation.json", {"static_poses": 16, "existing_references": 2, "new_poses": 14, "unique_rgba": 16, "all_source_png_exact": True, "records": records, "animations_created": 0, "walking_excluded": True, "runtime_integration": False})

font = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 18)
small = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 14)
sheet = Image.new("RGB", (1024, 4 * 310 + 60), "#292c33")
draw = ImageDraw.Draw(sheet)
draw.text((18, 12), "16 стоек и хватов · анимацию ходьбы не делаем", font=font, fill="#f0dfc2")
draw.text((18, 37), "Первые два меча — прежние ориентиры; остальные варианты — новая примерка", font=small, fill="#d5c9b8")
for index, item in enumerate(items):
    x, y = index % 4 * 256, index // 4 * 310 + 60
    draw.text((x + 8, y + 7), item["label"], font=font, fill="#f0dfc2")
    if item["reference"]:
        draw.text((x + 8, y + 30), "Прежняя стойка", font=small, fill="#a4c4a6")
    image = Image.open(ROOT / item["imagePath"]).convert("RGBA")
    sheet.paste(image, (x, y + 48), image)
sheet.save(ROOT / "all-grips.png")
print("16 static poses packaged: 2 byte-exact existing references +14 new grips.")
