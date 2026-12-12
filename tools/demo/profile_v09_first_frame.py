"""Measure live v0.9 actions in a fresh copy. The source checkout is never instrumented."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import uuid

from isolate import has_engine_errors
from profile_snapshot_preflight import ROOT, digest, tracked_sources


def insert(source, anchor, before="", after=""):
    """Fail closed on drift instead of silently shifting a timing boundary."""
    lines = source.splitlines(keepends=True)
    index, = [i for i, line in enumerate(lines) if line.strip() == anchor]
    line = lines[index]
    indent = line[:len(line) - len(line.lstrip())]

    def block(body):
        return "".join(indent + part + "\n" for part in body.splitlines())

    lines[index] = block(before) + line + block(after)
    return "".join(lines)


def instrument_worker(src):
    # Only the owning thread touches the timing dictionary between start and join.
    src = insert(src, "var _audit: TransferAudit", after="var _probe: Dictionary = {}")
    src = insert(src, "_audit = TransferAudit.new(session)", after=
                 '_probe = {"slices": [], "roots": [], "owned": Time.get_ticks_usec()}\n'
                 'set_meta(&"first_frame", _probe)')
    poll = "if not _audit.advance(0 if wait else AUDIT_SLICE_USEC): return {}"
    if src.count(poll) != 1:
        raise ValueError("unexpected transfer audit")
    src = src.replace(poll, """var begin := Time.get_ticks_usec()
