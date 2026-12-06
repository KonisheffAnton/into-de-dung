"""Check actual browser pixels, not just source PNG identity, on held poses."""
import json
from pathlib import Path
from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent
REPORT = ROOT.parents[2] / "test_reports/mannequin-attacks-refined-20261206"
failures, total = [], 0
for group in ["sword", "greatsword"]:
    records = json.loads((ROOT / f"stability-{group}.json").read_text(encoding="utf-8"))["items"]["a1"]["frames"]
    for slug in ["2x1", "4x3"]:
        for record in records:
            frame, canonical = record["frame"], record["canonical_source_frame"]
            if frame == canonical:
                continue
            for card in range(5):
                folder = REPORT / "frames" / f"{group}-{slug}"
                actual = Image.open(folder / f"{card}-{frame:03}.png").convert("RGB")
                expected = Image.open(folder / f"{card}-{canonical:03}.png").convert("RGB")
                total += 1
                box = ImageChops.difference(actual, expected).getbbox()
                if box:
                    failures.append({"group": group, "projection": slug, "frame": frame, "canonical": canonical, "card": card, "bbox": box})
result = {"checks": total, "identical_poses_render_identically": not failures, "failures": failures}
(REPORT / "rendered-hold-checks.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
assert not failures, f"Rendered held poses differ: {len(failures)} cases; see report"
print(f"PASS: {total} rendered held-pose comparisons are pixel-identical.")
