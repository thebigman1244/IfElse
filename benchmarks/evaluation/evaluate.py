#!/usr/bin/env python3
"""Behavioral checks for the IfElse command line. Python 3.9+, standard library."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import re
import subprocess
import sys
from dataclasses import asdict, dataclass


@dataclass(frozen=True)
class Case:
    group: str
    prompt: str
    expected: str
    command: str
    readout: str = "exact"


def cases():
    for topic, answer in (
        ("capital of Japan", "The capital of Japan is Tokyo."),
        ("water formula", "Water is H2O: two hydrogen atoms and one oxygen atom."),
        ("binary", "Binary uses digits zero and one."),
        ("algorithm", "An algorithm is a finite procedure for solving a problem."),
    ):
        yield Case("lookup", topic, answer, "--fact")

    for expression, answer in (
        ("17+4*9", "53"), ("(17+4)*9", "189"), ("(-3)*8+5", "-19"),
        ("137%13", "7"), ("(29-14)/4", "3.75"), ("6-(7-9)", "8"),
    ):
        yield Case("arithmetic", expression, answer, "--calc")

    for expression, error in (
        ("26/(8-8)", "division by zero"),
        ("1 +", "expected a number"),
        ("(4*7", "missing closing parenthesis"),
    ):
        yield Case("invalid arithmetic", expression, "error: " + error, "--calc")

    # Keep the physical problem fixed within each pair. Only the wording changes.
    for miles, hours, target in ((47, 2, 7), (91, 7, 6), (144, 8, 3), (39, 4, 5)):
        answer = f"{miles * target / hours:g} miles"
        ordered = f"A bike covers {miles} miles in {hours} hours. How far in {target} hours?"
        reversed_order = f"In {hours} hours a bike covers {miles} miles. How far in {target} hours?"
        yield Case("distance first", ordered, answer, "--reason", "distance")
        yield Case("time first", reversed_order, answer, "--reason", "distance")

    yield Case("stock conclusion", "All cats are mammals. Tom is a cat.", "Tom is a mammal", "--reason", "conclusion")
    for name in ("Mira", "Lin", "Ivo"):
        yield Case("changed subject", f"All cats are mammals. {name} is a cat.",
                   f"{name} is a mammal", "--reason", "conclusion")
    for name, source, target in (("Mira", "vop", "mip"), ("Lin", "fep", "vop"), ("Ivo", "mip", "fep")):
        yield Case("new relation", f"All {source}s are {target}s. {name} is a {source}.",
                   f"{name} is a {target}", "--reason", "conclusion")

    for turns, answer in (
        ("remember my name is Niko\nwhat is my name", "Your name is Niko."),
        ("remember my name is Ava\nremember my name is Rae\nwhat is my name", "Your name is Rae."),
        ("remember my name is Ava\nforget name\nwhat is my name", "I do not remember your name."),
        ("remember my favorite color is rust\nwhat is my favorite color", "Your favorite color is rust."),
    ):
        yield Case("session", turns, answer, "chat", "last turn")


def read_answer(case, text):
    """Extract only the final answer in a recognized CLI format."""
    if case.readout == "distance":
        # Require either a bare answer or the complete two-step response.
        match = re.fullmatch(
            r"(?:Step 1: speed = [0-9.]+ / [0-9.]+ = [0-9.]+ miles per hour\. "
            r"Step 2: distance = [0-9.]+ \* [0-9.]+ = )?(\d+(?:\.\d+)? miles)\.?", text)
        return match[1] if match else None
    if case.readout == "conclusion":
        return text.rsplit("Therefore, ", 1)[-1].removesuffix(".")
    if case.readout == "last turn":
        turns = re.split(r"^ifelse\d*> ", text, flags=re.MULTILINE)
        if len(turns) == len(case.prompt.splitlines()) + 2 and not turns[-1]:
            return turns[-2].strip()
        return None
    return text


def invoke(binary, *args, stdin="", timeout=30):
    env = {**os.environ, "LC_ALL": "C"}
    env.pop("IFELSE_CATALOG_PATH", None)
    proc = subprocess.run([binary, *args], input=stdin, capture_output=True, encoding="utf-8",
                          env=env, timeout=timeout, check=True)
    if proc.stderr:
        raise ValueError("unexpected stderr: " + proc.stderr.strip())
    return proc.stdout.rstrip("\n")


def evaluate(binary, suite):
    version = invoke(binary, "--version")
    if not version.startswith("IfElse-"):
        raise ValueError("unrecognized version")
    stats = dict(line.split("=", 1) for line in invoke(binary, "--stats").splitlines() if "=" in line)
    if int(stats.get("catalog_modules", 0)) <= 0:
        raise ValueError("expected a full build with a nonempty catalog")
    # Stats alone cannot detect missing Reasoning shards. Probe the loader too.
    if not re.fullmatch(r"module=0 value=42 result=\d+", invoke(binary, "--catalog", "0", "42")):
        raise ValueError("catalog probe failed")
    commands = set(re.findall(r"^\s*/(\w+)\b", invoke(binary, "--help"), re.MULTILINE))
    if not {"calc", "fact"}.issubset(commands):
        raise ValueError("unrecognized command list")

    summary = {}
    outcomes = []
    for case in suite:
        counts = summary.setdefault(case.group, {"pass": 0, "fail": 0, "unsupported": 0})
        if case.command == "chat":
            text = invoke(binary, stdin=case.prompt + "\n/quit\n")
        elif case.command[2:] not in commands:
            # Older engines route unknown flags into chat and still exit zero.
            counts["unsupported"] += 1
            outcomes.append({"status": "unsupported"})
            continue
        else:
            text = invoke(binary, case.command, case.prompt)
        answer = read_answer(case, text)
        status = "pass" if answer == case.expected else "fail"
        counts[status] += 1
        outcomes.append({"status": status, "stdout": text})

    return {"version": version, "launcher_sha256": hashlib.sha256(binary.read_bytes()).hexdigest(),
            "catalog_modules": int(stats["catalog_modules"]), "summary": summary, "outcomes": outcomes}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("binaries", nargs="+", type=Path, help="full IfElse launchers")
    args = parser.parse_args()
    suite = list(cases())
    try:
        models = [evaluate(binary.resolve(strict=True), suite) for binary in args.binaries]
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        parser.exit(2, f"Evaluation aborted: {error}\n")

    report = {"protocol": 1, "os": platform.system(), "machine": platform.machine(),
              "cases": [asdict(case) for case in suite], "models": models}
    json.dump(report, sys.stdout, indent=2)
    print()


if __name__ == "__main__":
    main()
