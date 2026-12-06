"""Show exact-pose gear holds before/after, and verify the source blade restore."""
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont
from foreground import restore_foreground

ROOT = Path(__file__).resolve().parent
OLD = ROOT.parent / "mannequin-attacks-20261206"
font = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 23)
small = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 18)
sha = lambda im: hashlib.sha256(im.tobytes()).hexdigest()


def load(path):
    return Image.open(path).convert("RGBA")


def dressed(group, frame, h, a, layer_folder="layers"):
    body = load(ROOT / "base" / group / f"{frame:03}.png")
    top = load(ROOT / layer_folder / group / a / f"{frame:03}.png")
    head = load(ROOT / layer_folder / group / h / f"{frame:03}.png")
    return body, Image.alpha_composite(Image.alpha_composite(body, top), head)


checks = {"holds": {}, "foreground": []}
for group in ["sword", "greatsword"]:
    records = json.loads((ROOT / f"stability-{group}.json").read_text(encoding="utf-8"))
    pose_map = {r["frame"]: r["canonical_source_frame"] for r in records["items"]["a1"]["frames"]}
    combo_counts = {}
    for h in ["h1", "h2"]:
        for a in ["a1", "a2"]:
            hashes = []
            for frame in sorted(pose_map):
                body, composite = dressed(group, frame, h, a)
                composite, mask = restore_foreground(group, frame, body, composite)
                hashes.append(sha(composite))
            assert all(hashes[i] == hashes[c] for i, c in pose_map.items())
            combo_counts[f"{h}-{a}"] = len(set(hashes))
    checks["holds"][group] = {"all_four_composites_identical_on_identical_body": True, "unique_composites": combo_counts}

    first = 15 if group == "sword" else 22
    frames = []
    for frame in range(first, 33):
        sheet = Image.new("RGB", (1024, 570), "#292c33")
        draw = ImageDraw.Draw(sheet)
        for col, folder in enumerate(["provider-layers", "layers"]):
            body, image = dressed(group, frame, "h1", "a1", folder)
            image, _ = restore_foreground(group, frame, body, image)
            draw.text((col * 512 + 18, 12), "Было: нагрудник меняется" if col == 0 else "Стало: одна поза — один слой", font=font, fill="#efdfc0")
            sheet.paste(image.resize((512, 512), Image.Resampling.NEAREST), (col * 512, 50), image.resize((512, 512), Image.Resampling.NEAREST))
        frames.append(sheet)
    palette_source = Image.new("RGB", (1024, 570 * len(frames)))
    for i, frame in enumerate(frames):
        palette_source.paste(frame, (0, i * 570))
    palette = palette_source.quantize(colors=256)
    quantized = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
    quantized[0].save(ROOT / f"{group}-hold-before-after.gif", save_all=True, append_images=quantized[1:], duration=100, loop=0, disposal=2, optimize=False)

for h in ["h1", "h2"]:
    for a in ["a1", "a2"]:
        body, before = dressed("greatsword", 3, h, a)
        after, mask = restore_foreground("greatsword", 3, body, before)
        difference = ImageChops.difference(after, before)
        outside = mask.point(lambda alpha: 0 if alpha else 255)
        assert all(ImageChops.multiply(ch, outside).getbbox() is None for ch in difference.split())
        assert all(ImageChops.multiply(ch, mask).getbbox() is None for ch in ImageChops.difference(after, body).split())
        changed = sum(p != q for p, q in zip(before.getdata(), after.getdata()))
        assert changed > 0
        for point in [(120, 80), (116, 100)]:
            assert mask.getpixel(point) and after.getpixel(point) == body.getpixel(point)
        checks["foreground"].append({"combination": f"{h}-{a}", "changed_pixels": changed, "source_pixels_exact": True, "outside_mask_unchanged": True})

sheet = Image.new("RGB", (1024, 1100), "#292c33")
draw = ImageDraw.Draw(sheet)
for row, index in enumerate([0, 32]):
    for col, folder in enumerate([OLD, ROOT]):
        draw.text((col * 512 + 18, row * 550 + 10), ("Было" if col == 0 else "Стало") + f" · кадр {index}", font=font, fill="#efdfc0")
        im = load(folder / "base/sword" / f"{index:03}.png").resize((512, 512), Image.Resampling.NEAREST)
        sheet.paste(im, (col * 512, row * 550 + 38), im)
sheet.save(ROOT / "free-hand-before-after.png")
(ROOT / "refinement-validation.json").write_text(json.dumps(checks, indent=2) + "\n", encoding="utf-8")
print("Four-combination repeated-pose parity and foreground regression checks PASS; diagnostic comparisons saved.")
