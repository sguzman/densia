#!/usr/bin/env python3
"""Build a standalone Blood package with the pinned native compiler."""
import os
from pathlib import Path
import subprocess
import sys

package, output = map(Path, sys.argv[1:])
env = dict(os.environ)
env.setdefault("BLOOD_CPU", "generic")
subprocess.run(["blood", "build", "bench.main", "--opt", "3", "-o",
                str(output.resolve())], cwd=package, env=env, check=True)
