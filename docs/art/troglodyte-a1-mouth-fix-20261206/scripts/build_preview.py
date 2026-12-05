"""Собирает внешний синхронный показ исправления рта A1 при копании."""
import hashlib
import json
import shutil
from pathlib import Path

R = Path(__file__).resolve().parent
O = Path("D:/Games/into-de-dung/docs/art/troglodyte-bones-whole-nine-20261206")
V = R / "preview"
V.mkdir(exist_ok=True)
sha = lambda path: hashlib.sha256(path.read_bytes()).hexdigest()

def copy(source: Path, relative: str, records: list[dict[str, str]]) -> str:
    destination = V / relative
    destination.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, destination)
    digest = sha(source)
    assert sha(destination) == digest, f"Копия отличается от источника: {relative}"
    records.append({"source": str(source), "copy": relative, "sha256": digest})
    return relative

def write_json(path: Path, value: object) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

records: list[dict[str, str]] = []
before = json.loads((R / "before" / "clip.json").read_text(encoding="utf-8"))
after = json.loads((R / "after" / "clip.json").read_text(encoding="utf-8"))
assert before["frame_count"] == after["frame_count"] == 33
assert before["durations_ms"] == after["durations_ms"]
assert before["columns"] == after["columns"] == 8
for clip in (before, after):
    assert clip["frame_size"] == [256, 256]
    assert len(clip["frames"]) == 33
    assert sum(clip["durations_ms"]) > 0

assets = V / "assets"
data = {
    "frame_size": 256, "columns": 8, "anchor": [128, 200], "zoom": 2.5,
    "geometry": {"native_tile_width": 128, "native_tile_heights": {"2:1": 64, "4:3": 96}, "native_depth": 64, "actor_scales": {"troglodyte": 0.3, "warrior": 0.4}},
    "textures": {}, "ordinary": {}, "warrior": {}, "groups": []
}
for name in ("floor", "masonry"):
    data["textures"][name] = copy(O / "preview" / "assets" / f"{name}.png", f"assets/{name}.png", records)

durations = before["durations_ms"]
data["ordinary"]["dig"] = {"atlas": copy(O / "preview/assets/ordinary/dig.png", "assets/ordinary/dig.png", records), "frame_count": 33, "columns": 8, "durations_ms": durations}
data["warrior"] = {"atlas": copy(O / "preview/assets/warrior.png", "assets/warrior.png", records), "frame_count": 1, "columns": 1, "durations_ms": [1000]}
variants = []
for model, directory, metadata in (("A1 до", "before", before), ("A1 после", "after", after)):
    variants.append({"key": model, "model": model, "atlas": copy(R / directory / "spritesheet.png", f"assets/{directory}.png", records), "frame_count": 33, "columns": 8, "durations_ms": metadata["durations_ms"]})
source_atlas = copy(R / "sources/A1.png", "assets/source-a1.png", records)
source_entry = {"key": "source-a1", "model": "Исходник A1", "atlas": source_atlas, "frame_count": 1, "columns": 1, "durations_ms": [1000]}
data["groups"].append({"id": "a1-dig", "model": "A1", "action": "dig", "label": "Копание · исправление рта", "variants": variants, "source": source_entry})
write_json(V / "manifest.json", data)
(V / "data.js").write_text("window.TILE_DATA = " + json.dumps(data, ensure_ascii=False) + ";\n", encoding="utf-8")
write_json(V / "sources.json", records)
print("PASS: 1 ряд, 5 актёров, 33 синхронных кадра; 7 PNG-копий сверены по SHA-256.")
