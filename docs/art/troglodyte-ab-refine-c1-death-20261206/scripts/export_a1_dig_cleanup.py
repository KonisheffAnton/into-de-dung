"""Экспортирует совместный A1-dig/B3-death inpaint по точечным маскам."""

from __future__ import annotations

import base64
import hashlib
import json
from io import BytesIO
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw

R = Path(__file__).resolve().parent
REQUEST_DIR = R / "pixellab" / "A1-dig-cleanup"
PLAN_PATH = R / "a1-dig-cleanup-plan.json"
FRAME_SIZE = (256, 256)
GRID_SIZE = (512, 512)
ATLAS_SIZE = (2048, 1280)
CONTACT_SIZE = (2048, 1400)
COLUMNS = 8


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")


def read_source_clip(key: str) -> tuple[Path, dict[str, Any]]:
    directory = R / "clips" / key
    metadata = read_json(directory / "clip.json")
    if metadata.get("frame_count") != 33 or len(metadata.get("durations_ms", [])) != 33:
        raise ValueError(f"{key}: clip.json должен содержать 33 кадра и 33 длительности")
    return directory, metadata


def red_blood_pixel(pixel: tuple[int, int, int, int]) -> bool:
    red, green, blue, alpha = pixel
    maximum = max(red, green, blue)
    saturation = (maximum - min(red, green, blue)) / maximum if maximum else 0.0
    return alpha > 0 and red > 200 and green < 60 and blue < 60 and saturation > 0.8


def foreign_brown_pixel(pixel: tuple[int, int, int, int]) -> bool:
    red, green, blue, alpha = pixel
    return alpha > 0 and red > 75 and red > green * 1.2 and green > blue * 1.15 and blue < 130


def bbox_for_points(points: list[tuple[int, int]], padding: int = 0) -> tuple[int, int, int, int]:
    return (
        max(0, min(x for x, _ in points) - padding),
        max(0, min(y for _, y in points) - padding),
        min(256, max(x for x, _ in points) + padding + 1),
        min(256, max(y for _, y in points) + padding + 1),
    )


