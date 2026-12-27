#!/usr/bin/env python3
"""Run C fixtures under UBSan and check seeded cases against Python oracles."""
import argparse
import itertools
import json
import math
from pathlib import Path
import random
import subprocess
import tempfile

import lab

ROOT = Path(__file__).resolve().parents[1]


def generated(seed, count):
    rng = random.Random(seed)
    for _ in range(count):
        a, b = (rng.randrange(0, 1000000) for _ in range(2))
        yield "gcd", f"{a} {b}\n", math.gcd(a, b), "integer"
        n = rng.randrange(0, 200001)
        yield "sum-squares-input", f"{n}\n", n*(n-1)*(2*n-1)//6, "integer"
        xs = [rng.randrange(-100, 101) for _ in range(rng.randrange(1, 80))]
        ys = [rng.randrange(-100, 101) for _ in xs]
        line = " ".join(map(str, xs)) + "\n"
        yield "dot-product", line + " ".join(map(str, ys)) + "\n", sum(x*y for x,y in zip(xs,ys)), "integer"
        yield "variance-numerator", line, len(xs)*sum(x*x for x in xs)-sum(xs)**2, "integer"
        yield "stable-dedup", line, list(dict.fromkeys(xs)), "integer-vector"
        runs = [(x, len(list(group))) for x, group in itertools.groupby(xs)]
        yield "run-length", line, [v for run in runs for v in run], "integer-vector"


def run(exe, data, expected, output_format, label):
    p = subprocess.run([str(exe)], input=data, capture_output=True, text=True, timeout=30)
    if p.returncode or p.stderr:
        raise RuntimeError(f"{label}: exit {p.returncode}: {p.stderr[:1000]}")
    lab.validate(p.stdout, expected, output_format)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seed", type=int, default=20261227)
    parser.add_argument("--count", type=int, default=30)
    parser.add_argument("--address", action="store_true", help="also enable AddressSanitizer on Linux")
    args = parser.parse_args()
    if args.count < 1:
        parser.error("--count must be positive")
    with tempfile.TemporaryDirectory(prefix="densia-c-ubsan-") as tmp:
        tmp = Path(tmp)
        executables = {}
        fixtures = 0
        for manifest in sorted((ROOT / "projects").rglob("project.json")):
            spec = json.loads(manifest.read_text())
            impl = next((i for i in spec["implementations"] if i["language"] == "C"), None)
            if not impl:
                raise RuntimeError(f"Missing C implementation for {spec['id']}")
            build = tmp / spec["id"]
            build.mkdir()
            command = lab.expand(impl["build"], manifest.parent, build)
            command[command.index("-O3")] = "-O1"
            sanitizers = ["-fsanitize=address,undefined", "-fno-omit-frame-pointer", "-no-pie"] if args.address else ["-fsanitize=undefined"]
            command[1:1] = ["-g", "-fno-sanitize-recover=all", *sanitizers]
            subprocess.run(command, check=True, capture_output=True, text=True)
            exe = build / "main"
            executables[spec["id"]] = exe
            cases = spec.get("cases", [{"id": "default", "expected": spec.get("expected"), "stdin": ""}])
            for case in cases:
                with lab.case_input(case) as data:
                    run(exe, data or "", case["expected"], spec.get("output_format", "integer"),
                        f"{spec['id']}/{case['id']}")
                fixtures += 1
        if not executables:
            raise RuntimeError("No C implementations found")
        checked = 0
        for project, data, expected, fmt in generated(args.seed, args.count):
            run(executables[project], data, expected, fmt, project)
            checked += 1
    mode = "ASan/UBSan" if args.address else "UBSan"
    print(f"{mode} passed {len(executables)} programs, {fixtures} fixtures and {checked} seeded cases (seed {args.seed})")


if __name__ == "__main__":
    main()
