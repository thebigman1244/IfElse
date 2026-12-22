import json
from pathlib import Path
import subprocess
import sys
import unittest
from statistics import median
from unittest.mock import patch

import locality

from evaluate import cases, invoke, read_answer


FOLDER = Path(__file__).parent
REPORTS = {
    "": FOLDER / "results.json",
    "-v3": FOLDER / "results-v3.json",
    "-v4": FOLDER.parents[1] / "benchmarks70" / "evaluation_v4.json",
}


class ScoringTests(unittest.TestCase):
    def setUp(self):
        self.suite = list(cases())

    def example(self, group):
        return next(c for c in self.suite if c.group == group)

    def test_distances_are_paired(self):
        original = [c.expected for c in self.suite if c.group == "distance first"]
        reversed_order = [c.expected for c in self.suite if c.group == "time first"]
        self.assertEqual(original, ["164.5 miles", "78 miles", "54 miles", "48.75 miles"])
        self.assertEqual(original, reversed_order)

    def test_distance_requires_final_value_and_units(self):
        case = self.example("time first")
        self.assertEqual(read_answer(case, "164.5 miles."), case.expected)
        for reply in ("1164.5 miles.", "164.5 kilometers", "164.5 miles. Answer: 3 miles."):
            self.assertNotEqual(read_answer(case, reply), case.expected)

    def test_wrong_subject_and_echo_do_not_count(self):
        case = self.example("changed subject")
        self.assertEqual(read_answer(case, "Therefore, Mira is a mammal."), case.expected)
        for reply in (case.prompt, "Mira is a mammal. Therefore, Tom is a mammal.",
                      "Mira is a mammal? No."):
            self.assertNotEqual(read_answer(case, reply), case.expected)

    def test_only_last_turn_counts(self):
        case = self.example("session")
        earlier = "ifelse14> Your name is Niko.\nifelse14> I forgot.\nifelse14> "
        self.assertEqual(read_answer(case, earlier), "I forgot.")
        self.assertIsNone(read_answer(case, earlier.strip()))

    def test_output_does_not_mask_process_errors(self):
        with self.assertRaises(subprocess.CalledProcessError):
            invoke(sys.executable, "-c", "print(53); raise SystemExit(1)")
        with self.assertRaises(ValueError):
            invoke(sys.executable, "-c", "import sys; print(53); print('error', file=sys.stderr)")
        with self.assertRaises(subprocess.TimeoutExpired):
            invoke(sys.executable, "-c", "import time; time.sleep(2)", timeout=0.01)

    def test_published_runs(self):
        versions = ["IfElse-3GB", "IfElse-14GB", "IfElse-32GB", "IfElse-70GB"]
        previous = []
        for count, (suffix, path) in enumerate(REPORTS.items(), 2):
            with self.subTest(suffix=suffix):
                report = json.loads(path.read_text())
                self.check_report(report, count)
                models = report["models"]
                self.assertEqual([m["version"].split()[0] for m in models], versions[:count])
                self.assertEqual(models[:len(previous)], previous)
                previous = models

    def check_report(self, report, model_count):
        self.assertEqual(report["protocol"], 1)
        self.assertEqual([c.__dict__ for c in self.suite], report["cases"])
        self.assertEqual(len(report["models"]), model_count)
        for model in report["models"]:
            self.assertEqual(len(model["outcomes"]), len(self.suite))
            counts = {}
            for case, outcome in zip(self.suite, model["outcomes"]):
                group = counts.setdefault(case.group, {"pass": 0, "fail": 0, "unsupported": 0})
                result = outcome["status"]
                if result == "unsupported":
                    self.assertTrue(model["version"].startswith("IfElse-3GB "))
                    self.assertEqual(case.command, "--reason")
                else:
                    match = read_answer(case, outcome["stdout"]) == case.expected
                    self.assertEqual(result, "pass" if match else "fail")
                group[result] += 1
            self.assertEqual(counts, model["summary"])


class LocalityTests(unittest.TestCase):
    def test_inputs_match_and_only_order_changes(self):
        workloads = locality.workloads("first", "last")
        self.assertCountEqual(workloads["grouped"], workloads["alternating"])
        for name, switches in (("grouped", 1), ("alternating", 127)):
            calls = workloads[name]
            self.assertEqual(len(calls), 128)
            self.assertEqual(sum(a != b for a, b in zip(calls, calls[1:])), switches)

    def test_reject_missing_or_incorrect_reply(self):
        for transcript in ("ifelse> ", "ifelse> wrong\nifelse> "):
            with patch.object(locality, "invoke", return_value=transcript):
                with self.assertRaises(ValueError):
                    locality.measure(None, [("a", "expected")])

    def test_recorded_medians_and_binaries(self):
        for suffix in REPORTS:
            with self.subTest(suffix=suffix):
                self.check_sessions(suffix)

    def check_sessions(self, suffix):
        data = json.loads((FOLDER / f"locality{suffix}.json").read_text())
        behavior = json.loads(REPORTS[suffix].read_text())
        self.assertEqual(data["protocol"], 1)
        self.assertEqual(data["calls_per_session"], 2 * locality.PAIRS)
        self.assertEqual(data["rounds"], locality.ROUNDS)
        self.assertEqual([m["launcher_sha256"] for m in data["models"]],
                         [m["launcher_sha256"] for m in behavior["models"]])
        for model, record in zip(data["models"], behavior["models"]):
            self.assertEqual(model["version"], record["version"])
            first, last = model["endpoints"]
            self.assertRegex(first, r"^module=0 value=42 result=[0-9]+$")
            self.assertRegex(last, f"^module={record['catalog_modules'] - 1} value=42 result=[0-9]+$")
            self.assertEqual(set(model["sessions"]), {"grouped", "alternating"})
            for session in model["sessions"].values():
                samples = session["elapsed_ns"]
                self.assertEqual(len(samples), locality.ROUNDS)
                self.assertTrue(all(t > 0 for t in samples))
                self.assertEqual(round(median(samples) / 1e6, 4), session["median_ms"])


if __name__ == "__main__":
    unittest.main()