def main() -> None:
    response = read_json(REQUEST_DIR / "job-latest.json")
    if response.get("status") != "completed":
        raise ValueError("A1-dig-cleanup provider job должен иметь status=completed")
    encoded = response.get("last_response", {}).get("image", {}).get("base64")
    if not isinstance(encoded, str):
        raise ValueError("В job-latest.json отсутствует last_response.image.base64")
    provider_bytes = base64.b64decode(encoded.split(",")[-1], validate=True)
    with Image.open(BytesIO(provider_bytes)) as provider_image:
        if provider_image.size != GRID_SIZE:
            raise ValueError(f"Ожидался результат 512x512, получено {provider_image.size}")
        provider = provider_image.convert("RGBA")

    plan = read_json(PLAN_PATH)
    if sha256((REQUEST_DIR / "request.json").read_bytes()) != plan["request_sha256"]:
        raise AssertionError("request.json не совпадает с запросом из cleanup plan")
    target_entries = {(entry["key"], entry["frame"]): entry for entry in plan["frames"] if not entry["reference_only"]}
    expected_targets = {
        ("A1-dig", frame) for frame in (15, 28, 29)
    } | {
        ("B3-death", frame) for frame in (25, 26, 27, 28, 29)
    }
    if set(target_entries) != expected_targets:
        raise ValueError("Cleanup plan содержит неожиданный набор целевых кадров")

    clip_checks: dict[str, Any] = {}
    for key in ("A1-dig", "B3-death"):
        source_dir, source_meta = read_source_clip(key)
        durations = source_meta["durations_ms"]
        if not isinstance(durations, list) or len(durations) != 33 or any(not isinstance(d, int) or d <= 0 for d in durations):
            raise ValueError(f"{key}: некорректные длительности")
        destination = R / "refined" / key
        frames_dir = destination / "frames"
        frames_dir.mkdir(parents=True, exist_ok=True)
        atlas = Image.new("RGBA", ATLAS_SIZE, (0, 0, 0, 0))
        contact = Image.new("RGB", CONTACT_SIZE, (42, 43, 50))
        draw = ImageDraw.Draw(contact)
        output_frames: list[Image.Image] = []
        png_hashes: list[str] = []
        rgba_hashes: list[str] = []
        verification: dict[str, Any] = {
            "outside_mask_rgba_exact": True,
            "non_target_frame_bytes_exact": True,
            "source_alpha_outside_mask_exact": True,
            "provider_pixels_used_at_every_mask_pixel": True,
            "frames": [],
        }
        leftovers: dict[str, dict[str, Any]] = {}

        for frame_index in range(33):
            source_path = source_dir / "frames" / f"{frame_index:02}.png"
            source_bytes = source_path.read_bytes()
            with Image.open(source_path) as source_image:
                if source_image.size != FRAME_SIZE:
                    raise ValueError(f"{key} кадр {frame_index}: размер должен быть 256x256")
                original = source_image.convert("RGBA")
            result = original.copy()
            target = target_entries.get((key, frame_index))
            mask: Image.Image | None = None
            coords: list[tuple[int, int]] = []
            if target is not None:
                if sha256(source_bytes) != target["source_sha256"]:
                    raise AssertionError(f"{key} кадр {frame_index}: source изменился после подготовки маски")
                mask_path = R / "a1-dig-cleanup-masks" / f"{key}-{frame_index:02}.png"
                with Image.open(mask_path) as source_mask:
                    mask = source_mask.convert("L")
                if mask.size != FRAME_SIZE:
                    raise ValueError(f"{key} кадр {frame_index}: маска должна иметь размер 256x256")
                cell_x, cell_y = target["cell"]
                crop_x, crop_y = target["crop_origin"]
                provider_pixels = provider.load()
                output_pixels = result.load()
                for y in range(FRAME_SIZE[1]):
                    for x in range(FRAME_SIZE[0]):
                        if mask.getpixel((x, y)) == 0:
                            continue
                        provider_x = cell_x * 128 + x - crop_x
                        provider_y = cell_y * 128 + y - crop_y
                        if not (cell_x * 128 <= provider_x < (cell_x + 1) * 128 and cell_y * 128 <= provider_y < (cell_y + 1) * 128):
                            raise AssertionError(f"{key} кадр {frame_index}: маска выходит за пределы request-cell")
                        # Внутри узкой маски используем RGBA провайдера целиком, чтобы можно было убрать пиксели в прозрачность.
                        output_pixels[x, y] = provider_pixels[provider_x, provider_y]
                        coords.append((x, y))

                source_rgba = original.tobytes()
                result_rgba = result.tobytes()
                mask_bytes = mask.tobytes()
                for offset in range(0, len(source_rgba), 4):
                    if mask_bytes[offset // 4] == 0:
                        if source_rgba[offset:offset + 4] != result_rgba[offset:offset + 4]:
                            verification["outside_mask_rgba_exact"] = False
                        if source_rgba[offset + 3] != result_rgba[offset + 3]:
                            verification["source_alpha_outside_mask_exact"] = False

                detection_points = [tuple(point) for point in target["target_points"]]
                if key == "A1-dig":
                    roi = bbox_for_points(detection_points, padding=4)
                    leftover_points = [
                        (x, y) for y in range(roi[1], roi[3]) for x in range(roi[0], roi[2])
                        if foreign_brown_pixel(result.getpixel((x, y)))
                    ]
                else:
                    roi = bbox_for_points(detection_points, padding=3)
                    leftover_points = [
                        (x, y) for y in range(roi[1], roi[3]) for x in range(roi[0], roi[2])
                        if red_blood_pixel(result.getpixel((x, y)))
                    ]
                leftovers[str(frame_index)] = {
                    "roi_xyxy": list(roi),
                    "remaining_foreign_pixels": len(leftover_points),
                    "remaining_points": [[x, y] for x, y in leftover_points],
                }
            else:
                if result.tobytes() != original.tobytes():
                    raise AssertionError(f"{key} кадр {frame_index}: неожиданные изменения в исходном кадре")

            output_path = frames_dir / f"{frame_index:02}.png"
            if target is None:
                output_path.write_bytes(source_bytes)
                if output_path.read_bytes() != source_bytes:
                    verification["non_target_frame_bytes_exact"] = False
            else:
                result.save(output_path, optimize=False)
            saved_bytes = output_path.read_bytes()
            with Image.open(output_path) as saved_image:
                saved = saved_image.convert("RGBA")
            output_frames.append(saved)
            png_hashes.append(sha256(saved_bytes))
            rgba_hashes.append(sha256(saved.tobytes()))
            verification["frames"].append({
                "frame": frame_index,
                "source_frame": frame_index,
                "source_png_sha256": sha256(source_bytes),
                "output_png_sha256": sha256(saved_bytes),
                "mask_pixels": len(coords),
                "alpha_bbox": list(saved.getchannel("A").getbbox()) if saved.getchannel("A").getbbox() else None,
            })

        if not all(verification[field] for field in (
            "outside_mask_rgba_exact", "non_target_frame_bytes_exact",
            "source_alpha_outside_mask_exact", "provider_pixels_used_at_every_mask_pixel",
        )):
            raise AssertionError(f"{key}: pixel-level export verification failed")

        frame_metadata: list[dict[str, Any]] = []
        for frame_index, frame in enumerate(output_frames):
            x, y = (frame_index % COLUMNS) * 256, (frame_index // COLUMNS) * 256
            atlas.paste(frame, (x, y))
            contact.paste(frame, (x, (frame_index // COLUMNS) * 280 + 24), frame)
            draw.text((x + 4, (frame_index // COLUMNS) * 280 + 4), f"{key} frame {frame_index}", fill="white")
            bbox = frame.getchannel("A").getbbox()
            frame_metadata.append({
                "frame": frame_index,
                "source_frame": frame_index,
                "source_file": f"clips/{key}/frames/{frame_index:02}.png",
                "output_file": f"frames/{frame_index:02}.png",
                "png_sha256": png_hashes[frame_index],
                "rgba_sha256": rgba_hashes[frame_index],
                "alpha_bbox": list(bbox) if bbox else None,
                "edges_with_alpha": sum(1 for edge in (
                    (0, 0, 256, 1), (0, 255, 256, 256), (0, 0, 1, 256), (255, 0, 256, 256),
                ) if frame.getchannel("A").crop(edge).getbbox() is not None),
            })

        atlas.save(destination / "spritesheet.png", optimize=False)
        contact.save(destination / "contact.png", optimize=False)
        output_frames[0].save(
            destination / "animation.webp", save_all=True, append_images=output_frames[1:],
            duration=durations, loop=0, lossless=True, method=1,
        )
        signature = sha256(("".join(png_hashes) + json.dumps(durations, separators=(",", ":"))).encode("utf-8"))
        clip_json = {
            "key": key,
            "model": source_meta.get("model"),
            "action": source_meta.get("action"),
            "frame_count": 33,
            "frame_size": [256, 256],
            "columns": COLUMNS,
            "durations_ms": durations,
            "total_duration_ms": sum(durations),
            "signature": signature,
            "frames": frame_metadata,
            "identity_key": key,
            "whole_motion_preserved": True,
            "cleanup_source_clip_json_sha256": sha256((source_dir / "clip.json").read_bytes()),
            "cleanup_request_sha256": sha256((REQUEST_DIR / "request.json").read_bytes()),
            "cleanup_provider_image_sha256": sha256(provider_bytes),
            "cleanup_provider_job_id": response.get("id", response.get("background_job_id")),
            "preview_loop": True,
            "webp_loop_count": 0,
        }
        write_json(destination / "clip.json", clip_json)
        target_frames = {str(frame): details for (target_key, frame), details in target_entries.items() if target_key == key}
        clip_checks[key] = {
            **verification,
            "targets": target_frames,
            "remaining_foreign_pixel_summary": {
                "remaining_total": sum(item["remaining_foreign_pixels"] for item in leftovers.values()),
                "by_frame": leftovers,
                "foreign_material_removed_in_checked_rois": sum(item["remaining_foreign_pixels"] for item in leftovers.values()) == 0,
            },
            "provider_image_sha256": sha256(provider_bytes),
            "request_sha256": sha256((REQUEST_DIR / "request.json").read_bytes()),
        }
        write_json(destination / "pixel-verification.json", {
            "provider_key": "A1-dig-cleanup",
            "provider_job_id": response.get("id", response.get("background_job_id")),
            "provider_image_sha256": sha256(provider_bytes),
            "clip": clip_checks[key],
        })

    print("Exported A1-dig and B3-death 33-frame clips; see each refined clip's pixel-verification.json for residual checks.")


if __name__ == "__main__":
    main()
