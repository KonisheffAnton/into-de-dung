"""Preserve PixelLab pixels and assemble the neutral-hand map comparison."""
import argparse
import base64
import hashlib
import io
import json
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
OLD = ROOT.parent / "mannequin-attacks-refined-20261206"
RAW = Path("D:/Codex/home/generated_images/mannequin-neutral-hand-map-20261206")
sha = lambda b: hashlib.sha256(b).hexdigest()


def write_json(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def data_uri(path):
    return "data:image/png;base64," + base64.b64encode(path.read_bytes()).decode()


def rgba(payload):
    return Image.open(io.BytesIO(payload)).convert("RGBA")


def contacts(name, frames):
    names = []
    for start in range(0, len(frames), 15):
        sheet = Image.new("RGB", (1280, 834), "#292c33")
        draw = ImageDraw.Draw(sheet)
        for cell, frame in enumerate(frames[start:start + 15]):
            x, y = cell % 5 * 256, cell // 5 * 278
            sheet.paste(frame, (x, y + 22), frame)
            draw.text((x + 4, y + 4), str(start + cell), fill="white")
        path = ROOT / "contacts" / f"{name}-{start // 15 + 1:02}.png"
        path.parent.mkdir(parents=True, exist_ok=True)
        sheet.save(path)
        names.append(path.relative_to(ROOT).as_posix())
    return names


parser = argparse.ArgumentParser()
parser.add_argument("--base-only", action="store_true")
parser.add_argument("--job-name", default="neutral-attack-v2-job.json")
args = parser.parse_args()
job = json.loads((RAW / args.job_name).read_text(encoding="utf-8-sig"))
assert job["status"] == "completed"
response = job["last_response"]
base_dir = ROOT / "base/neutral"
base_dir.mkdir(parents=True, exist_ok=True)
bases, base_records = [], []
for index, image in enumerate(response["images"]):
    payload = base64.b64decode(image["base64"].split(",")[-1])
    body = rgba(payload)
    assert body.size == (256, 256)
    (base_dir / f"{index:03}.png").write_bytes(payload)
    bases.append(body)
    base_records.append({"frame": index, "png_sha256": sha(payload), "rgba_sha256": sha(body.tobytes()), "bbox": body.getchannel("A").getbbox()})
assert len(bases) == 33
assert bases[0].tobytes() == Image.open(ROOT / "poses/neutral-image.png").convert("RGBA").tobytes()
base_validation = {"animation_group_id": response["animation_group_id"], "frame_count": len(bases), "unique_rgba": len({sha(f.tobytes()) for f in bases}), "canvas": [256, 256], "anchor": [128, 198], "first_frame_exact": True, "frames": base_records}
write_json(ROOT / "base-validation.json", base_validation)
contacts("neutral-base", bases)
if args.base_only:
    print(json.dumps({k: base_validation[k] for k in ["frame_count", "unique_rgba", "first_frame_exact"]}))
    raise SystemExit(0)

ids = json.loads((OLD / "item-ids.json").read_text(encoding="utf-8"))
write_json(ROOT / "item-ids.json", ids)
raw_records = {}
with zipfile.ZipFile(RAW / "outfit-final.zip") as archive:
    meta = json.loads(archive.read("outfit.json"))
    (ROOT / "outfit.json").write_bytes(archive.read("outfit.json"))
    animation = next(a for a in meta["animations"] if a["animation_group_id"] == base_validation["animation_group_id"])
    assert animation["directions"]["south-east"]["frames"] == 33
    assert set(ids.values()).issubset(animation["directions"]["south-east"]["items_on"])
    suffix = f"animations/{animation['folder']}/south-east"
    for index, body in enumerate(bases):
        assert rgba(archive.read(f"bare/{suffix}/frame_{index:03}.png")).tobytes() == body.tobytes()
    for key, item_id in ids.items():
        item = next(i for i in meta["items"] if i["item_id"] == item_id)
        folder = ROOT / "provider-layers/neutral" / key
        folder.mkdir(parents=True, exist_ok=True)
        raw_records[key] = []
        for index in range(33):
            payload = archive.read(f"{item['folder']}/{suffix}/frame_{index:03}.png")
            layer = rgba(payload)
            assert layer.size == (256, 256)
            (folder / f"{index:03}.png").write_bytes(payload)
            raw_records[key].append({"frame": index, "png_sha256": sha(payload), "rgba_sha256": sha(layer.tobytes())})

subprocess.run([sys.executable, str(ROOT / "stabilize_layers.py"), "--base-dir", str(base_dir), "--layers-dir", str(ROOT / "provider-layers/neutral"), "--output-dir", str(ROOT / "layers/neutral"), "--report", str(ROOT / "stability-neutral.json")], check=True)
layers = {key: [Image.open(ROOT / "layers/neutral" / key / f"{i:03}.png").convert("RGBA") for i in range(33)] for key in ids}
items, checks = [], []
combinations = [("h1", "a1", "Открытый шлем · серебряный нагрудник"), ("h1", "a2", "Открытый шлем · кожа и кольчуга"), ("h2", "a1", "Закрытый шлем · серебряный нагрудник"), ("h2", "a2", "Закрытый шлем · кожа и кольчуга")]
(ROOT / "assets").mkdir(parents=True, exist_ok=True)
for h, a, note in combinations:
    frames = []
    for index, body in enumerate(bases):
        top, head = layers[a][index], layers[h][index]
        composite = Image.alpha_composite(Image.alpha_composite(body, top), head)
        outside = ImageChops.lighter(top.getchannel("A"), head.getchannel("A")).point(lambda alpha: 0 if alpha else 255)
        assert all(ImageChops.multiply(ch, outside).getbbox() is None for ch in ImageChops.difference(composite, body).split())
        frames.append(composite)
    atlas = Image.new("RGBA", (2048, 1280))
    canonical, sources, bounds = {}, [], []
    for index, frame in enumerate(frames):
        x, y = index % 8 * 256, index // 8 * 256
        atlas.paste(frame, (x, y))
        assert atlas.crop((x, y, x + 256, y + 256)).tobytes() == frame.tobytes()
        digest = sha(frame.tobytes())
        canonical.setdefault(digest, index)
        assert frames[canonical[digest]].tobytes() == frame.tobytes()
        sources.append(canonical[digest])
        bounds.append(frame.getchannel("A").getbbox())
    path = ROOT / "assets" / f"neutral-{h}-{a}.png"
    atlas.save(path)
    items.append({"id": f"neutral-{h}-{a}", "label": f"{h.upper()} + {a.upper()}", "note": note, "atlas": data_uri(path), "atlasPath": path.relative_to(ROOT).as_posix(), "frameWidth": 256, "frameHeight": 256, "columns": 8, "frameCount": 33, "durationsMs": [100] * 33, "anchor": [128, 198], "scale": .4, "frameBounds": bounds, "frameSources": sources, "providerItemIds": [ids[h], ids[a]]})
    checks.append({"combination": f"{h}-{a}", "frames": 33, "unique_rgba": len(canonical), "outside_gear_pixels_exact": True, "contacts": contacts(f"neutral-{h}-{a}", frames)})

previous = json.loads((OLD / "manifest.json").read_text(encoding="utf-8"))
old_group = next(g for g in previous["groups"] if g["id"] == "sword")
guard_items = []
references = {}
for item in old_group["items"][1:]:
    target = ROOT / "assets" / f"guard-{item['id']}.png"
    source = OLD / "assets" / f"{item['id']}.png"
    shutil.copyfile(source, target)
    references[target.relative_to(ROOT).as_posix()] = {"source": str(source.relative_to(REPO)).replace("\\", "/"), "sha256": sha(source.read_bytes())}
    guard_items.append({**item, "id": "guard-" + item["id"], "atlas": data_uri(target), "atlasPath": target.relative_to(ROOT).as_posix()})
for key, relative in {"warrior": "assets/art_presets/approved/character_skins_v1/red_bastion/still.png", "floor": "assets/art_presets/trials/dungeon_room_v2/floor.png", "masonry": "assets/art_presets/trials/dungeon_room_v2/masonry.png"}.items():
    source, target = REPO / relative, ROOT / "assets" / f"{key}.png"
    shutil.copyfile(source, target)
    references[target.relative_to(ROOT).as_posix()] = {"source": relative, "sha256": sha(source.read_bytes())}
warrior = Image.open(ROOT / "assets/warrior.png").convert("RGBA")
assert warrior.size == (256, 256)
data = {"tile": {"floor": data_uri(ROOT / "assets/floor.png"), "masonry": data_uri(ROOT / "assets/masonry.png"), "nativeWidth": 128}, "warrior": {"atlas": data_uri(ROOT / "assets/warrior.png"), "frameWidth": 256, "frameHeight": 256, "anchor": [128, 200], "scale": .4, "label": "Воин · масштаб", "frameBounds": warrior.getchannel("A").getbbox()}, "groups": [{"id": "neutral", "label": "Рука опущена", "items": items}, {"id": "guard", "label": "Прежняя стойка", "items": guard_items}]}
(ROOT / "map-data.js").write_text("window.MAP_DATA = " + json.dumps(data, ensure_ascii=False) + ";\n", encoding="utf-8")
manifest = {**data, "tile": {"nativeWidth": 128}, "warrior": {k: v for k, v in data["warrior"].items() if k != "atlas"}, "groups": [{**g, "items": [{k: v for k, v in i.items() if k != "atlas"} for i in g["items"]]} for g in data["groups"]]}
write_json(ROOT / "manifest.json", manifest)
write_json(ROOT / "sources.json", references)
write_json(ROOT / "validation.json", {"base_rgba_matches_provider_bare": True, "previous_four_item_ids_reused": True, "source_layer_records": raw_records, "combinations": checks, "canonical_atlas_sources_exact": True, "integration": False})
print("Neutral and previous-guard groups assembled for one common map; source pixels and canonical atlas cells verified.")
