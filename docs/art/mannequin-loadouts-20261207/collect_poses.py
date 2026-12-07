"""Extract exact provider images; never draw or modify the character locally."""
import base64
import hashlib
import io
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent
RAW = Path("D:/Codex/home/generated_images/mannequin-loadouts-20261207")
(ROOT / "poses").mkdir(exist_ok=True)
records = []
for path in sorted(RAW.glob("*-job.json")):
    job = json.loads(path.read_text(encoding="utf-8-sig"))
    if job.get("status") != "completed":
        continue
    name = path.name.removesuffix("-job.json")
    response = job.get("last_response") or {}
    for kind in ["image", "quantized_image"]:
        if kind not in response:
            continue
        payload = base64.b64decode(response[kind]["base64"].split(",")[-1])
        image = Image.open(io.BytesIO(payload)).convert("RGBA")
        assert image.size == (256, 256), (name, image.size)
        bbox = image.getchannel("A").getbbox()
        assert bbox and min(bbox[:2]) > 0 and max(bbox[2:]) < 256, (name, bbox)
        destination = ROOT / "poses" / f"{name}-{kind}.png"
        if not destination.exists() or destination.read_bytes() != payload:
            destination.write_bytes(payload)
        records.append({"id": name, "variant": kind, "job_id": job["id"], "path": destination.relative_to(ROOT).as_posix(), "png_sha256": hashlib.sha256(payload).hexdigest(), "rgba_sha256": hashlib.sha256(image.tobytes()).hexdigest(), "bounds": bbox, "source_png_exact": True})
(ROOT / "pose-provenance.json").write_text(json.dumps(records, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"completed_poses": len({record['id'] for record in records}), "preserved_variants": len(records)}))
