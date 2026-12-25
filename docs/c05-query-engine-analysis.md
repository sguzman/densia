# C05.08 query engine results

[CI run 51819588200](https://github.com/sguzman/densia/actions/runs/51819588200)
passed 60 fixture checks across six implementations at revision `b59aef0dbe69d84a1d95a3361cd30a796a2b8491`.
The [test](../results/c05-query-engine-test.json) and
[benchmark](../results/c05-query-engine-benchmark.json) reports retain
toolchain versions, density and individual samples.

| Language | Nonblank lines | UTF-8 bytes | Random-2048 median (ms) |
| --- | ---: | ---: | ---: |
| Rust | 23 | 816 | 1.97 |
| Python | 13 | 475 | 19.74 |
| Ruby | 15 | 453 | 58.75 |
| Common Lisp | 13 | 601 | 22.68 |
| V | 21 | 616 | 3.09 |
| Uiua | 21 | 812 | 117.27 |

The 256- and 2048-fact cases were each timed seven times. Timings include
startup and I/O on the CI host. The bounded experiment filters facts, joins
against unique build keys and aggregates weighted sums and counts. It does
not measure a general SQL optimizer or concurrent query execution.
