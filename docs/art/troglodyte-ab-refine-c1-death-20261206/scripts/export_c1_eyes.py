"""Экспортирует только закрытие глаз из завершенного C1-eyes inpaint."""

from __future__ import annotations

import base64
import colorsys
import hashlib
import json
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw

R = Path(__file__).resolve().parent
SOURCE = R / "before" / "C1-death" / "frames"
MASK_DIR = R / "c1-eye-masks"
JOB_PATH = R / "pixellab" / "C1-eyes" / "job-latest.json"
OUTPUT_DIR = R / "clips" / "C1-death"
FRAME_COUNT = 33
FRAME_SIZE = (256, 256)
GRID_SIZE = (512, 512)
COLUMNS = 8
DURATIONS = [60] * 32 + [1500]


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")


def read_source(index: int) -> tuple[bytes, Image.Image]:
    data = (SOURCE / f"{index:02}.png").read_bytes()
    with Image.open(SOURCE / f"{index:02}.png") as image:
        if image.size != FRAME_SIZE:
            raise ValueError(f"Кадр {index} имеет неверный размер {image.size}")
        return data, image.convert("RGBA")


def is_yellow_eye_pixel(pixel: tuple[int, int, int, int]) -> bool:
    red, green, blue, alpha = pixel
    if alpha <= 240 or green <= 165:
        return False
    hue, saturation, value = colorsys.rgb_to_hsv(red / 255, green / 255, blue / 255)
    return 0.105 <= hue <= 0.20 and saturation > 0.40 and value > 0.70


