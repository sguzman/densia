# Blood integration

Densia uses Blood 0.0.25, an early pre-alpha systems language with static ownership checks, explicit capabilities and explicit failure handling. The language and compiler may change between releases. Upstream warns that its cryptography and TLS components are unaudited.

## Setup

On x86-64 or AArch64 Linux, enter the pinned Nix development shell.

```sh
nix develop --no-update-lock-file
blood --version
python3 tools/lab.py test --language Blood --language Rust
```

The [Nix package](../nix/blood.nix) verifies the upstream release archive by SHA-256, preserves its sealed standard library, and configures the LLVM shared library and Clang. The compiler requires LLVM 18 or newer. The package can also be built with `nix build .#blood`. Native ARM CI verifies a smoke fixture. The complete fixture suite and paired report were verified on x86-64 Linux.

For a non-Nix installation, use the [upstream release](https://github.com/anomalyco/blood/releases/tag/v0.0.25) matching the host architecture. Extract the full archive, including `std-store`, and place `blood` on PATH. Provide a compatible LLVM shared library through `BLOOD_LIBLLVM` when the compiler cannot discover one. The runner defaults to `BLOOD_CPU=generic`.

## Checks and measurement

```sh
python3 tools/lab.py test --language Blood
python3 tools/check_blood_properties.py
python3 tools/check_blood_contracts.py
python3 tools/lab.py benchmark --language Blood --language Rust --repeat 7
```

Each project has its own Blood package and standalone source. The shared runner checks the same fixtures used by Rust and the other languages. The seeded property check compares four projects against independent Python oracles. The compiler contract checks compile accepted and rejected examples without running network operations.

The [paired report](../results/c08-blood-rust-paired-benchmark.json) contains clean x86-64 CI measurements. Builds use Blood `--opt 3` and Rust `-O`. Runtime includes process startup, input parsing and output. Blood source counts include the local input and output helpers in each package. The CI runner discovers its host LLVM; the Nix shell pins LLVM through Nixpkgs. Results from different hosts or LLVM versions should not be interpreted as controlled comparisons.

The Blood workflow runs fixtures and seeded checks on each relevant change. A manual workflow dispatch or a commit message containing `[blood-benchmark]` also collects the paired benchmark. CI uploads the report and prints compressed chunks for retention in the repository. Regenerate the browser with `python3 tools/results_browser.py` and verify it with `--check` after adding a clean report.
