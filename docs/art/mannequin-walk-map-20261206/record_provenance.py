"""Keep paid receipts and sanitized input provenance separate from account balance."""
import base64
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RAW = Path("D:/Codex/home/generated_images/mannequin-walk-map-20261206")


def read(name):
    return json.loads((RAW / name).read_text(encoding="utf-8-sig"))


def sanitize(value):
    if isinstance(value, dict):
        return {key: ({"payload_sha256": hashlib.sha256(base64.b64decode(item.split(",")[-1])).hexdigest()} if key == "base64" else sanitize(item)) for key, item in value.items()}
    if isinstance(value, list):
        return [sanitize(item) for item in value]
    return value


jobs = []
for stage, job_name, admission_name in [("walk", "walk-job.json", "walk-custom-admission.json"), ("equipment", "dress-job.json", "dress-admission.json")]:
    job, admission = read(job_name), read(admission_name)
    assert job["status"] == "completed"
    response = job.get("last_response") or {}
    jobs.append({"stage": stage, "job_id": job["id"], "status": job["status"], "animation_group_id": response.get("animation_group_id", admission.get("animation_group_id")), "usage": job.get("usage"), "billing_usage": response.get("billing_usage"), "admission_generations": admission.get("generations")})
before, after, equipment = read("balance-before.json"), read("balance-after.json"), read("equipment-after.json")
assert equipment["running"] == []
usage = {"balance_before": before, "balance_after": after, "account_delta_generations": before["subscription"]["generations"] - after["subscription"]["generations"], "jobs": jobs, "equipment_running": equipment["running"], "rejected_template_request": {"http_status": 422, "job_admitted": False, "reason": "template_action cannot take custom_start_frame/subject_description/initial_pose; custom animation used instead"}, "note": "Shared-account balance delta is not an exclusive invoice. Completed equipment usage USD0 is distinct from its admission cost."}
(ROOT / "usage.json").write_text(json.dumps(usage, indent=2) + "\n", encoding="utf-8")
requests = {name: sanitize(read(name)) for name in ["walk-request.json", "walk-custom-request.json", "dress-request.json"]}
(ROOT / "requests.json").write_text(json.dumps(requests, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"jobs_completed": len(jobs), "account_delta": usage["account_delta_generations"], "equipment_running": equipment["running"]}))
