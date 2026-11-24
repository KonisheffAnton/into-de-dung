"""Снимает PL51–PL55 на изолированном поле при масштабе 1:1."""
from pathlib import Path
import hashlib
import json
import os
import subprocess
from PIL import Image

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[2]
PROJECT = REPO / "test_reports/demo-c2ab9a25ab714e08b2322d9ff62a1bda/project"
MANIFEST = REPO / "test_reports/demo-918a59b132454affb4587cfe33ff481d/manifest.json"
GODOT = Path(r"D:/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe")
SOURCE_DIR = REPO / "docs/art/bones-ribs-skull-twenty-20261124/pixellab/ribs-skull"
SOURCES = {"PL51": "image-2.png", "PL52": "image-3.png", "PL53": "image-5.png",
           "PL54": "image-7.png", "PL55": "image-9.png"}


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def save(name: str, value: object) -> None:
    (ROOT / name).write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def verify_snapshot() -> dict:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    rows = [row for row in manifest if row["path"].startswith(("scripts/", "scenes/", "assets/"))
            or row["path"] == "project.godot"]
    mismatches = []
    missing_paths = []
    for row in rows:
        live = REPO / row["path"]
        isolated = PROJECT / row["path"]
        if not live.is_file() or not isolated.is_file():
            missing_paths.append({"path": row["path"], "live": live.is_file(), "isolated": isolated.is_file()})
            continue
        live_hash, isolated_hash = sha(live), sha(isolated)
        if live_hash != isolated_hash:
            mismatches.append({"path": row["path"], "live": live_hash, "isolated": isolated_hash})
    head = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=REPO, text=True).strip()
    result = {"isolated_project": str(PROJECT), "manifest_used_as_path_list_only": str(MANIFEST),
              "runtime_file_count": len(rows), "mismatch_count": len(mismatches), "missing_count": len(missing_paths),
              "mismatches": mismatches, "missing_paths": missing_paths, "root_head": head,
              "runtime_parity_against_current_checkout": not mismatches and not missing_paths}
    save("runtime-check.json", result)
    if mismatches or missing_paths:
        raise RuntimeError("isolated runtime differs from current checkout; see runtime-check.json")
    return result


def main() -> None:
    ROOT.mkdir(parents=True, exist_ok=True)
    snapshot = verify_snapshot()
    variants = []
    hashes = {}
    for ident, filename in SOURCES.items():
        path = SOURCE_DIR / filename
        with Image.open(path) as image:
            assert image.size == (64, 64) and image.mode in ("RGBA", "P")
            rgba = image.convert("RGBA")
        variants.append({"id": ident, "path": str(path), "display_size": [64, 64]})
        hashes[str(path)] = sha(path)
    save("variants.json", variants)
    save("source-hashes.json", hashes)
    (PROJECT / "tools/demo").mkdir(parents=True, exist_ok=True)
    helper = PROJECT / "tools/demo/capture_bones_pl51_pl55.gd"
    helper.write_bytes((ROOT / "capture_five.gd").read_bytes())
    env = dict(os.environ, APPDATA=str(PROJECT.parent / "profile"))
    command = [str(GODOT), "--path", str(PROJECT), "--screen", "0", "--script", "tools/demo/capture_bones_pl51_pl55.gd",
               "--", "--captures=" + str(ROOT), "--variants=" + str(ROOT / "variants.json")]
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = 0
    with (ROOT / "capture.log").open("wb") as log:
        run = subprocess.run(command, cwd=REPO, env=env, stdout=log, stderr=subprocess.STDOUT,
                             startupinfo=startup, creationflags=subprocess.CREATE_NO_WINDOW, timeout=90)
    output = (ROOT / "capture.log").read_text(encoding="utf-8", errors="replace")
    report = json.loads((ROOT / "capture-five.json").read_text(encoding="utf-8"))
    assert run.returncode == 0 and "SCRIPT ERROR" not in output and "ERROR:" not in output, output
    assert not report["failed_checks"] and report["snapshot_unchanged"]
    assert len(report["variants"]) == 5 and report["selected_cells_unique"] == 5
    assert report["camera_zoom"] == 1.0 and report["tile_size"] == [128.0, 64.0]
    frame = Image.open(ROOT / "field-full-100.png").convert("RGB")
    checks = []
    for row in report["variants"]:
        image = Image.open(row["path"]).convert("RGBA")
        x, y = [int(v) for v in row["viewport_bounds"][:2]]
        exact = sum(frame.getpixel((x + px, y + py)) == image.getpixel((px, py))[:3]
                    for py in range(64) for px in range(64) if image.getpixel((px, py))[3] == 255)
        opaque = sum(1 for py in range(64) for px in range(64) if image.getpixel((px, py))[3] == 255)
        checks.append({"id": row["id"], "opaque_pixels": opaque, "exact_rgb": exact})
    assert all(c["opaque_pixels"] > 0 and c["opaque_pixels"] == c["exact_rgb"] for c in checks), checks
    save("pixel-check.json", {"scale": 1, "variants": checks})
    # Crop по runtime-границам бойца и всех костей: не увеличиваем исходный кадр.
    boxes = ([row["viewport_bounds"] for row in report["variants"]]
             + report["label_bounds"]
             + [report["warrior"]["viewport_bounds"]])
    left = max(0, int(min(b[0] for b in boxes)) - 20)
    top = max(0, int(min(b[1] for b in boxes)) - 20)
    right = min(frame.width, int(max(b[0] + b[2] for b in boxes)) + 20)
    bottom = min(frame.height, int(max(b[1] + b[3] for b in boxes)) + 20)
    frame.crop((left, top, right, bottom)).save(ROOT / "field-five-100.png")
    assert all(sha(Path(path)) == expected for path, expected in hashes.items())
    save("capture-five.json", report | {"snapshot_check": snapshot, "pixel_check": checks,
         "crop_box": [left, top, right, bottom], "crop_scale": 1, "process_exit_code": run.returncode})
    print("PASS: five native 64x64 variants, unchanged state/RNG/counters/revision, exact opaque RGB, source hashes unchanged")


if __name__ == "__main__":
    main()
