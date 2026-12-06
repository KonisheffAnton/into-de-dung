"""Assemble four outfits from unchanged PixelLab walk frames and item layers."""
import argparse
import base64
import hashlib
import io
import json
import math
import shutil
import zipfile
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
PREVIOUS = ROOT.parent / "mannequin-neutral-hand-map-20261206"
RAW = Path("D:/Codex/home/generated_images/mannequin-walk-map-20261206")
sha = lambda payload: hashlib.sha256(payload).hexdigest()


def write_json(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def rgba(payload):
    return Image.open(io.BytesIO(payload)).convert("RGBA")


def uri(path):
    return "data:image/png;base64," + base64.b64encode(path.read_bytes()).decode()


def contact(name, frames):
    sheet = Image.new("RGB", (1280, math.ceil(len(frames) / 5) * 278), "#292c33")
    draw = ImageDraw.Draw(sheet)
    for index, frame in enumerate(frames):
        x, y = index % 5 * 256, index // 5 * 278
        sheet.paste(frame, (x, y + 22), frame)
        draw.text((x + 4, y + 4), str(index) + (" *" if index in selection["indices"] else ""), fill="white")
    path = ROOT / "contacts" / (name + ".png")
    path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(path)


def atlas(name, frames, label, note, provider_ids=None):
    image = Image.new("RGBA", (2048, math.ceil(len(frames) / 8) * 256))
    canonical, sources, bounds = {}, [], []
    for index, frame in enumerate(frames):
        x, y = index % 8 * 256, index // 8 * 256
        image.paste(frame, (x, y))
        assert image.crop((x, y, x + 256, y + 256)).tobytes() == frame.tobytes()
        first = canonical.setdefault(sha(frame.tobytes()), index)
        assert frames[first].tobytes() == frame.tobytes()
        sources.append(first)
        bounds.append(frame.getchannel("A").getbbox())
    path = ROOT / "assets" / (name + ".png")
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)
    return {"id": name, "label": label, "note": note, "atlas": uri(path), "atlasPath": path.relative_to(ROOT).as_posix(), "frameWidth": 256, "frameHeight": 256, "columns": 8, "frameCount": len(frames), "anchor": [128, 198], "scale": .4, "frameBounds": bounds, "frameSources": sources, "providerItemIds": provider_ids or []}


parser = argparse.ArgumentParser()
parser.add_argument("--base-only", action="store_true")
args = parser.parse_args()
selection = json.loads((ROOT / "walk-selection.json").read_text(encoding="utf-8"))
job = json.loads((RAW / "walk-job.json").read_text(encoding="utf-8-sig"))
assert job["status"] == "completed"
response = job["last_response"]
(ROOT / "base").mkdir(exist_ok=True)
bases, records = [], []
for index, image in enumerate(response["images"]):
    payload = base64.b64decode(image["base64"].split(",")[-1])
    body = rgba(payload)
    assert body.size == (256, 256)
    (ROOT / "base" / f"{index:03}.png").write_bytes(payload)
    bases.append(body)
    records.append({"frame": index, "png_sha256": sha(payload), "rgba_sha256": sha(body.tobytes()), "bbox": body.getchannel("A").getbbox()})
assert len(bases) == 17
assert bases[0].tobytes() == Image.open(PREVIOUS / "poses/neutral-image.png").convert("RGBA").tobytes()
assert selection["indices"] == list(range(8)) and len(selection["durationsMs"]) == 8
assert all(duration > 0 for duration in selection["durationsMs"])
for index in [8, 16]:
    assert bases[0].getchannel("A").crop((0, 140, 256, 256)).tobytes() == bases[index].getchannel("A").crop((0, 140, 256, 256)).tobytes()
contact("base-all", bases)
write_json(ROOT / "base-validation.json", {"frame_count": 17, "selected_loop_frames": selection["indices"], "unique_rgba": len({sha(f.tobytes()) for f in bases}), "first_frame_exact": True, "repeated_lower_body_alpha_exact": [0, 8, 16], "note": "The repeated lower-body silhouette matches; RGB does not. Only the first intact cycle is selected.", "animation_group_id": response["animation_group_id"], "frames": records})
base_descriptor = atlas("bare-walk", bases, "Болванчик", "Исходное тело без экипировки")
if args.base_only:
    print("17 exact source frames; selected intact eight-frame loop.")
    raise SystemExit(0)

