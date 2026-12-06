"""Summarize provider receipts without credentials or embedded image payloads."""
import base64
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RAW = Path("D:/Codex/home/generated_images/mannequin-neutral-hand-map-20261206")


def read(name):
    return json.loads((RAW / name).read_text(encoding="utf-8-sig"))


def sanitize(value):
    if isinstance(value, dict):
        return {key: ({"payload_sha256": hashlib.sha256(base64.b64decode(item.split(",")[-1])).hexdigest()} if key == "base64" else sanitize(item)) for key, item in value.items()}
    if isinstance(value, list):
        return [sanitize(item) for item in value]
    return value


jobs = []
for stage, name, accepted in [("pose", "neutral-pose", True), ("attack-v1", "rejected-attack-v1", False), ("attack-v2", "neutral-attack-v2", True), ("equipment", "neutral-dress", True)]:
    job = read(name + "-job.json")
    assert job["status"] == "completed", stage
    admission = read(name + "-admission.json")
    response = job.get("last_response") or {}
    jobs.append({"stage": stage, "job_id": job["id"], "status": job["status"], "selected_for_preview": accepted, "animation_group_id": response.get("animation_group_id"), "usage": job.get("usage"), "billing_usage": response.get("billing_usage"), "admission_generations": admission.get("generations")})
before, after = read("balance-before.json"), read("balance-after.json")
equipment = read("equipment-after.json")
usage = {"balance_before": before, "balance_after": after, "account_delta_generations": before["subscription"]["generations"] - after["subscription"]["generations"], "jobs": jobs, "equipment_running": equipment.get("running"), "note": "Shared account balance delta is not an exclusive task invoice. Equipment admission is separate from completed-job USD0 usage. The rejected first attack is included in costs."}
(ROOT / "usage.json").write_text(json.dumps(usage, indent=2) + "\n", encoding="utf-8")
requests = {name: sanitize(read(name)) for name in ["neutral-pose-request.json", "rejected-attack-v1-request.json", "neutral-attack-v2-request.json", "neutral-dress-request.json"]}
(ROOT / "requests.json").write_text(json.dumps(requests, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"jobs": len(jobs), "status": "completed", "account_delta": usage["account_delta_generations"], "equipment_running": usage["equipment_running"]}))
