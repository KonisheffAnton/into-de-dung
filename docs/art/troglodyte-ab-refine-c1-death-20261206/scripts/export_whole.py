"""Экспортирует целиком кадры каждого завершённого PixelLab animation job."""

import base64
from io import BytesIO
import hashlib
import json
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw

R = Path(__file__).resolve().parent
EXPECTED_KEYS = {'A1-idle','A1-death','A1-dig','B3-idle','B3-death','B3-dig'}
FRAME_COUNT = 33
FRAME_SIZE = (256, 256)
COLUMNS = 8


def read_json(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def rgba_bytes(path: Path) -> bytes:
    with Image.open(path) as image:
        return image.convert("RGBA").tobytes()


def alpha_edges(image: Image.Image) -> int:
    alpha = image.getchannel("A")
    edges = (
        (0, 0, FRAME_SIZE[0], 1),
        (0, FRAME_SIZE[1] - 1, FRAME_SIZE[0], FRAME_SIZE[1]),
        (0, 0, 1, FRAME_SIZE[1]),
        (FRAME_SIZE[0] - 1, 0, FRAME_SIZE[0], FRAME_SIZE[1]),
    )
    return sum(1 for box in edges if alpha.crop(box).getbbox() is not None)


def remove_detached_specks(data: bytes, key: str, index: int) -> tuple[bytes, dict]:
    # Убираем только отделённый мусор прозрачности; основной рисунок и поза точны.
    selected_frames = {"A1-death": [25, 26, 29, 30, 31], "A1-dig": [5, 6, 7, 8, 16, 17, 18, 29, 30, 31], "B3-idle": list(range(1, 31))}
    if index not in selected_frames.get(key, []):
        return data, {"frame": index, "removed_alpha_pixels": 0}
    image = Image.open(BytesIO(data)).convert("RGBA")
    original = image.tobytes()
    pixels = image.load()
    remaining = {(x, y) for y in range(256) for x in range(256) if pixels[x, y][3]}
    islands = []
    while remaining:
        start = remaining.pop(); queue = [start]; component = [start]
        while queue:
            x, y = queue.pop()
            for dx in [-1, 0, 1]:
                for dy in [-1, 0, 1]:
                    q = (x + dx, y + dy)
                    if q in remaining:
                        remaining.remove(q); queue.append(q); component.append(q)
        if len(component) <= (160 if key == "A1-dig" else 16):
            islands.append(component)
    selected = {point for island in islands for point in island}
    for x, y in selected:
        red, green, blue, alpha = pixels[x, y]
        pixels[x, y] = (red, green, blue, 0)
    result = image.tobytes()
    for pixel in range(256 * 256):
        offset = pixel * 4
        assert original[offset:offset+3] == result[offset:offset+3]
        if (pixel % 256, pixel // 256) not in selected:
            assert original[offset:offset+4] == result[offset:offset+4]
    output = BytesIO(); image.save(output, format="PNG")
    return output.getvalue(), {"frame": index, "removed_alpha_pixels": len(selected),
        "island_sizes": [len(c) for c in islands], "all_rgb_exact": True,
        "outside_selected_alpha_exact": True, "source_png_sha256": sha256(data)}


def main() -> None:
    jobs = [j for j in read_json(R / "jobs.json") if j["endpoint"] == "animate-pixminimax"]
    if len(jobs) != 6 or {job.get("key") for job in jobs} != EXPECTED_KEYS:
        raise ValueError("jobs.json должен содержать ровно шесть ожидаемых ключей")

    completed_jobs = 0
    exported: list[str] = []
    batches: list[dict[str, Any]] = []
    for job in jobs:
        key = job["key"]
        job_dir = R / "pixellab" / job.get("provider_key", key)
        response_path = job_dir / "job-latest.json"
        if not response_path.exists():
            continue
        response = read_json(response_path)
        if response.get("status") != "completed":
            continue

        completed_jobs += 1
        images = response.get("last_response", {}).get("images", [])
        if len(images) != FRAME_COUNT:
            raise ValueError(f"{key}: ожидалось {FRAME_COUNT} изображений, получено {len(images)}")
        durations = job.get("durations_ms")
        if not isinstance(durations, list) or len(durations) != FRAME_COUNT or any(
            not isinstance(value, int) or value <= 0 for value in durations
        ):
            raise ValueError(f"{key}: durations_ms должен содержать {FRAME_COUNT} положительных целых чисел")

        raw_dir = job_dir / "raw"
        raw_dir.mkdir(parents=True, exist_ok=True)
        raw_bytes: list[bytes] = []
        raw_paths: list[Path] = []
        png_hashes: list[str] = []
        rgba_hashes: list[str] = []
        cleanup_records = []
        for index, image_info in enumerate(images):
            encoded = image_info.get("base64")
            if not isinstance(encoded, str):
                raise ValueError(f"{key}: у кадра {index} отсутствует base64 PNG")
            data = base64.b64decode(encoded.split(",")[-1], validate=True)
            path = raw_dir / f"{index:02}.png"
            path.write_bytes(data)
            data, cleanup = remove_detached_specks(data, key, index)
            cleanup_records.append(cleanup)
            with Image.open(BytesIO(data)) as image:
                if image.format != "PNG" or image.size != FRAME_SIZE:
                    raise ValueError(f"{key}: кадр {index} должен быть PNG размером 256x256")
                rgba = image.convert("RGBA")
                rgba_data = rgba.tobytes()
            raw_bytes.append(data)
            raw_paths.append(path)
            png_hashes.append(sha256(data))
            rgba_hashes.append(sha256(rgba_data))

        signature_payload = "".join(png_hashes) + json.dumps(durations, separators=(",", ":"))
        signature = sha256(signature_payload.encode("utf-8"))
        dest = R / "clips" / key
        clip_path = dest / "clip.json"
        old_clip = read_json(clip_path) if clip_path.exists() else {}
        expected_outputs = [
            dest / "spritesheet.png", dest / "contact.png", dest / "animation.webp",
            *(dest / "frames" / f"{index:02}.png" for index in range(FRAME_COUNT)),
        ]
        if old_clip.get("signature") == signature and all(path.exists() for path in expected_outputs):
            exported.append(key)
        else:
            dest.mkdir(parents=True, exist_ok=True)
            frames_dir = dest / "frames"
            frames_dir.mkdir(parents=True, exist_ok=True)
            atlas = Image.new("RGBA", (COLUMNS * FRAME_SIZE[0], 5 * FRAME_SIZE[1]))
            contact = Image.new("RGB", (COLUMNS * FRAME_SIZE[0], 5 * 280), (42, 43, 50))
            draw = ImageDraw.Draw(contact)
            metadata: list[dict[str, Any]] = []
            frames: list[Image.Image] = []
            for index, (data, raw_path) in enumerate(zip(raw_bytes, raw_paths)):
                frame_path = frames_dir / f"{index:02}.png"
                frame_path.write_bytes(data)
                with Image.open(BytesIO(data)) as source_image:
                    frame = source_image.convert("RGBA")
                frames.append(frame)
                x = (index % COLUMNS) * FRAME_SIZE[0]
                y = (index // COLUMNS) * FRAME_SIZE[1]
                atlas.paste(frame, (x, y))
                contact.paste(frame, (x, (index // COLUMNS) * 280 + 24), frame)
                draw.text((x + 4, (index // COLUMNS) * 280 + 4), f"{key} frame {index}", fill="white")
                alpha_bbox = frame.getchannel("A").getbbox()
                metadata.append({
                    "frame": index,
                    "source_frame": index,
                    "source_file": raw_path.relative_to(R).as_posix(),
                    "png_sha256": png_hashes[index],
                    "rgba_sha256": rgba_hashes[index],
                    "alpha_bbox": list(alpha_bbox) if alpha_bbox else None,
                    "edges_with_alpha": alpha_edges(frame),
                })

            atlas.save(dest / "spritesheet.png")
            contact.save(dest / "contact.png")
            webp_loop = 0  # Repeat only for review; the final hold remains in durations.
            frames[0].save(
                dest / "animation.webp", save_all=True, append_images=frames[1:],
                duration=durations, loop=webp_loop, lossless=True, method=1,
            )
            source_path = R / job["source"]
            with Image.open(source_path) as source_image:
                source_rgb = source_image.convert("RGB").tobytes()
            with Image.open(raw_paths[0]) as first_image:
                first_rgb = first_image.convert("RGB").tobytes()
            write_json(clip_path, {
                "key": key,
                "model": job["model"],
                "action": job["action"],
                "frame_count": FRAME_COUNT,
                "frame_size": [FRAME_SIZE[0], FRAME_SIZE[1]],
                "columns": COLUMNS,
                "durations_ms": durations,
                "total_duration_ms": sum(durations),
                "signature": signature,
                "frames": metadata,
                "whole_clip_from_one_job": True,
                "alpha_cleanup": cleanup_records,
                "job_id": response.get("id"),
                "preview_loop": True,
                "webp_loop_count": webp_loop,
                "first_frame_rgb_matches_source": first_rgb == source_rgb,
                "first_frame_rgb_sha256": sha256(first_rgb),
                "source_rgb_sha256": sha256(source_rgb),
            })
            exported.append(key)

        request_path = job_dir / "request.json"
        source_path = R / job["source"]
        end_path = R / job["last_frame"] if job.get("last_frame") else None
        batches.append({
            "key": key,
            "endpoint": job.get("endpoint"),
            "provider_key": job.get("provider_key", key),
            "job_id": response.get("id"),
            "usage": response.get("usage"),
            "request_sha256": sha256(request_path.read_bytes()) if request_path.exists() else job.get("request_sha256"),
            "source_sha256": sha256(source_path.read_bytes()),
            "end_sha256": sha256(end_path.read_bytes()) if end_path else None,
            "raw_png_sha256": [sha256(p.read_bytes()) for p in raw_paths],
            "exported_png_sha256": png_hashes,
            "alpha_cleanup": cleanup_records,
        })

    write_json(R / "export-status.json", {
        "status": "completed" if len(exported) == 6 else "processing",
        "completed": exported,
        "expected_clips": 6,
        "completed_jobs": completed_jobs,
        "expected_jobs": 6,
    })
    write_json(R / "provenance.json", {
        "batches": batches,
        "completed_jobs": completed_jobs,
        "generations_used": sum(
            batch["usage"].get("generations", 0)
            for batch in batches if isinstance(batch.get("usage"), dict)
        ),
    })
    print(f"Ready clips {len(exported)}/6; completed jobs {completed_jobs}/6", flush=True)


if __name__ == "__main__":
    main()
