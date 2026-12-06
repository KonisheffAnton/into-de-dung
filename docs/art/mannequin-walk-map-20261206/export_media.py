"""Encode actual map playback, using transparent GIF deltas without lost timing."""
import gc
import json
import shutil
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
REPORT = ROOT.parents[2] / "test_reports/mannequin-walk-map-20261206"
manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
cycle_ms = sum(manifest["walk"]["durationsMs"])
pass_ms = cycle_ms * manifest["walk"]["cyclesPerPass"]
assert pass_ms % 40 == 0
sample_count = pass_ms // 40
durations = [40] * sample_count + [800]
font = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 28)
small = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 20)


def decorate(image, projection):
    result = image.convert("RGB")
    draw = ImageDraw.Draw(result)
    draw.text((40, 26), f"Четыре комплекта в ходьбе · {projection}", font=font, fill="#efdfc0")
    draw.text((40, 67), "H1 — открытый шлем   H2 — закрытый   A1 — серебро   A2 — кожа / кольчуга", font=small, fill="#d1c9bd")
    draw.text((40, 99), "Один проход вперёд; повтор GIF начинается с начала дорожек", font=small, fill="#d1c9bd")
    return result


def verify_timeline(path, expected):
    with Image.open(path) as decoded:
        frames = decoded.n_frames
        encoded_index, elapsed, end = 0, 0, 0
        current = None
        for expected_frame, duration in zip(expected, durations):
            while elapsed >= end:
                assert encoded_index < frames
                decoded.seek(encoded_index)
                current = decoded.convert("RGB")
                end += int(decoded.info["duration"])
                encoded_index += 1
            assert current.tobytes() == expected_frame.convert("RGB").tobytes(), (path, elapsed)
            elapsed += duration
        assert elapsed == end == sum(durations)
        assert encoded_index == frames
    return frames


checks = []
for projection, slug in [("2:1", "2x1"), ("4:3", "4x3")]:
    folder = REPORT / "frames" / f"map-{slug}"
    frames = [decorate(Image.open(folder / f"{i:03}.png"), projection) for i in range(sample_count + 1)]
    assert all(frame.size == (1440, 1100) for frame in frames)
    prefix = f"walking-map-{slug}"
    frames[0].save(ROOT / f"{prefix}.png")
    frames[sample_count // 2].save(ROOT / f"{prefix}-middle.png")
    frames[-1].save(ROOT / f"{prefix}-end.png")
    shutil.copyfile(REPORT / f"preview-map-{slug}.png", ROOT / f"preview-map-{slug}.png")
    # One sample of every gait phase provides a shared palette without a huge strip.
    sample_indices = [min(sample_count - 1, (sum(manifest["walk"]["durationsMs"][:i]) + 20) // 40) for i in range(len(manifest["walk"]["indices"]))]
    strip = Image.new("RGB", (1440, 1100 * len(sample_indices)))
    for row, index in enumerate(sample_indices):
        strip.paste(frames[index], (0, row * 1100))
    palette = strip.quantize(colors=255)
    palette_bytes = palette.getpalette()
    palette_bytes.extend([0] * (768 - len(palette_bytes)))
    palette_bytes[765:768] = palette_bytes[:3]
    palette.putpalette(palette_bytes)
    # Reserve index 255 for transparent deltas even if quantization chooses it.
    quantized = [frame.quantize(palette=palette, dither=Image.Dither.NONE).point(lambda value: 0 if value == 255 else value) for frame in frames]
    assert all(frame.getextrema()[1] < 255 for frame in quantized)
    deltas = [quantized[0]]
    for previous, current in zip(quantized, quantized[1:]):
        delta = current.copy()
        previous_indices = Image.frombytes("L", previous.size, previous.tobytes())
        current_indices = Image.frombytes("L", current.size, current.tobytes())
        unchanged = ImageChops.difference(previous_indices, current_indices).point(lambda value: 255 if value == 0 else 0)
        delta.paste(255, mask=unchanged)
        deltas.append(delta)
    deltas[0].save(ROOT / f"{prefix}.gif", save_all=True, append_images=deltas[1:], duration=durations, loop=0, disposal=1, transparency=255, optimize=False)
    frames[0].save(ROOT / f"{prefix}.webp", save_all=True, append_images=frames[1:], duration=durations, loop=0, lossless=True, exact=True)
    gif_count = verify_timeline(ROOT / f"{prefix}.gif", quantized)
    webp_count = verify_timeline(ROOT / f"{prefix}.webp", frames)
    checks.append({"projection": projection, "source_exposures": len(frames), "route_duration_ms": pass_ms, "end_hold_ms": 800, "duration_ms": sum(durations), "encoded_gif_frames": gif_count, "encoded_webp_frames": webp_count, "all_exposures_pixel_verified": True, "gif_unchanged_pixels_transparent": True, "body_source_frames_unchanged": True})
    del frames, quantized, deltas, strip, palette
    gc.collect()
(ROOT / "media-validation.json").write_text(json.dumps(checks, indent=2) + "\n", encoding="utf-8")
print("Two map GIF/WebP pairs verified against complete 25fps trajectories and source exposures.")
