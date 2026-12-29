# Densia

A comparative programming laboratory exploring code density, expressiveness, performance and scaling in Uiua, Rust, Python, Ruby, Common Lisp (SBCL), V, x86-64 assembly (NASM), Blood, and C.

Every project has a shared specification and independent idiomatic implementations. Dense variants are optional and separately labelled. Correctness precedes comparisons; no missing measurement is treated as zero.

## Getting started (Linux)

```sh
nix develop
python3 tools/lab.py test
python3 tools/lab.py measure
python3 tools/lab.py benchmark --repeat 7
```

The benchmark prints JSON; redirect to a named results file to retain it. The Nix input is an exact revision with a committed lockfile. Toolchain installation is excluded from performance measurements.

## Vulkan benchmarks

Run the complete software Vulkan suite on x86-64 Linux with `nix run .#vulkan-cpu`. For a local GPU, use `nix run .#vulkan-gpu`. The GPU command now defaults to a lit 3D scene and a fractal shader, with rendered previews. Both commands produce JSON and an offline HTML chart report. See [Vulkan setup and methodology](docs/vulkan.md), the [CPU results](results/c10-vulkan.md), and the [RTX 3090 GPU results](results/c10-vulkan-gpu.md).

## Browse retained results

Open [results/browser.html](results/browser.html) locally for the offline, searchable results browser. The [cross-domain analysis](results/c06-cross-domain.md) summarizes paired measurements and coverage.

```sh
python3 tools/results_browser.py
python3 tools/results_browser.py --check
python3 -m unittest discover -s tests -v
```

On x86-64 Linux, use `python3 tools/lab.py test --language 'x86-64 Assembly' --language Rust` for paired checks. See [assembly setup](docs/x86-64.md). On Linux, the [Blood setup](docs/blood.md) covers the pinned compiler, checks and paired benchmarks. See [C setup](docs/c.md) for the C11 baseline and sanitizer checks.

See [methodology](docs/methodology.md), [roadmap](ROADMAP.md), [status](STATUS.md) and [calibration project](projects/mathematics/sum-squares/SPEC.md).
