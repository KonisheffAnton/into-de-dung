"""Подготавливает ограниченные маски закрытия глаз для C1-death."""

from __future__ import annotations

import base64
import colorsys
import hashlib
import json
from pathlib import Path
from typing import Any

from PIL import Image, ImageChops, ImageDraw

R = Path(__file__).resolve().parent
SOURCE = R / "before" / "C1-death" / "frames"
MASK_DIR = R / "c1-eye-masks"
REQUEST_DIR = R / "pixellab" / "C1-eyes"
FRAME_SIZE = 256
CANVAS_SIZE = 512
CELL_SIZE = 64
PATCH_FRAMES = range(1, 22)
REFERENCE_FRAME = 22
REFERENCE_CROP = (42, 169, 106, 233)
PROMPT = (
    "In the white masked pixels only, replace the yellow glowing open eyes with "
    "natural closed grey eyelids and a thin dark crease. No yellow glow, no pupils. "
    "Match the closed eyelids in the identical face references across the entire top row. "
    "Preserve the exact skull, brow, nose, mouth, skin, outline, pixel style, lighting, "
    "and every unmasked pixel. Do not add or remove any other detail."
)


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def load_rgba(index: int) -> Image.Image:
    path = SOURCE / f"{index:02}.png"
    if not path.is_file():
        raise FileNotFoundError(path)
    with Image.open(path) as image:
        if image.size != (FRAME_SIZE, FRAME_SIZE):
            raise ValueError(f"Кадр {index} имеет неверный размер {image.size}")
        return image.convert("RGBA")


def yellow_pixels(image: Image.Image) -> list[tuple[int, int]]:
    pixels = image.load()
    found: list[tuple[int, int]] = []
    for y in range(40, 226):
        for x in range(20, 171):
            red, green, blue, alpha = pixels[x, y]
            if alpha <= 240 or green <= 165:
                continue
            hue, saturation, value = colorsys.rgb_to_hsv(red / 255, green / 255, blue / 255)
            # Порог повторяет замер в целевом диапазоне лица и отсеивает золотистую кожу.
            if 0.105 <= hue <= 0.20 and saturation > 0.40 and value > 0.70:
                found.append((x, y))
    return found


def components(points: set[tuple[int, int]]) -> list[set[tuple[int, int]]]:
    remaining = set(points)
    result: list[set[tuple[int, int]]] = []
    while remaining:
        seed = remaining.pop()
        group = {seed}
        stack = [seed]
        while stack:
            x, y = stack.pop()
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    neighbor = (x + dx, y + dy)
                    if neighbor in remaining:
                        remaining.remove(neighbor)
                        group.add(neighbor)
                        stack.append(neighbor)
        result.append(group)
    return sorted(result, key=lambda group: (min(x for x, _ in group), min(y for _, y in group)))


def encode_png(image: Image.Image) -> str:
    from io import BytesIO

    stream = BytesIO()
    image.save(stream, format="PNG", optimize=False)
    return "data:image/png;base64," + base64.b64encode(stream.getvalue()).decode("ascii")


