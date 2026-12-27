#!/usr/bin/env python3
"""Print a compressed report in short, ordered CI log lines."""
import base64
import gzip
from pathlib import Path
import sys

label = sys.argv[2] if len(sys.argv) > 2 else "BLOOD"
if not label.isascii() or not label.isalpha():
    raise ValueError("Report label must contain ASCII letters")
data = base64.b64encode(gzip.compress(Path(sys.argv[1]).read_bytes(), mtime=0)).decode("ascii")
parts = [data[i:i + 3000] for i in range(0, len(data), 3000)]
for i, part in enumerate(parts, 1):
    print(f"DENSIA_{label}_CHUNK {i}/{len(parts)} {part}", flush=True)
