"""Готовит узкий inpaint-запрос для частиц земли и запрещённой крови."""

from __future__ import annotations

import base64
import hashlib
import json
from io import BytesIO
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw

R = Path(__file__).resolve().parent
A1_SOURCE = R / "clips" / "A1-dig" / "frames"
B3_SOURCE = R / "clips" / "B3-death" / "frames"
MASK_DIR = R / "a1-dig-cleanup-masks"
REQUEST_DIR = R / "pixellab" / "A1-dig-cleanup"
CANVAS_SIZE = 512
CELL_SIZE = 128
GRID_SIDE = 4
PROMPT = (
    "Edit only the white masked pixels. Remove the foreign brown dirt flecks and their "
    "hairline bridges around the A1 hands, and remove every bright red blood or splash "
    "mark around the B3 fallen body. The project forbids dirt and splashes. Reconstruct "
    "only the tiny masked edge area using the unmasked nearby hand/body and clean reference "
    "crops: keep the exact original fingers, hand silhouette, leg contour, bones, armor, "
    "face, eyes, pose, palette, pixel scale and outline. Do not change any unmasked pixel, "
    "do not add particles, blood, dirt, debris or effects. Transparent background stays transparent."
)


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def load_frame(directory: Path, index: int) -> Image.Image:
    path = directory / f"{index:02}.png"
    if not path.is_file():
        raise FileNotFoundError(path)
    with Image.open(path) as image:
        if image.size != (256, 256):
            raise ValueError(f"{path} должен иметь размер 256x256")
        return image.convert("RGBA")


def encode_png(image: Image.Image) -> str:
    stream = BytesIO()
    image.save(stream, format="PNG", optimize=False)
    return "data:image/png;base64," + base64.b64encode(stream.getvalue()).decode("ascii")


def red_blood_points(image: Image.Image) -> list[tuple[int, int]]:
    points: list[tuple[int, int]] = []
    pixels = image.load()
    for y in range(256):
        for x in range(256):
            red, green, blue, alpha = pixels[x, y]
            maximum = max(red, green, blue)
            saturation = (maximum - min(red, green, blue)) / maximum if maximum else 0.0
            if alpha > 0 and red > 200 and green < 60 and blue < 60 and saturation > 0.8:
                points.append((x, y))
    return points


def dilate(points: set[tuple[int, int]], radius: int) -> set[tuple[int, int]]:
    result: set[tuple[int, int]] = set()
    for x, y in points:
        for dy in range(-radius, radius + 1):
            for dx in range(-radius, radius + 1):
                if max(abs(dx), abs(dy)) <= radius:
                    result.add((x + dx, y + dy))
    return {(x, y) for x, y in result if 0 <= x < 256 and 0 <= y < 256}


def mask_for_a1(frame: int) -> tuple[Image.Image, tuple[int, int, int, int]]:
    """Маскирует только внешние частицы и их однопиксельный мост к контуру."""
    image = load_frame(A1_SOURCE, frame)
    if frame == 15:
        box = (171, 190, 181, 197)
        target = {(173, 192), (177, 194), (178, 194)}
    elif frame == 28:
        box = (55, 177, 64, 185)
        target = {(x, y) for y in range(179, 184) for x in range(57, 62)}
    elif frame == 29:
        box = (56, 168, 65, 174)
        target = {(x, y) for y in range(169, 172) for x in range(59, 62)}
    else:
        raise ValueError(frame)
    mask = Image.new("L", (256, 256), 0)
    draw = ImageDraw.Draw(mask)
    # Точечные частицы получают только узкий запас для удаления соединительной каймы.
    for x, y in dilate(target, 1):
        draw.point((x, y), fill=255)
    frame_mask = mask.crop(box).resize((256, 256), Image.Resampling.NEAREST)
    return frame_mask, box


def mask_for_b3(frame: int) -> tuple[Image.Image, tuple[int, int, int, int], list[tuple[int, int]]]:
    image = load_frame(B3_SOURCE, frame)
    red_points = red_blood_points(image)
    if not red_points:
        raise ValueError(f"B3-death frame {frame}: не найден запрещённый красный эффект")
    # Кадр 29 содержит редкие красные остатки: чуть больший запас чистит тонкие кончики линий.
    radius = 2 if frame in (25, 26, 27, 28) else 1
    dilated = dilate(set(red_points), radius)
    mask = Image.new("L", (256, 256), 0)
    for x, y in dilated:
        mask.putpixel((x, y), 255)
    return mask, (128, 96, 256, 224), red_points


