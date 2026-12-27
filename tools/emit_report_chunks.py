#!/usr/bin/env python3
"""Print a compressed report in short, ordered CI log lines."""
import base64
import gzip
from pathlib import Path
import sys

data = base64.b64encode(gzip.compress(Path(sys.argv[1]).read_bytes(), mtime=0)).decode("ascii")
parts = [data[i:i + 3000] for i in range(0, len(data), 3000)]
for i, part in enumerate(parts, 1):
    print(f"DENSIA_BLOOD_CHUNK {i}/{len(parts)} {part}", flush=True)
