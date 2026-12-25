# C05.06 database session results

[Focused CI](https://github.com/sguzman/densia/actions/runs/51812562622) passed
60 fixture checks across six implementations at revision `aca916aa2da769d80544e5e4841b04cdd1111aad`.
The [test](../results/c05-database-server-test.json) and
[benchmark](../results/c05-database-server-benchmark.json) reports retain
toolchain versions, density and individual measurements.

| Language | Nonblank lines | UTF-8 bytes | Random-1000 median (ms) |
| --- | ---: | ---: | ---: |
| Rust | 36 | 1532 | 2.08 |
| Python | 46 | 1179 | 20.98 |
| Ruby | 51 | 904 | 60.78 |
| Common Lisp | 26 | 1047 | 27.40 |
| V | 50 | 1493 | 2.77 |
| Uiua | 37 | 1698 | 86.94 |

The two randomized sessions were each timed seven times. Timings include
process startup, parsing and output on the CI host. They do not isolate query
execution or measure concurrent network service throughput. The bounded
single-session model includes inclusive range aggregation and snapshot
transactions. It does not model durability or concurrent isolation.
