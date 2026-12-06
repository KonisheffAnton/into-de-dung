"""Bounded PixelLab generation for the authorized five healing concepts."""
from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
import time
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
BRIEF = json.loads((ROOT / "briefs.json").read_text(encoding="utf-8"))
TOKEN = os.environ.pop("TASK_PIXELLAB_TOKEN")
API = "https://api.pixellab.ai/v2"


def save(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def compact(value: Any) -> Any:
    if isinstance(value, dict):
        return {
            key: ({"omitted_base64_chars": len(child)} if key == "base64" and isinstance(child, str) else compact(child))
            for key, child in value.items()
        }
    if isinstance(value, list):
        return [compact(child) for child in value]
    return value


def request(method: str, endpoint: str, payload: dict[str, Any] | None = None) -> dict[str, Any]:
    data = None if payload is None else json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        API + endpoint,
        data=data,
        method=method,
        headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=120) as response:
        return json.load(response)


def save_images(value: dict[str, Any], directory: Path) -> list[dict[str, str]]:
    result = value.get("last_response") or value
    images = result.get("images", [])
    if result.get("image"):
        images = [result["image"]]
    files: list[dict[str, str]] = []
    for index, item in enumerate(images):
        encoded = item.get("base64", "") if isinstance(item, dict) else item
        if not encoded:
            continue
        raw = base64.b64decode(encoded.split(",")[-1])
        if not raw.startswith(b"\x89PNG\r\n\x1a\n"):
            raise ValueError("PixelLab response was not a PNG")
        target = directory / "image.png"
        if target.exists() and target.read_bytes() != raw:
            raise FileExistsError(f"Refusing to replace different provider output: {target}")
        target.write_bytes(raw)
        files.append({"file": target.name, "sha256": hashlib.sha256(raw).hexdigest()})
        if index == 0:
            break
    return files


def variant(variant_id: str) -> dict[str, Any]:
    for item in BRIEF["variants"]:
        if item["id"] == variant_id:
            return item
    raise ValueError(f"Unknown variant {variant_id}")


def submit(variant_id: str) -> None:
    item = variant(variant_id)
    directory = HERE / ("PL" + variant_id)
    directory.mkdir(exist_ok=True)
    if (directory / "attempt.json").exists():
        raise RuntimeError(f"{variant_id}: prior attempt exists; inspect receipt before any retry")
    payload = {
        "description": BRIEF["common"] + item["description"],
        "image_size": {"width": 256, "height": 256},
        "no_background": True,
        "seed": 2026120600 + next(i for i, v in enumerate(BRIEF["variants"]) if v["id"] == variant_id),
    }
    reference = Path("assets/art_presets/approved/character_skins_v1/red_bastion/still.png")
    payload["reference_images"] = [{
        "image": {"base64": base64.b64encode(reference.read_bytes()).decode("ascii")},
        "size": {"width": 256, "height": 256},
        "usage_description": "Style reference only; draw just the healing effect. No hero, body, clothes, weapon or tile.",
    }]
    save(directory / "request.json", {"endpoint": "/generate-image-v2", "payload": compact(payload),
                                      "reference_file": str(reference), "reference_sha256": hashlib.sha256(reference.read_bytes()).hexdigest()})
    # Исключительное создание фиксирует единственную отправку даже при параллельном запуске.
    with (directory / "attempt.json").open("x", encoding="utf-8") as receipt:
        json.dump({"started_unix": time.time(), "automatic_retry": False, "state": "submitting"}, receipt)
        receipt.write("\n")
    try:
        value = request("POST", "/generate-image-v2", payload)
    except urllib.error.HTTPError as error:
        detail = error.read().decode("utf-8", errors="replace").replace(TOKEN, "[REDACTED]")
        save(directory / "error.json", {"http_status": error.code, "detail": detail[:4000]})
        raise RuntimeError(f"{variant_id}: HTTP {error.code}; inspect error.json") from None
    except Exception as error:
        save(directory / "uncertain.json", {"error_type": type(error).__name__, "detail": str(error).replace(TOKEN, "[REDACTED]")[:1000]})
        raise RuntimeError(f"{variant_id}: POST outcome uncertain; do not retry blindly") from None
    save(directory / "response.json", compact(value))
    if value.get("background_job_id"):
        save(directory / "job.json", {"background_job_id": value["background_job_id"], "status": value.get("status")})
    save(directory / "usage.json", value.get("usage", {}))
    files = save_images(value, directory)
    print(json.dumps({"id": variant_id, "job": value.get("background_job_id"), "files": files, "usage": value.get("usage")}, ensure_ascii=False), flush=True)


def poll(variant_id: str) -> None:
    variant(variant_id)
    directory = HERE / ("PL" + variant_id)
    if (directory / "image.png").exists():
        print(f"{variant_id}: image ready", flush=True)
        return
    job_path = directory / "job.json"
    if not job_path.exists():
        raise RuntimeError(f"{variant_id}: job receipt missing")
    job_id = json.loads(job_path.read_text(encoding="utf-8"))["background_job_id"]
    value = request("GET", "/background-jobs/" + job_id)
    save(directory / "status.json", compact(value))
    if value.get("usage") or (value.get("last_response") or {}).get("usage"):
        save(directory / "usage.json", value.get("usage") or value["last_response"]["usage"])
    files = save_images(value, directory) if value.get("status") == "completed" else []
    print(json.dumps({"id": variant_id, "status": value.get("status"), "files": files, "usage": value.get("usage") or (value.get("last_response") or {}).get("usage")}, ensure_ascii=False), flush=True)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=["submit", "poll"])
    parser.add_argument("ids", nargs="+")
    args = parser.parse_args()
    for variant_id in args.ids:
        (submit if args.action == "submit" else poll)(variant_id)


if __name__ == "__main__":
    main()
