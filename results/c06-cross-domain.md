# C06 cross-domain analysis

Ratios compare each implementation with Rust from the same project and
the same clean benchmark report. Below 1 means fewer bytes or less time.
Time ratios are the median of paired case medians per project, then the
median across projects. Each project has equal weight. Coverage counts
show how many projects contributed. Missing measurements are omitted.
Wall time includes process startup and I/O. Reports from different hosts
are never paired with one another. Domain summaries combine ratios from
separate runs and are descriptive, not controlled cross-host rankings.

| Domain | Language | Passed projects | Size pairs | Median byte ratio | Time pairs | Median time ratio |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| applications | Blood | 14 | 14 | 2.09 | 14 | 0.92 |
| applications | C | 14 | 14 | 2.35 | 14 | 0.90 |
| applications | Common Lisp | 14 | 14 | 0.74 | 14 | 12.09 |
| applications | Python | 14 | 14 | 0.58 | 14 | 10.54 |
| applications | Ruby | 14 | 14 | 0.52 | 14 | 29.16 |
| applications | Rust | 14 | 14 | 1.00 | 14 | 1.00 |
| applications | Uiua | 14 | 14 | 0.89 | 14 | 37.18 |
| applications | V | 14 | 14 | 0.79 | 14 | 1.16 |
| applications | x86-64 Assembly | 14 | 14 | 2.24 | 14 | 0.88 |
| graphics | Blood | 5 | 5 | 3.95 | 5 | 0.43 |
| graphics | C | 5 | 5 | 4.84 | 5 | 0.51 |
| graphics | Common Lisp | 5 | 5 | 0.58 | 5 | 7.08 |
| graphics | Python | 5 | 5 | 0.37 | 5 | 8.27 |
| graphics | Ruby | 5 | 5 | 0.36 | 5 | 20.14 |
| graphics | Rust | 5 | 5 | 1.00 | 5 | 1.00 |
| graphics | Uiua | 5 | 5 | 0.30 | 5 | 10.97 |
| graphics | V | 5 | 5 | 0.59 | 5 | 0.65 |
| graphics | x86-64 Assembly | 5 | 5 | 4.11 | 5 | 0.50 |
| mathematics | Blood | 9 | 9 | 3.94 | 9 | 0.94 |
| mathematics | C | 9 | 9 | 5.20 | 9 | 0.90 |
| mathematics | Common Lisp | 9 | 9 | 0.62 | 9 | 12.33 |
| mathematics | Python | 9 | 9 | 0.26 | 9 | 11.77 |
| mathematics | Ruby | 9 | 9 | 0.22 | 9 | 35.11 |
| mathematics | Rust | 9 | 9 | 1.00 | 9 | 1.00 |
| mathematics | Uiua | 9 | 9 | 0.24 | 9 | 20.58 |
| mathematics | V | 9 | 9 | 0.64 | 9 | 1.17 |
| mathematics | x86-64 Assembly | 9 | 9 | 3.76 | 9 | 0.90 |
| utilities | Blood | 5 | 5 | 4.60 | 5 | 0.92 |
| utilities | C | 5 | 5 | 5.85 | 5 | 0.77 |
| utilities | Common Lisp | 5 | 5 | 1.14 | 5 | 11.75 |
| utilities | Python | 5 | 5 | 0.18 | 5 | 11.20 |
| utilities | Ruby | 5 | 5 | 0.14 | 5 | 31.41 |
| utilities | Rust | 5 | 5 | 1.00 | 5 | 1.00 |
| utilities | Uiua | 5 | 5 | 0.26 | 5 | 16.90 |
| utilities | V | 5 | 5 | 0.57 | 5 | 1.32 |
| utilities | x86-64 Assembly | 5 | 5 | 4.33 | 5 | 0.96 |

## Coverage notes

- results/c01-matrix-benchmark.json — excluded, dirty or unknown checkout
- results/c01-polynomial-benchmark.json — excluded, dirty or unknown checkout
- results/c01-prime-benchmark.json — excluded, dirty or unknown checkout
- results/c01-variance-benchmark.json — excluded, dirty or unknown checkout
- results/calibration-ci1-benchmark.json — excluded, dirty or unknown checkout

## Report selection

For each project, prefer the clean report with the most passing
languages, then most timed cases, then prefer a single-project
report. Ties use the lexicographically greatest path.
Missing languages are filled from other clean reports. This is
coverage selection, not a claim that the revision is the newest.
The browser links the selected report and shows its revision.
Dirty reports are excluded. Failed rows never enter ratios.