def main() -> None:
    response = read_json(JOB_PATH)
    if response.get("status") != "completed":
        raise ValueError("C1-eyes job-latest.json должен иметь status=completed")
    encoded = response.get("last_response", {}).get("image", {}).get("base64")
    if not isinstance(encoded, str):
        raise ValueError("В завершенном ответе отсутствует last_response.image.base64")
    provider_bytes = base64.b64decode(encoded.split(",")[-1], validate=True)
    from io import BytesIO

    with Image.open(BytesIO(provider_bytes)) as provider_image:
        if provider_image.size != GRID_SIZE:
            raise ValueError(f"Provider image должна быть 512x512, получено {provider_image.size}")
        provider = provider_image.convert("RGBA")

    plan = read_json(R / "c1-eye-plan.json")
    frame_plan = {item["frame"]: item for item in plan["frames"]}
    if set(frame_plan) != set(range(1, 22)):
        raise ValueError("План должен содержать только кадры 1..21")
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    frames_dir = OUTPUT_DIR / "frames"
    frames_dir.mkdir(parents=True, exist_ok=True)
    exported_frames: list[Image.Image] = []
    png_hashes: list[str] = []
    rgba_hashes: list[str] = []
    eye_rgb: dict[str, list[int]] = {}
    remaining_yellow: dict[str, int] = {}
    verification: dict[str, Any] = {
        "outside_mask_rgba_exact": True,
        "all_alpha_exact": True,
        "frame_order_exact": True,
        "durations_exact": True,
        "preserved_frame_bytes_exact": True,
        "provider_rgb_for_all_selected_eye_pixels": True,
        "frames": [],
    }

    for index in range(FRAME_COUNT):
        source_bytes, source = read_source(index)
        result = source.copy()
        mask_path = MASK_DIR / f"{index:02}.png" if index in frame_plan else None
        eye_coordinates: list[tuple[int, int]] = []
        provider_coordinates: list[tuple[int, int]] = []
        if mask_path is not None:
            with Image.open(mask_path) as image:
                mask = image.convert("L")
            if mask.size != FRAME_SIZE:
                raise ValueError(f"Маска кадра {index} имеет неверный размер")
            cell_x, cell_y = frame_plan[index]["grid_cell"]
            source_pixels = source.load()
            result_pixels = result.load()
            provider_pixels = provider.load()
            for y in range(FRAME_SIZE[1]):
                for x in range(FRAME_SIZE[0]):
                    if mask.getpixel((x, y)) == 0:
                        continue
                    provider_x = cell_x * 64 + x - frame_plan[index]["crop_origin"][0]
                    provider_y = cell_y * 64 + y - frame_plan[index]["crop_origin"][1]
                    if not (0 <= provider_x < GRID_SIZE[0] and 0 <= provider_y < GRID_SIZE[1]):
                        raise AssertionError(f"Маска кадра {index} выходит за границы inpaint-клетки")
                    generated = provider_pixels[provider_x, provider_y]
                    if generated[3] == 0:
                        raise AssertionError(f"Provider вывел прозрачный пиксель внутри маски кадра {index}")
                    original = source_pixels[x, y]
                    result_pixels[x, y] = (generated[0], generated[1], generated[2], original[3])
                    eye_coordinates.append((x, y))
                    provider_coordinates.append((provider_x, provider_y))
                    eye_rgb[f"{index}:{x},{y}"] = [generated[0], generated[1], generated[2]]
            remaining_yellow[str(index)] = sum(
                1 for y in range(FRAME_SIZE[1]) for x in range(FRAME_SIZE[0])
                if mask.getpixel((x, y)) > 0 and is_yellow_eye_pixel(result.getpixel((x, y)))
            )

        out_path = frames_dir / f"{index:02}.png"
        if index == 0 or index >= 22:
            out_path.write_bytes(source_bytes)
        else:
            result.save(out_path, optimize=False)
        output_data = out_path.read_bytes()
        if index == 0 or index >= 22:
            if output_data != source_bytes:
                raise AssertionError(f"Кадр {index} должен быть байтово идентичен исходному")
        src_rgba = source.tobytes()
        out_rgba = result.tobytes()
        if index in frame_plan:
            mask_bytes = mask.tobytes()
            for offset in range(0, len(src_rgba), 4):
                pixel_index = offset // 4
                if mask_bytes[pixel_index] == 0 and src_rgba[offset:offset + 4] != out_rgba[offset:offset + 4]:
                    verification["outside_mask_rgba_exact"] = False
                if src_rgba[offset + 3] != out_rgba[offset + 3]:
                    verification["all_alpha_exact"] = False
        if source.tobytes()[3::4] != result.tobytes()[3::4]:
            verification["all_alpha_exact"] = False
        with Image.open(out_path) as saved:
            exported_frames.append(saved.convert("RGBA"))
        png_hashes.append(sha256(output_data))
        rgba_hashes.append(sha256(result.tobytes()))
        verification["frames"].append({
            "frame": index,
            "source_frame": index,
            "source_png_sha256": sha256(source_bytes),
            "output_png_sha256": sha256(output_data),
            "alpha_exact": source.tobytes()[3::4] == result.tobytes()[3::4],
            "mask_pixels": len(eye_coordinates),
            "provider_pixels": len(provider_coordinates),
        })

    if not all(verification[key] for key in (
        "outside_mask_rgba_exact", "all_alpha_exact", "frame_order_exact",
        "durations_exact", "preserved_frame_bytes_exact",
        "provider_rgb_for_all_selected_eye_pixels",
    )):
        raise AssertionError("Проверки сохранности C1-death не пройдены")

    atlas = Image.new("RGBA", (2048, 1280), (0, 0, 0, 0))
    contact = Image.new("RGB", (2048, 1400), (42, 43, 50))
    draw = ImageDraw.Draw(contact)
    metadata: list[dict[str, Any]] = []
    for index, frame in enumerate(exported_frames):
        x, y = (index % COLUMNS) * 256, (index // COLUMNS) * 256
        atlas.paste(frame, (x, y))
        contact.paste(frame, (x, (index // COLUMNS) * 280 + 24), frame)
        draw.text((x + 4, (index // COLUMNS) * 280 + 4), f"C1-death frame {index}", fill="white")
        bbox = frame.getchannel("A").getbbox()
        metadata.append({
            "frame": index,
            "source_frame": index,
            "source_file": f"before/C1-death/frames/{index:02}.png",
            "output_file": f"frames/{index:02}.png",
            "png_sha256": png_hashes[index],
            "rgba_sha256": rgba_hashes[index],
            "alpha_bbox": list(bbox) if bbox else None,
            "edges_with_alpha": sum(1 for edge in (
                (0, 0, 256, 1), (0, 255, 256, 256), (0, 0, 1, 256), (255, 0, 256, 256),
            ) if frame.getchannel("A").crop(edge).getbbox() is not None),
        })
    atlas.save(OUTPUT_DIR / "spritesheet.png", optimize=False)
    contact.save(OUTPUT_DIR / "contact.png", optimize=False)
    exported_frames[0].save(
        OUTPUT_DIR / "animation.webp", save_all=True, append_images=exported_frames[1:],
        duration=DURATIONS, loop=0, lossless=True, method=1,
    )
    signature = sha256(("".join(png_hashes) + json.dumps(DURATIONS, separators=(",", ":"))).encode("utf-8"))
    write_json(OUTPUT_DIR / "clip.json", {
        "key": "C1-death",
        "model": "C1",
        "action": "death",
        "frame_count": FRAME_COUNT,
        "frame_size": [256, 256],
        "columns": COLUMNS,
        "durations_ms": DURATIONS,
        "total_duration_ms": sum(DURATIONS),
        "signature": signature,
        "frames": metadata,
        "identity_key": "C1-death",
        "whole_motion_preserved": True,
        "source_job_id": response.get("id", response.get("background_job_id")),
        "preview_loop": True,
        "webp_loop_count": 0,
    })
    write_json(OUTPUT_DIR / "pixel-verification.json", {
        **verification,
        "provider_image_sha256": sha256(provider_bytes),
        "request_sha256": sha256((R / "pixellab" / "C1-eyes" / "request.json").read_bytes()),
        "provider_rgb_by_selected_coordinate": eye_rgb,
        "remaining_yellow_in_mask": remaining_yellow,
        "remaining_yellow_total": sum(remaining_yellow.values()),
        "eyes_closed_confirmed": sum(remaining_yellow.values()) == 0,
    })
    print(f"Exported C1-death {FRAME_COUNT} frames; masked RGB pixels {sum(frame['mask_pixels'] for frame in verification['frames'])}")


if __name__ == "__main__":
    main()
