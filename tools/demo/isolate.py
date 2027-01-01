"""Run the current working-tree demo without importing archived test reports."""
import argparse
import atexit
import ast
import hashlib
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import time
import uuid

from interactive_cache import CacheBusyError, InteractiveCache
from project_retention import mark_completed, prune_projects


def cleanup_test_projects(repo):
    """Report cleanup failures without changing the result of the requested check."""
    result = prune_projects(repo)
    if result["removed"]:
        print("Removed old test project copies:", len(result["removed"]), flush=True)
    for error in result["errors"]:
        print("Test project cleanup warning:", error, flush=True)
    return result


def project_source_names(repo, include_docs=False):
    """Select working-tree sources for both cached and fresh projects."""
    names = subprocess.check_output(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"], cwd=repo
    ).decode().split("\0")
    # Только корневые каталоги исключаются целиком. Вложенные docs остаются частью проекта.
    return [name for name in names if name and not name.startswith(("test_reports/", ".godot/"))
            and (include_docs or not name.startswith("docs/"))]


def run_cached_interactive(repo, godot, screen=None):
    started = time.perf_counter()
    executable = Path(shutil.which(godot) or godot).resolve()
    executable_stat = executable.stat()
    engine = {"path": str(executable), "size": executable_stat.st_size,
              "mtime_ns": executable_stat.st_mtime_ns}
    # Windows console.exe — оболочка. Запускаем сам движок, чтобы PID/ожидание принадлежали игре.
    if os.name == "nt" and executable.name.lower().endswith("_console.exe"):
        runtime = executable.with_name(executable.name[:-len("_console.exe")] + ".exe")
        if runtime.is_file():
            runtime_stat = runtime.stat()
            engine["runtime"] = {"path": str(runtime), "size": runtime_stat.st_size,
                                 "mtime_ns": runtime_stat.st_mtime_ns}
            godot = str(runtime)
    with InteractiveCache(repo, engine) as cache:
        out = repo / "test_reports" / ("demo-" + uuid.uuid4().hex)
        out.mkdir()
        env = os.environ.copy()
        env["APPDATA"] = str(out / "profile")
        Path(env["APPDATA"]).mkdir()
        print(out, flush=True)
        print("Synchronizing interactive project...", flush=True)
        snapshot_started = time.perf_counter()
        names = project_source_names(repo)
        print("Skipping docs/ in cached interactive project.", flush=True)
        manifest = cache.sync(names)
        (out / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
        timing = {"mode": "interactive_cached", "project": str(cache.project),
                  "snapshot_seconds": time.perf_counter() - snapshot_started,
                  "source_sync": cache.stats, "checks": {}, "total_seconds": None}

        def save_timing():
            (out / "timing.json").write_text(json.dumps(timing, indent=2), encoding="utf-8")

        if cache.needs_import:
            print("Importing new or changed resources...", flush=True)
            import_started = time.perf_counter()
            hidden = {}
            if os.name == "nt":
                startup = subprocess.STARTUPINFO()
                startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
                startup.wShowWindow = 0
                hidden = {"startupinfo": startup, "creationflags": subprocess.CREATE_NO_WINDOW}
            try:
                cache.begin_import()
                with (out / "import.log").open("wb") as log:
                    result = subprocess.run([godot, "--path", str(cache.project), "--headless", "--import"],
                                            env=env, stdout=log, stderr=subprocess.STDOUT, timeout=120, **hidden)
                cache.end_import()
                output = (out / "import.log").read_text(encoding="utf-8", errors="replace")
                failed = (result.returncode != 0 or "SCRIPT ERROR" in output or "Parse Error" in output
                          or has_engine_errors("import", output)
                          or any(int(count) > 0 for count in re.findall(r"\b(\d+) failed\b", output)))
                status = "FAIL" if failed else "PASS"
            except (OSError, subprocess.TimeoutExpired) as exc:
                output = str(exc)
                status = "TIMEOUT" if isinstance(exc, subprocess.TimeoutExpired) else "FAIL"
            timing["checks"]["import"] = {"status": status, "elapsed_seconds": time.perf_counter() - import_started}
            save_timing()
            if status != "PASS":
                print("Import failed; game was not started.\n" + output[-4000:], flush=True)
                return 1
        else:
            timing["checks"]["import"] = {"status": "SKIPPED", "elapsed_seconds": 0,
                                          "reason": "Unchanged source mirror and valid cached resources"}
            print("Import cache reused; no import needed.", flush=True)
        class_cache = cache.project / ".godot/global_script_class_cache.cfg"
        if not class_cache.is_file() or "test_reports" in class_cache.read_text(encoding="utf-8"):
            timing["checks"]["import"]["status"] = "FAIL"
            timing["blocked"] = "class cache missing or contains archived scripts"
            save_timing()
            print(timing["blocked"], flush=True)
            return 1
        cache.imported(manifest)
        command = [godot, "--path", str(cache.project)]
        if screen is not None:
            command += ["--screen", str(screen)]
        process = None
        cache.begin_play()
        try:
            # Lease живёт до закрытия игры: следующий запуск не переписывает её исходники.
            with (out / "play.log").open("wb") as log:
                process = subprocess.Popen(command, env=env, stdout=log, stderr=subprocess.STDOUT)
            timing["total_seconds"] = time.perf_counter() - started
            timing["pid"] = process.pid
            save_timing()
            print("Demo window launched, PID", process.pid, "({:.2f}s preparation)".format(timing["total_seconds"]), flush=True)
            exit_code = process.wait()
            if exit_code == 0:
                cache.end_play()
            timing["play_exit_code"] = exit_code
            save_timing()
            return exit_code
        finally:
            # Неизвестный результат Popen оставляет playing: новая попытка не тронет возможную игру.
            if process is not None and process.poll() is None:
                # При Ctrl+C закрываем только дочернюю игру, которую запустил этот launcher.
                if os.name == "nt":
                    subprocess.run(["taskkill", "/PID", str(process.pid), "/T", "/F"],
                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                                   timeout=10, creationflags=subprocess.CREATE_NO_WINDOW)
                else:
                    process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait(timeout=5)


def has_engine_errors(label, output):
    # Единственный подтверждённый ERROR — отказ занятой клетки в negative core test.
    # Разрешение ограничено точной строкой и одним вхождением; leaks не исключаются.
    expected = "ERROR: BattleBoard.add_unit: клетка (2, 2) уже занята"
    lines = output.splitlines()
    if label == "core" and lines.count(expected) == 1:
        lines.remove(expected)
    remaining = "\n".join(lines)
    return "ERROR:" in remaining or re.search(r"WARNING:.*ObjectDB", remaining) is not None


def available_check_labels():
    """Read labels from the real schedule so the CLI cannot drift from it."""
    tree = ast.parse(Path(__file__).read_text(encoding="utf-8"))
    labels = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == "run" and node.args:
            first = node.args[0]
            if isinstance(first, ast.Constant) and isinstance(first.value, str):
                labels.add(first.value)
            elif isinstance(first, ast.Name):
                # Existing batch schedules pass a loop variable into run().
                for loop in ast.walk(tree):
                    if isinstance(loop, ast.For) and isinstance(loop.target, ast.Name) and loop.target.id == first.id:
                        if isinstance(loop.iter, (ast.Tuple, ast.List)):
                            labels.update(item.value for item in loop.iter.elts if isinstance(item, ast.Constant) and isinstance(item.value, str))
    # Infrastructure is mandatory; core still requires explicit selection or --full.
    labels.difference_update({"import", "startup"})
    return sorted(labels)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--check", action="store_true", help="headless import, startup and demo input checks")
    modes.add_argument("--render-check", action="store_true", help="render demo checks and save screenshots")
    parser.add_argument("--full", action="store_true", help="also run the existing core regression")
    parser.add_argument("--only", nargs="+", action="append", metavar="LABEL", help="run only these scheduled checks (requires --check or --render-check; import/startup still run)")
    parser.add_argument("--list-checks", action="store_true", help="print scheduled check labels and exit")
    parser.add_argument("--fresh", action="store_true", help="interactive only: launch a fresh isolated copy without using the play cache")
    parser.add_argument("--include-docs", action="store_true", help="include root docs/ in fresh projects (checks or --fresh only)")
    parser.add_argument("--keep-project", action="store_true", help="preserve this check's project copy from automatic cleanup (checks only)")
    parser.add_argument("--godot", default=os.environ.get("GODOT_BIN"))
    parser.add_argument("--screen", type=int, default=os.environ.get("GODOT_TEST_SCREEN"), help="Godot screen index for windowed runs (or GODOT_TEST_SCREEN)")
    args = parser.parse_args()
    if args.include_docs and not (args.check or args.render_check or args.fresh):
        parser.error("--include-docs requires --check, --render-check or --fresh")
    if args.list_checks:
        print("\n".join(available_check_labels()))
        return
    if args.only and not (args.check or args.render_check):
        parser.error("--only requires --check or --render-check")
    if args.keep_project and not (args.check or args.render_check):
        parser.error("--keep-project requires --check or --render-check")
    if args.fresh and (args.check or args.render_check):
        parser.error("--fresh is interactive only; checks already use fresh copies")
    if args.only and args.full:
        parser.error("--only cannot be combined with --full")
    selected = {label for group in (args.only or []) for label in group}
    visual_gate_triggers = {"current_art_zoom", "art_trial_battle", "battle_view_reuse"}
    if selected.intersection(visual_gate_triggers):
        selected.update({"environment_visual_contract", "unit_visual_contract", "visual_scene_contract", "defender_idle", "defender_idle_clock", "defender_buff",
                         "presentation_consequences", "presentation_environment", "battle_camera_ui", "battle_execution_ui", "defender_death", "defender_death_routes", "defender_cloth_palette", "rogue_cloth_palette", "archer_cloth_palette", "rogue_animations", "rogue_buff", "rogue_death_routes", "archer_idle"})
    unknown = sorted(selected - set(available_check_labels()))
    if unknown:
        parser.error("unknown --only label(s): " + ", ".join(unknown))
    repo = Path(__file__).resolve().parents[2]
    godot = args.godot or shutil.which("godot") or shutil.which("godot4")
    local = Path(r"D:\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe")
    if not godot and local.is_file():
        godot = str(local)
    if not godot:
        parser.error("Set GODOT_BIN or pass --godot with the Godot 4.7 executable path.")
    retention_safe_process = True
    if (args.check or args.render_check) and os.name == "nt":
        # Метка завершения зависит от остановки движка, а не его console-оболочки.
        executable = Path(shutil.which(godot) or godot).resolve()
        if executable.name.lower().endswith("_console.exe"):
            runtime = executable.with_name(executable.name[:-len("_console.exe")] + ".exe")
            if runtime.is_file():
                godot = str(runtime)
            else:
                retention_safe_process = False
    cleanup_before = cleanup_test_projects(repo)
    if not (args.check or args.render_check or args.fresh):
        try:
            code = run_cached_interactive(repo, godot, args.screen)
        except (CacheBusyError, OSError, ValueError, RuntimeError) as exc:
            parser.exit(1, str(exc) + "\n")
        except KeyboardInterrupt:
            parser.exit(130, "Interactive launch interrupted.\n")
        if code:
            raise SystemExit(code)
        return
    out = repo / "test_reports" / ("demo-" + uuid.uuid4().hex)
    total_started = time.perf_counter()
    snapshot_started = total_started
    project = out / "project"
    project.mkdir(parents=True)
    names = project_source_names(repo, include_docs=args.include_docs)
    manifest = []
    for name in sorted(set(names)):
        source = repo / name
        if not source.is_file():
            continue
        target = project / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
        manifest.append({"path": name, "sha256": hashlib.sha256(source.read_bytes()).hexdigest()})
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    timing = {"snapshot_seconds": time.perf_counter() - snapshot_started, "checks": {}, "total_seconds": None,
              "project_cleanup_before": cleanup_before}
    timing_path = out / "timing.json"
    def save_timing():
        timing["total_seconds"] = time.perf_counter() - total_started
        timing_path.write_text(json.dumps(timing, indent=2), encoding="utf-8")
    save_timing()
    atexit.register(save_timing)
    def finish(blocked=None):
        checks = timing["checks"]
        failed = [label for label, check in checks.items() if check["status"] != "PASS"]
        missing = sorted(selected - checks.keys())
        timing["summary"] = {
            "passed": sum(check["status"] == "PASS" for check in checks.values()),
            "failed": sum(check["status"] == "FAIL" for check in checks.values()),
            "timed_out": sum(check["status"] == "TIMEOUT" for check in checks.values()),
            "failed_labels": failed,
            "unexecuted_requested": missing,
            "blocked": blocked,
        }
        save_timing()
        summary = timing["summary"]
        # Метку публикуем только после известных завершений дочерних процессов.
        # Timeout/неизвестный spawn могли оставить живой движок; такие копии не удаляем.
        if (args.check or args.render_check) and retention_safe_process and all(
            check["status"] != "TIMEOUT" and "launch_error" not in check for check in checks.values()
        ):
            try:
                mark_completed(repo, out, keep=args.keep_project)
            except (OSError, ValueError) as exc:
                print("Test project retention warning:", exc, flush=True)
            timing["project_cleanup_after"] = cleanup_test_projects(repo)
            save_timing()
        print("SUMMARY: {passed} passed, {failed} failed, {timed_out} timed out".format(**summary), flush=True)
        if failed:
            print("Failed checks: " + ", ".join(failed), flush=True)
        if missing:
            print("Requested checks were not executed: " + ", ".join(missing), flush=True)
        if blocked:
            print("Blocked: " + blocked, flush=True)
        if failed or missing or blocked:
            raise SystemExit(1)
    env = os.environ.copy()
    env["APPDATA"] = str(out / "profile")
    Path(env["APPDATA"]).mkdir()
    print(out, flush=True)
    hidden = {}
    if os.name == "nt":
        startup = subprocess.STARTUPINFO()
        startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
        startup.wShowWindow = 0
        hidden = {"startupinfo": startup, "creationflags": subprocess.CREATE_NO_WINDOW}

    def run(label, command_args, headless=True, legacy=False):
        # Импорт и запуск сцены обязательны для targeted режима: так выбранный тест проверяет рабочий проект.
        if args.only and label not in selected and label not in ("import", "startup"):
            return
        check_started = time.perf_counter()
        command = [godot, "--path", str(project)]
        if headless:
            command.append("--headless")
        elif args.screen is not None:
            command += ["--screen", str(args.screen)]
        command += command_args
        timed_out = False
        launch_error = None
        try:
            with (out / (label + ".log")).open("wb") as log:
                result = subprocess.run(command, env=env, stdout=log, stderr=subprocess.STDOUT,
                                        timeout=600 if legacy or label in ("balance_v09_full_battles", "battle_v09_pacing") else 120, **hidden)
        except subprocess.TimeoutExpired:
            timed_out = True
            result = None
        except OSError as exc:
            launch_error = str(exc)
            result = None
        output = (out / (label + ".log")).read_text(encoding="utf-8", errors="replace")
        invalid = timed_out or launch_error is not None or result.returncode != 0 or "SCRIPT ERROR" in output or "Parse Error" in output
        # Старый core получает лишь больший timeout, а не освобождение от diagnostics.
        invalid = invalid or has_engine_errors(label, output)
        invalid = invalid or any(int(count) > 0 for count in re.findall(r"\b(\d+) failed\b", output))
        if label in ("demo", "battle", "forecast", "guard", "healing", "summon", "summon_snapshot", "attack_calculation", "attack_d1", "armor_calculation", "armor_snapshot", "armor_integration", "armor_recovery", "armor_ui"):
            marker = {"demo": "DEMO RESULTS:", "battle": "BATTLE RESULTS:", "forecast": "FORECAST RESULTS:", "guard": "GUARD RESULTS:", "healing": "HEALING RESULTS:", "summon": "SUMMON RESULTS:", "summon_snapshot": "SUMMON SNAPSHOT RESULTS:", "attack_calculation": "D1 CALCULATION RESULTS:", "attack_d1": "D1 INTEGRATION RESULTS:", "armor_calculation": "ARMOR RESULTS:", "armor_snapshot": "ARMOR SNAPSHOT RESULTS:", "armor_integration": "ARMOR INTEGRATION RESULTS:", "armor_recovery": "ARMOR RECOVERY RESULTS:", "armor_ui": "ARMOR UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if legacy:
            invalid = invalid or re.search(r"\b0 failed\b", output) is None
        if label in ("fractional_armor_hit", "status_contributions", "character_attributes_v1", "movement_path_style_ui", "reachable_paths", "movement_route_map", "movement_route_latency_ui", "attack_target_marker_ui", "attack_target_marker_scale"):
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "movement_path_style":
            invalid = invalid or "MOVEMENT PATH STYLE:" not in output or ", 0 failed" not in output
        if label in ("hub_scene_authoring", "hub_dashboard", "hub_sections", "hub_mercenaries", "hub_smith", "hub_development", "hub_deck", "hub_party_order", "hub_approved_ui", "hub_card_presentation", "hub_r04_ui"):
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "battle_hud_authoring":
            invalid = invalid or "BATTLE HUD AUTHORING RESULTS:" not in output or ", 0 failed" not in output
        if label == "unit_vital_bars":
            invalid = invalid or "UNIT VITAL BARS RESULTS:" not in output or ", 0 failed" not in output
        if label == "battle_hud_input":
            invalid = invalid or "BATTLE HUD INPUT RESULTS:" not in output or ", 0 failed" not in output
        if label == "battle_character_card":
            invalid = invalid or "BATTLE CHARACTER CARD RESULTS:" not in output or ", 0 failed" not in output
        if label in ("passive_opportunist", "raised_shield", "raise_shields", "shieldbearer_profile", "shieldbearer_ui", "warrior_class", "warrior_recovery", "warrior_visuals", "shieldbearer_palette", "character_skins", "character_skins_hub", "mage_archer_skins", "character_coverage", "class_showcase", "class_showcase_ui", "sick_hobgoblin", "tamed_troglodyte_visual", "troglodyte_cannibalism_presentation", "animation_timing", "unit_creature_identity", "tamed_troglodyte", "trog", "trog_presentation", "fresh_corpses", "fresh_remains_visual", "remains_hover_badge"):
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "hero_direct_progression":
            invalid = invalid or "HERO DIRECT PROGRESSION RESULTS:" not in output or ", 0 failed" not in output
        if label in ("balance_v09_hit_calculation", "balance_v09_armor_runtime", "balance_v09_attack"):
            marker = {"balance_v09_hit_calculation": "BALANCE V09 HIT RESULTS:", "balance_v09_armor_runtime": "BALANCE V09 RUNTIME RESULTS:", "balance_v09_attack": "BALANCE V09 ATTACK RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("balance_v09_equilibrium", "balance_v09_control_state", "balance_v09_spatial"):
            marker = {"balance_v09_equilibrium": "BALANCE V09 EQUILIBRIUM RESULTS:", "balance_v09_control_state": "BALANCE V09 CONTROL STATE RESULTS:", "balance_v09_spatial": "BALANCE V09 SPATIAL RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "balance_v09_hit_integration":
            invalid = invalid or "BALANCE V09 HIT INTEGRATION RESULTS:" not in output or ", 0 failed" not in output
        if label in ("balance_v09_poison", "balance_v09_statuses"):
            marker = "BALANCE V09 POISON RESULTS:" if label == "balance_v09_poison" else "BALANCE V09 STATUSES RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("balance_v09_protection", "balance_v09_protection_runtime"):
            marker = "BALANCE V09 PROTECTION:" if label == "balance_v09_protection" else "BALANCE V09 PROTECTION RUNTIME:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("balance_v09_cover", "balance_v09_cover_runtime"):
            marker = "BALANCE V09 COVER RESULTS:" if label == "balance_v09_cover" else "BALANCE V09 COVER RUNTIME RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "balance_v09_cover_geometry":
            invalid = invalid or "BALANCE V09 COVER GEOMETRY RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_reactions":
            invalid = invalid or "BALANCE V09 REACTIONS RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_temporary_move":
            invalid = invalid or "BALANCE V09 TEMPORARY MOVE RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_movement_actions":
            invalid = invalid or "BALANCE V09 MOVEMENT ACTIONS RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_fighter":
            invalid = invalid or "BALANCE V09 FIGHTER RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_class_passives":
            invalid = invalid or "BALANCE V09 CLASS PASSIVES RESULTS:" not in output or ", 0 failed" not in output
        if label == "class_v09_state":
            invalid = invalid or "CLASS V09 STATE RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_fire_arrow":
            invalid = invalid or "BALANCE V09 FIRE ARROW RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_mage_support":
            invalid = invalid or "BALANCE V09 MAGE SUPPORT RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_class_attacks":
            invalid = invalid or "BALANCE V09 CLASS ATTACKS RESULTS:" not in output or ", 0 failed" not in output
        if label == "class_v09_effects":
            invalid = invalid or "CLASS V09 EFFECTS RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_class_effects":
            invalid = invalid or "BALANCE V09 CLASS EFFECTS RESULTS:" not in output or ", 0 failed" not in output
        if label == "balance_v09_root_shot":
            invalid = invalid or "BALANCE V09 ROOT SHOT RESULTS:" not in output or ", 0 failed" not in output
        if label in ("class_v09_series_rules", "balance_v09_class_series", "balance_v09_series_edges"):
            invalid = invalid or label.replace("_", " ").upper() + " RESULTS:" not in output or ", 0 failed" not in output
        if label in ("class_v09_equipment", "balance_v09_equipment", "balance_v09_equipment_edges"):
            invalid = invalid or label.replace("_", " ").upper() + " RESULTS:" not in output or ", 0 failed" not in output
        if label in ("hub_v09_ui", "hub_v09_migration_ui"):
            invalid = invalid or label.replace("_", " ").upper() + " RESULTS:" not in output or ", 0 failed" not in output
        if label in ("hero_progression", "hero_hub", "hero_hub_ui", "hero_hub_playthrough"):
            marker = {"hero_progression": "HERO PROGRESSION RESULTS:", "hero_hub": "HERO HUB RESULTS:", "hero_hub_ui": "HERO HUB UI RESULTS:", "hero_hub_playthrough": "HERO HUB PLAYTHROUGH RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label.startswith("expedition_") or label == "battle_artifact_snapshot":
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "ally_transit":
            invalid = invalid or "ALLY TRANSIT RESULTS:" not in output or ", 0 failed" not in output
        if label in ("balance_recovery", "integer_balance", "compact_forecast", "reaction_bonus", "balance_v09_rules", "balance_v09_recovery"):
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("attack_modifiers", "critical_control", "control_ui"):
            marker = {"attack_modifiers": "ATTACK MODIFIERS RESULTS:", "critical_control": "Critical control:", "control_ui": "CONTROL UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("summon_definition", "summon_definition_ui"):
            invalid = invalid or "M1 RESULTS:" not in output or ", 0 failed" not in output
        if label == "item_use":
            invalid = invalid or "ITEM USE RESULTS:" not in output or ", 0 failed" not in output
        if label == "click_attack":
            invalid = invalid or "CLICK ATTACK RESULTS:" not in output or ", 0 failed" not in output
        if label in ("item_forecast", "item_forecast_ui"):
            marker = "ITEM FORECAST RESULTS:" if label == "item_forecast" else "ITEM FORECAST UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("move_forecast", "move_forecast_ui"):
            marker = "MOVE FORECAST RESULTS:" if label == "move_forecast" else "MOVE FORECAST UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("raise_forecast", "raise_forecast_ui"):
            marker = "RAISE FORECAST RESULTS:" if label == "raise_forecast" else "RAISE FORECAST UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("guard_forecast", "guard_forecast_ui"):
            marker = "GUARD FORECAST RESULTS:" if label == "guard_forecast" else "GUARD FORECAST UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("core_combinations", "core_combination_turns"):
            marker = "CORE COMBINATIONS RESULTS:" if label == "core_combinations" else "CORE COMBINATION TURNS RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("core_combination_session", "core_combination_ui"):
            marker = "CORE COMBINATION SESSION RESULTS:" if label == "core_combination_session" else "CORE COMBINATION UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("core_batch", "core_batch_ui", "summon_composition"):
            marker = {"core_batch": "CORE BATCH RESULTS:", "core_batch_ui": "CORE BATCH UI RESULTS:", "summon_composition": "SUMMON COMPOSITION RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("snapshot_walk", "unit_snapshot_performance"):
            marker = "SNAPSHOT WALK RESULTS:" if label == "snapshot_walk" else "UNIT SNAPSHOT PERFORMANCE RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "battle_event_text":
            invalid = invalid or "BATTLE EVENT TEXT RESULTS:" not in output or ", 0 failed" not in output
        if label in ("surround_damage", "surround_damage_calculation"):
            marker = "SURROUND DAMAGE RESULTS:" if label == "surround_damage" else "SURROUND DAMAGE CALCULATION RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "battle_inspection_text":
            invalid = invalid or "BATTLE INSPECTION TEXT RESULTS:" not in output or ", 0 failed" not in output
        if label == "battle_forecast_text":
            invalid = invalid or "BATTLE FORECAST TEXT RESULTS:" not in output or ", 0 failed" not in output
        if label == "battle_action_descriptors":
            invalid = invalid or "BATTLE ACTION DESCRIPTORS RESULTS:" not in output or ", 0 failed" not in output
        if label == "battle_mage_presenter":
            invalid = invalid or "BATTLE MAGE PRESENTER RESULTS:" not in output or ", 0 failed" not in output
        if label in ("battle_execution_worker", "battle_execution_ui"):
            marker = "BATTLE EXECUTION WORKER RESULTS:" if label == "battle_execution_worker" else "BATTLE EXECUTION UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("battle_forecast_preparation_worker", "battle_forecast_preparation_ui", "battle_forecast_freshness", "battle_magic_freshness_ui", "battle_magic_mode_refresh", "battle_pointer_pick"):
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "board_audit_probe":
            invalid = invalid or "BOARD AUDIT PROBE RESULTS:" not in output or ", 0 failed" not in output or "BOARD AUDIT PROBE DONE" not in output
        if label == "board_clone_probe":
            invalid = invalid or "BOARD CLONE PROBE RESULTS:" not in output or ", 0 failed" not in output or "BOARD CLONE PROBE DONE" not in output
        if label == "item_graph_clone_probe":
            invalid = invalid or "ITEM GRAPH CLONE RESULTS:" not in output or ", 0 failed" not in output or "ITEM GRAPH CLONE DONE" not in output
        if label == "forecast_clone_probe":
            invalid = invalid or "FORECAST CLONE RESULTS:" not in output or ", 0 failed" not in output or "FORECAST CLONE DONE" not in output or "WARNING:" in output
        if label in ("current_schema_boundary", "action_event_validator", "forecast_definition_copy", "forecast_restore_isolation", "restore_vitals"):
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output or "WARNING:" in output
        if label in ("archer_idle", "archer_cloth_palette", "rogue_animations", "rogue_buff", "rogue_death_routes", "defender_buff", "defender_death", "defender_death_routes", "defender_idle", "defender_idle_clock", "defender_cloth_palette", "rogue_cloth_palette", "current_art_zoom", "art_trial_battle", "dungeon_room_comparison", "acid_tile_animation", "biome_showcase_layout", "presentation_capture", "battle_presentation", "presentation_foundation", "presentation_contact", "presentation_attack_styles", "presentation_consequences", "presentation_push_slide", "presentation_environment", "presentation_ranged", "presentation_mage", "presentation_reactions", "presentation_status", "battle_board_camera", "battle_camera_ui", "battle_view_reuse", "four_slot_bar", "battle_panels", "environment_visual_contract", "unit_visual_contract", "visual_scene_contract", "battle_action_performance", "battle_v09_pacing", "battle_soak_performance", "battle_polygon_batch", "battle_presentation_owned", "battle_motion_pose"):
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "battle_soak_planner":
            invalid = invalid or "BATTLE SOAK PLANNER RESULTS:" not in output or ", 0 failed" not in output
        if label == "battle_interactive_soak":
            invalid = invalid or "BATTLE SOAK PERFORMANCE RESULTS:" not in output or ", 0 failed" not in output
        if label in ("snapshot_value_copy", "live_snapshot_capture", "summon_checkpoint"):
            marker = {"snapshot_value_copy": "SNAPSHOT VALUE COPY RESULTS:", "live_snapshot_capture": "LIVE SNAPSHOT CAPTURE RESULTS:", "summon_checkpoint": "SUMMON CHECKPOINT RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("mage_r14", "battle_mage_bar", "spell_shield", "presentation_support"):
            marker = label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("counterattack", "counterattack_ui"):
            marker = "COUNTERATTACK RESULTS:" if label == "counterattack" else "COUNTERATTACK UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "equipment_attacks":
            invalid = invalid or "EQUIPMENT ATTACKS RESULTS:" not in output or ", 0 failed" not in output
        if label in ("combat_perks_state", "core_reactions", "core_reactions_ui"):
            marker = {"combat_perks_state": "COMBAT PERKS STATE RESULTS:", "core_reactions": "CORE REACTIONS RESULTS:", "core_reactions_ui": "CORE REACTIONS UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("action_forecast_worker", "action_async_ui"):
            marker = "ACTION FORECAST WORKER RESULTS:" if label == "action_forecast_worker" else "ACTION ASYNC UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("action_clone_worker", "action_clone_ui"):
            marker = "ACTION FORECAST WORKER RESULTS:" if label == "action_clone_worker" else "ACTION ASYNC UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("turn_forecast", "turn_forecast_ui"):
            marker = "TURN FORECAST RESULTS:" if label == "turn_forecast" else "TURN FORECAST UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("safe_retreat", "safe_retreat_ui"):
            marker = "SAFE RETREAT RESULTS:" if label == "safe_retreat" else "SAFE RETREAT UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "safe_retreat_integration":
            invalid = invalid or "SAFE RETREAT INTEGRATION RESULTS:" not in output or ", 0 failed" not in output
        if label in ("push_chain", "push_chain_reactions", "push_chain_ui"):
            marker = {"push_chain": "PUSH CHAIN RESULTS:", "push_chain_reactions": "PUSH CHAIN REACTIONS RESULTS:", "push_chain_ui": "PUSH CHAIN UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("ability_catalog", "mage_cooldowns", "mage_guards", "mage_ui"):
            marker = {"ability_catalog": "ABILITY CATALOG RESULTS:", "mage_cooldowns": "MAGE COOLDOWNS RESULTS:", "mage_guards": "MAGE GUARDS RESULTS:", "mage_ui": "MAGE UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("return_effects", "mage_return", "host_anchor_view", "host_corpse_input", "host_reselection_ui", "host_card_geometry", "host_cards", "host_expedition", "host_selection", "host_ui", "host_glow", "mage_deck_models", "deck_ability_state", "mage_deck_expedition", "mage_deck_battle", "mage_deck_playthrough", "mage_deck_ui"):
            marker = "MAGE DECK MODEL RESULTS:" if label == "mage_deck_models" else label.replace("_", " ").upper() + " RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "poison":
            invalid = invalid or "POISON RESULTS:" not in output or ", 0 failed" not in output
        if label in ("acid", "hazards", "hazards_ui", "trap_feedback"):
            invalid = invalid or label.replace("_", " ").upper() + " RESULTS:" not in output or ", 0 failed" not in output
        if label in ("status_models", "status_snapshots", "status_effects", "status_ui"):
            marker = {"status_models": "STATUS STATE MODEL RESULTS:", "status_snapshots": "ELEMENTAL SNAPSHOT RESULTS:", "status_effects": "STATUS EFFECTS RESULTS:", "status_ui": "STATUS EFFECTS UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label == "core_readiness_status":
            invalid = invalid or "CORE READINESS STATUS RESULTS:" not in output or ", 0 failed" not in output
        if label == "enemy_first":
            invalid = invalid or "ENEMY FIRST RESULTS:" not in output or ", 0 failed" not in output
        if label in ("collapse_state", "collapse_phase", "collapse_ui"):
            marker = {"collapse_state": "COLLAPSE STATE RESULTS:", "collapse_phase": "COLLAPSE PHASE RESULTS:", "collapse_ui": "COLLAPSE UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("attack_forecast_worker", "attack_async_ui", "spatial_guard_stats"):
            marker = {"attack_forecast_worker": "ATTACK FORECAST WORKER RESULTS:", "attack_async_ui": "ATTACK ASYNC UI RESULTS:", "spatial_guard_stats": "SPATIAL GUARD STATS RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("control_perks_codec", "control_package", "control_package_ui"):
            marker = {"control_perks_codec": "CONTROL PERKS CODEC RESULTS:", "control_package": "CONTROL PACKAGE RESULTS:", "control_package_ui": "CONTROL PACKAGE UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("entangle_attack", "entangle_ui"):
            marker = "ENTANGLE ATTACK RESULTS:" if label == "entangle_attack" else "ENTANGLE UI RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label in ("piercing_calculation", "piercing"):
            marker = "ARMOR PIERCING CALCULATION RESULTS:" if label == "piercing_calculation" else "ARMOR PIERCING RESULTS:"
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label.startswith("bleeding"):
            marker = {"bleeding": "BLEEDING RESULTS:", "bleeding_snapshot": "BLEEDING SNAPSHOT RESULTS:", "bleeding_ui": "BLEEDING UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label.startswith("d4_"):
            marker = {"d4_run": "D4 RUN RESULTS:", "d4_integration": "D4 INTEGRATION RESULTS:", "d4_ui": "D4 UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        if label.startswith("d5_"):
            marker = {"d5_state": "D5 STATE RESULTS:", "d5_integration": "D5 INTEGRATION RESULTS:", "d5_ui": "D5 UI RESULTS:"}[label]
            invalid = invalid or marker not in output or ", 0 failed" not in output
        elapsed = time.perf_counter() - check_started
        timing["checks"][label] = {"elapsed_seconds": elapsed, "status": "TIMEOUT" if timed_out else ("FAIL" if invalid else "PASS")}
        if launch_error:
            timing["checks"][label]["launch_error"] = launch_error
        save_timing()
        print(label, "TIMEOUT" if timed_out else ("FAIL" if invalid else "PASS"), "({:.2f}s)".format(elapsed), flush=True)
        if invalid:
            print(launch_error or output[-4000:])
        return not invalid

    if not run("import", ["--import"]):
        finish("import failed; dependent checks were not started")
    cache_path = project / ".godot/global_script_class_cache.cfg"
    if not cache_path.is_file() or "test_reports" in cache_path.read_text(encoding="utf-8"):
        timing["checks"]["import"]["status"] = "FAIL"
        finish("class cache missing or contains archived scripts")
    if args.check or args.render_check:
        if not run("startup", ["--quit-after", "3"]):
            finish("startup failed; dependent checks were not started")
        run("presentation_capture", ["--script", "tests/test_presentation_capture.gd"])
        run("battle_view_reuse", ["--script", "tests/test_battle_view_reuse.gd"], headless=not args.render_check)
        run("environment_visual_contract", ["--script", "tests/test_environment_visual_contract.gd"], headless=not args.render_check)
        run("unit_visual_contract", ["--script", "tests/test_unit_visual_contract.gd"], headless=not args.render_check)
        run("defender_idle_clock", ["--script", "tests/test_defender_idle_clock.gd"])
        idle_args = ["--script", "tests/test_defender_idle.gd"]
        if args.render_check:
            idle_captures = out / "defender-idle-screenshots"
            idle_captures.mkdir()
            idle_args += ["--", "--captures=" + str(idle_captures)]
        run("defender_idle", idle_args, headless=not args.render_check)
        buff_args = ["--script", "tests/test_defender_buff.gd"]
        if args.render_check:
            buff_captures = out / "defender-buff-screenshots"
            buff_captures.mkdir()
            buff_args += ["--", "--captures=" + str(buff_captures)]
        run("defender_buff", buff_args, headless=not args.render_check)
        death_args = ["--script", "tests/test_defender_death.gd"]
        if args.render_check:
            death_captures = out / "defender-death-screenshots"
            death_captures.mkdir()
            death_args += ["--", "--captures=" + str(death_captures)]
        run("defender_death", death_args, headless=not args.render_check)
        death_routes_args = ["--script", "tests/test_defender_death_routes.gd"]
        if args.render_check:
            death_routes_captures = out / "defender-death-routes-screenshots"
            death_routes_captures.mkdir()
            death_routes_args += ["--", "--captures=" + str(death_routes_captures)]
        run("defender_death_routes", death_routes_args, headless=not args.render_check)
        cloth_args = ["--script", "tests/test_defender_cloth_palette.gd"]
        if args.render_check:
            cloth_captures = out / "defender-cloth-screenshots"
            cloth_captures.mkdir()
            cloth_args += ["--", "--captures=" + str(cloth_captures)]
        run("defender_cloth_palette", cloth_args, headless=not args.render_check)
        rogue_cloth_args = ["--script", "tests/test_rogue_cloth_palette.gd"]
        if args.render_check:
            rogue_cloth_captures = out / "rogue-cloth-screenshots"
            rogue_cloth_captures.mkdir()
            rogue_cloth_args += ["--", "--captures=" + str(rogue_cloth_captures)]
        run("rogue_cloth_palette", rogue_cloth_args, headless=not args.render_check)
        rogue_args = ["--script", "tests/test_rogue_animations.gd"]
        rogue_buff_args = ["--script", "tests/test_defender_buff.gd", "--", "--rogue"]
        rogue_death_args = ["--script", "tests/test_defender_death_routes.gd", "--", "--rogue"]
        if args.render_check:
            rogue_captures = out / "rogue-screenshots"
            rogue_captures.mkdir()
            (rogue_captures / "death").mkdir()
            rogue_args += ["--", "--captures=" + str(rogue_captures)]
            rogue_buff_args += ["--captures=" + str(rogue_captures / "buff")]
            rogue_death_args += ["--captures=" + str(rogue_captures / "death")]
        run("rogue_animations", rogue_args, headless=not args.render_check)
        run("rogue_buff", rogue_buff_args, headless=not args.render_check)
        run("rogue_death_routes", rogue_death_args, headless=not args.render_check)
        archer_args = ["--script", "tests/test_archer_idle.gd"]
        if args.render_check:
            archer_captures = out / "archer-idle-screenshots"
            archer_captures.mkdir()
            archer_args += ["--", "--captures=" + str(archer_captures)]
        run("archer_idle", archer_args, headless=not args.render_check)
        archer_cloth_args = ["--script", "tests/test_archer_cloth_palette.gd"]
        if args.render_check:
            archer_cloth_captures = out / "archer-cloth-screenshots"
            archer_cloth_captures.mkdir()
            archer_cloth_args += ["--", "--captures=" + str(archer_cloth_captures)]
        run("archer_cloth_palette", archer_cloth_args, headless=not args.render_check)
        run("visual_scene_contract", ["--script", "tests/test_visual_scene_contract.gd"], headless=not args.render_check)
        run("battle_action_performance", ["--script", "tests/test_battle_action_performance.gd"], headless=not args.render_check)
        run("battle_soak_planner", ["--script", "tests/test_battle_soak_planner.gd"], headless=True)
        run("battle_polygon_batch", ["--script", "tests/test_battle_polygon_batch.gd"], headless=not args.render_check)
        run("battle_presentation_owned", ["--script", "tests/test_battle_presentation_owned.gd"], headless=not args.render_check)
        run("battle_motion_pose", ["--script", "tests/test_battle_motion_pose.gd"], headless=not args.render_check)
        # Длительный GPU soak включается явно: обычный набор не удлиняем на минуты.
        if "battle_v09_pacing" in selected:
            run("battle_v09_pacing", ["--script", "tests/test_battle_v09_pacing.gd"], headless=not args.render_check)
        if args.only and "battle_soak_performance" in args.only:
            run("battle_soak_performance", ["--script", "tests/test_battle_soak_performance.gd", "--", "--units=32"], headless=not args.render_check)
        if args.only and "battle_interactive_soak" in args.only:
            run("battle_interactive_soak", ["--script", "tests/test_battle_interactive_soak.gd", "--", "--units=32", "--rounds=5", "--idle-frames=120"], headless=not args.render_check)
        presentation_args = ["--script", "tests/test_battle_presentation.gd"]
        if args.render_check:
            presentation_captures = out / "presentation-screenshots"
            presentation_captures.mkdir()
            presentation_args += ["--", "--captures=" + str(presentation_captures)]
        run("battle_presentation", presentation_args, headless=not args.render_check)
        foundation_args = ["--script", "tests/test_presentation_foundation.gd"]
        if args.render_check:
            foundation_captures = out / "foundation-screenshots"
            foundation_captures.mkdir()
            foundation_args += ["--", "--captures=" + str(foundation_captures)]
        run("presentation_foundation", foundation_args, headless=not args.render_check)
        art_trial_args = ["--script", "tests/test_art_trial_battle.gd"]
        if args.render_check:
            art_trial_captures = out / "art-trial-screenshots"
            art_trial_captures.mkdir()
            art_trial_args += ["--", "--captures=" + str(art_trial_captures)]
        run("art_trial_battle", art_trial_args, headless=not args.render_check)
        run("biome_showcase_layout", ["--script", "tests/test_biome_showcase_layout.gd"])
        dungeon_args = ["--script", "tests/test_dungeon_room_comparison.gd"]
        if args.render_check:
            dungeon_captures = out / "dungeon-room-comparison-screenshots"
            dungeon_captures.mkdir()
            dungeon_args += ["--", "--captures=" + str(dungeon_captures)]
        run("dungeon_room_comparison", dungeon_args, headless=not args.render_check)
        acid_animation_args = ["--script", "tests/test_acid_tile_animation.gd"]
        if args.render_check:
            acid_captures = out / "acid-tile-animation-screenshots"
            acid_captures.mkdir()
            acid_animation_args += ["--", "--captures=" + str(acid_captures)]
        run("acid_tile_animation", acid_animation_args, headless=not args.render_check)
        fire_animation_args = ["--script", "tests/test_fire29_animation.gd"]
        if args.render_check:
            fire_captures = out / "fire29-animation-screenshots"
            fire_captures.mkdir()
            fire_animation_args += ["--", "--captures=" + str(fire_captures)]
        run("fire29_animation", fire_animation_args, headless=not args.render_check)
        fire_overlap_args = ["--script", "tests/test_fire29_overlap.gd"]
        if args.render_check:
            fire_overlap_captures = out / "fire29-overlap-screenshots"
            fire_overlap_captures.mkdir()
            fire_overlap_args += ["--", "--captures=" + str(fire_overlap_captures)]
        run("fire29_overlap", fire_overlap_args, headless=not args.render_check)
        current_art_args = ["--script", "tests/test_current_art_zoom.gd"]
        if args.render_check:
            current_art_captures = out / "current-art-screenshots"
            current_art_captures.mkdir()
            current_art_args += ["--", "--captures=" + str(current_art_captures)]
        run("current_art_zoom", current_art_args, headless=not args.render_check)
        status_args = ["--script", "tests/test_presentation_status.gd"]
        if args.render_check:
            status_captures = out / "presentation-status-screenshots"
            status_captures.mkdir()
            status_args += ["--", "--captures=" + str(status_captures)]
        run("presentation_status", status_args, headless=not args.render_check)
        condition_args = ["--script", "tests/test_battle_condition_icons.gd"]
        if args.render_check:
            condition_captures = out / "condition-icon-screenshots"
            condition_captures.mkdir()
            condition_args += ["--", "--captures=" + str(condition_captures)]
        run("battle_condition_icons", condition_args, headless=not args.render_check)
        counter_args = ["--script", "tests/test_status_counter_layout.gd"]
        if args.render_check:
            counter_captures = out / "status-counter-screenshots"
            counter_captures.mkdir()
            counter_args += ["--", "--captures=" + str(counter_captures)]
        run("status_counter_layout", counter_args, headless=not args.render_check)
        vital_args = ["--script", "tests/test_unit_vital_bars.gd"]
        if args.render_check:
            vital_captures = out / "unit-vital-bars-screenshots"
            vital_captures.mkdir()
            vital_args += ["--", "--captures=" + str(vital_captures)]
        run("unit_vital_bars", vital_args, headless=not args.render_check)
        run("four_slot_bar", ["--script", "tests/test_four_slot_bar.gd"])
        panel_args = ["--script", "tests/test_battle_panels.gd"]
        if args.render_check:
            panel_captures = out / "battle-panel-screenshots"
            panel_captures.mkdir()
            panel_args += ["--", "--captures=" + str(panel_captures)]
        run("battle_panels", panel_args, headless=not args.render_check)
        run("battle_mage_bar", ["--script", "tests/test_battle_mage_bar.gd"])
        mage_r14_args = ["--script", "tests/test_mage_r14.gd"]
        if args.render_check:
            mage_r14_captures = out / "mage-r14-screenshots"
            mage_r14_captures.mkdir()
            mage_r14_args += ["--", "--captures=" + str(mage_r14_captures)]
        run("mage_r14", mage_r14_args, headless=not args.render_check)
        run("spell_shield", ["--script", "tests/test_spell_shield.gd"])
        run("passive_opportunist", ["--script", "tests/test_passive_opportunist.gd"])
        run("raised_shield", ["--script", "tests/test_raised_shield_state.gd"])
        run("raise_shields", ["--script", "tests/test_raise_shields.gd"])
        run("shieldbearer_profile", ["--script", "tests/test_shieldbearer_profile.gd"])
        run("warrior_class", ["--script", "tests/test_warrior_class.gd"])
        run("warrior_recovery", ["--script", "tests/test_warrior_recovery.gd"])
        run("warrior_visuals", ["--script", "tests/test_warrior_visuals.gd"], headless=not args.render_check)
        run("class_showcase", ["--script", "tests/test_class_showcase.gd"])
        showcase_ui_args = ["--script", "tests/test_class_showcase_ui.gd"]
        if args.render_check:
            showcase_ui_args += ["--", "--captures=" + str(out / "class-showcase-screenshots")]
        run("class_showcase_ui", showcase_ui_args, headless=not args.render_check)
        for skin_label in ("character_skins_hub", "character_skins", "mage_archer_skins", "sick_hobgoblin", "tamed_troglodyte_visual", "troglodyte_cannibalism_presentation", "animation_timing", "unit_creature_identity", "tamed_troglodyte", "trog", "trog_presentation", "fresh_corpses", "fresh_remains_visual", "remains_hover_badge"):
            skin_args = ["--script", "tests/test_" + skin_label + ".gd"]
            if args.render_check:
                skin_args += ["--", "--captures=" + str(out / "character-skins-screenshots")]
            run(skin_label, skin_args, headless=not args.render_check)
        run("shieldbearer_palette", ["--script", "tests/test_shieldbearer_palette.gd"], headless=not args.render_check)
        run("character_coverage", ["--script", "tests/test_character_coverage.gd"], headless=not args.render_check)
        shieldbearer_args = ["--script", "tests/test_shieldbearer_ui.gd"]
        if args.render_check:
            shieldbearer_captures = out / "shieldbearer-screenshots"
            shieldbearer_captures.mkdir()
            shieldbearer_args += ["--", "--captures=" + str(shieldbearer_captures)]
        run("shieldbearer_ui", shieldbearer_args, headless=not args.render_check)
        support_args = ["--script", "tests/test_presentation_support.gd"]
        if args.render_check:
            support_captures = out / "support-presentation-screenshots"
            support_captures.mkdir()
            support_args += ["--", "--captures=" + str(support_captures)]
        run("presentation_support", support_args, headless=not args.render_check)
        run("battle_damage_feedback", ["--script", "tests/test_battle_damage_feedback.gd"])
        contact_args = ["--script", "tests/test_presentation_contact.gd"]
        if args.render_check:
            contact_captures = out / "contact-screenshots"
            contact_captures.mkdir()
            contact_args += ["--", "--captures=" + str(contact_captures)]
        run("presentation_contact", contact_args, headless=not args.render_check)
        death_feedback_args = ["--script", "tests/test_death_feedback.gd"]
        if args.render_check:
            death_feedback_args += ["--", "--captures=" + str(out / "death-feedback-screenshots")]
        run("death_feedback", death_feedback_args, headless=not args.render_check)
        style_args = ["--script", "tests/test_presentation_attack_styles.gd"]
        if args.render_check:
            style_captures = out / "attack-style-screenshots"
            style_captures.mkdir()
            style_args += ["--", "--captures=" + str(style_captures)]
        run("presentation_attack_styles", style_args, headless=not args.render_check)
        consequence_args = ["--script", "tests/test_presentation_consequences.gd"]
        if args.render_check:
            consequence_captures = out / "consequence-screenshots"
            consequence_captures.mkdir()
            consequence_args += ["--", "--captures=" + str(consequence_captures)]
        run("presentation_consequences", consequence_args, headless=not args.render_check)
        push_slide_args = ["--script", "tests/test_presentation_push_slide.gd"]
        if args.render_check:
            push_slide_captures = out / "push-slide-screenshots"
            push_slide_captures.mkdir()
            push_slide_args += ["--", "--captures=" + str(push_slide_captures)]
        run("presentation_push_slide", push_slide_args, headless=not args.render_check)
        environment_args = ["--script", "tests/test_presentation_environment.gd"]
        if args.render_check:
            environment_captures = out / "environment-presentation-screenshots"
            environment_captures.mkdir()
            environment_args += ["--", "--captures=" + str(environment_captures)]
        run("presentation_environment", environment_args, headless=not args.render_check)
        ranged_args = ["--script", "tests/test_presentation_ranged.gd"]
        if args.render_check:
            ranged_captures = out / "ranged-screenshots"
            ranged_captures.mkdir()
            ranged_args += ["--", "--captures=" + str(ranged_captures)]
        run("presentation_ranged", ranged_args, headless=not args.render_check)
        mage_presentation_args = ["--script", "tests/test_presentation_mage.gd"]
        if args.render_check:
            mage_presentation_captures = out / "mage-presentation-screenshots"
            mage_presentation_captures.mkdir()
            mage_presentation_args += ["--", "--captures=" + str(mage_presentation_captures)]
        run("presentation_mage", mage_presentation_args, headless=not args.render_check)
        reaction_presentation_args = ["--script", "tests/test_presentation_reactions.gd"]
        if args.render_check:
            reaction_captures = out / "reaction-presentation-screenshots"
            reaction_captures.mkdir()
            reaction_presentation_args += ["--", "--captures=" + str(reaction_captures)]
        run("presentation_reactions", reaction_presentation_args, headless=not args.render_check)
        run("reaction_bonus", ["--script", "tests/test_reaction_bonus.gd"])
        run("battle_board_camera", ["--script", "tests/test_battle_board_camera.gd"])
        camera_args = ["--script", "tests/test_battle_camera_ui.gd"]
        if args.render_check:
            camera_captures = out / "camera-screenshots"
            camera_captures.mkdir()
            camera_args += ["--", "--captures=" + str(camera_captures)]
        run("battle_camera_ui", camera_args, headless=not args.render_check)
        run("hero_progression", ["--script", "tests/test_hero_progression.gd"])
        run("balance_v09_rules", ["--script", "tests/test_balance_v09_rules.gd"])
        run("balance_v09_recovery", ["--script", "tests/test_balance_v09_recovery.gd"])
        run("balance_v09_hit_calculation", ["--script", "tests/test_balance_v09_hit_calculation.gd"])
        run("balance_v09_armor_runtime", ["--script", "tests/test_balance_v09_armor_runtime.gd"])
        run("balance_v09_attack", ["--script", "tests/test_balance_v09_attack.gd"])
        run("balance_v09_hit_integration", ["--script", "tests/test_balance_v09_hit_integration.gd"])
        run("balance_v09_equilibrium", ["--script", "tests/test_balance_v09_equilibrium.gd"])
        run("balance_v09_control_state", ["--script", "tests/test_balance_v09_control_state.gd"])
        run("balance_v09_spatial", ["--script", "tests/test_balance_v09_spatial.gd"])
        run("balance_v09_poison", ["--script", "tests/test_balance_v09_poison.gd"])
        run("balance_v09_statuses", ["--script", "tests/test_balance_v09_statuses.gd"])
        run("balance_v09_protection", ["--script", "tests/test_balance_v09_protection.gd"])
        run("balance_v09_protection_runtime", ["--script", "tests/test_balance_v09_protection_runtime.gd"])
        run("balance_v09_cover", ["--script", "tests/test_balance_v09_cover.gd"])
        run("balance_v09_cover_runtime", ["--script", "tests/test_balance_v09_cover_runtime.gd"])
        run("balance_v09_cover_geometry", ["--script", "tests/test_balance_v09_cover_geometry.gd"])
        run("balance_v09_reactions", ["--script", "tests/test_balance_v09_reactions.gd"])
        run("balance_v09_temporary_move", ["--script", "tests/test_balance_v09_temporary_move.gd"])
        run("balance_v09_movement_actions", ["--script", "tests/test_balance_v09_movement_actions.gd"])
        run("balance_v09_fighter", ["--script", "tests/test_balance_v09_fighter.gd"])
        run("balance_v09_class_passives", ["--script", "tests/test_balance_v09_class_passives.gd"])
        run("class_v09_state", ["--script", "tests/test_class_v09_state.gd"])
        run("balance_v09_fire_arrow", ["--script", "tests/test_balance_v09_fire_arrow.gd"])
        run("balance_v09_mage_support", ["--script", "tests/test_balance_v09_mage_support.gd"])
        run("balance_v09_class_attacks", ["--script", "tests/test_balance_v09_class_attacks.gd"])
        run("class_v09_effects", ["--script", "tests/test_class_v09_effects.gd"])
        run("balance_v09_class_effects", ["--script", "tests/test_balance_v09_class_effects.gd"])
        run("balance_v09_root_shot", ["--script", "tests/test_balance_v09_root_shot.gd"])
        run("class_v09_series_rules", ["--script", "tests/test_class_v09_series_rules.gd"])
        run("balance_v09_class_series", ["--script", "tests/test_balance_v09_class_series.gd"])
        run("balance_v09_series_edges", ["--script", "tests/test_balance_v09_series_edges.gd"])
        run("class_v09_equipment", ["--script", "tests/test_class_v09_equipment.gd"])
        run("balance_v09_equipment", ["--script", "tests/test_balance_v09_equipment.gd"])
        run("balance_v09_equipment_edges", ["--script", "tests/test_balance_v09_equipment_edges.gd"])
        run("hero_direct_progression", ["--script", "tests/test_hero_direct_progression.gd"])
        run("balance_v09_card_catalog", ["--script", "tests/test_balance_v09_card_catalog.gd"])
        run("balance_v09_card_control_optional", ["--script", "tests/test_balance_v09_card_control_optional.gd"])
        run("balance_v09_card_edges", ["--script", "tests/test_balance_v09_card_edges.gd"])
        run("balance_v09_cards", ["--script", "tests/test_balance_v09_cards.gd"])
        run("balance_v09_deck_profile", ["--script", "tests/test_balance_v09_deck_profile.gd"])
        run("balance_v09_hero_migration", ["--script", "tests/test_balance_v09_hero_migration.gd"])
        run("battle_v09_actions", ["--script", "tests/test_battle_v09_actions.gd"])
        run("battle_v09_ai", ["--script", "tests/test_battle_v09_ai.gd"])
        run("battle_v09_session", ["--script", "tests/test_battle_v09_session.gd"])
        run("balance_v09_full_battles", ["--script", "tests/test_balance_v09_full_battles.gd", "--", "--report=user://balance-v09-full-battles.json"])
        run("balance_v09_inspection", ["--script", "tests/test_balance_v09_inspection.gd", "--", "--captures=user://v09-inspection-captures"], headless=not args.render_check)
        run("battle_v09_ui", ["--script", "tests/test_battle_v09_ui.gd"], headless=not args.render_check)
        run("expedition_v09_plan", ["--script", "tests/test_expedition_v09_plan.gd"])
        run("expedition_v09_roster", ["--script", "tests/test_expedition_v09_roster.gd"])
        run("expedition_v09_start", ["--script", "tests/test_expedition_v09_start.gd"])
        run("expedition_v09_outcome", ["--script", "tests/test_expedition_v09_outcome.gd"])
        run("expedition_v09_flow", ["--script", "tests/test_expedition_v09_flow.gd"])
        run("expedition_v09_runtime", ["--script", "tests/test_expedition_v09_runtime.gd"])
        run("hub_v09_ui", ["--script", "tests/test_hub_v09_ui.gd"], headless=not args.render_check)
        run("hub_v09_migration_ui", ["--script", "tests/test_hub_v09_migration_ui.gd"])
        run("expedition_v09_ui", ["--script", "tests/test_expedition_v09_ui.gd"], headless=not args.render_check)
        run("hero_hub_v09_battle_factory", ["--script", "tests/test_hero_hub_v09_battle_factory.gd"])
        run("hero_hub_v09_battle_runtime", ["--script", "tests/test_hero_hub_v09_battle_runtime.gd"])
        run("hero_hub_v09_operations", ["--script", "tests/test_hero_hub_v09_operations.gd"])
        run("hero_hub_v09_profile", ["--script", "tests/test_hero_hub_v09_profile.gd"])
        run("hero_hub_v09_store", ["--script", "tests/test_hero_hub_v09_store.gd"])
        run("hero_v09_battle_setup", ["--script", "tests/test_hero_v09_battle_setup.gd"])
        run("hero_v09_gear", ["--script", "tests/test_hero_v09_gear.gd"])
        run("fractional_armor_hit", ["--script", "tests/test_fractional_armor_hit_calculation.gd"])
        run("status_contributions", ["--script", "tests/test_status_contributions.gd"])
        run("character_attributes_v1", ["--script", "tests/test_character_attributes_v1.gd"])
        run("hero_hub", ["--script", "tests/test_hero_hub.gd"])
        run("hub_party_order", ["--script", "tests/test_hub_party_order.gd"])
        run("hub_card_presentation", ["--script", "tests/test_hub_card_presentation.gd"])
        r04_args = ["--script", "tests/test_hub_r04_ui.gd"]
        if args.render_check:
            r04_args += ["--", "--captures=" + str(out / "hub-r04-screenshots")]
        run("hub_r04_ui", r04_args, headless=not args.render_check)
        approved_ui_args = ["--script", "tests/test_hub_approved_ui.gd"]
        if args.render_check:
            approved_ui_args += ["--", "--captures=" + str(out / "hub-approved-screenshots")]
        run("hub_approved_ui", approved_ui_args, headless=not args.render_check)
        run("hero_hub_playthrough", ["--script", "tests/test_hero_hub_playthrough.gd"])
        hub_scene_args = ["--script", "tests/test_hub_scene_authoring.gd"]
        if args.render_check:
            hub_scene_args += ["--", "--captures=" + str(out / "hub-scene-screenshots")]
        run("hub_scene_authoring", hub_scene_args, headless=not args.render_check)
        dashboard_args = ["--script", "tests/test_hub_dashboard.gd"]
        if args.render_check:
            dashboard_args += ["--", "--captures=" + str(out / "hub-dashboard-screenshots")]
        run("hub_dashboard", dashboard_args, headless=not args.render_check)
        sections_args = ["--script", "tests/test_hub_sections.gd"]
        if args.render_check:
            sections_args += ["--", "--captures=" + str(out / "hub-sections-screenshots")]
        run("hub_sections", sections_args, headless=not args.render_check)
        mercenaries_args = ["--script", "tests/test_hub_mercenaries.gd"]
        if args.render_check:
            mercenaries_args += ["--", "--captures=" + str(out / "hub-mercenaries-screenshots")]
        run("hub_mercenaries", mercenaries_args, headless=not args.render_check)
        smith_args = ["--script", "tests/test_hub_smith.gd"]
        if args.render_check:
            smith_args += ["--", "--captures=" + str(out / "hub-smith-screenshots")]
        run("hub_smith", smith_args, headless=not args.render_check)
        development_args = ["--script", "tests/test_hub_development.gd"]
        if args.render_check:
            development_args += ["--", "--captures=" + str(out / "hub-development-screenshots")]
        run("hub_development", development_args, headless=not args.render_check)
        deck_args = ["--script", "tests/test_hub_deck.gd"]
        if args.render_check:
            deck_args += ["--", "--captures=" + str(out / "hub-deck-screenshots")]
        run("hub_deck", deck_args, headless=not args.render_check)
        hud_args = ["--script", "tests/test_battle_hud_authoring.gd"]
        if args.render_check:
            hud_args += ["--", "--captures=" + str(out / "battle-hud-screenshots")]
        run("battle_hud_authoring", hud_args, headless=not args.render_check)
        hud_input_args = ["--script", "tests/test_battle_hud_input.gd"]
        if args.render_check:
            hud_input_args += ["--", "--captures=" + str(out / "battle-hud-input-screenshots")]
        run("battle_hud_input", hud_input_args, headless=not args.render_check)
        character_card_args = ["--script", "tests/test_battle_character_card.gd"]
        if args.render_check:
            character_card_args += ["--", "--captures=" + str(out / "battle-character-card-screenshots")]
        run("battle_character_card", character_card_args, headless=not args.render_check)
        run("battle_event_text", ["--script", "tests/test_battle_event_text.gd"])
        run("battle_inspection_text", ["--script", "tests/test_battle_inspection_text.gd"])
        run("battle_forecast_text", ["--script", "tests/test_battle_forecast_text.gd"])
        run("battle_action_descriptors", ["--script", "tests/test_battle_action_descriptors.gd"])
        run("battle_mage_presenter", ["--script", "tests/test_battle_mage_presenter.gd"])
        hero_ui_args = ["--script", "tests/test_hero_hub_ui.gd"]
        if args.render_check:
            hero_ui_args += ["--", "--captures=" + str(out / "captures")]
        run("hero_hub_ui", hero_ui_args, headless=not args.render_check)
        for label in ("expedition_generator", "expedition_transitions", "expedition_postbattle", "battle_artifact_snapshot", "expedition_artifacts", "expedition_playthrough"):
            run(label, ["--script", "tests/test_" + label + ".gd"])
        expedition_ui_args = ["--script", "tests/test_expedition_ui.gd"]
        if args.render_check:
            expedition_ui_args += ["--", "--captures=" + str(out / "expedition_ui")]
        run("expedition_ui", expedition_ui_args, headless=not args.render_check)
        for label in ("return_effects", "mage_return", "host_reselection_ui", "host_card_geometry", "host_cards", "host_expedition", "host_selection", "mage_deck_models", "deck_ability_state", "mage_deck_expedition", "mage_deck_battle"):
            run(label, ["--script", "tests/test_" + label + ".gd"])
        for label in ("host_anchor_view", "host_corpse_input"):
            anchor_args = ["--script", "tests/test_" + label + ".gd"]
            if args.render_check:
                anchor_args += ["--", "--captures=" + str(out / "host_anchor")]
            run(label, anchor_args, headless=not args.render_check)
        host_ui_args = ["--script", "tests/test_host_ui.gd"]
        if args.render_check:
            host_ui_args += ["--", "--captures=" + str(out / "host_ui")]
        run("host_ui", host_ui_args, headless=not args.render_check)
        host_glow_args = ["--script", "tests/test_host_glow.gd"]
        if args.render_check:
            host_glow_args += ["--", "--captures=" + str(out / "host_glow")]
        run("host_glow", host_glow_args, headless=not args.render_check)
        run("mage_deck_playthrough", ["--script", "tests/test_expedition_playthrough.gd", "--", "--deck"])
        deck_ui_args = ["--script", "tests/test_mage_deck_ui.gd"]
        if args.render_check:
            deck_ui_args += ["--", "--captures=" + str(out / "mage_deck_ui")]
        run("mage_deck_ui", deck_ui_args, headless=not args.render_check)
        run("ability_catalog", ["--script", "tests/test_ability_catalog.gd"])
        run("mage_cooldowns", ["--script", "tests/test_mage_cooldowns.gd"])
        run("mage_guards", ["--script", "tests/test_mage_boundaries_guards.gd"])
        mage_args = ["--script", "tests/test_mage_ui.gd"]
        if args.render_check:
            mage_captures = out / "mage-screenshots"
            mage_captures.mkdir()
            mage_args += ["--", "--captures=" + str(mage_captures)]
        run("mage_ui", mage_args, headless=not args.render_check)
        run("status_models", ["--script", "tests/test_status_state_models.gd"])
        run("status_snapshots", ["--script", "tests/test_elemental_snapshots.gd"])
        run("status_effects", ["--script", "tests/test_status_effects.gd"])
        run("acid", ["--script", "tests/test_acid.gd"])
        run("poison", ["--script", "tests/test_poison.gd"])
        run("hazards", ["--script", "tests/test_hazards.gd"])
        hazards_ui_args = ["--script", "tests/test_hazards_ui.gd"]
        if args.render_check:
            (out / "hazards-screenshots").mkdir(exist_ok=True)
            hazards_ui_args += ["--", "--captures=" + str(out / "hazards-screenshots")]
        run("hazards_ui", hazards_ui_args, headless=not args.render_check)
        trap_feedback_args = ["--script", "tests/test_trap_feedback.gd"]
        if args.render_check:
            (out / "trap-feedback-screenshots").mkdir(exist_ok=True)
            trap_feedback_args += ["--", "--captures=" + str(out / "trap-feedback-screenshots")]
        run("trap_feedback", trap_feedback_args, headless=not args.render_check)
        run("core_readiness_status", ["--script", "tests/test_core_readiness_status.gd"])
        status_args = ["--script", "tests/test_status_effects_ui.gd"]
        if args.render_check:
            status_captures = out / "status-screenshots"
            status_captures.mkdir()
            status_args += ["--", "--captures=" + str(status_captures)]
        run("status_ui", status_args, headless=not args.render_check)
        run("summon_definition", ["--script", "tests/test_summon_definition.gd"])
        run("item_use", ["--script", "tests/test_item_use_action.gd"])
        run("item_forecast", ["--script", "tests/test_item_use_forecast.gd"])
        run("move_forecast", ["--script", "tests/test_move_forecast.gd"])
        run("raise_forecast", ["--script", "tests/test_raise_corpse_forecast.gd"])
        run("guard_forecast", ["--script", "tests/test_guard_forecast.gd"])
        run("attack_calculation", ["--script", "tests/test_attack_damage_calculation.gd"])
        run("attack_d1", ["--script", "tests/test_attack_damage_d1.gd"])
        run("attack_modifiers", ["--script", "tests/test_attack_modifiers.gd"])
        run("critical_control", ["--script", "tests/test_critical_control.gd"])
        run("armor_calculation", ["--script", "tests/test_armor_hit_calculation.gd"])
        run("piercing_calculation", ["--script", "tests/test_armor_piercing_calculation.gd"])
        run("piercing", ["--script", "tests/test_armor_piercing.gd"])
        run("armor_snapshot", ["--script", "tests/test_armor_snapshot.gd"])
        run("restore_vitals", ["--script", "tests/test_restore_vitals.gd"])
        run("snapshot_walk", ["--script", "tests/test_snapshot_walk_performance.gd"])
        run("unit_snapshot_performance", ["--script", "tests/test_unit_snapshot_performance.gd"])
        run("battle_execution_worker", ["--script", "tests/test_battle_execution_worker.gd"])
        run("battle_forecast_preparation_worker", ["--script", "tests/test_battle_forecast_preparation_worker.gd"])
        run("battle_forecast_freshness", ["--script", "tests/test_battle_forecast_freshness.gd"])
        run("click_attack", ["--script", "tests/test_click_attack.gd"], headless=not args.render_check)
        run("snapshot_value_copy", ["--script", "tests/test_snapshot_value_copy.gd"])
        run("live_snapshot_capture", ["--script", "tests/test_live_snapshot_capture.gd"])
        run("action_event_validator", ["--script", "tests/test_action_event_validator.gd"])
        run("current_schema_boundary", ["--script", "tests/test_current_schema_boundary.gd"])
        run("forecast_definition_copy", ["--script", "tests/test_forecast_definition_copy.gd"])
        run("forecast_restore_isolation", ["--script", "tests/test_forecast_restore_isolation.gd"])
        if "snapshot_strategies" in selected:
            run("snapshot_strategies", ["--script", "tools/demo/profile_snapshot_strategies.gd"])
        if "board_audit_probe" in selected:
            run("board_audit_probe", ["--script", "tools/demo/profile_board_audit.gd", "--", "--verify-only"])
        if "board_clone_probe" in selected:
            run("board_clone_probe", ["--script", "tools/demo/profile_board_clone.gd", "--", "--verify-only"])
        if "item_graph_clone_probe" in selected:
            run("item_graph_clone_probe", ["--script", "tools/demo/profile_item_graph_clone.gd", "--", "--verify-only"])
        if "forecast_clone_probe" in selected:
            run("forecast_clone_probe", ["--script", "tools/demo/profile_forecast_clone.gd", "--", "--verify-only"])
        if "action_clone_worker" in selected:
            run("action_clone_worker", ["--script", "tests/test_action_forecast_worker.gd", "--", "--forecast-clone"])
        if "action_clone_ui" in selected:
            run("action_clone_ui", ["--script", "tests/test_action_forecast_async_ui.gd", "--", "--forecast-clone"], headless=not args.render_check)
        run("summon_checkpoint", ["--script", "tests/test_summon_checkpoint.gd"])
        run("armor_integration", ["--script", "tests/test_armor_integration.gd"])
        run("armor_recovery", ["--script", "tests/test_armor_recovery.gd"])
        run("bleeding_snapshot", ["--script", "tests/test_bleeding_snapshot.gd"])
        run("bleeding", ["--script", "tests/test_bleeding.gd"])
        run("d4_run", ["--script", "tests/test_d4_run.gd"])
        run("d4_integration", ["--script", "tests/test_d4_integration.gd"])
        run("d5_state", ["--script", "tests/test_d5_state.gd"])
        run("d5_integration", ["--script", "tests/test_d5_integration.gd"])
        run("core_combinations", ["--script", "tests/test_core_combinations.gd"])
        run("core_combination_turns", ["--script", "tests/test_core_combination_turns.gd"])
        run("core_combination_session", ["--script", "tests/test_core_combination_session.gd"])
        run("summon_composition", ["--script", "tests/test_summon_composition.gd"])
        run("core_batch", ["--script", "tests/test_core_batch.gd"])
        run("combat_perks_state", ["--script", "tests/test_combat_perks_state.gd"])
        run("core_reactions", ["--script", "tests/test_core_reactions.gd"])
        run("surround_damage_calculation", ["--script", "tests/test_surround_damage_calculation.gd"])
        run("surround_damage", ["--script", "tests/test_surround_damage.gd"])
        run("counterattack", ["--script", "tests/test_counterattack.gd"])
        run("equipment_attacks", ["--script", "tests/test_equipment_attacks.gd"])
        run("entangle_attack", ["--script", "tests/test_entangle_attack.gd"])
        run("forecast", ["--script", "tests/test_attack_forecast.gd"])
        run("attack_forecast_worker", ["--script", "tests/test_attack_forecast_worker.gd"])
        run("action_forecast_worker", ["--script", "tests/test_action_forecast_worker.gd"])
        run("turn_forecast", ["--script", "tests/test_turn_forecast.gd"])
        run("balance_recovery", ["--script", "tests/test_balance_recovery.gd"])
        run("integer_balance", ["--script", "tests/test_integer_balance.gd"])
        run("compact_forecast", ["--script", "tests/test_compact_forecast.gd"])
        run("safe_retreat", ["--script", "tests/test_safe_retreat.gd"])
        run("safe_retreat_integration", ["--script", "tests/test_safe_retreat_integration.gd"])
        run("collapse_state", ["--script", "tests/test_collapse_state.gd"])
        run("collapse_phase", ["--script", "tests/test_collapse_phase.gd"])
        run("enemy_first", ["--script", "tests/test_enemy_first.gd"])
        run("push_chain", ["--script", "tests/test_push_chain.gd"])
        run("push_chain_reactions", ["--script", "tests/test_push_chain_reactions.gd"])
        run("spatial_guard_stats", ["--script", "tests/test_spatial_guard_stats.gd"])
        run("control_perks_codec", ["--script", "tests/test_control_perks_codec.gd"])
        run("control_package", ["--script", "tests/test_control_package.gd"])
        run("guard", ["--script", "tests/test_guard_stance.gd"])
        run("summon_snapshot", ["--script", "tests/test_summon_snapshot.gd"])
        run("summon", ["--script", "tests/test_summoning_item.gd"])
        run("healing", ["--script", "tests/test_healing_item.gd"])
        if args.full or "core" in selected:
            run("core", ["--script", "tests/run_tests.gd"], legacy=True)
        demo_args = ["--script", "tests/test_battle_demo.gd"]
        if args.render_check:
            captures = out / "screenshots"
            captures.mkdir()
            run("summon_definition_ui", ["--script", "tests/test_summon_definition.gd", "--", "--captures=" + str(captures)], headless=False)
            demo_args += ["--", "--captures=" + str(captures)]
        run("demo", demo_args, headless=not args.render_check)
        battle_args = ["--script", "tests/test_tactical_battle.gd"]
        if args.render_check:
            battle_args += ["--", "--captures=" + str(captures)]
        run("battle", battle_args, headless=not args.render_check)
        item_forecast_args = ["--script", "tests/test_item_forecast_ui.gd"]
        if args.render_check:
            item_forecast_args += ["--", "--captures=" + str(captures)]
        run("item_forecast_ui", item_forecast_args, headless=not args.render_check)
        raise_forecast_args = ["--script", "tests/test_raise_forecast_ui.gd"]
        if args.render_check:
            raise_forecast_args += ["--", "--captures=" + str(captures)]
        run("raise_forecast_ui", raise_forecast_args, headless=not args.render_check)
        guard_forecast_args = ["--script", "tests/test_guard_forecast_ui.gd"]
        if args.render_check:
            guard_forecast_args += ["--", "--captures=" + str(captures)]
        run("guard_forecast_ui", guard_forecast_args, headless=not args.render_check)
        armor_args = ["--script", "tests/test_armor_battle.gd"]
        if args.render_check:
            armor_args += ["--", "--captures=" + str(captures)]
        run("armor_ui", armor_args, headless=not args.render_check)
        transit_args = ["--script", "tests/test_ally_transit.gd"]
        if args.render_check:
            transit_args += ["--", "--captures=" + str(captures)]
        run("ally_transit", transit_args, headless=not args.render_check)
        bleeding_args = ["--script", "tests/test_bleeding_battle.gd"]
        if args.render_check:
            bleeding_args += ["--", "--captures=" + str(captures)]
        run("bleeding_ui", bleeding_args, headless=not args.render_check)
        d4_args = ["--script", "tests/test_d4_ui.gd"]
        if args.render_check:
            d4_args += ["--", "--captures=" + str(captures)]
        run("d4_ui", d4_args, headless=not args.render_check)
        d5_args = ["--script", "tests/test_d5_ui.gd"]
        if args.render_check:
            d5_args += ["--", "--captures=" + str(captures)]
        run("d5_ui", d5_args, headless=not args.render_check)
        control_args = ["--script", "tests/test_control_battle.gd"]
        if args.render_check:
            control_args += ["--", "--captures=" + str(captures)]
        run("control_ui", control_args, headless=not args.render_check)
        combination_args = ["--script", "tests/test_core_combination_battle.gd"]
        if args.render_check:
            combination_args += ["--", "--captures=" + str(captures)]
        run("core_combination_ui", combination_args, headless=not args.render_check)
        batch_args = ["--script", "tests/test_core_batch_ui.gd"]
        if args.render_check:
            batch_args += ["--", "--captures=" + str(captures)]
        run("core_batch_ui", batch_args, headless=not args.render_check)
        execution_args = ["--script", "tests/test_battle_execution_ui.gd"]
        if args.render_check:
            execution_args += ["--", "--captures=" + str(captures)]
        run("battle_execution_ui", execution_args, headless=not args.render_check)
        run("battle_forecast_preparation_ui", ["--script", "tests/test_battle_forecast_preparation_ui.gd"], headless=not args.render_check)
        run("battle_magic_freshness_ui", ["--script", "tests/test_battle_magic_freshness_ui.gd"], headless=not args.render_check)
        run("battle_magic_mode_refresh", ["--script", "tests/test_battle_magic_mode_refresh.gd"], headless=not args.render_check)
        run("battle_pointer_pick", ["--script", "tests/test_battle_pointer_pick.gd"], headless=not args.render_check)
        reactions_args = ["--script", "tests/test_core_reactions_ui.gd"]
        if args.render_check:
            reactions_args += ["--", "--captures=" + str(captures)]
        run("core_reactions_ui", reactions_args, headless=not args.render_check)
        counter_args = ["--script", "tests/test_counterattack_ui.gd"]
        if args.render_check:
            counter_args += ["--", "--captures=" + str(captures)]
        run("counterattack_ui", counter_args, headless=not args.render_check)
        control_package_args = ["--script", "tests/test_control_package_ui.gd"]
        if args.render_check:
            control_package_args += ["--", "--captures=" + str(captures)]
        run("control_package_ui", control_package_args, headless=not args.render_check)
        attack_async_args = ["--script", "tests/test_attack_forecast_async_ui.gd"]
        if args.render_check:
            attack_async_args += ["--", "--captures=" + str(out)]
        run("attack_async_ui", attack_async_args, headless=not args.render_check)
        action_async_args = ["--script", "tests/test_action_forecast_async_ui.gd"]
        if args.render_check:
            action_async_args += ["--", "--captures=" + str(captures)]
        run("action_async_ui", action_async_args, headless=not args.render_check)
        turn_forecast_args = ["--script", "tests/test_turn_forecast_ui.gd"]
        if args.render_check:
            turn_forecast_args += ["--", "--captures=" + str(out)]
        run("turn_forecast_ui", turn_forecast_args, headless=not args.render_check)
        safe_retreat_args = ["--script", "tests/test_safe_retreat_ui.gd"]
        if args.render_check:
            safe_retreat_args += ["--", "--captures=" + str(out)]
        run("safe_retreat_ui", safe_retreat_args, headless=not args.render_check)
        chain_args = ["--script", "tests/test_push_chain_ui.gd"]
        if args.render_check:
            chain_args += ["--", "--captures=" + str(out)]
        run("push_chain_ui", chain_args, headless=not args.render_check)
        collapse_args = ["--script", "tests/test_collapse_ui.gd"]
        if args.render_check:
            collapse_args += ["--", "--captures=" + str(out)]
        run("collapse_ui", collapse_args, headless=not args.render_check)
        entangle_args = ["--script", "tests/test_entangle_ui.gd"]
        if args.render_check:
            entangle_args += ["--", "--captures=" + str(captures)]
        run("entangle_ui", entangle_args, headless=not args.render_check)
        move_forecast_args = ["--script", "tests/test_move_forecast_ui.gd"]
        if args.render_check:
            move_forecast_args += ["--", "--captures=" + str(captures)]
        run("move_forecast_ui", move_forecast_args, headless=not args.render_check)
        run("movement_path_style", ["--script", "tests/test_movement_path_style.gd"])
        movement_style_args = ["--script", "tests/test_movement_path_style_ui.gd"]
        if args.render_check:
            movement_style_args += ["--", "--captures=" + str(captures)]
        run("movement_path_style_ui", movement_style_args, headless=not args.render_check)
        run("reachable_paths", ["--script", "tests/test_reachable_paths.gd"])
        run("movement_route_map", ["--script", "tests/test_movement_route_map.gd"])
        if "movement_route_latency_ui" in selected:
            run("movement_route_latency_ui", ["--script", "tests/test_movement_route_latency_ui.gd", "--", "--captures=" + str(captures)], headless=False)
        if "attack_target_marker_ui" in selected:
            run("attack_target_marker_ui", ["--script", "tests/test_attack_target_marker_ui.gd", "--", "--captures=" + str(captures)], headless=False)
        if "attack_target_marker_scale" in selected:
            run("attack_target_marker_scale", ["--script", "tests/test_attack_target_marker_scale.gd", "--", "--captures=" + str(captures)], headless=False)
        finish()
    else:
        # This is the user-requested interactive window, so it is intentionally visible.
        with (out / "play.log").open("wb") as log:
            process = subprocess.Popen([godot, "--path", str(project)], env=env, stdout=log, stderr=subprocess.STDOUT)
        print("Demo window launched, PID", process.pid)


if __name__ == "__main__":
    main()
