"""Export the actual browser map pixels, retaining every logical exposure."""
import json
import shutil
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
REPORT = ROOT.parents[2] / "test_reports/mannequin-neutral-hand-map-20261206"
data = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
font = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 28)
small = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 20)


def decorate(image, group, projection):
    result = image.convert("RGB")
    draw = ImageDraw.Draw(result)
    draw.text((40, 30), f"{group['label']} · {projection}", font=font, fill="#efdfc0")
    draw.text((40, 72), "Четыре комплекта и Воин для сравнения масштаба", font=small, fill="#d1c9bd")
    draw.text((40, 104), "H1 — открытый шлем   H2 — закрытый   A1 — серебро   A2 — кожа / кольчуга", font=small, fill="#d1c9bd")
    return result


def verify_timeline(path, expected, durations):
    decoded = []
    with Image.open(path) as image:
        for index in range(image.n_frames):
            image.seek(index)
            frame = image.convert("RGB")
            decoded.append((frame, int(image.info["duration"])))
    assert sum(duration for _, duration in decoded) == sum(durations)
    elapsed, index, end = 0, 0, decoded[0][1]
    for frame, duration in zip(expected, durations):
        while elapsed + 1 >= end:
            index += 1
            end += decoded[index][1]
        assert decoded[index][0].tobytes() == frame.convert("RGB").tobytes(), str(path)
        elapsed += duration
    return len(decoded)


checks = []
for group in data["groups"]:
    count = group["items"][0]["frameCount"]
    durations = group["items"][0]["durationsMs"]
    for projection, slug in [("2:1", "2x1"), ("4:3", "4x3")]:
        prefix = f"map-{group['id']}-{slug}"
        frames = [decorate(Image.open(REPORT / "frames" / f"{group['id']}-{slug}" / f"{index:03}.png"), group, projection) for index in range(count)]
        assert all(frame.size == (1440, 1000) for frame in frames)
        frames[0].save(ROOT / f"{prefix}.png")
        shutil.copyfile(REPORT / f"preview-{group['id']}-{slug}.png", ROOT / f"preview-{group['id']}-{slug}.png")
        if group["id"] != "neutral":
            continue
        palette_source = Image.new("RGB", (frames[0].width, frames[0].height * count))
        for index, frame in enumerate(frames):
            palette_source.paste(frame, (0, index * frame.height))
        palette = palette_source.quantize(colors=256)
        gifs = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
        gifs[0].save(ROOT / f"{prefix}.gif", save_all=True, append_images=gifs[1:], duration=durations, loop=0, disposal=2, optimize=False)
        frames[0].save(ROOT / f"{prefix}.webp", save_all=True, append_images=frames[1:], duration=durations, loop=0, lossless=True, exact=True)
        gif_count = verify_timeline(ROOT / f"{prefix}.gif", gifs, durations)
        webp_count = verify_timeline(ROOT / f"{prefix}.webp", frames, durations)
        checks.append({"group": group["id"], "projection": projection, "source_exposures": count, "duration_ms": sum(durations), "encoded_gif_frames": gif_count, "encoded_webp_frames": webp_count, "all_exposures_pixel_verified": True, "four_outfits_one_map": True})
(ROOT / "media-validation.json").write_text(json.dumps(checks, indent=2) + "\n", encoding="utf-8")
# Fixed magnification and the same complete frame keep the pose change comparable.
comparison = Image.new("RGB", (1536, 920), "#25272d")
draw = ImageDraw.Draw(comparison)
for row, group_id in enumerate(["guard", "neutral"]):
    group = next(group for group in data["groups"] if group["id"] == group_id)
    top = row * 460
    draw.text((24, top + 18), group["label"], font=font, fill="#efdfc0")
    for column, item in enumerate(group["items"]):
        atlas = Image.open(ROOT / item["atlasPath"]).convert("RGBA")
        source = item["frameSources"][0]
        x, y = source % item["columns"] * 256, source // item["columns"] * 256
        frame = atlas.crop((x, y, x + 256, y + 256)).resize((384, 384), Image.Resampling.NEAREST)
        comparison.paste(frame, (column * 384, top + 46), frame)
        draw.text((column * 384 + 130, top + 422), item["label"], font=small, fill="#efdfc0")
comparison.save(ROOT / "stance-before-after.png")
print("Two map GIF/WebP pairs verified against the complete exposure timeline.")
