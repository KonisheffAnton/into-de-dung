"""Launcher selection/failure checks without starting Godot or touching user saves."""
import contextlib
import io
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import isolate


class IsolateSelectionTests(unittest.TestCase):
    def test_fresh_interactive_bypasses_cache_and_runs_import(self):
        with patch.object(isolate, "run_cached_interactive", side_effect=AssertionError("fresh reused cache")), patch.object(isolate.subprocess, "Popen") as game:
            code, calls, timing, _ = self.exercise(["--fresh"])
            self.assertEqual((code, calls), (0, ["import"]))
            self.assertEqual(timing["checks"]["import"]["status"], "PASS")
            self.assertEqual(game.call_count, 1)

    def test_validation_modes_never_enter_interactive_cache(self):
        with patch.object(isolate, "run_cached_interactive", side_effect=AssertionError("validation reused play cache")):
            for mode in ("--check", "--render-check"):
                with self.subTest(mode=mode):
                    code, calls, timing, _ = self.exercise([mode, "--only", "battle_hud_authoring"])
                    self.assertEqual((code, calls), (0, ["import", "startup", "battle_hud_authoring"]))
                    self.assertEqual(timing["summary"]["passed"], 3)

    def test_fresh_projects_exclude_root_docs_unless_requested(self):
        for mode in ("--check", "--render-check", "--fresh"):
            for include_docs in (False, True):
                for keep in ((False, True) if mode != "--fresh" else (False,)):
                    with self.subTest(mode=mode, include_docs=include_docs, keep=keep):
                        def prepare(repo):
                            for name in ("assets/docs/art.png", "assets/unit.png", "docs/new.md", "docs_extra/file.md",
                                         "test_reports/old.txt", ".godot/old.txt"):
                                path = repo / name
                                path.parent.mkdir(parents=True, exist_ok=True)
                                path.write_bytes(name.encode())

                        def inspect(repo, out):
                            project = out / "project"
                            manifest = json.loads((out / "manifest.json").read_text(encoding="utf-8"))
                            expected = {"project.godot", "assets/docs/art.png", "assets/unit.png", "docs_extra/file.md"}
                            if include_docs:
                                expected.update({"docs/tracked.md", "docs/untracked.md", "docs/new.md"})
                            self.assertEqual({entry["path"] for entry in manifest}, expected)
                            self.assertEqual({path.relative_to(project).as_posix() for path in project.rglob("*")
                                              if path.is_file() and ".godot" not in path.relative_to(project).parts}, expected)
                            self.assertFalse((project / ".godot/old.txt").exists())
                            for entry in manifest:
                                source = (repo / entry["path"]).read_bytes()
                                self.assertEqual((project / entry["path"]).read_bytes(), source)
                                self.assertEqual(entry["sha256"], isolate.hashlib.sha256(source).hexdigest())

                        options = [mode]
                        if mode != "--fresh":
                            options += ["--only", "battle_hud_authoring"]
                        if include_docs:
                            options.append("--include-docs")
                        if keep:
                            options.append("--keep-project")
                        with patch.object(isolate.subprocess, "Popen"):
                            code, _, _, _ = self.exercise(options, prepare=prepare, inspect=inspect,
                                                          extra_names=("assets/docs/art.png", "assets/unit.png",
                                                                       "docs/new.md", "docs_extra/file.md",
                                                                       "test_reports/old.txt", ".godot/old.txt"))
                        self.assertEqual(code, 0)

    def test_include_docs_rejected_for_cached_launch_before_report(self):
        with patch.object(isolate, "cleanup_test_projects") as cleanup, patch.object(isolate, "run_cached_interactive") as cached:
            code, calls, timing, output = self.exercise(["--include-docs"])
            self.assertEqual((code, calls, timing), (2, [], None))
            self.assertIn("--include-docs requires", output)
            cleanup.assert_not_called()
            cached.assert_not_called()

    def test_confirmed_diagnostic_is_exact_and_core_only(self):
        expected = "ERROR: BattleBoard.add_unit: клетка (2, 2) уже занята"
        self.assertFalse(isolate.has_engine_errors("core", expected))
        self.assertTrue(isolate.has_engine_errors("battle", expected))
        self.assertTrue(isolate.has_engine_errors("core", expected + "\n" + expected))
        self.assertTrue(isolate.has_engine_errors("core", expected + " changed"))
        self.assertTrue(isolate.has_engine_errors("core", expected + "\nERROR: unrelated"))
        self.assertTrue(isolate.has_engine_errors("core", "WARNING: 47 ObjectDB instances were leaked"))

    def exercise(self, options, failure=None, prepare=None, inspect=None, extra_names=()):
        calls = []
        commands = []
        self.last_commands = commands
        with tempfile.TemporaryDirectory(prefix="into-dedung-launcher-") as directory:
            repo = Path(directory)
            (repo / "docs").mkdir()
            (repo / "docs/tracked.md").write_text("tracked docs\n", encoding="utf-8")
            (repo / "docs/untracked.md").write_text("untracked docs\n", encoding="utf-8")
            source = repo / "tools/demo/isolate.py"
            source.parent.mkdir(parents=True)
            source.write_text(Path(isolate.__file__).read_text(encoding="utf-8"), encoding="utf-8")
            (repo / "project.godot").write_text("config_version=5\n", encoding="utf-8")
            if prepare:
                prepare(repo)

            def fake_run(command, **kwargs):
                commands.append((list(command), kwargs.get("timeout"), "--headless" in command))
                project = Path(command[command.index("--path") + 1])
                label = "import" if "--import" in command else "startup"
                if "--script" in command:
                    script = command[command.index("--script") + 1]
                    label = "core" if script == "tests/run_tests.gd" else Path(script).stem.removeprefix("test_")
                    if script == "tools/demo/profile_forecast_clone.gd": label = "forecast_clone_probe"
                    if "--forecast-clone" in command:
                        label = "action_clone_ui" if script.endswith("test_action_forecast_async_ui.gd") else "action_clone_worker"
                    if "--rogue" in command:
                        label = "rogue_buff" if script.endswith("test_defender_buff.gd") else "rogue_death_routes"
                calls.append(label)
                if label == "import":
                    (project / ".godot").mkdir()
                    (project / ".godot/global_script_class_cache.cfg").write_text("", encoding="utf-8")
                failure_kind, separator, failure_label = (failure or "").partition(":")
                if not separator:
                    failure_kind, failure_label = failure_kind, "battle_hud_authoring"
                if label == "import" and failure_label == label:
                    cache = project / ".godot/global_script_class_cache.cfg"
                    if failure_kind == "cache_missing": cache.unlink()
                    if failure_kind == "cache_archived": cache.write_text("res://test_reports/old.gd", encoding="utf-8")
                if failure_kind == "timeout" and label == failure_label:
                    raise subprocess.TimeoutExpired(command, kwargs["timeout"])
                if failure_kind == "launch" and label == failure_label:
                    raise OSError("cannot start test process")
                if failure_kind == "interrupt" and label == failure_label:
                    raise KeyboardInterrupt
                markers = {
                    "hub_mercenaries": "HUB MERCENARIES RESULTS:",
                    "hub_smith": "HUB SMITH RESULTS:",
                    "hub_development": "HUB DEVELOPMENT RESULTS:",
                    "hub_deck": "HUB DECK RESULTS:",
                    "hub_party_order": "HUB PARTY ORDER RESULTS:",
                    "hub_approved_ui": "HUB APPROVED UI RESULTS:",
                    "hub_card_presentation": "HUB CARD PRESENTATION RESULTS:",
                    "hub_r04_ui": "HUB R04 UI RESULTS:",
                    "battle_action_descriptors": "BATTLE ACTION DESCRIPTORS RESULTS:",
                    "battle_mage_presenter": "BATTLE MAGE PRESENTER RESULTS:",
                    "battle_hud_authoring": "BATTLE HUD AUTHORING RESULTS:",
                    "battle_hud_input": "BATTLE HUD INPUT RESULTS:",
                    "environment_visual_contract": "ENVIRONMENT VISUAL CONTRACT RESULTS:",
                    "unit_visual_contract": "UNIT VISUAL CONTRACT RESULTS:",
                    "defender_idle": "DEFENDER IDLE RESULTS:",
                    "defender_idle_clock": "DEFENDER IDLE CLOCK RESULTS:",
                    "defender_buff": "DEFENDER BUFF RESULTS:",
                    "defender_death": "DEFENDER DEATH RESULTS:",
                    "defender_death_routes": "DEFENDER DEATH ROUTES RESULTS:",
                    "defender_cloth_palette": "DEFENDER CLOTH PALETTE RESULTS:",
                    "rogue_cloth_palette": "ROGUE CLOTH PALETTE RESULTS:",
                    "rogue_animations": "ROGUE ANIMATIONS RESULTS:",
                    "rogue_buff": "ROGUE BUFF RESULTS:",
                    "rogue_death_routes": "ROGUE DEATH ROUTES RESULTS:",
                    "archer_idle": "ARCHER IDLE RESULTS:",
                    "archer_cloth_palette": "ARCHER CLOTH PALETTE RESULTS:",
                    "visual_scene_contract": "VISUAL SCENE CONTRACT RESULTS:",
                    "battle_action_performance": "BATTLE ACTION PERFORMANCE RESULTS:",
                    "battle_soak_performance": "BATTLE SOAK PERFORMANCE RESULTS:",
                    "battle_interactive_soak": "BATTLE SOAK PERFORMANCE RESULTS:",
                    "battle_polygon_batch": "BATTLE POLYGON BATCH RESULTS:",
                    "battle_presentation_owned": "BATTLE PRESENTATION OWNED RESULTS:",
                    "battle_motion_pose": "BATTLE MOTION POSE RESULTS:",
                    "current_art_zoom": "CURRENT ART ZOOM RESULTS:",
                    "art_trial_battle": "ART TRIAL BATTLE RESULTS:",
                    "dungeon_room_comparison": "DUNGEON ROOM COMPARISON RESULTS:",
                    "acid_tile_animation": "ACID TILE ANIMATION RESULTS:",
                    "battle_view_reuse": "BATTLE VIEW REUSE RESULTS:",
                    "presentation_consequences": "PRESENTATION CONSEQUENCES RESULTS:",
                    "presentation_environment": "PRESENTATION ENVIRONMENT RESULTS:",
                    "battle_camera_ui": "BATTLE CAMERA UI RESULTS:",
                    "battle_execution_ui": "BATTLE EXECUTION UI RESULTS:",
                    "battle_forecast_preparation_worker": "BATTLE FORECAST PREPARATION WORKER RESULTS:",
                    "battle_forecast_preparation_ui": "BATTLE FORECAST PREPARATION UI RESULTS:",
                    "battle_forecast_freshness": "BATTLE FORECAST FRESHNESS RESULTS:",
                    "battle_magic_freshness_ui": "BATTLE MAGIC FRESHNESS UI RESULTS:",
                    "battle_magic_mode_refresh": "BATTLE MAGIC MODE REFRESH RESULTS:",
                    "battle_pointer_pick": "BATTLE POINTER PICK RESULTS:",
                    "action_clone_worker": "ACTION FORECAST WORKER RESULTS:",
                    "action_clone_ui": "ACTION ASYNC UI RESULTS:",
                    "forecast_definition_copy": "FORECAST DEFINITION COPY RESULTS:",
                    "forecast_restore_isolation": "FORECAST RESTORE ISOLATION RESULTS:",
                    "restore_vitals": "RESTORE VITALS RESULTS:",
                }
                text = markers[label] + " 3 passed, 0 failed\n" if label in markers else "0 failed\n"
                if label == "profile_board_clone":
                    text = "BOARD CLONE PROBE RESULTS: 3 passed, 0 failed\nBOARD CLONE PROBE DONE\n"
                if label == "profile_item_graph_clone":
                    text = "ITEM GRAPH CLONE RESULTS: 3 passed, 0 failed\nITEM GRAPH CLONE DONE\n"
                    if failure_kind == "done": text = text.replace("ITEM GRAPH CLONE DONE", "")
                    if failure_kind == "diagnostic": text += "SCRIPT ERROR: probe failure\n"
                if label == "forecast_clone_probe":
                    text = "FORECAST CLONE RESULTS: 3 passed, 0 failed\nFORECAST CLONE DONE\n"
                    if failure_kind == "done": text = text.replace("FORECAST CLONE DONE", "")
                    if failure_kind == "diagnostic": text += "ERROR: probe failure\n"
                    if failure_kind == "warning": text += "WARNING: probe warning\n"
                if failure_kind == "marker" and label == failure_label: text = "no result\n"
                if failure_kind == "engine" and label == failure_label: text += "ERROR: unexpected engine error\n"
                if failure_kind == "leak" and label == failure_label: text += "WARNING: ObjectDB instances leaked at exit\n"
                if failure_kind == "count" and label == failure_label: text = "10 failed\n"
                kwargs["stdout"].write(text.encode())
                return subprocess.CompletedProcess(command, 1 if failure_kind == "exit" and label == failure_label else 0)

            output = io.StringIO()
            code = 0
            with patch.object(isolate, "__file__", str(source)), patch.object(isolate.subprocess, "check_output", return_value=("project.godot\0docs/tracked.md\0docs/untracked.md\0" + "".join(name + "\0" for name in extra_names)).encode()), patch.object(isolate.subprocess, "run", side_effect=fake_run), patch.object(isolate.atexit, "register"), patch("sys.argv", ["isolate", "--godot", "fake-godot", *options]), contextlib.redirect_stdout(output), contextlib.redirect_stderr(output):
                try:
                    isolate.main()
                except SystemExit as exc:
                    code = exc.code
            timings = list(repo.glob("test_reports/*/timing.json"))
            timing = json.loads(timings[0].read_text()) if timings else None
            if inspect:
                inspect(repo, timings[0].parent if timings else None)
            return code, calls, timing, output.getvalue()

    def test_retention_bounds_completed_copies_and_keeps_report_artifacts(self):
        def prepare(repo):
            for index in range(4):
                out = repo / "test_reports" / ("demo-" + f"{index:032x}")
                (out / "project").mkdir(parents=True)
                (out / "project/project.godot").write_bytes(b"old project")
                (out / "check.log").write_bytes(b"old log")
                (out / "screenshots").mkdir()
                (out / "screenshots/capture.png").write_bytes(b"old screenshot")
                isolate.mark_completed(repo, out)

        def inspect(repo, out):
            runs = list((repo / "test_reports").glob("demo-*"))
            self.assertEqual(len(runs), 5)
            self.assertEqual(sum((run / "project").is_dir() for run in runs), 3)
            self.assertTrue((out / "project").is_dir())
            for run in runs:
                if run != out:
                    self.assertEqual((run / "check.log").read_bytes(), b"old log")
                    self.assertEqual((run / "screenshots/capture.png").read_bytes(), b"old screenshot")

        code, _, timing, _ = self.exercise(["--check", "--only", "battle_hud_authoring"], prepare=prepare, inspect=inspect)
        self.assertEqual(code, 0)
        self.assertEqual(len(timing["project_cleanup_before"]["removed"]), 1)
        self.assertEqual(len(timing["project_cleanup_after"]["removed"]), 1)

    def test_only_known_finished_checks_get_completion_marker(self):
        for failure in (None, "exit", "engine:import", "timeout", "launch"):
            with self.subTest(failure=failure), patch.object(isolate, "mark_completed", wraps=isolate.mark_completed) as mark:
                self.exercise(["--check", "--only", "battle_hud_authoring"], failure)
                self.assertEqual(mark.call_count, 0 if failure in ("timeout", "launch") else 1)
        with patch.object(isolate, "mark_completed") as mark, self.assertRaises(KeyboardInterrupt):
            self.exercise(["--check", "--only", "battle_hud_authoring"], "interrupt")
        mark.assert_not_called()

    def test_keep_project_pins_both_validation_modes_and_rejects_interactive(self):
        for mode in ("--check", "--render-check"):
            with self.subTest(mode=mode), patch.object(isolate, "mark_completed", wraps=isolate.mark_completed) as mark:
                code, _, _, _ = self.exercise([mode, "--only", "battle_hud_authoring", "--keep-project"])
                self.assertEqual(code, 0)
                self.assertTrue(mark.call_args.kwargs["keep"])
        for options in (["--keep-project"], ["--fresh", "--keep-project"]):
            code, calls, _, _ = self.exercise(options)
            self.assertEqual((code, calls), (2, []))

    def test_cleanup_failure_does_not_change_check_result(self):
        with patch.object(isolate, "prune_projects", return_value={"removed": [], "skipped": [], "errors": ["locked"]}):
            code, calls, _, output = self.exercise(["--check", "--only", "battle_hud_authoring"])
            self.assertEqual((code, calls), (0, ["import", "startup", "battle_hud_authoring"]))
            self.assertIn("cleanup warning:", output)

    @unittest.skipUnless(isolate.os.name == "nt", "Windows console wrapper")
    def test_checks_wait_on_native_runtime_instead_of_console_wrapper(self):
        with tempfile.TemporaryDirectory(prefix="into-dedung-engine-") as directory:
            wrapper = Path(directory) / "Godot_console.exe"
            runtime = Path(directory) / "Godot.exe"
            wrapper.write_bytes(b"wrapper")
            runtime.write_bytes(b"runtime")
            for mode in ("--check", "--render-check"):
                code, _, _, _ = self.exercise([mode, "--godot", str(wrapper), "--only", "battle_hud_authoring"])
                self.assertEqual(code, 0)
                self.assertTrue(all(command[0] == str(runtime) for command, _, _ in self.last_commands))
            runtime.unlink()
            with patch.object(isolate, "mark_completed") as mark:
                code, _, _, _ = self.exercise(["--check", "--godot", str(wrapper), "--only", "battle_hud_authoring"])
            mark.assert_not_called()
            self.assertEqual(code, 0)
            self.assertTrue(all(command[0] == str(wrapper) for command, _, _ in self.last_commands))

    def test_targeted_only_runs_selected_and_infrastructure(self):
        code, calls, timing, output = self.exercise(["--check", "--only", "battle_hud_authoring", "--only", "battle_hud_authoring"])
        self.assertEqual((code, calls), (0, ["import", "startup", "battle_hud_authoring"]))
        self.assertEqual(set(timing["checks"]), set(calls))
        self.assertGreaterEqual(timing["total_seconds"], timing["snapshot_seconds"])
        self.assertEqual(output.count(" PASS"), 3)

    def test_invalid_selection_never_starts_godot(self):
        for options in (["--check", "--only", "typo"], ["--only", "battle_hud_authoring"], ["--check", "--full", "--only", "battle_hud_authoring"]):
            with self.subTest(options=options):
                code, calls, timing, _ = self.exercise(options)
                self.assertEqual((code, calls, timing), (2, [], None))

    def test_ui_helpers_require_own_success_marker(self):
        for label in ("battle_action_descriptors", "battle_mage_presenter", "restore_vitals", "hub_mercenaries", "hub_smith", "hub_development", "hub_deck", "hub_party_order", "hub_approved_ui"):
            with self.subTest(label=label):
                options = ["--check", "--only", label]
                code, calls, _, _ = self.exercise(options)
                self.assertEqual((code, calls), (0, ["import", "startup", label]))
                code, _, timing, _ = self.exercise(options, "marker:" + label)
                self.assertEqual(code, 1)
                self.assertEqual(timing["checks"][label]["status"], "FAIL")

    def test_failures_record_status_and_never_pass(self):
        for failure in ("marker", "exit", "timeout"):
            with self.subTest(failure=failure):
                code, _, timing, output = self.exercise(["--check", "--only", "battle_hud_authoring"], failure)
                self.assertEqual(code, 1)
                self.assertEqual(timing["checks"]["battle_hud_authoring"]["status"], "TIMEOUT" if failure == "timeout" else "FAIL")
                self.assertNotIn("battle_hud_authoring PASS", output)

    def test_core_can_be_selected_without_entire_schedule(self):
        code, calls, timing, _ = self.exercise(["--check", "--only", "core"])
        self.assertEqual((code, calls), (0, ["import", "startup", "core"]))
        self.assertEqual(timing["checks"]["core"]["status"], "PASS")

    def test_independent_checks_continue_after_failure(self):
        for failure in ("marker", "exit", "timeout", "launch", "engine"):
            with self.subTest(failure=failure):
                code, calls, timing, output = self.exercise(
                    ["--check", "--only", "battle_hud_authoring", "battle_mage_presenter"], failure)
                self.assertEqual(code, 1)
                self.assertEqual(calls[-2:], ["battle_hud_authoring", "battle_mage_presenter"])
                self.assertEqual(timing["checks"]["battle_mage_presenter"]["status"], "PASS")
                self.assertEqual(timing["summary"]["failed_labels"], ["battle_hud_authoring"])
                self.assertEqual(timing["summary"]["unexecuted_requested"], [])
                self.assertIn("SUMMARY:", output)

    def test_infrastructure_failure_blocks_dependents_with_summary(self):
        for label in ("import", "startup"):
            for failure in ("exit", "timeout", "launch", "engine"):
                with self.subTest(label=label, failure=failure):
                    code, calls, timing, _ = self.exercise(
                        ["--check", "--only", "battle_hud_authoring"], failure + ":" + label)
                    self.assertEqual(code, 1)
                    self.assertNotIn("battle_hud_authoring", calls)
                    self.assertEqual(timing["summary"]["failed_labels"], [label])
                    self.assertEqual(timing["summary"]["unexecuted_requested"], ["battle_hud_authoring"])
                    self.assertIn(label, timing["summary"]["blocked"])

    def test_core_has_no_blanket_diagnostic_exemption(self):
        for failure in ("engine", "leak", "count"):
            with self.subTest(failure=failure):
                code, _, timing, _ = self.exercise(["--check", "--only", "core"], failure + ":core")
                self.assertEqual(code, 1)
                self.assertEqual(timing["summary"]["failed_labels"], ["core"])

    def test_invalid_import_cache_blocks_startup_and_requested_suite(self):
        for failure in ("cache_missing", "cache_archived"):
            with self.subTest(failure=failure):
                code, calls, timing, _ = self.exercise(
                    ["--check", "--only", "battle_hud_authoring"], failure + ":import")
                self.assertEqual((code, calls), (1, ["import"]))
                self.assertEqual(timing["summary"]["failed_labels"], ["import"])
                self.assertEqual(timing["summary"]["unexecuted_requested"], ["battle_hud_authoring"])
                self.assertIn("class cache", timing["summary"]["blocked"])

    def test_success_summary_covers_every_executed_check(self):
        code, calls, timing, _ = self.exercise(["--check", "--only", "battle_hud_authoring"])
        self.assertEqual(code, 0)
        self.assertEqual(timing["summary"], {
            "passed": len(calls), "failed": 0, "timed_out": 0,
            "failed_labels": [], "unexecuted_requested": [], "blocked": None,
        })

    def test_list_does_not_copy_or_start_godot(self):
        code, calls, timing, output = self.exercise(["--list-checks"])
        self.assertEqual((code, calls, timing), (0, [], None))
        self.assertIn("battle_hud_authoring\n", output)

    def test_board_clone_probe_is_opt_in_and_keeps_infrastructure(self):
        code, calls, timing, _ = self.exercise(["--check", "--only", "board_clone_probe"])
        self.assertEqual((code, calls), (0, ["import", "startup", "profile_board_clone"]))
        self.assertEqual(timing["checks"]["board_clone_probe"]["status"], "PASS")
        _, default_calls, _, _ = self.exercise(["--check"])
        self.assertNotIn("profile_board_clone", default_calls)

    def test_board_clone_probe_cannot_pass_without_completion_or_clean_exit(self):
        for failure in ("marker", "exit", "timeout"):
            with self.subTest(failure=failure):
                code, _, timing, _ = self.exercise(["--check", "--only", "board_clone_probe"], failure + ":profile_board_clone")
                self.assertEqual(code, 1)
                self.assertNotEqual(timing["checks"]["board_clone_probe"]["status"], "PASS")

    def test_item_graph_clone_probe_is_opt_in(self):
        code, calls, timing, _ = self.exercise(["--check", "--only", "item_graph_clone_probe"])
        self.assertEqual((code, calls), (0, ["import", "startup", "profile_item_graph_clone"]))
        self.assertEqual(timing["checks"]["item_graph_clone_probe"]["status"], "PASS")
        for mode in (["--check"], ["--check", "--full"], ["--render-check"]):
            _, default_calls, _, _ = self.exercise(mode)
            self.assertNotIn("profile_item_graph_clone", default_calls)

    def test_item_graph_clone_probe_requires_complete_clean_run(self):
        for failure in ("marker", "done", "diagnostic", "exit", "timeout"):
            with self.subTest(failure=failure):
                code, _, timing, _ = self.exercise(["--check", "--only", "item_graph_clone_probe"], failure + ":profile_item_graph_clone")
                self.assertEqual(code, 1)
                self.assertNotEqual(timing["checks"]["item_graph_clone_probe"]["status"], "PASS")

    def test_forecast_clone_probe_is_explicit_opt_in(self):
        code, calls, timing, _ = self.exercise(["--check", "--only", "forecast_clone_probe"])
        self.assertEqual((code, calls), (0, ["import", "startup", "forecast_clone_probe"]))
        self.assertEqual(timing["checks"]["forecast_clone_probe"]["status"], "PASS")
        command = self.last_commands[-1][0]
        self.assertEqual(command[command.index("--script") + 1], "tools/demo/profile_forecast_clone.gd")
        self.assertEqual(command[-2:], ["--", "--verify-only"])
        for mode in (["--check"], ["--check", "--full"], ["--render-check"]):
            _, default_calls, _, _ = self.exercise(mode)
            self.assertNotIn("forecast_clone_probe", default_calls)

    def test_forecast_clone_probe_requires_complete_clean_run(self):
        for failure in ("marker", "done", "diagnostic", "warning", "exit", "timeout"):
            with self.subTest(failure=failure):
                code, _, timing, _ = self.exercise(["--check", "--only", "forecast_clone_probe"], failure + ":forecast_clone_probe")
                self.assertEqual(code, 1)
                self.assertNotEqual(timing["checks"]["forecast_clone_probe"]["status"], "PASS")

    def test_action_clone_tests_are_explicit_opt_in(self):
        cases = (("action_clone_worker", "tests/test_action_forecast_worker.gd", "ACTION FORECAST WORKER RESULTS:"),
                 ("action_clone_ui", "tests/test_action_forecast_async_ui.gd", "ACTION ASYNC UI RESULTS:"))
        for label, script, marker in cases:
            with self.subTest(label=label):
                code, calls, timing, _ = self.exercise(["--check", "--only", label])
                self.assertEqual((code, calls), (0, ["import", "startup", label]))
                self.assertEqual(timing["checks"][label]["status"], "PASS")
                command, _, headless = self.last_commands[-1]
                self.assertEqual(command[command.index("--script") + 1], script)
                self.assertEqual(command[-2:], ["--", "--forecast-clone"])
                self.assertTrue(headless)
                for mode in (["--check"], ["--check", "--full"], ["--render-check"]):
                    _, default_calls, _, _ = self.exercise(mode)
                    self.assertNotIn(label, default_calls)
                if label == "action_clone_ui":
                    _, render_calls, _, _ = self.exercise(["--render-check", "--only", label])
                    self.assertEqual(render_calls, ["import", "startup", label])
                    self.assertFalse(self.last_commands[-1][2])

    def test_art_checks_automatically_include_all_visual_gates(self):
        code, calls, timing, _ = self.exercise(["--check", "--only", "art_trial_battle"])
        self.assertEqual(code, 0)
        self.assertEqual(calls, ["import", "startup", "environment_visual_contract", "unit_visual_contract",
                                 "defender_idle_clock", "defender_idle", "defender_buff",
                                 "defender_death", "defender_death_routes", "defender_cloth_palette", "rogue_cloth_palette",
                                 "rogue_animations", "rogue_buff", "rogue_death_routes", "archer_idle", "archer_cloth_palette",
                                 "visual_scene_contract", "art_trial_battle", "presentation_consequences",
                                 "presentation_environment", "battle_camera_ui", "battle_execution_ui"])
        self.assertEqual(timing["checks"]["visual_scene_contract"]["status"], "PASS")

    def test_archer_cloth_palette_is_an_independent_check(self):
        code, calls, timing, _ = self.exercise(["--check", "--only", "archer_cloth_palette"])
        self.assertEqual(code, 0)
        self.assertEqual(calls, ["import", "startup", "archer_cloth_palette"])
        self.assertEqual(timing["checks"]["archer_cloth_palette"]["status"], "PASS")
        _, render_calls, _, _ = self.exercise(["--render-check", "--only", "archer_cloth_palette"])
        self.assertEqual(render_calls, ["import", "startup", "archer_cloth_palette"])
        command, _, headless = self.last_commands[-1]
        self.assertFalse(headless)
        self.assertEqual(command[-2], "--")
        self.assertTrue(command[-1].startswith("--captures="))

    def test_visual_gate_requires_its_result_marker(self):
        code, calls, timing, output = self.exercise(
            ["--check", "--only", "visual_scene_contract"], "marker:visual_scene_contract")
        self.assertEqual(code, 1)
        self.assertIn("visual_scene_contract", calls)
        self.assertEqual(timing["checks"]["visual_scene_contract"]["status"], "FAIL")
        self.assertNotIn("visual_scene_contract PASS", output)

        code, calls, timing, output = self.exercise(
            ["--check", "--only", "defender_cloth_palette"], "marker:defender_cloth_palette")
        self.assertEqual(code, 1)
        self.assertIn("defender_cloth_palette", calls)
        self.assertEqual(timing["checks"]["defender_cloth_palette"]["status"], "FAIL")
        self.assertNotIn("defender_cloth_palette PASS", output)

        code, calls, timing, output = self.exercise(
            ["--check", "--only", "rogue_cloth_palette"], "marker:rogue_cloth_palette")
        self.assertEqual(code, 1)
        self.assertIn("rogue_cloth_palette", calls)
        self.assertEqual(timing["checks"]["rogue_cloth_palette"]["status"], "FAIL")
        self.assertNotIn("rogue_cloth_palette PASS", output)

        code, calls, timing, output = self.exercise(
            ["--check", "--only", "archer_cloth_palette"], "marker:archer_cloth_palette")
        self.assertEqual(code, 1)
        self.assertIn("archer_cloth_palette", calls)
        self.assertEqual(timing["checks"]["archer_cloth_palette"]["status"], "FAIL")
        self.assertNotIn("archer_cloth_palette PASS", output)

    def test_acid_tile_animation_is_opt_in_and_has_strict_marker(self):
        code, calls, timing, _ = self.exercise(["--check", "--only", "acid_tile_animation"])
        self.assertEqual((code, calls), (0, ["import", "startup", "acid_tile_animation"]))
        self.assertEqual(timing["checks"]["acid_tile_animation"]["status"], "PASS")
        command, _, headless = self.last_commands[-1]
        self.assertTrue(headless)
        self.assertEqual(command[command.index("--script") + 1], "tests/test_acid_tile_animation.gd")
        _, other_calls, _, _ = self.exercise(["--check", "--only", "battle_hud_authoring"])
        self.assertNotIn("acid_tile_animation", other_calls)
        _, render_calls, _, _ = self.exercise(["--render-check", "--only", "acid_tile_animation"])
        self.assertEqual(render_calls, ["import", "startup", "acid_tile_animation"])
        command, _, headless = self.last_commands[-1]
        self.assertFalse(headless)
        self.assertEqual(command[command.index("--script") + 1], "tests/test_acid_tile_animation.gd")
        self.assertEqual(command[-2], "--")
        self.assertTrue(command[-1].startswith("--captures="))

    def test_acid_tile_animation_requires_its_result_marker(self):
        code, calls, timing, output = self.exercise(
            ["--check", "--only", "acid_tile_animation"], "marker:acid_tile_animation")
        self.assertEqual(code, 1)
        self.assertIn("acid_tile_animation", calls)
        self.assertEqual(timing["checks"]["acid_tile_animation"]["status"], "FAIL")
        self.assertNotIn("acid_tile_animation PASS", output)

    def test_all_visual_gates_propagate_process_failures(self):
        for label in ("environment_visual_contract", "unit_visual_contract", "visual_scene_contract", "defender_idle_clock", "defender_idle", "defender_buff", "defender_death", "defender_death_routes", "defender_cloth_palette", "rogue_cloth_palette", "rogue_animations", "rogue_buff", "rogue_death_routes", "archer_idle", "archer_cloth_palette",
                      "presentation_consequences", "presentation_environment", "battle_camera_ui", "battle_execution_ui"):
            with self.subTest(label=label):
                code, calls, timing, output = self.exercise(
                    ["--check", "--only", label], "exit:" + label)
                self.assertEqual(code, 1)
                self.assertIn(label, calls)
                self.assertEqual(timing["checks"][label]["status"], "FAIL")
                self.assertNotIn(label + " PASS", output)


