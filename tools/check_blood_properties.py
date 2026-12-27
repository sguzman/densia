#!/usr/bin/env python3
"""Seeded differential checks for selected Blood and Rust implementations."""
import argparse
import itertools
import math
from pathlib import Path
import random
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def cases(seed, count):
    rng = random.Random(seed)
    for _ in range(count):
        a, b = (rng.randrange(0, 1000000) for _ in range(2))
        yield "gcd", f"{a}\n{b}\n", [math.gcd(a, b)]
        n = rng.randrange(0, 1000)
        yield "sum-squares-input", f"{n}\n", [n * (n - 1) * (2 * n - 1) // 6]
        xs = [rng.randrange(-15, 16) for _ in range(rng.randrange(1, 70))]
        data = " ".join(map(str, xs)) + "\n"
        yield "stable-dedup", data, list(dict.fromkeys(xs))
        runs = [(value, len(list(group))) for value, group in itertools.groupby(xs)]
        yield "run-length", data, [x for pair in runs for x in pair]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seed", type=int, default=20261227)
    parser.add_argument("--count", type=int, default=40)
    args = parser.parse_args()
    if args.count < 1:
        parser.error("--count must be positive")
    with tempfile.TemporaryDirectory(prefix="densia-blood-properties-") as tmp:
        tmp = Path(tmp)
        executables = {}
        for project in ("gcd", "sum-squares-input", "stable-dedup", "run-length"):
            path = next((ROOT / "projects").glob(f"*/{project}"))
            blood, rust = tmp / (project + "-blood"), tmp / (project + "-rust")
            subprocess.run(["python3", str(ROOT / "tools/build_blood.py"),
                            str(path / "blood"), str(blood)], check=True)
            subprocess.run(["rustc", "-O", str(path / "rust/main.rs"),
                            "-o", str(rust)], check=True)
            executables[project] = (blood, rust)
        checked = 0
        for project, data, expected in cases(args.seed, args.count):
            for exe in executables[project]:
                result = subprocess.run([str(exe)], input=data, text=True,
                                        capture_output=True, check=True, timeout=10)
                actual = [int(x) for x in result.stdout.split()]
                if actual != expected:
                    raise AssertionError(f"{project} {exe.name}: {data!r}: {actual} != {expected}")
            checked += 1
    print(f"Passed {checked} generated cases against both languages and Python oracles (seed {args.seed})")


if __name__ == "__main__":
    main()
