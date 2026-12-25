# C05.05 roguelike results

[CI run 51806912566](https://github.com/sguzman/densia/actions/runs/51806912566) passed all 54 checks across six implementations. The retained [test](../results/c05-roguelike-test.json) and [benchmark](../results/c05-roguelike-benchmark.json) reports identify revision `9029be57ea71e6f5d3d0bca4ff70a25b115f12b4`.

## Density and runtime

| Language | Nonblank lines | UTF-8 bytes | Random-32 median (ms) |
| --- | ---: | ---: | ---: |
| Rust | 39 | 1611 | 1.21 |
| Python | 35 | 1036 | 13.79 |
| Ruby | 40 | 881 | 37.86 |
| Common Lisp | 27 | 1323 | 21.91 |
| V | 42 | 1097 | 1.53 |
| Uiua | 61 | 2196 | 61.19 |

Each runtime median uses seven samples. Timings include process startup and input/output. They describe this CI host and invocation method. Small cases can be dominated by startup costs. Source length is a descriptive measure and does not establish maintainability.

The nine fixtures cover no turns, walls, combat, death, pickups, blocked pursuit and three deterministic random grid sizes. All six implementations passed. The reports retain per-case timings, memory observations and toolchain versions for inspection.
