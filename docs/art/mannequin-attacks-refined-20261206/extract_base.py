"""Preserve the newly generated guard attack and unchanged greatsword body."""
import base64
import hashlib
import io
import json
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
OLD = ROOT.parent / "mannequin-attacks-20261206"
RAW = Path("D:/Codex/home/generated_images/mannequin-attacks-refined-20261206")
sha = lambda b: hashlib.sha256(b).hexdigest()
job = json.loads((RAW / "sword-guard-attack-job.json").read_text(encoding="utf-8-sig"))
assert job["status"] == "completed"
response = job["last_response"]
images = response["images"]
records = {"greatsword": json.loads((OLD / "base-validation.json").read_text())["greatsword"]}
folder = ROOT / "base/sword"
folder.mkdir(parents=True, exist_ok=True)
frames, rows = [], []
for i, item in enumerate(images):
    payload = base64.b64decode(item["base64"].split(",")[-1])
    (folder / f"{i:03}.png").write_bytes(payload)
    image = Image.open(io.BytesIO(payload)).convert("RGBA")
    assert image.size == (256, 256)
    frames.append(image)
    rows.append({"frame": i, "png_sha256": sha(payload), "rgba_sha256": sha(image.tobytes()), "size": list(image.size), "bbox": image.getbbox()})
pose = Image.open(ROOT / "poses/sword-guard-image.png").convert("RGBA")
assert frames[0].tobytes() == pose.tobytes()
records["sword"] = {"animation_group_id": response["animation_group_id"], "frame_count": len(frames), "canvas": [256, 256], "anchor": [128, 198], "first_pose_rgba_exact_after_padding": True, "padding_offset": [0, 0], "frames": rows}
(ROOT / "base-validation.json").write_text(json.dumps({k: records[k] for k in ["sword", "greatsword"]}, indent=2) + "\n", encoding="utf-8")
for part in range((len(frames) + 14) // 15):
    sheet = Image.new("RGB", (256 * 5, 278 * 3), "#292c33")
    draw = ImageDraw.Draw(sheet)
    for cell, index in enumerate(range(part * 15, min(len(frames), (part + 1) * 15))):
        x, y = cell % 5 * 256, cell // 5 * 278
        sheet.paste(frames[index], (x, y + 22), frames[index])
        draw.text((x + 4, y + 4), str(index), fill="white")
    sheet.save(ROOT / f"sword-base-contact-{part + 1}.png")
print({"sword_frames": len(frames), "sword_unique_rgba": len({sha(f.tobytes()) for f in frames}), "first_frame_exact": True})
