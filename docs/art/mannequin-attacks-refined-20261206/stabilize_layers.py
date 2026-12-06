"""Normalize equipment holds only when the source body RGBA pose is byte-identical.

This copies original PNG bytes from the earliest frame of each exact body-pose group;
it never moves, resizes, filters, repaints, or recompresses equipment pixels.
"""
from __future__ import annotations

import argparse
import hashlib
import io
import json
import struct
from collections import defaultdict
from pathlib import Path
from typing import Any

from PIL import Image

ITEM_KEYS = ("h1", "h2", "a1", "a2")
LIMITATION = (
    "Exact-pose hold normalization removes layer changes inside identical body poses; "
    "it does not establish smooth animation between different poses."
)


def sha256(payload: bytes) -> str:
    return hashlib.sha256(payload).hexdigest()


def load_rgba(png_bytes: bytes, path: Path) -> tuple[tuple[int, int], bytes]:
    try:
        with Image.open(io.BytesIO(png_bytes)) as source:
            rgba = source.convert("RGBA")
            return rgba.size, rgba.tobytes()
    except Exception as error:
        raise ValueError(f"Invalid PNG: {path}: {error}") from error


def indexed_pngs(directory: Path) -> dict[int, Path]:
    if not directory.is_dir():
        raise FileNotFoundError(f"Missing directory: {directory}")
    indexed: dict[int, Path] = {}
    for path in directory.glob("*.png"):
        if len(path.stem) != 3 or not path.stem.isdigit():
            continue
        index = int(path.stem)
        if index in indexed:
            raise ValueError(f"Duplicate frame index {index} in {directory}")
        indexed[index] = path
    if not indexed:
        raise ValueError(f"No NNN.png frames in {directory}")
    expected = set(range(len(indexed)))
    if set(indexed) != expected:
        raise ValueError(f"Frames in {directory} must be consecutive from 000; found {sorted(indexed)}")
    return indexed


def is_same_or_child(path: Path, parent: Path) -> bool:
    return path == parent or parent in path.parents


def reject_output_overlap(output_dir: Path, base_dir: Path, layers_dir: Path) -> None:
    for input_dir in (base_dir, layers_dir):
        if is_same_or_child(output_dir, input_dir) or is_same_or_child(input_dir, output_dir):
            raise ValueError(f"Output directory may not overlap input directory: {output_dir} and {input_dir}")


