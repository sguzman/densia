# Roadmap

C00: bootstrap Nix, manifest-driven test runner, source and performance measurements, one calibration project, lock and verify the original five toolchains. Complete; V added during C01.

C01: small math (primes, statistics, numeric routines). Complete: seven experiments × six languages.
C02: graphics and arrays (Mandelbrot, raster filters, Game of Life). Complete: five experiments × six languages.
C03: general utilities (word count, CSV, deduplication, RLE, HTTP client). Complete: five experiments × six languages.
C04: medium applications (ray tracer, N-body, Lisp interpreter, Tetris, key-value store, audio synthesizer, neural network). Complete: seven applications across six languages.
C05: larger applications (algebra system, software renderer, query engine, fluid simulator, compiler, roguelike, database server, transformer inference). Polynomial algebra, software renderer, fluid simulator, expression compiler and roguelike complete. C05.06 transactional database session is complete. C05.07 fixed-point causal transformer inference is complete. C05.08 filtered join and grouped query engine is complete.
C06: results browser and cross-domain analysis. Complete. See [browser](results/browser.html) and [analysis](results/c06-cross-domain.md).

C07: native x86-64 NASM integration. Complete across all 33 projects, with paired Rust benchmarks. See [report](results/c07-x86-64-paired-benchmark.json).

C08: Blood integration. Complete across all 33 projects with pinned Nix packaging, native fixture checks, compiler contract checks and paired Rust benchmarks. See [Blood setup](docs/blood.md) and the [report](results/c08-blood-rust-paired-benchmark.json).

C09: C11 integration. Complete across all 33 projects with paired Rust benchmarks, sanitizer checks and native Linux CI. See [C setup](docs/c.md) and the [report](results/c09-c-rust-paired-benchmark.json).

C10: Vulkan software and hardware benchmark harness. See [Vulkan setup](docs/vulkan.md) for the nine-host compute and raster workloads and separate run commands. CPU verification and hardware results are tracked separately in [status](STATUS.md).

Catalog is a backlog, not a promise to finish all projects. Advance incrementally; do not claim unsupported language features as successful. Each project: spec, fixtures, configured idiomatic variants or documented limitations, correctness, density, benchmark, notes. Dense variants are separate.