def main() -> None:
    MASK_DIR.mkdir(parents=True, exist_ok=True)
    REQUEST_DIR.mkdir(parents=True, exist_ok=True)
    canvas = Image.new("RGBA", (CANVAS_SIZE, CANVAS_SIZE), (0, 0, 0, 0))
    mask_canvas = Image.new("L", (CANVAS_SIZE, CANVAS_SIZE), 0)
    plan_frames: list[dict[str, Any]] = []

    reference = load_rgba(REFERENCE_FRAME).crop(REFERENCE_CROP)
    if reference.size != (CELL_SIZE, CELL_SIZE):
        raise AssertionError("Закрытая reference-зона должна быть ровно 64x64")
    for column in range(8):
        canvas.paste(reference, (column * CELL_SIZE, 0))

    for frame_index in PATCH_FRAMES:
        image = load_rgba(frame_index)
        points = yellow_pixels(image)
        groups = components(set(points))
        if not groups:
            raise ValueError(f"Кадр {frame_index}: не найдены целевые желтые пиксели глаз")
        all_x = [x for x, _ in points]
        all_y = [y for _, y in points]
        crop_x = max(0, min(FRAME_SIZE - CELL_SIZE, min(all_x) - 16))
        crop_y = max(0, min(FRAME_SIZE - CELL_SIZE, min(all_y) - 16))
        cell_index = frame_index + 7
        column, row = cell_index % 8, cell_index // 8
        cell_x, cell_y = column * CELL_SIZE, row * CELL_SIZE
        canvas.paste(image.crop((crop_x, crop_y, crop_x + CELL_SIZE, crop_y + CELL_SIZE)), (cell_x, cell_y))

        frame_mask = Image.new("L", (FRAME_SIZE, FRAME_SIZE), 0)
        draw = ImageDraw.Draw(frame_mask)
        for group in groups:
            # Компоненты расширяются раздельно, чтобы не замкнуть маску полосой между глазами.
            for x, y in group:
                draw.rectangle((x - 2, y - 2, x + 2, y + 2), fill=255)
        alpha = image.getchannel("A")
        frame_mask = ImageChops.multiply(frame_mask, alpha.point(lambda value: 255 if value >= 240 else 0))
        mask_path = MASK_DIR / f"{frame_index:02}.png"
        frame_mask.save(mask_path, optimize=False)
        cropped_mask = frame_mask.crop((crop_x, crop_y, crop_x + CELL_SIZE, crop_y + CELL_SIZE))
        mask_canvas.paste(cropped_mask, (cell_x, cell_y))
        selected = [(x, y) for y in range(FRAME_SIZE) for x in range(FRAME_SIZE) if frame_mask.getpixel((x, y))]
        plan_frames.append({
            "frame": frame_index,
            "grid_cell": [column, row],
            "source_sha256": sha256((SOURCE / f"{frame_index:02}.png").read_bytes()),
            "yellow_pixels": len(points),
            "yellow_bbox": [min(all_x), min(all_y), max(all_x), max(all_y)],
            "yellow_points": [[x, y] for x, y in sorted(points, key=lambda p: (p[1], p[0]))],
            "components": [len(group) for group in groups],
            "crop_origin": [crop_x, crop_y],
            "mask_pixels": len(selected),
            "mask_bbox": [min(x for x, _ in selected), min(y for _, y in selected), max(x for x, _ in selected), max(y for _, y in selected)],
            "mask_sha256": sha256(mask_path.read_bytes()),
        })

    canvas.save(REQUEST_DIR / "input.png", optimize=False)
    mask_canvas.save(REQUEST_DIR / "mask.png", optimize=False)
    (REQUEST_DIR / "prompt.txt").write_text(PROMPT + "\n", encoding="utf-8", newline="\n")
    request = {
        "description": PROMPT,
        "inpainting_image": {"image": {"type": "base64", "base64": encode_png(canvas)}, "size": {"width": CANVAS_SIZE, "height": CANVAS_SIZE}},
        "mask_image": {"image": {"type": "base64", "base64": encode_png(mask_canvas)}, "size": {"width": CANVAS_SIZE, "height": CANVAS_SIZE}},
        "no_background": True,
        "crop_to_mask": False,
        "seed": 612063,
    }
    (REQUEST_DIR / "request.json").write_text(json.dumps(request, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8", newline="\n")
    plan = {
        "base_commit": "a1bc20c3f050fef062bde1bd8c5beb8ef9b35f71",
        "source": "before/C1-death/frames",
        "reference_frame": REFERENCE_FRAME,
        "reference_crop_xyxy": list(REFERENCE_CROP),
        "patched_frames": list(PATCH_FRAMES),
        "preserved_frames": [0, *range(22, 33)],
        "canvas": [CANVAS_SIZE, CANVAS_SIZE],
        "cell_size": CELL_SIZE,
        "mask_dilation_px": 2,
        "request_sha256": sha256((REQUEST_DIR / "request.json").read_bytes()),
        "input_sha256": sha256((REQUEST_DIR / "input.png").read_bytes()),
        "mask_canvas_sha256": sha256((REQUEST_DIR / "mask.png").read_bytes()),
        "frames": plan_frames,
    }
    (R / "c1-eye-plan.json").write_text(json.dumps(plan, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(f"Prepared {len(plan_frames)} frames; yellow {sum(f['yellow_pixels'] for f in plan_frames)}, mask {sum(f['mask_pixels'] for f in plan_frames)} px")


if __name__ == "__main__":
    main()
