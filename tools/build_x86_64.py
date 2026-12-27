#!/usr/bin/env python3
"""Assemble NASM ELF64 sources and link a System V AMD64 executable."""
import argparse
from pathlib import Path
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(dir=args.output.parent) as directory:
        obj = Path(directory) / "main.o"
        subprocess.run(["nasm", "-f", "elf64", "-o", str(obj), str(args.source)], check=True)
        subprocess.run(["gcc", "-no-pie", "-o", str(args.output), str(obj), "-lm"], check=True)


if __name__ == "__main__":
    main()
