# Measurement protocol v1

Compare equivalent externally observable behavior against a common specification and fixtures. Start with standard-library-only idiomatic variants, allowing built-in primitives. Record dependency-assisted and dense variants separately. Avoid language-specific algorithm mandates unless the experiment is explicitly about an algorithm.

Density: count physical and nonblank lines, Unicode code points, UTF-8 bytes and deterministic gzip bytes of authored implementation files, including comments and whitespace. Count all implementation files declared in a manifest, excluding shared harness/fixtures; future multi-file reports retain per-file counts. Do not equate Unicode code points with tokens; language-native lexical token counting is deferred. Record dependency choices separately.

Performance: run on the same host, with identical inputs, toolchain versions and build settings. Measure wall time with a monotonic clock around subprocess execution (includes process launch and tiny harness overhead); peak RSS in KiB from GNU time on Linux. Each sample runs in a fresh process. Discard no samples silently; report raw samples, median and maximum RSS. One correctness run precedes timing; repeat sequentially. Compilation is a separate clean artifact build where applicable; interpreted or runtime-compiled languages report separate build as null, not zero. Rust uses rustc -O. V uses v -prod -cc gcc, including C backend compilation/linking in the build measurement. Each builds to a new temporary executable; toolchain-level caches are not explicitly flushed. Compare production builds, not identical optimization passes. SBCL script startup and any internal compilation, Python/Ruby startup and Uiua parsing/compilation are included in end-to-end runtime. This is not an isolated kernel benchmark. Later larger workloads will distinguish startup and steady-state. Do not compare timings from different hosts as if matched.

Keep source-only results distinct from verified execution results. Report failing implementations, missing tools and timeouts explicitly. Store machine metadata, exact source revision, toolchain versions and samples with published measurements. Nix environment provisioning is not counted.

Uiua runs from an isolated temporary copy of the project to keep automatic formatting out of the checkout. Source density is measured before copying or executing. Historical reports with dirty=true are retained unchanged; use clean reports for committed-source comparisons.

The results browser selects a clean report per project by passing-language coverage, timed-case coverage and single-project preference, with path ordering as the final tie breaker. It pairs each language with Rust in the same report and case. Cross-domain summaries give each project equal weight and retain coverage counts. They are descriptive across runs, not controlled cross-host comparisons.

For x86-64 assembly, NASM produces ELF64 objects linked with GCC and libc.
Source size includes authored assembly and comments. Runtime includes libc
startup and text I/O. The paired C07 report measures Rust and assembly in the
same run. The browser fills missing languages from clean reports and computes
each ratio using Rust from that language's own report. Assembly requires
x86-64 Linux and is marked unsupported on other hosts.
