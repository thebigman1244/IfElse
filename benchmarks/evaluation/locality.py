#!/usr/bin/env python3
"""Measure the effect of command order in complete IfElse CLI sessions."""

import argparse
import hashlib
import json
from pathlib import Path
import platform
import re
from statistics import median
import subprocess
import sys
from time import perf_counter_ns

from evaluate import invoke


PAIRS = 64
ROUNDS = 10


def endpoint(binary, module):
    output = invoke(binary, "--catalog", str(module), "42")
    if not re.fullmatch(fr"module={module} value=42 result=[0-9]+", output):
        raise ValueError(f"invalid catalog reply for module {module}")
    return f"/catalog {module} 42", output


def workloads(first, last):
    return {
        "grouped": [first] * PAIRS + [last] * PAIRS,
        "alternating": [first, last] * PAIRS,
    }


def measure(binary, calls):
    inputs = "".join(command + "\n" for command, _ in calls) + "/quit\n"
    start = perf_counter_ns()
    output = invoke(binary, stdin=inputs)
    elapsed = perf_counter_ns() - start
    replies = re.split(r"^ifelse\d*> ", output, flags=re.MULTILINE)[1:]
    if replies != [answer + "\n" for _, answer in calls] + [""]:
        raise ValueError("session differs from direct catalog calls")
    return elapsed


def run(paths):
    models = []
    jobs = []
    for binary in paths:
        stats = dict(line.split("=", 1) for line in invoke(binary, "--stats").splitlines() if "=" in line)
        count = int(stats.get("catalog_modules", 0))
        if count < 2:
            raise ValueError("need a full build with at least two catalog modules")
        first, last = endpoint(binary, 0), endpoint(binary, count - 1)
        samples = {}
        models.append({
            "version": invoke(binary, "--version"),
            "launcher_sha256": hashlib.sha256(binary.read_bytes()).hexdigest(),
            "endpoints": [first[1], last[1]],
            "sessions": samples,
        })
        for name, calls in workloads(first, last).items():
            samples[name] = {"elapsed_ns": []}
            jobs.append((binary, calls, samples[name]["elapsed_ns"]))

    for binary, calls, _ in jobs:
        measure(binary, calls)  # One discarded session per condition.
    for index in range(ROUNDS):
        for binary, calls, elapsed in (jobs if index % 2 == 0 else reversed(jobs)):
            elapsed.append(measure(binary, calls))
    for model in models:
        for session in model["sessions"].values():
            session["median_ms"] = round(median(session["elapsed_ns"]) / 1e6, 4)
    return models


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("binaries", nargs="+", type=Path)
    args = parser.parse_args()
    try:
        models = run([p.resolve(strict=True) for p in args.binaries])
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        parser.exit(2, f"Measurement aborted: {error}\n")
    report = {"protocol": 1, "calls_per_session": 2 * PAIRS, "rounds": ROUNDS,
              "os": platform.system(), "os_release": platform.release(),
              "machine": platform.machine(), "python": platform.python_version(),
              "models": models}
    json.dump(report, sys.stdout, indent=2)
    print()


if __name__ == "__main__":
    main()
