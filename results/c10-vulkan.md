# C10 Vulkan CPU results

The full nine-host suite passed through Nix on [GitHub Actions](https://github.com/sguzman/densia/actions/runs/52403855853). The [source revision](https://github.com/sguzman/densia/commit/363f1cdb22a2d881d8b170500e26a79ca72ac425) was clean. The [raw report](vulkan-cpu.json) retains all samples and tool versions. Open [the offline charts](vulkan-cpu.html) locally to compare each size and host.

Device: llvmpipe (LLVM 21.1.8, 256 bits). Driver: Mesa 26.1.8 (LLVM 21.1.8). CPU: AMD EPYC 9V45 96-Core Processor. Four Mesa workers. Seven process samples per host and case, five timed submissions per sample, two warmups. All 378 process samples passed the output checks, covering 1,890 timed submissions.

## Host time at 512 × 512

Median milliseconds per submission. Host time includes FFI or native calls, submission, fence wait and timestamp retrieval. The device columns use Vulkan timestamps.

| Host | Box host | Box device | Raster host | Raster device |
|---|---:|---:|---:|---:|
| Uiua | 0.846 | 0.741 | 0.428 | 0.348 |
| Rust | 0.822 | 0.727 | 0.411 | 0.346 |
| Python | 0.847 | 0.756 | 0.410 | 0.340 |
| Ruby | 0.838 | 0.736 | 0.423 | 0.350 |
| Common Lisp | 0.820 | 0.726 | 0.417 | 0.351 |
| V | 0.820 | 0.731 | 0.420 | 0.346 |
| x86-64 Assembly | 0.833 | 0.735 | 0.412 | 0.343 |
| Blood | 0.856 | 0.761 | 0.418 | 0.347 |
| C | 0.842 | 0.750 | 0.425 | 0.350 |

## Scaling

The ranges below span the nine host medians. They are descriptive and do not establish a language ranking.

| Workload | Size | Host median range (ms) |
|---|---:|---:|
| box | 32 | 0.128–0.141 |
| box | 128 | 0.173–0.186 |
| box | 512 | 0.820–0.856 |
| raster | 32 | 0.189–0.209 |
| raster | 128 | 0.213–0.231 |
| raster | 512 | 0.410–0.428 |

All hosts use the same C backend and SPIR-V. Driver execution dominates much of the measured time, and short host loops are sensitive to scheduling noise. The numbers measure this software Vulkan setup. Hardware performance remains unmeasured.

Run `nix run .#vulkan-cpu` to reproduce the suite. Run `nix run .#vulkan-gpu` on a machine with a Vulkan 1.2 GPU driver to collect separate hardware results. See [setup and methodology](../docs/vulkan.md).
