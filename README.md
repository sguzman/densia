# Densia

A comparative programming laboratory exploring code density, expressiveness, performance and scaling in Uiua, Rust, Python, Ruby and Common Lisp (SBCL).

Every project has a shared specification and independent idiomatic implementations. Dense variants are optional and separately labelled. Correctness precedes comparisons; no missing measurement is treated as zero.

## Getting started (Linux)

```sh
nix develop
python3 tools/lab.py test
python3 tools/lab.py measure
python3 tools/lab.py benchmark --repeat 7
```

The benchmark prints JSON; redirect to a named results file to retain it. The Nix input is an exact revision; generate and commit flake.lock before claiming fully verified reproducibility. Toolchain installation is excluded from performance measurements.

See [methodology](docs/methodology.md), [roadmap](ROADMAP.md), [status](STATUS.md) and [calibration project](projects/mathematics/sum-squares/SPEC.md).
