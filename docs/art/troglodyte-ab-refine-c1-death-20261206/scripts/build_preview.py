"""Собирает автономную галерею девяти клипов для локального просмотра."""

from __future__ import annotations

import hashlib
import json
import shutil
from pathlib import Path
from typing import Any

R = Path(__file__).resolve().parent
P = Path("D:/Games/into-de-dung")
OLD = P / "docs/art/troglodyte-bones-whole-nine-20261206"
V = R / "preview"
TASK = json.loads((R / "task.json").read_text(encoding="utf-8"))
ACTION_ORDER = ("idle", "death", "dig")
MODEL_ORDER = ("A1", "B3", "C1")


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8", newline="\n")


def copy_exact(source: Path, relative: str, records: list[dict[str, str]]) -> str:
    if not source.is_file():
        raise FileNotFoundError(source)
    output = V / relative
    output.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, output)
    digest = sha(source)
    if sha(output) != digest:
        raise AssertionError(f"Копия отличается от источника: {source}")
    records.append({"source": str(source), "copy": relative, "sha256": digest})
    return relative


def clip_source(key: str) -> Path:
    model, action = key.split("-", 1)
    if key in ("A1-dig", "B3-death"):
        return R / "final" / key
    if model in ("A1", "B3"):
        return R / "clips" / key
    if key == "C1-death":
        return R / "clips" / key
    if key in ("C1-idle", "C1-dig"):
        return OLD / "clips" / key
    raise ValueError(f"Неожиданный ключ клипа: {key}")


def main() -> None:
    # Сначала проверяются все девять источников: частичный preview не должен выглядеть завершённым.
    keys = [f"{model}-{action}" for action in ACTION_ORDER for model in MODEL_ORDER]
    sources: dict[str, tuple[Path, dict[str, Any]]] = {}
    missing: list[str] = []
    for key in keys:
        directory = clip_source(key)
        metadata_path = directory / "clip.json"
        atlas_path = directory / "spritesheet.png"
        if not metadata_path.is_file() or not atlas_path.is_file():
            missing.append(key)
            continue
        metadata = json.loads(metadata_path.read_text(encoding="utf-8-sig"))
        if metadata.get("frame_count") != 33 or len(metadata.get("durations_ms", [])) != 33:
            raise ValueError(f"{key}: ожидалось 33 кадра и 33 длительности")
        sources[key] = (directory, metadata)
    if missing:
        raise FileNotFoundError("Не готовы источники: " + ", ".join(missing))

    # Защитные хеши читаются из фактической схемы task.json, без старого имени ключа.
    for relative, expected in TASK["runtime_protected"].items():
        if sha(P / relative) != expected:
            raise AssertionError(f"Изменился защищённый runtime-файл: {relative}")
    for relative, expected in TASK["protected_existing_clip_files"].items():
        if sha(P / relative) != expected:
            raise AssertionError(f"Изменился защищённый исходный клип: {relative}")
    for relative, expected in TASK["accepted_C1_idle_dig"].items():
        if sha(P / relative) != expected:
            raise AssertionError(f"C1 idle/dig больше не совпадают с принятыми исходниками: {relative}")

    V.mkdir(parents=True, exist_ok=True)
    records: list[dict[str, str]] = []
    data: dict[str, Any] = {
        "frame_size": 256,
        "columns": 8,
        "anchor": [128, 200],
        "zoom": 2.5,
        "geometry": {
            "native_tile_width": 128,
            "native_tile_heights": {"2:1": 64, "4:3": 96},
            "native_depth": 64,
            "actor_scales": {"troglodyte": 0.3, "warrior": 0.4},
        },
        "textures": {},
        "ordinary": {},
        "groups": [],
    }
    for name in ("floor", "masonry"):
        data["textures"][name] = copy_exact(OLD / "preview" / "assets" / f"{name}.png", f"assets/{name}.png", records)
    data["warrior"] = {
        "atlas": copy_exact(OLD / "preview/assets/warrior.png", "assets/warrior.png", records),
        "frame_count": 1,
        "columns": 1,
        "durations_ms": [1000],
    }
    old_manifest = json.loads((OLD / "preview/manifest.json").read_text(encoding="utf-8-sig"))
    labels = {"idle": "Ожидание", "death": "Смерть", "dig": "Копание"}
    for action in ACTION_ORDER:
        ordinary = old_manifest["ordinary"][action]
        ordinary_durations = TASK["ordinary_durations"][action]
        if ordinary["durations_ms"] != ordinary_durations or len(ordinary_durations) != 33:
            raise ValueError(f"Обычная анимация {action}: durations из task.json не совпали")
        atlas = copy_exact(OLD / "preview" / ordinary["atlas"], f"assets/ordinary/{action}.png", records)
        data["ordinary"][action] = {"atlas": atlas, "frame_count": 33, "columns": 8, "durations_ms": ordinary_durations}
        group: dict[str, Any] = {
            "id": f"match-{action}",
            "model": "all",
            "action": action,
            "label": labels[action] + " · обычный и три комплекта",
            "variants": [],
        }
        row_durations: list[list[int]] = []
        for model in MODEL_ORDER:
            key = f"{model}-{action}"
            source_dir, metadata = sources[key]
            variant_durations = metadata["durations_ms"]
            row_durations.append(variant_durations)
            if model == "C1" and action in ("idle", "dig"):
                # Принятые C1 idle/dig копируются из исходного пакета без перекодирования.
                expected_clip = TASK["accepted_C1_idle_dig"].get(f"docs/art/troglodyte-bones-whole-nine-20261206/clips/{key}/spritesheet.png")
                if expected_clip is None or sha(source_dir / "spritesheet.png") != expected_clip:
                    raise AssertionError(f"Принятый атлас {key} изменён")
            atlas = copy_exact(source_dir / "spritesheet.png", f"assets/candidates/{key}.png", records)
            group["variants"].append({
                "key": key,
                "model": model,
                "atlas": atlas,
                "frame_count": metadata["frame_count"],
                "columns": metadata.get("columns", 8),
                "durations_ms": variant_durations,
                "source_clip_json_sha256": sha(source_dir / "clip.json"),
                "source_atlas_sha256": sha(source_dir / "spritesheet.png"),
            })
        if any(durations != row_durations[0] for durations in row_durations[1:]):
            raise ValueError(f"{action}: клипы в одном ряду должны иметь общие durations для синхронного scrub")
        if row_durations[0] != ordinary_durations:
            raise ValueError(f"{action}: ordinary и наборы должны иметь общие durations для синхронного scrub")
        data["groups"].append(group)

    if len(records) != 15:
        raise AssertionError(f"Ожидалось 15 точных PNG-копий, получено {len(records)}")
    html = (V / "index.html").read_text(encoding="utf-8")
    if "без внедрения" not in html or "C1" not in html or "закрываются глаза" not in html:
        raise ValueError("Галерея должна прямо обозначать ограниченное изменение C1 и статус без внедрения")
    write_json(V / "manifest.json", data)
    (V / "data.js").write_text("window.TILE_DATA = " + json.dumps(data, ensure_ascii=False, separators=(",", ":")) + ";\n", encoding="utf-8", newline="\n")
    write_json(V / "sources.json", records)
    print("PASS: 9 clips, 3 synchronized rows, 15 exact PNG copies, current source hashes and protected hashes verified.")


if __name__ == "__main__":
    main()
