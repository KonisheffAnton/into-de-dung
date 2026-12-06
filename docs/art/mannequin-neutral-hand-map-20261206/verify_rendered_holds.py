"""Equivalent source frames must produce identical pixels on the entire map."""
import hashlib
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent
REPORT = ROOT.parents[2] / "test_reports/mannequin-neutral-hand-map-20261206"
manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
checks = []
for group in manifest["groups"]:
    canonical = {}
    for frame in range(group["items"][0]["frameCount"]):
        sources = tuple(item["frameSources"][frame] for item in group["items"])
        first = canonical.setdefault(sources, frame)
        if first == frame:
            continue
        for projection in ["2x1", "4x3"]:
            folder = REPORT / "frames" / f"{group['id']}-{projection}"
            a = Image.open(folder / f"{first:03}.png").convert("RGBA")
            b = Image.open(folder / f"{frame:03}.png").convert("RGBA")
            assert a.size == b.size == (1440, 1000)
            assert a.tobytes() == b.tobytes(), (group["id"], projection, first, frame)
            checks.append({"group": group["id"], "projection": projection, "frame": frame, "canonical": first, "rgba_sha256": hashlib.sha256(b.tobytes()).hexdigest()})
assert checks, "No holds were tested"
(ROOT / "rendered-hold-validation.json").write_text(json.dumps({"pixel_exact": True, "comparisons": len(checks), "checks": checks}, indent=2) + "\n", encoding="utf-8")
print(f"{len(checks)} complete-map hold comparisons: exact RGBA match.")
