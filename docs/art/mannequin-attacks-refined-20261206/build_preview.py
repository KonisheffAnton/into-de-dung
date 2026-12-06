"""Build two attack groups with exact-pose gear holds and foreground blade order.

The swords are embedded in each supplied body-and-weapon attack animation; they are
not separate swappable held-slot items. Identical body poses share the exact same
gear pixels; a source blade mask fixes the documented foreground crossing.
"""
import base64
import hashlib
import io
import json
import math
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw
from foreground import restore_foreground

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
BASE_VALIDATION = ROOT / "base-validation.json"
BASE_DIR = ROOT / "base"
ITEM_IDS_PATH = REPO / "docs/art/mannequin-equipment-20261206/item-ids.json"
RAW = Path("D:/Codex/home/generated_images/mannequin-attacks-refined-20261206")
ARCHIVE_PATH = RAW / "outfit-final.zip"
SOURCE = REPO / "docs/art/mannequin-base-20261206"
DIRECTION = "south-east"
GROUP_LABELS = {
    "sword": "Одноручный меч",
    "greatsword": "Двуручный меч",
}
ITEM_KEYS = ("h1", "h2", "a1", "a2")
COMBINATIONS = (
    ("h1-a1", "H1 + A1", "Открытый шлем · серебряный нагрудник", "h1", "a1"),
    ("h1-a2", "H1 + A2", "Открытый шлем · кожа и кольчуга", "h1", "a2"),
    ("h2-a1", "H2 + A1", "Закрытый шлем · серебряный нагрудник", "h2", "a1"),
    ("h2-a2", "H2 + A2", "Закрытый шлем · кожа и кольчуга", "h2", "a2"),
)


def sha256(payload: bytes) -> str:
    return hashlib.sha256(payload).hexdigest()


def write_json(path: Path, value: object) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def data_uri(path: Path) -> str:
    return "data:image/png;base64," + base64.b64encode(path.read_bytes()).decode("ascii")


def rgba_image(payload: bytes, expected_size: tuple[int, int], description: str) -> Image.Image:
    with Image.open(io.BytesIO(payload)) as source:
        image = source.convert("RGBA")
    if image.size != expected_size:
        raise ValueError(f"Размер {description}: {image.size}, ожидался {expected_size}")
    return image


def rgba_bbox(image: Image.Image) -> list[int] | None:
    bounds = image.getchannel("A").getbbox()
    return list(bounds) if bounds else None


def validation_groups() -> dict[str, dict]:
    raw = json.loads(BASE_VALIDATION.read_text(encoding="utf-8"))
    if not isinstance(raw, dict) or not all(group_id in raw for group_id in GROUP_LABELS):
        raise ValueError("base-validation.json должен содержать ключи sword и greatsword")
    return {group_id: raw[group_id] for group_id in GROUP_LABELS}


def verify_base_frames(group_id: str, record: dict) -> list[Image.Image]:
    frame_count = record["frame_count"]
    canvas = tuple(record["canvas"])
    anchor = record["anchor"]
    if not isinstance(frame_count, int) or frame_count < 1 or len(canvas) != 2 or not all(isinstance(value, int) and value > 0 for value in canvas):
        raise ValueError(f"Некорректная геометрия base-validation для {group_id}")
    if len(anchor) != 2 or not all(isinstance(value, (int, float)) and math.isfinite(value) for value in anchor):
        raise ValueError(f"Некорректный якорь base-validation для {group_id}")
    if record.get("first_pose_rgba_exact_after_padding") is not True:
        raise ValueError(f"Первый кадр {group_id} не подтверждён как точная копия после padding")
    if len(record["frames"]) != frame_count:
        raise ValueError(f"Число хешей base-validation не совпало для {group_id}")
    frames = []
    for index, frame_record in enumerate(record["frames"]):
        if frame_record["frame"] != index:
            raise ValueError(f"Нарушен порядок кадров base-validation: {group_id}/{index}")
        path = BASE_DIR / group_id / f"{index:03}.png"
        payload = path.read_bytes()
        image = rgba_image(payload, canvas, f"base {group_id}/{index:03}")
        if sha256(payload) != frame_record["png_sha256"]:
            raise ValueError(f"PNG-хеш основы изменился: {group_id}/{index:03}")
        if sha256(image.tobytes()) != frame_record["rgba_sha256"]:
            raise ValueError(f"RGBA-хеш основы изменился: {group_id}/{index:03}")
        frames.append(image)
    return frames


