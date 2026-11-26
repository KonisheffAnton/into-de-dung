"""Reproducible crop/scale export of ImageGen sources; never repaints source art."""
from pathlib import Path
import hashlib
import json
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
OUT = ROOT / "assets/ui/hub/r04"
OUT.mkdir(parents=True, exist_ok=True)
SPECS = {
    "button-burgundy": ((69, 120, 2103, 596), (344, 80)),
    "button-charcoal": ((50, 121, 2122, 597), (348, 80)),
    "panel-parchment": ((51, 56, 1203, 1198), (192, 190)),
    "card-frame": ((19, 19, 1041, 1464), (90, 127)),
    "art-backdrop": ((0, 0, 1774, 887), (400, 200)),
}
manifest = {}
for name, (box, size) in SPECS.items():
    source = HERE / "source" / (name + ".png")
    target = OUT / (name + ".png")
    image = Image.open(source).convert("RGBA")
    image.crop(box).resize(size, Image.Resampling.LANCZOS).save(target)
    manifest[name] = {"source_size": image.size, "crop": box, "export_size": size,
                      "source_sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                      "export_sha256": hashlib.sha256(target.read_bytes()).hexdigest()}
(HERE / "exports.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
print("Exported", len(manifest), "R04 textures; source pixels retained unchanged.")