ids = json.loads((PREVIOUS / "item-ids.json").read_text(encoding="utf-8"))
write_json(ROOT / "item-ids.json", ids)
layers, layer_records = {}, {}
with zipfile.ZipFile(RAW / "outfit-final.zip") as archive:
    metadata_bytes = archive.read("outfit.json")
    metadata = json.loads(metadata_bytes)
    (ROOT / "outfit.json").write_bytes(metadata_bytes)
    animation = next(a for a in metadata["animations"] if a["animation_group_id"] == response["animation_group_id"])
    assert animation["directions"]["south-east"]["frames"] == len(bases)
    assert set(ids.values()).issubset(animation["directions"]["south-east"]["items_on"])
    suffix = f"animations/{animation['folder']}/south-east"
    for index, frame in enumerate(bases):
        assert rgba(archive.read(f"bare/{suffix}/frame_{index:03}.png")).tobytes() == frame.tobytes()
    for key, item_id in ids.items():
        item = next(i for i in metadata["items"] if i["item_id"] == item_id)
        folder = ROOT / "layers" / key
        folder.mkdir(parents=True, exist_ok=True)
        layers[key], layer_records[key] = [], []
        for index in range(len(bases)):
            payload = archive.read(f"{item['folder']}/{suffix}/frame_{index:03}.png")
            layer = rgba(payload)
            assert layer.size == (256, 256)
            (folder / f"{index:03}.png").write_bytes(payload)
            layers[key].append(layer)
            layer_records[key].append({"frame": index, "png_sha256": sha(payload), "rgba_sha256": sha(layer.tobytes())})

items, checks = [], []
for h, a, note in [("h1", "a1", "Открытый шлем · серебряный нагрудник"), ("h1", "a2", "Открытый шлем · кожа и кольчуга"), ("h2", "a1", "Закрытый шлем · серебряный нагрудник"), ("h2", "a2", "Закрытый шлем · кожа и кольчуга")]:
    frames = []
    for index, body in enumerate(bases):
        top, head = layers[a][index], layers[h][index]
        result = Image.alpha_composite(Image.alpha_composite(body, top), head)
        outside = ImageChops.lighter(top.getchannel("A"), head.getchannel("A")).point(lambda alpha: 0 if alpha else 255)
        assert all(ImageChops.multiply(channel, outside).getbbox() is None for channel in ImageChops.difference(result, body).split())
        frames.append(result)
    name = f"walk-{h}-{a}"
    items.append(atlas(name, frames, f"{h.upper()} + {a.upper()}", note, [ids[h], ids[a]]))
    contact(name, frames)
    checks.append({"id": name, "composite_frames": len(frames), "outside_gear_pixels_exact": True})

references = {}
for key, relative in {"warrior": "assets/art_presets/approved/character_skins_v1/red_bastion/still.png", "floor": "assets/art_presets/trials/dungeon_room_v2/floor.png", "masonry": "assets/art_presets/trials/dungeon_room_v2/masonry.png", "input": "docs/art/mannequin-neutral-hand-map-20261206/poses/neutral-image.png"}.items():
    source, target = REPO / relative, ROOT / "assets" / (key + ".png")
    shutil.copyfile(source, target)
    references[target.relative_to(ROOT).as_posix()] = {"source": relative, "sha256": sha(source.read_bytes())}
data = {"tile": {"floor": uri(ROOT / "assets/floor.png"), "masonry": uri(ROOT / "assets/masonry.png"), "nativeWidth": 128}, "warrior": {"atlas": uri(ROOT / "assets/warrior.png"), "frameWidth": 256, "frameHeight": 256, "anchor": [128, 200], "scale": .4, "label": "Воин · масштаб"}, "base": base_descriptor, "items": items, "walk": selection}
(ROOT / "walk-data.js").write_text("window.WALK_DATA = " + json.dumps(data, ensure_ascii=False) + ";\n", encoding="utf-8")
manifest = {**data, "tile": {"nativeWidth": 128}, "warrior": {k: v for k, v in data["warrior"].items() if k != "atlas"}, "base": {k: v for k, v in base_descriptor.items() if k != "atlas"}, "items": [{k: v for k, v in item.items() if k != "atlas"} for item in items]}
write_json(ROOT / "manifest.json", manifest)
write_json(ROOT / "sources.json", references)
write_json(ROOT / "validation.json", {"base_rgba_matches_provider_bare": True, "previous_four_item_ids_reused": True, "source_layer_records": layer_records, "combinations": checks, "canonical_atlas_sources_exact": True, "body_frames_modified": 0, "item_layers_modified": 0, "integration": False})
print("17 base / 68 item / 68 composite frames verified; four outfits assembled.")
