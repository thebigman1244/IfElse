"""Fixed capital lookups across four full launchers, separate from Protocol 1."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys


# Three legacy keys, three Expert additions, three Frontier additions and
# three missing keys. These strata were selected after reading the tables.
CASES = (
    ("France", "Paris"), ("Japan", "Tokyo"), ("Canada", "Ottawa"),
    ("Italy", "Rome"), ("Germany", "Berlin"), ("Norway", "Oslo"),
    ("Morocco", "Rabat"), ("Kenya", "Nairobi"), ("Ireland", "Dublin"),
    ("Peru", "Lima"), ("Austria", "Vienna"), ("Chile", "Santiago"),
)


def measure(launcher):
    path = Path(launcher).resolve()
    env = os.environ.copy()
    env.pop("IFELSE_CATALOG_PATH", None)

    def ask(*args):
        run = subprocess.run([path, *args], env=env, check=True, capture_output=True,
                             text=True, timeout=30)
        if run.stderr:
            raise RuntimeError(run.stderr)
        return run.stdout.rstrip("\r\n")

    answers = []
    for country, city in CASES:
        prompt = f"capital of {country}"
        expected = f"The capital of {country} is {city}."
        actual = ask("--fact", prompt)
        answers.append(dict(prompt=prompt, expected=expected, actual=actual,
                            passed=actual == expected or actual.startswith(expected + " ")))
    return dict(version=ask("--version"), sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                passed=sum(row["passed"] for row in answers), answers=answers)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("usage: lookup.py LAUNCHER [LAUNCHER ...]")
    print(json.dumps([measure(path) for path in sys.argv[1:]], indent=2))
