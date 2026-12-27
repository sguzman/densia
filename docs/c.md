# C integration

The C baseline uses C11 and GCC with `-O3 -ffp-contract=off`. Builds also enable
strict warnings and link the system math library. The HTTP fixture uses POSIX
sockets on Linux. All other implementation code uses the C standard library.

## Run

```sh
nix develop --no-update-lock-file
python3 tools/lab.py test --language C --language Rust
python3 tools/check_c.py --address
python3 tools/lab.py benchmark --language C --language Rust --repeat 7
```

The sanitizer check builds every C program with AddressSanitizer and
UndefinedBehaviorSanitizer, runs the shared fixtures and checks 180 seeded cases
against independent Python oracles. Use `python3 tools/check_c.py` for UBSan
alone. The CI workflow also checks native AArch64 Linux fixtures and the Nix
compiler. Sanitizer builds are separate from performance measurements.

## Source and measurement

Most programs use the shared [input reader](../tools/c_input.h). Its source is
declared in each applicable manifest and included in that implementation's
density totals. The fixed sum-of-squares program does not use the reader.
Source counts include headers, whitespace and comments. This choice affects
comparisons with languages that use built-in readers.

Runtime includes process startup, text parsing and output. C and Rust are
measured on the same host with seven samples per timed case. Each language uses
its own optimized native build. Floating-point contraction is disabled for C
to keep the numerical fixtures comparable.

A workflow dispatch or a commit message containing `[c-benchmark]` collects
a new paired report. The CI log contains compressed report chunks and the
workflow uploads the report as an artifact. Retain clean reports in
`results/`, then regenerate and check the browser with
`python3 tools/results_browser.py` and `python3 tools/results_browser.py --check`.