def paste_cell(canvas: Image.Image, image: Image.Image, cell: int, crop_origin: tuple[int, int]) -> tuple[int, int]:
    column, row = cell % GRID_SIDE, cell // GRID_SIDE
    x, y = column * CELL_SIZE, row * CELL_SIZE
    ox, oy = crop_origin
    canvas.paste(image.crop((ox, oy, ox + CELL_SIZE, oy + CELL_SIZE)), (x, y))
    return x, y


def add_plan_entry(
    entries: list[dict[str, Any]],
    *,
    key: str,
    frame: int,
    cell: int,
    crop_origin: tuple[int, int],
    directory: Path,
    reference: bool = False,
    mask: Image.Image | None = None,
    target_points: list[tuple[int, int]] | None = None,
    red_points: list[tuple[int, int]] | None = None,
) -> None:
    entries.append({
        "key": key,
        "frame": frame,
        "cell": [cell % GRID_SIDE, cell // GRID_SIDE],
        "crop_origin": list(crop_origin),
        "source_png": f"clips/{key}/frames/{frame:02}.png",
        "source_sha256": sha256((directory / f"{frame:02}.png").read_bytes()),
        "reference_only": reference,
        "mask_pixels": sum(1 for value in mask.tobytes() if value) if mask is not None else 0,
        "mask_sha256": sha256(mask.tobytes()) if mask is not None else None,
        "target_points": [[x, y] for x, y in sorted((target_points or red_points or []), key=lambda p: (p[1], p[0]))],
        "target_count": len(target_points if target_points is not None else red_points or []),
    })


def main() -> None:
    MASK_DIR.mkdir(parents=True, exist_ok=True)
    REQUEST_DIR.mkdir(parents=True, exist_ok=True)
    source_canvas = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    mask_canvas = Image.new("L", (CANVAS_SIZE, CANVAS_SIZE), 0)
    entries: list[dict[str, Any]] = []
    targets: list[tuple[str, int, tuple[int, int], Image.Image, list[tuple[int, int]]]] = []

    a1_target_specs = ((15, (128, 128)), (28, (0, 128)), (29, (0, 128)))
    for frame, origin in a1_target_specs:
        local_mask, box = mask_for_a1(frame)
        original_mask = Image.new("L", (256, 256), 0)
        original_mask.paste(local_mask.resize((box[2] - box[0], box[3] - box[1]), Image.Resampling.NEAREST), box[:2])
        mask_path = MASK_DIR / f"A1-dig-{frame:02}.png"
        original_mask.save(mask_path, optimize=False)
        selected = [(x, y) for y in range(256) for x in range(256) if original_mask.getpixel((x, y))]
        targets.append(("A1-dig", frame, origin, original_mask, selected))

    red_counts: dict[int, int] = {}
    for frame in range(24, 31):
        points = red_blood_points(load_frame(B3_SOURCE, frame))
        red_counts[frame] = len(points)
    red_frames = [frame for frame, count in red_counts.items() if count]
    if red_frames != [25, 26, 27, 28, 29]:
        raise ValueError(f"Ожидались красные частицы в B3 кадрах 25..29, обнаружено: {red_counts}")
    for frame in red_frames:
        b3_mask, crop_box, points = mask_for_b3(frame)
        mask_path = MASK_DIR / f"B3-death-{frame:02}.png"
        b3_mask.save(mask_path, optimize=False)
        targets.append(("B3-death", frame, (crop_box[0], crop_box[1]), b3_mask, points))

    # Первые восемь клеток — цели; последние восемь дают чистую форму рук и тела.
    layouts = [
        ("A1-dig", 15, (128, 128), False),
        ("A1-dig", 28, (0, 128), False),
        ("A1-dig", 29, (0, 128), False),
        ("B3-death", 25, (128, 96), False),
        ("B3-death", 26, (128, 96), False),
        ("B3-death", 27, (128, 96), False),
        ("B3-death", 28, (128, 96), False),
        ("B3-death", 29, (128, 96), False),
        ("A1-dig", 14, (128, 128), True),
        ("A1-dig", 27, (0, 128), True),
        ("A1-dig", 30, (0, 128), True),
        ("A1-dig", 31, (0, 128), True),
        ("B3-death", 30, (128, 96), True),
        ("B3-death", 31, (128, 96), True),
        ("B3-death", 32, (128, 96), True),
        ("B3-death", 24, (128, 96), True),
    ]
    target_by_key_frame = {(key, frame): (mask, points) for key, frame, _, mask, points in targets}
    for cell, (key, frame, origin, reference) in enumerate(layouts):
        directory = A1_SOURCE if key == "A1-dig" else B3_SOURCE
        image = load_frame(directory, frame)
        paste_cell(source_canvas, image, cell, origin)
        if reference:
            add_plan_entry(entries, key=key, frame=frame, cell=cell, crop_origin=origin, directory=directory, reference=True)
            continue
        mask, points = target_by_key_frame[(key, frame)]
        mask_origin = mask.crop((origin[0], origin[1], origin[0] + CELL_SIZE, origin[1] + CELL_SIZE))
        cx, cy = cell % GRID_SIDE * CELL_SIZE, cell // GRID_SIDE * CELL_SIZE
        mask_canvas.paste(mask_origin, (cx, cy))
        add_plan_entry(
            entries,
            key=key,
            frame=frame,
            cell=cell,
            crop_origin=origin,
            directory=directory,
            mask=mask,
            target_points=points if key == "A1-dig" else None,
            red_points=points if key == "B3-death" else None,
        )

    input_path = REQUEST_DIR / "input.png"
    mask_path = REQUEST_DIR / "mask.png"
    source_canvas.save(input_path, optimize=False)
    mask_canvas.save(mask_path, optimize=False)
    (REQUEST_DIR / "prompt.txt").write_text(PROMPT + "\n", encoding="utf-8", newline="\n")
    request = {
        "description": PROMPT,
        "inpainting_image": {"image": {"type": "base64", "base64": encode_png(source_canvas)}, "size": {"width": CANVAS_SIZE, "height": CANVAS_SIZE}},
        "mask_image": {"image": {"type": "base64", "base64": encode_png(mask_canvas)}, "size": {"width": CANVAS_SIZE, "height": CANVAS_SIZE}},
        "no_background": True,
        "crop_to_mask": False,
        "seed": 612064,
    }
    request_path = REQUEST_DIR / "request.json"
    request_path.write_text(json.dumps(request, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8", newline="\n")
    plan = {
        "base_commit": "a1bc20c3f050fef062bde1bd8c5beb8ef9b35f71",
        "provider_key": "A1-dig-cleanup",
        "endpoint": "inpaint-v3",
        "targets": ["A1-dig:15", "A1-dig:28", "A1-dig:29", "B3-death:25", "B3-death:26", "B3-death:27", "B3-death:28", "B3-death:29"],
        "target_frames": {
            "A1-dig": [15, 28, 29],
            "B3-death": [25, 26, 27, 28, 29],
        },
        "red_detection_counts_by_frame_24_30": {str(key): value for key, value in red_counts.items()},
        "canvas": [CANVAS_SIZE, CANVAS_SIZE],
        "cell_size": CELL_SIZE,
        "grid": [GRID_SIDE, GRID_SIDE],
        "mask_dilation_px": {"A1-dig": 1, "B3-death": {"25-28": 2, "29": 1}},
        "request_sha256": sha256(request_path.read_bytes()),
        "input_sha256": sha256(input_path.read_bytes()),
        "mask_canvas_sha256": sha256(mask_path.read_bytes()),
        "frames": entries,
    }
    (R / "a1-dig-cleanup-plan.json").write_text(json.dumps(plan, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(
        "Prepared A1 dirt frames 15/28/29 and B3 blood frames 25..29; "
        f"red pixels={sum(red_counts.values())}, mask pixels={sum(entry['mask_pixels'] for entry in entries)}"
    )


if __name__ == "__main__":
    main()