def assert_outside_layers_unchanged(base: Image.Image, composite: Image.Image, layers: list[Image.Image], group_id: str, frame: int) -> None:
    gear_alpha = ImageChops.lighter(layers[0].getchannel("A"), layers[1].getchannel("A"))
    outside_gear = gear_alpha.point(lambda alpha: 0 if alpha else 255)
    difference = ImageChops.difference(composite, base)
    if any(ImageChops.multiply(channel, outside_gear).getbbox() is not None for channel in difference.split()):
        raise ValueError(f"Пиксели вне слоёв экипировки изменились: {group_id}/{frame:03}")


def save_contact_sheets(group_id: str, combo_id: str, frames: list[Image.Image]) -> list[str]:
    paths = []
    frame_width, frame_height = frames[0].size
    for start in range(0, len(frames), 15):
        page_frames = frames[start:start + 15]
        sheet = Image.new("RGB", (frame_width * 5, (frame_height + 22) * 3), "#292c33")
        draw = ImageDraw.Draw(sheet)
        for local_index, image in enumerate(page_frames):
            frame_index = start + local_index
            x = (local_index % 5) * frame_width
            y = (local_index // 5) * (frame_height + 22)
            sheet.paste(image, (x, y + 22), image)
            draw.text((x + 4, y + 4), str(frame_index), fill="white")
        path = ROOT / "contacts" / group_id / f"{combo_id}-{start // 15 + 1:02}.png"
        path.parent.mkdir(parents=True, exist_ok=True)
        sheet.save(path)
        paths.append(path.relative_to(ROOT).as_posix())
    return paths


# Inputs are intentionally checked before creating or replacing any generated files.
if not BASE_VALIDATION.is_file():
    raise FileNotFoundError(f"Ожидается результат извлечения: {BASE_VALIDATION}")
if not ARCHIVE_PATH.is_file():
    raise FileNotFoundError(f"Ожидается архив экипировки: {ARCHIVE_PATH}")

validated_groups = validation_groups()
ids = json.loads(ITEM_IDS_PATH.read_text(encoding="utf-8"))
if not all(key in ids for key in ITEM_KEYS):
    raise ValueError(f"В {ITEM_IDS_PATH} должны быть IDs {ITEM_KEYS}")
(ROOT / "assets").mkdir(parents=True, exist_ok=True)
shutil.copyfile(SOURCE / "assets" / "floor.png", ROOT / "assets" / "floor.png")

with zipfile.ZipFile(ARCHIVE_PATH) as archive:
    provider_meta_bytes = archive.read("outfit.json")
    provider_meta = json.loads(provider_meta_bytes)
    (ROOT / "outfit.json").write_bytes(provider_meta_bytes)
    provider_items = {item["item_id"]: item for item in provider_meta["items"]}
    for key in ITEM_KEYS:
        if ids[key] not in provider_items:
            raise ValueError(f"Provider outfit.json не содержит прежний item_id {key}: {ids[key]}")
    if provider_meta.get("draw_order", [])[:2] != ["top", "head"]:
        raise ValueError("Ожидаемый порядок слоёв provider outfit.json: top, затем head")

    groups_output = []
    validation_output = []
    layer_records = {}

    for group_id, display_label in GROUP_LABELS.items():
        base_record = validated_groups[group_id]
        animation_group_id = base_record["animation_group_id"]
        animation = next((entry for entry in provider_meta["animations"] if entry["animation_group_id"] == animation_group_id), None)
        if animation is None:
            raise ValueError(f"В outfit-final.zip нет animation_group_id для {group_id}: {animation_group_id}")
        direction_record = animation["directions"][DIRECTION]
        frame_count = base_record["frame_count"]
        canvas = tuple(base_record["canvas"])
        anchor = list(base_record["anchor"])
        if direction_record["frames"] != frame_count:
            raise ValueError(f"Число кадров provider-анимации не совпало для {group_id}")
        if not set(ids.values()).issubset(set(direction_record["items_on"])):
            raise ValueError(f"Не все четыре прежних item_id присутствуют в группе {group_id}")

        base_frames = verify_base_frames(group_id, base_record)
        animation_suffix = f"animations/{animation['folder']}/{DIRECTION}"
        bare_frames = []
        for index, expected in enumerate(base_frames):
            payload = archive.read(f"bare/{animation_suffix}/frame_{index:03}.png")
            barefoot = rgba_image(payload, canvas, f"provider bare {group_id}/{index:03}")
            if barefoot.tobytes() != expected.tobytes():
                raise ValueError(f"Provider bare RGBA отличается от проверенной основы: {group_id}/{index:03}")
            bare_frames.append(barefoot)

        item_layers = {}
        for key in ITEM_KEYS:
            provider_item = provider_items[ids[key]]
            layer_dir = ROOT / "provider-layers" / group_id / key
            layer_dir.mkdir(parents=True, exist_ok=True)
            item_layers[key] = []
            layer_records[f"{group_id}/{key}"] = []
            for index in range(frame_count):
                payload = archive.read(f"{provider_item['folder']}/{animation_suffix}/frame_{index:03}.png")
                layer_path = layer_dir / f"{index:03}.png"
                layer_path.write_bytes(payload)
                layer = rgba_image(payload, canvas, f"{group_id}/{key}/{index:03}")
                item_layers[key].append(layer)
                layer_records[f"{group_id}/{key}"].append({
                    "frame": index,
                    "png_sha256": sha256(payload),
                    "rgba_sha256": sha256(layer.tobytes()),
                    "alpha_bbox": rgba_bbox(layer),
                })

        subprocess.run([
            sys.executable, str(ROOT / "stabilize_layers.py"),
            "--base-dir", str(BASE_DIR / group_id),
            "--layers-dir", str(ROOT / "provider-layers" / group_id),
            "--output-dir", str(ROOT / "layers" / group_id),
            "--report", str(ROOT / f"stability-{group_id}.json"),
        ], check=True)
        for key in ITEM_KEYS:
            item_layers[key] = [rgba_image((ROOT / "layers" / group_id / key / f"{i:03}.png").read_bytes(), canvas, f"stable {group_id}/{key}/{i}") for i in range(frame_count)]

        combination_frames = {}
        group_combinations = []
        for combo_id, combo_label, combo_note, helmet, armor in COMBINATIONS:
            frames = []
            for index, body in enumerate(bare_frames):
                top = item_layers[armor][index]
                head = item_layers[helmet][index]
                composite = Image.alpha_composite(Image.alpha_composite(body, top), head)
                before_foreground = composite.copy()
                composite, foreground_mask = restore_foreground(group_id, index, body, composite)
                # Передний слой только возвращает исходные пиксели клинка.
                difference = ImageChops.difference(composite, before_foreground)
                outside_foreground = foreground_mask.point(lambda a: 0 if a else 255)
                assert all(ImageChops.multiply(ch, outside_foreground).getbbox() is None for ch in difference.split())
                assert all(ImageChops.multiply(ch, foreground_mask).getbbox() is None for ch in ImageChops.difference(composite, body).split())
                assert_outside_layers_unchanged(body, composite, [top, head], group_id, index)
                frames.append(composite)
            combination_frames[combo_id] = frames
            group_combinations.append({
                "combination": combo_id,
                "helmet_item_id": ids[helmet],
                "armor_item_id": ids[armor],
                "frames": frame_count,
                "unique_rgba_frames": len({sha256(frame.tobytes()) for frame in frames}),
                "pixels_outside_items_unchanged": True,
                "contact_sheets": save_contact_sheets(group_id, combo_id, frames),
            })

        all_descriptors = [("base", "Без брони", "Та же атака с оружием", None, None)] + list(COMBINATIONS)
        items = []
        for item_key, label, note, helmet, armor in all_descriptors:
            frames = bare_frames if item_key == "base" else combination_frames[item_key]
            columns = 8
            rows = math.ceil(frame_count / columns)
            atlas = Image.new("RGBA", (canvas[0] * columns, canvas[1] * rows))
            frame_bounds = []
            for index, frame in enumerate(frames):
                cell = (index % columns * canvas[0], index // columns * canvas[1])
                atlas.paste(frame, cell)
                extracted = atlas.crop((cell[0], cell[1], cell[0] + canvas[0], cell[1] + canvas[1]))
                if extracted.tobytes() != frame.tobytes():
                    raise ValueError(f"Атлас изменил пиксели кадра: {group_id}/{item_key}/{index:03}")
                frame_bounds.append(rgba_bbox(frame))
            atlas_path = ROOT / "assets" / f"{group_id}-{item_key}.png"
            atlas.save(atlas_path)
            canonical_frames = {}
            frame_sources = []
            for index, frame in enumerate(frames):
                digest = sha256(frame.tobytes())
                canonical_frames.setdefault(digest, index)
                canonical = canonical_frames[digest]
                assert frames[canonical].tobytes() == frame.tobytes()
                frame_sources.append(canonical)
            items.append({
                "id": f"{group_id}-{item_key}",
                "label": label,
                "note": note,
                "atlas": data_uri(atlas_path),
                "frameWidth": canvas[0],
                "frameHeight": canvas[1],
                "columns": columns,
                "frameCount": frame_count,
                "frameSources": frame_sources,
                "durationsMs": [100] * frame_count,
                "anchor": anchor,
                "scale": 0.4,
                "frameBounds": frame_bounds,
                "providerItemIds": [] if helmet is None else [ids[helmet], ids[armor]],
            })
        groups_output.append({"id": group_id, "label": display_label, "note": base_record.get("note", ""), "items": items})
        validation_output.append({
            "id": group_id,
            "animation_group_id": animation_group_id,
            "animation_folder": animation["folder"],
            "frames": frame_count,
            "unique_base_rgba_frames": len({sha256(frame.tobytes()) for frame in bare_frames}),
            "canvas": list(canvas),
            "anchor": anchor,
            "first_pose_rgba_exact_after_padding": base_record["first_pose_rgba_exact_after_padding"],
            "padding_offset": base_record["padding_offset"],
            "baseline_rgba_matches_provider_bare": True,
            "same_timing_100ms": True,
            "duration_source": "preview cadence: 100 ms per returned frame",
            "layers": {key: len(item_layers[key]) for key in ITEM_KEYS},
            "combinations": group_combinations,
        })

preview_data = {
    "groups": groups_output,
    "tile": {"image": data_uri(ROOT / "assets" / "floor.png"), "width": 128, "height": 96},
    "subtitle": "Двуручный меч перед шлемом; свободная рука одноручника впереди. Паузы брони стабилизированы. Без внедрения в игру.",
}
(ROOT / "preview-data.js").write_text("window.PREVIEW_DATA = " + json.dumps(preview_data, ensure_ascii=False) + ";\n", encoding="utf-8")
manifest = {
    **preview_data,
    "groups": [{**group, "items": [{key: value for key, value in item.items() if key != "atlas"} for item in group["items"]]} for group in groups_output],
    "tile": {"width": 128, "height": 96},
}
write_json(ROOT / "manifest.json", manifest)
write_json(ROOT / "item-ids.json", ids)
write_json(ROOT / "validation.json", {
    "body_pixels_match_validated_pre_dress_frames": True,
    "provider_bare_rgba_matches_base": True,
    "composition_order": ["bare", "top", "head", "source_blade_mask_when_in_front"],
    "foreground_source_pixels_exact": True,
    "layers_normalized_only_for_identical_body_poses": True,
    "same_item_ids_reused_across_combinations": True,
    "integration": False,
    "provider_layers": layer_records,
    "groups": validation_output,
})
print("Two attack groups built; original bases preserved, repeated-pose gear stabilized, source blade restored in front.")
