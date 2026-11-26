"""Record final isolated results and closeout checks without changing runtime files."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
parser = argparse.ArgumentParser()
parser.add_argument("report", type=Path)
args = parser.parse_args()
timing = json.loads((args.report / "timing.json").read_text(encoding="utf-8"))
assert all(check["status"] == "PASS" for check in timing["checks"].values())
counts = {}
for suite in ["hub_r04_ui", "hub_dashboard"]:
    log = (args.report / (suite + ".log")).read_text(encoding="utf-8")
    match = re.search(r"RESULTS: (\d+) passed, (\d+) failed", log)
    assert match and match[2] == "0", suite
    counts[suite] = {"passed": int(match[1]), "failed": int(match[2])}

def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)

protected = ["scripts/core", "project.godot", "scenes/demo/main_menu.tscn",
             "assets/ui/combat_fonts", "assets/art_presets", "assets/ui/hub/r04_theme.tres",
             "assets/ui/hub/r04/forged-iron.png"]
assert not git("diff", "HEAD", "--", *protected), "Protected file changed"
scene_changes = git("diff", "--name-only", "HEAD", "--", "scenes").decode().splitlines()
assert scene_changes == ["scenes/demo/hub/expedition_dashboard.tscn"], scene_changes
archive = ROOT / "docs/CODEX_HANDOFF.history-20261126-7.md"
old_handoff = git("show", "HEAD:docs/CODEX_HANDOFF.md")
# The archive preserves the original working-tree CRLF bytes, recorded before replacement.
archive_sha = hashlib.sha256(archive.read_bytes()).hexdigest()
assert archive_sha == "04cd3c7a6179e4826bfb5768f69a8fd63505e123c1f66f20d82ea4f56a857299"
assert archive.read_bytes().replace(b"\r\n", b"\n") == old_handoff.replace(b"\r\n", b"\n")
subprocess.run(["git", "diff", "--check"], cwd=ROOT, check=True)

sizes = []
limits = {"AGENTS.md": 5000, "docs/CODEX_HANDOFF.md": 2500,
          "docs/PROJECT_CONTEXT.md": 3500, "docs/CODEX_WORKFLOW.md": 4500}
for path, limit in limits.items():
    before = git("show", "HEAD:" + path).decode().replace("\r\n", "\n")
    after = (ROOT / path).read_text(encoding="utf-8").replace("\r\n", "\n")
    sizes.append({"path": path, "before_chars": len(before), "after_chars": len(after), "limit": limit,
                  "note": "unchanged pre-existing size" if before == after else "updated current task; preserved constraints"})
    if before != after:
        assert len(after) <= limit and len(after) <= len(before) * 1.1, path
(HERE / "input-doc-sizes.json").write_text(json.dumps(sizes, indent=2) + "\n", encoding="utf-8")

data = {
    "base": git("rev-parse", "HEAD").decode().strip(),
    "report": args.report.as_posix(), "checks": timing["checks"], "counts": counts,
    "earlier_report": "test_reports/demo-20807c06863044f8a325595ec1523f1c",
    "earlier_failure": "One new hover assertion ran after a hide/show refresh without new pointer motion; fixed test sends native outside/inside motion and checks DRAW_HOVER_PRESSED. Runtime unchanged.",
    "visual_review": ["1080p hub and selected/unselected tabs", "1440p and 4K canvas scale",
                      "4K native crop", "1024px narrow hub", "mercenaries/smith/deck selection", "selected hover"],
    "protected_diff": "PASS", "prior_handoff_raw_sha256": archive_sha,
    "limits": ["full/core not rerun", "manual F5/Editor/DPI not run", "user art acceptance open"],
}
(HERE / "verification.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(json.dumps({"counts": counts, "protected_diff": "PASS", "archive": "PASS", "doc_sizes": sizes}, ensure_ascii=False))