\t\tvar finished := _audit.advance(0 if wait else AUDIT_SLICE_USEC)
\t\t_probe.slices.append([begin, Time.get_ticks_usec()])
\t\tif not finished: return {}""")
    src = insert(src, "func _run(args: Array) -> Variant:", after="\t_probe.thread = Time.get_ticks_usec()")
    src = insert(src, "result = _session.callv(method, args)",
                 '_session._queue.set_meta(&"profile_roots", _probe.roots)\n_probe.command = Time.get_ticks_usec()',
                 '_probe.executed = Time.get_ticks_usec()\n_session._queue.remove_meta(&"profile_roots")')
    src = insert(src, "_worker_after = ActionPresentationState.capture(_session.state)",
                 after="_probe.captured = Time.get_ticks_usec()")
    src = insert(src, "if plan.prepare(_session): _enemy_plan = plan", after="_probe.planned = Time.get_ticks_usec()")
    src = insert(src, "var result: Variant = _thread.wait_to_finish()", after="_probe.joined = Time.get_ticks_usec()")
    return insert(src, "return completed", before="_probe.ready = Time.get_ticks_usec()")


def instrument_queue(src):
    src = insert(src, "var admission := ActionAdmission.check(command, context, _max_commands, _max_events, _max_depth)",
                 'var timings := {"start": Time.get_ticks_usec(), "steps": []}',
                 'timings.admitted = Time.get_ticks_usec()\ntimings.snapshot = admission.get_meta(&"snapshot", {})')
    src = insert(src, "_execute_entry(entry, receipt, context, event_capacity, effects_ref, effects_expected)",
                 'var step_time := {"start": Time.get_ticks_usec()}', "step_time.executed = Time.get_ticks_usec()")
    src = insert(src, "if capture_presentation and receipt._steps.size() > step_count_before:",
                 before="step_time.checked = Time.get_ticks_usec()")
    src = insert(src, 'if _pending.is_empty() and receipt.status == &"APPLIED" and _attack_policy.finish_deferred_phase():',
                 before="step_time.captured = Time.get_ticks_usec()\ntimings.steps.append(step_time)")
    src = insert(src, "for event in receipt._events:", before="timings.publish = Time.get_ticks_usec()")
    return insert(src, "_processed_event_seq.clear()", before=
                  'timings.published = Time.get_ticks_usec()\nif has_meta(&"profile_roots"):\n'
                  '\tget_meta(&"profile_roots").append(timings)')


def instrument_capture(src):
    for line, label in [
        ("var shape_error := _live_shape_error(state)", "shape"),
        ("var error := _live_structure(state)", "structure"),
        ("var board_result := SimulationSnapshot.capture_board(state.get_board(), [])", "board"),
        ('var board_data := board_result.snapshot._data', "records"),
        ("error = _validate(payload, board_result.snapshot)", "validate"),
        ("var owned_payload: Dictionary = {}", "copy"),
    ]:
        src = insert(src, line, before=("var times := {}\n" if label == "shape" else "") +
                     f"times.{label} = Time.get_ticks_usec()")
    return insert(src, "snapshot._data = _normalize(owned_payload)",
                  after='times.done = Time.get_ticks_usec()\nsnapshot.set_meta(&"parts", times)')


def instrument_admission(src):
    return insert(src, "var capture := ItemSimulationSnapshot.capture(context.get_state(), context.get_unsupported_runtime_ids())",
                  "var started := Time.get_ticks_usec()",
                  'var done := Time.get_ticks_usec()\nif capture.snapshot != null:\n'
                  '\tresult.set_meta(&"snapshot", {"start": started, "done": done, '
                  '"parts": capture.snapshot.get_meta(&"parts")})')


def instrument_session(src):
    return insert(src, "_record_receipt(last_receipt)", "var recording := Time.get_ticks_usec()",
                  'var recorded := Time.get_ticks_usec()\nif _queue.has_meta(&"profile_roots"):\n'
                  '\tvar timing: Dictionary = _queue.get_meta(&"profile_roots").back()\n'
                  '\ttiming.kind = command.get_kind()\n\ttiming.record = recording\n\ttiming.recorded = recorded')


def instrument_ui(src):
    return insert(src, "_presentation_player.play_owned_frames(board_view, _presentation_before, frames, final_state)",
                  "_execution_worker._probe.play = Time.get_ticks_usec()",
                  "_execution_worker._probe.scheduled = Time.get_ticks_usec()")


PROBES = {
    "scripts/demo/battle_execution_worker.gd": instrument_worker,
    "scripts/demo/battle_demo_session.gd": instrument_session,
    "scripts/demo/battle_demo.gd": instrument_ui,
    "scripts/core/actions/action_queue.gd": instrument_queue,
    "scripts/core/actions/action_admission.gd": instrument_admission,
    "scripts/core/actions/item_simulation_snapshot.gd": instrument_capture,
}


def phases(action):
    """Exclusive elapsed intervals, including inter-frame gaps. Nested counters stay separate."""
    p = action["phases"]
    slices, roots = p["slices"], p["roots"]
    steps = [s for r in roots for s in r["steps"]]
    if not roots or len(steps) != len(action["kinds"]) or any(not r["steps"] for r in roots):
        raise ValueError("live roots and playback disagree")
    draw, = [f for f in action["trace"] if f.get("post_us") == action["draw_us"]]
    bounds = [action["start_us"], p["owned"], *(t for pair in slices for t in pair),
              p["thread"], p["command"], p["executed"], p["captured"], p.get("planned", p["captured"]),
              p["joined"], p["ready"], p["play"], p["scheduled"], action["playback_us"],
              draw["pre_us"], action["draw_us"]]
    if bounds != sorted(bounds):
        raise ValueError("invalid timestamps")
    audit = sum(end - start for start, end in slices)
    frames = sum(s["captured"] - s["checked"] for s in steps)
    record = sum(r["recorded"] - r["record"] for r in roots)
    planned = p.get("planned", p["captured"])
    elapsed = {
        "input": p["owned"] - action["start_us"],
        "audit": audit, "audit_gaps": slices[-1][1] - p["owned"] - audit,
        "launch": p["thread"] - slices[-1][1],
        "before": p["command"] - p["thread"],
        "execution": p["executed"] - p["command"] - frames - record,
        "frames": frames, "record": record, "after": p["captured"] - p["executed"],
        "plan_copy": planned - p["captured"], "join": p["joined"] - planned,
        "return": p["ready"] - p["joined"], "hud": p["play"] - p["ready"],
        "player": p["scheduled"] - p["play"], "defer": action["playback_us"] - p["scheduled"],
        "to_pre_draw": draw["pre_us"] - action["playback_us"], "draw": draw["post_us"] - draw["pre_us"],
    }
    total = action["draw_us"] - action["start_us"]
    if min(elapsed.values()) < 0 or sum(elapsed.values()) != total:
        raise ValueError("unaccounted first-frame interval")
    nested = {
        "admission": sum(r["admitted"] - r["start"] for r in roots),
        "snapshot": sum(r["snapshot"]["done"] - r["snapshot"]["start"] for r in roots),
        "entries": sum(s["executed"] - s["start"] for s in steps),
        "checks": sum(s["checked"] - s["executed"] for s in steps),
        "publish": sum(r["published"] - r["publish"] for r in roots),
    }
    parts = ["shape", "structure", "board", "records", "validate", "copy", "done"]
    for start, end in zip(parts, parts[1:]):
        nested[start] = sum(r["snapshot"]["parts"][end] - r["snapshot"]["parts"][start] for r in roots)
    return {"total_us": total, "elapsed_us": elapsed, "nested_us": nested,
            "slices": len(slices), "roots": len(roots), "steps": len(steps)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT_BIN") or shutil.which("godot"))
    parser.add_argument("--screen", default="0")
    parser.add_argument("--control", action="store_true", help="same battle without internal timers")
    parser.add_argument("--request-focus", action="store_true")
    args = parser.parse_args()
    if not args.godot:
        parser.error("Pass --godot or set GODOT_BIN")
    out = ROOT / "test_reports" / ("first-frame-" + uuid.uuid4().hex)
    project = out / "project"
    project.mkdir(parents=True)
    print(out, flush=True)
    manifest = {}
    for name in tracked_sources():
        source = ROOT / name
        if name.startswith("docs/") or not source.is_file():
            continue
        target = project / name
        target.parent.mkdir(parents=True, exist_ok=True)
        data = source.read_bytes()
        manifest[name] = digest(data)
        if name in PROBES and not args.control:
            data = PROBES[name](data.decode("utf-8").replace("\r\n", "\n")).encode("utf-8")
        target.write_bytes(data)
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    summary = {}
    for label in ("import", "startup", "4x3", "2x1"):
        profile = out / label
        profile.mkdir()
        cmd = [args.godot, "--path", str(project)]
        if label == "import":
            cmd += ["--headless", "--import"]
        elif label == "startup":
            cmd += ["--headless", "--quit-after", "3"]
        else:
            cmd += ["--screen", args.screen, "--script", "tools/demo/profile_v09_first_frame.gd", "--"]
            if label == "2x1":
                cmd.append("--shallow")
            if args.request_focus:
                cmd.append("--request-focus")
        log = profile / "game.log"
        with log.open("wb") as stream:
            subprocess.run(cmd, check=True, timeout=300, env=dict(os.environ, APPDATA=str(profile)),
                           stdout=stream, stderr=subprocess.STDOUT)
        output = log.read_text(encoding="utf-8", errors="replace")
        if has_engine_errors(label, output) or "Parse Error" in output:
            raise RuntimeError(f"Godot diagnostics: {log}")
        if label in ("import", "startup"):
            continue
        trace, = profile.rglob("first-frame.json")
        data = json.loads(trace.read_text(encoding="utf-8"))
        if data["failed"] or [r["units"] for r in data["runs"]] != [10, 32] or "FIRST FRAME RESULTS:" not in output:
            raise ValueError(f"incomplete trace: {trace}")
        for row in data["runs"]:
            for name in ("volley", "end_turn"):
                action = row[name]
                key = f"{row['units']}-{label}-{name}"
                other = summary.get(key.replace("2x1", "4x3"))
                if row["projection"] != label or (other and other["outcome"] != action["outcome"]):
                    raise ValueError(f"projection mismatch: {key}")
                summary[key] = {k: action[k] for k in ("outcome", "request_draw_ms", "first_draw_ms")}
                summary[key]["focused"] = all(f["focused"] for f in action["trace"] if f["start_us"] <= action["draw_us"])
                if not args.control:
                    summary[key].update(phases(action))
                print(key, round(action["first_draw_ms"], 1), "ms", flush=True)
    (out / "summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