class InteractiveLaunchTests(unittest.TestCase):
    def test_unknown_spawn_result_never_reuses_possibly_running_generation(self):
        with tempfile.TemporaryDirectory(prefix="into-dedung-play-orphan-") as directory:
            repo = Path(directory)
            engine = repo / "godot.exe"
            engine.write_bytes(b"fake engine")
            (repo / "project.godot").write_text("config_version=5\n", encoding="utf-8")

            def fake_import(command, **kwargs):
                project = Path(command[command.index("--path") + 1])
                (project / ".godot").mkdir(exist_ok=True)
                (project / ".godot/global_script_class_cache.cfg").write_text("", encoding="utf-8")
                return subprocess.CompletedProcess(command, 0)

            with patch.object(isolate.subprocess, "check_output", return_value=b"project.godot\0"), patch.object(isolate.subprocess, "run", side_effect=fake_import), patch.object(isolate.subprocess, "Popen", side_effect=KeyboardInterrupt), contextlib.redirect_stdout(io.StringIO()):
                with self.assertRaises(KeyboardInterrupt):
                    isolate.run_cached_interactive(repo, str(engine))
            state = json.loads((repo / "test_reports/interactive-cache/state.json").read_text(encoding="utf-8"))
            self.assertEqual(state["phase"], "playing")
            with isolate.InteractiveCache(repo, state["engine"]) as cache:
                self.assertNotEqual(cache.generation.name, state["generation"])
                self.assertTrue((cache.root / state["generation"] / "project/project.godot").is_file())

    def test_cached_launch_reuses_import_updates_sources_and_isolates_profiles(self):
        with tempfile.TemporaryDirectory(prefix="into-dedung-play-cli-") as directory:
            repo = Path(directory)
            engine = repo / "godot.exe"
            engine.write_bytes(b"fake engine")
            source = repo / "tools/demo/isolate.py"
            source.parent.mkdir(parents=True)
            source.write_text("", encoding="utf-8")
            (repo / "project.godot").write_text("config_version=5\n", encoding="utf-8")
            (repo / "docs").mkdir()
            (repo / "docs/tracked.md").write_text("tracked one\n", encoding="utf-8")
            (repo / "docs/untracked.md").write_text("untracked one\n", encoding="utf-8")
            imports, games = [], []

            def fake_import(command, **kwargs):
                project = Path(command[command.index("--path") + 1])
                imports.append(project)
                (project / ".godot").mkdir(exist_ok=True)
                (project / ".godot/global_script_class_cache.cfg").write_text("", encoding="utf-8")
                return subprocess.CompletedProcess(command, 0)

            class Game:
                pid = 123
                def wait(self, **_): return 0
                def poll(self): return 0

            def fake_game(command, **kwargs):
                games.append((command, kwargs["env"]["APPDATA"]))
                return Game()

            with patch.object(isolate, "__file__", str(source)), patch.object(isolate.subprocess, "check_output", return_value=b"project.godot\0tools/demo/isolate.py\0docs/tracked.md\0docs/untracked.md\0docs/added.md\0"), patch.object(isolate.subprocess, "run", side_effect=fake_import), patch.object(isolate.subprocess, "Popen", side_effect=fake_game), patch("sys.argv", ["isolate", "--godot", str(engine), "--screen", "2"]), contextlib.redirect_stdout(io.StringIO()):
                isolate.main()
                cached_project = imports[0]
                self.assertFalse((cached_project / "docs").exists())
                isolate.main()
                self.assertEqual(len(imports), 1)
                (repo / "docs/tracked.md").write_text("tracked changed\n", encoding="utf-8")
                (repo / "docs/added.md").write_text("new untracked doc\n", encoding="utf-8")
                isolate.main()
                self.assertEqual(len(imports), 1)
                self.assertFalse((cached_project / "docs").exists())
                (repo / "project.godot").write_text("config_version=5\n; changed\n", encoding="utf-8")
                isolate.main()
                self.assertEqual(len(imports), 2)
            self.assertEqual(imports[0], imports[1])
            self.assertEqual(len({profile for _, profile in games}), 4)
            self.assertTrue(all(command[-2:] == ["--screen", "2"] for command, _ in games))
            timings = [json.loads(p.read_text(encoding="utf-8")) for p in (repo / "test_reports").glob("demo-*/timing.json")]
            self.assertEqual(sorted(t["checks"]["import"]["status"] for t in timings), ["PASS", "PASS", "SKIPPED", "SKIPPED"])
            self.assertEqual((imports[0] / "project.godot").read_bytes(), (repo / "project.godot").read_bytes())

    def test_cached_launch_migrates_legacy_docs_out_of_managed_cache(self):
        with tempfile.TemporaryDirectory(prefix="into-dedung-play-migrate-") as directory:
            repo = Path(directory)
            engine = repo / "godot.exe"
            engine.write_bytes(b"fake engine")
            (repo / "project.godot").write_text("config_version=5\n", encoding="utf-8")
            (repo / "docs").mkdir()
            (repo / "docs/old.md").write_text("old report\n", encoding="utf-8")
            with isolate.InteractiveCache(repo, {"path": str(engine), "size": engine.stat().st_size, "mtime_ns": engine.stat().st_mtime_ns}) as cache:
                manifest = cache.sync(["project.godot", "docs/old.md"])
                (cache.project / ".godot/global_script_class_cache.cfg").parent.mkdir(parents=True, exist_ok=True)
                (cache.project / ".godot/global_script_class_cache.cfg").write_text("", encoding="utf-8")
                (cache.project / "docs/old.md.import").write_text("legacy sidecar", encoding="utf-8")
                cache.imported(manifest)
                cache.end_play()

            def fake_import(command, **kwargs):
                project = Path(command[command.index("--path") + 1])
                (project / ".godot/global_script_class_cache.cfg").write_text("", encoding="utf-8")
                return subprocess.CompletedProcess(command, 0)

            class Game:
                pid = 123
                def wait(self, **_): return 0
                def poll(self): return 0

            with patch.object(isolate.subprocess, "check_output", return_value=b"project.godot\0docs/old.md\0"), patch.object(isolate.subprocess, "run", side_effect=fake_import) as imported, patch.object(isolate.subprocess, "Popen", return_value=Game()), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(isolate.run_cached_interactive(repo, str(engine)), 0)
            imported.assert_called_once()
            with isolate.InteractiveCache(repo, {"path": str(engine), "size": engine.stat().st_size, "mtime_ns": engine.stat().st_mtime_ns}) as cache:
                self.assertFalse((cache.project / "docs").exists())
                self.assertFalse((cache.project / "docs/old.md.import").exists())
                cache.sync(["project.godot"])
                self.assertFalse(cache.needs_import)

    def test_failed_import_or_cache_never_starts_game(self):
        for failure in ("exit", "diagnostic", "cache", "timeout"):
            with self.subTest(failure=failure), tempfile.TemporaryDirectory(prefix="into-dedung-play-failure-") as directory:
                repo = Path(directory)
                engine = repo / "godot.exe"
                engine.write_bytes(b"fake engine")
                (repo / "project.godot").write_text("config_version=5\n", encoding="utf-8")

                def fail_import(command, **kwargs):
                    if failure == "timeout":
                        raise subprocess.TimeoutExpired(command, 120)
                    if failure == "diagnostic":
                        kwargs["stdout"].write(b"SCRIPT ERROR: test\n")
                    return subprocess.CompletedProcess(command, 1 if failure == "exit" else 0)

                with patch.object(isolate.subprocess, "check_output", return_value=b"project.godot\0"), patch.object(isolate.subprocess, "run", side_effect=fail_import), patch.object(isolate.subprocess, "Popen") as game, contextlib.redirect_stdout(io.StringIO()):
                    self.assertEqual(isolate.run_cached_interactive(repo, str(engine)), 1)
                    game.assert_not_called()


if __name__ == "__main__":
    unittest.main()