def frame_record(index: int, pose_hash: str, canonical: int, group_size: int,
                 source_bytes: bytes, output_bytes: bytes,
                 source_rgba: bytes, output_rgba: bytes) -> dict[str, Any]:
    return {
        "frame": index,
        "body_rgba_sha256": pose_hash,
        "canonical_source_frame": canonical,
        "body_pose_group_size": group_size,
        "before": {"png_sha256": sha256(source_bytes), "rgba_sha256": sha256(source_rgba)},
        "after": {"png_sha256": sha256(output_bytes), "rgba_sha256": sha256(output_rgba)},
        "modified_png": source_bytes != output_bytes,
        "modified_rgba": source_rgba != output_rgba,
        "unique_body_layer_unchanged": group_size != 1 or source_bytes == output_bytes,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description="Normalize equipment layers across exact repeated body poses.")
    parser.add_argument("--base-dir", required=True, type=Path, help="Directory with 000.png.. source body frames")
    parser.add_argument("--layers-dir", required=True, type=Path, help="Directory with h1,h2,a1,a2/<NNN>.png")
    parser.add_argument("--output-dir", required=True, type=Path, help="Directory for copied, normalized item layers")
    parser.add_argument("--report", required=True, type=Path, help="JSON report destination")
    args = parser.parse_args()

    base_dir = args.base_dir.resolve()
    layers_dir = args.layers_dir.resolve()
    output_dir = args.output_dir.resolve()
    report_path = args.report.resolve()
    reject_output_overlap(output_dir, base_dir, layers_dir)
    for input_dir in (base_dir, layers_dir):
        if is_same_or_child(report_path, input_dir):
            raise ValueError(f"Report may not be written inside an input directory: {report_path}")

    body_paths = indexed_pngs(base_dir)
    layer_paths = {key: indexed_pngs(layers_dir / key) for key in ITEM_KEYS}
    frame_indices = sorted(body_paths)
    expected_indices = set(frame_indices)
    for key, paths in layer_paths.items():
        if set(paths) != expected_indices:
            raise ValueError(f"Layer frame set for {key} does not match the body frame set")

    body_bytes: dict[int, bytes] = {}
    body_rgba: dict[int, bytes] = {}
    body_size: dict[int, tuple[int, int]] = {}
    body_hash: dict[int, str] = {}
    body_hash_inputs: dict[int, str] = {}
    body_groups: dict[str, list[int]] = defaultdict(list)
    for index in frame_indices:
        payload = body_paths[index].read_bytes()
        size, rgba = load_rgba(payload, body_paths[index])
        pose_hash = sha256(struct.pack(">II", size[0], size[1]) + rgba)
        body_bytes[index] = payload
        body_rgba[index] = rgba
        body_size[index] = size
        body_hash[index] = pose_hash
        body_hash_inputs[index] = sha256(payload)
        body_groups[pose_hash].append(index)

    canonical_by_frame = {
        index: min(group_frames)
        for group_frames in body_groups.values()
        for index in group_frames
    }
    group_size_by_frame = {
        index: len(group_frames)
        for group_frames in body_groups.values()
        for index in group_frames
    }
    planned_paths = {
        (output_dir / key / f"{index:03}.png").resolve()
        for key in ITEM_KEYS for index in frame_indices
    }
    if report_path in planned_paths:
        raise ValueError("Report path collides with an output layer PNG")

    output_dir.mkdir(parents=True, exist_ok=True)
    item_reports: dict[str, Any] = {}
    for key in ITEM_KEYS:
        item_output = output_dir / key
        item_output.mkdir(parents=True, exist_ok=True)
        records = []
        for index in frame_indices:
            source_path = layer_paths[key][index]
            source_bytes = source_path.read_bytes()
            source_size, source_rgba = load_rgba(source_bytes, source_path)
            if source_size != body_size[index]:
                raise ValueError(f"Canvas mismatch for {key}/{index:03}: {source_size} != {body_size[index]}")
            canonical = canonical_by_frame[index]
            canonical_path = layer_paths[key][canonical]
            output_bytes = source_bytes if group_size_by_frame[index] == 1 else canonical_path.read_bytes()
            output_size, output_rgba = load_rgba(output_bytes, canonical_path if canonical != index else source_path)
            if output_size != body_size[index]:
                raise ValueError(f"Canonical canvas mismatch for {key}/{index:03}")
            destination = item_output / f"{index:03}.png"
            destination.write_bytes(output_bytes)
            stored_bytes = destination.read_bytes()
            if stored_bytes != output_bytes:
                raise IOError(f"Output bytes changed during write: {destination}")
            records.append(frame_record(index, body_hash[index], canonical, group_size_by_frame[index],
                                        source_bytes, stored_bytes, source_rgba, output_rgba))

        item_reports[key] = {
            "frame_count": len(frame_indices),
            "modified_png_count": sum(record["modified_png"] for record in records),
            "modified_rgba_count": sum(record["modified_rgba"] for record in records),
            "identical_body_implies_identical_layer": all(
                records[index]["after"]["png_sha256"] == records[canonical_by_frame[index]]["after"]["png_sha256"]
                for index in frame_indices
            ),
            "unique_body_layers_unchanged": all(record["unique_body_layer_unchanged"] for record in records),
            "frames": records,
        }

    source_bodies_untouched = all(sha256(body_paths[index].read_bytes()) == body_hash_inputs[index] for index in frame_indices)
    report = {
        "inputs": {"base_dir": str(base_dir), "layers_dir": str(layers_dir), "output_dir": str(output_dir)},
        "frame_count": len(frame_indices),
        "exact_body_pose_groups": len(body_groups),
        "repeated_body_pose_groups": sum(len(group_frames) > 1 for group_frames in body_groups.values()),
        "body_frames_in_repeated_groups": sum(len(group_frames) for group_frames in body_groups.values() if len(group_frames) > 1),
        "source_body_files_untouched": source_bodies_untouched,
        "invariant_identical_body_implies_identical_layer": all(item["identical_body_implies_identical_layer"] for item in item_reports.values()),
        "invariant_unique_body_layers_unchanged": all(item["unique_body_layers_unchanged"] for item in item_reports.values()),
        "items": item_reports,
        "limitation": LIMITATION,
    }
    if not source_bodies_untouched:
        raise RuntimeError("A source body PNG changed during normalization")
    if not report["invariant_identical_body_implies_identical_layer"] or not report["invariant_unique_body_layers_unchanged"]:
        raise RuntimeError("A requested layer normalization invariant failed")
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({
        "frames": report["frame_count"],
        "pose_groups": report["exact_body_pose_groups"],
        "repeated_pose_groups": report["repeated_body_pose_groups"],
        "modified_pngs": {key: item["modified_png_count"] for key, item in item_reports.items()},
        "modified_rgba": {key: item["modified_rgba_count"] for key, item in item_reports.items()},
        "source_body_files_untouched": source_bodies_untouched,
        "report": str(report_path),
    }, ensure_ascii=False))


if __name__ == "__main__":
    main()
