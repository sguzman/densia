# C05.07 transformer inference results

[CI run 51818055801](https://github.com/sguzman/densia/actions/runs/51818055801)
passed 60 fixture checks across six implementations at revision `f4f82d71000d8455ad215d955dd0334af85b42ac`.
The [test](../results/c05-transformer-inference-test.json) and
[benchmark](../results/c05-transformer-inference-benchmark.json) reports retain
toolchain versions, source density and individual samples.

| Language | Nonblank lines | UTF-8 bytes | Random-128 median (ms) |
| --- | ---: | ---: | ---: |
| Rust | 44 | 1818 | 1.92 |
| Python | 33 | 1184 | 28.44 |
| Ruby | 33 | 932 | 58.34 |
| Common Lisp | 28 | 1362 | 29.54 |
| V | 50 | 1581 | 2.23 |
| Uiua | 26 | 988 | 78.91 |

The 64- and 128-token cases were each timed seven times. End-to-end timings
include process startup and I/O on the CI host. They do not isolate attention
kernels or measure accelerator throughput. The model uses one causal head,
integer projections, clipped power-of-two attention weights, residuals and
ReLU. It omits layer normalization and training. The results describe this
small fixed model and do not establish performance for production transformers.
