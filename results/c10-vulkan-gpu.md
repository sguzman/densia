# C10 Vulkan hardware results

The local hardware run completed on an NVIDIA GeForce RTX 3090 with driver 615.78.08 and an AMD Ryzen 9 7950X. The [raw report](vulkan-gpu.json) contains every sample, the tool versions, device metadata and the [measured source revision](https://github.com/sguzman/densia/commit/b7e87be2ae34986f7a35cd850c26bbae0e39339f). Open [the offline charts](vulkan-gpu.html) locally for the per-case plots. The [Lavapipe CPU report](c10-vulkan.md) is a separate run.

All nine hosts passed both workloads at all three sizes. Seven fresh process samples per host and case gave 378 process samples and 1,890 timed submissions. Each process performed two warmup submissions and five timed submissions. The backend checked the output after warmup and after the timed loop. The runner also checked the final checksum against its independent reference.

## What the timings mean

- **Device time** comes from Vulkan timestamp queries on the GPU. The box case measures a small compute dispatch. The raster case measures eight offscreen draws and the copy into a host-visible buffer. These are short workloads, so microsecond values are expected. The device measurement excludes process startup, pipeline creation, host verification and worker communication.
- **Host time** is the elapsed time around the five serial submissions, divided by five. It includes queue submission, fence waits, timestamp retrieval, language calls and the synchronous round trips to the host-runtime worker. It also includes scheduling delays. The worker starts its timer before acknowledging the begin command and stops it on the finish command.
- **Setup time** and **process time** are retained in the JSON. Setup covers Vulkan initialization, pipeline creation and command recording. Process time covers the entire launched host process, including warmups, checks and teardown. They are excluded from the host and device figures below.

Each cell is the median of seven process samples, expressed in **microseconds per submission**. Values are rounded to one decimal place. For example, 303.0 µs is 0.3030 ms.

## Host elapsed time

| Host | Box 32 | Box 128 | Box 512 | Raster 32 | Raster 128 | Raster 512 |
|---|---:|---:|---:|---:|---:|---:|
| Uiua | 50.4 | 170.1 | 475.1 | 83.8 | 167.9 | 348.2 |
| Rust | 47.3 | 167.2 | 484.5 | 49.9 | 162.9 | 343.6 |
| Python | 49.1 | 164.8 | 490.7 | 49.7 | 141.5 | 305.5 |
| Ruby | 49.8 | 167.4 | 490.9 | 65.6 | 163.4 | 350.6 |
| Common Lisp | 47.3 | 165.3 | 505.8 | 48.1 | 161.2 | 336.0 |
| V | 45.2 | 164.1 | 474.8 | 49.4 | 158.2 | 352.4 |
| x86-64 Assembly | 47.4 | 164.5 | 484.4 | 49.5 | 160.5 | 343.4 |
| Blood | 46.6 | 147.8 | 486.8 | 50.3 | 123.1 | 344.2 |
| C | 46.9 | 179.1 | 500.2 | 47.8 | 129.0 | 332.1 |

## GPU timestamp duration

| Host | Box 32 | Box 128 | Box 512 | Raster 32 | Raster 128 | Raster 512 |
|---|---:|---:|---:|---:|---:|---:|
| Uiua | 5.4 | 17.0 | 302.4 | 7.1 | 10.4 | 146.0 |
| Rust | 5.4 | 17.1 | 303.0 | 6.8 | 10.4 | 146.0 |
| Python | 5.5 | 16.8 | 302.6 | 6.9 | 10.3 | 145.9 |
| Ruby | 5.4 | 16.9 | 302.6 | 6.9 | 10.4 | 146.0 |
| Common Lisp | 5.4 | 17.0 | 302.5 | 6.9 | 10.3 | 145.8 |
| V | 5.4 | 17.0 | 303.1 | 6.9 | 10.4 | 146.1 |
| x86-64 Assembly | 5.4 | 17.0 | 302.7 | 6.9 | 10.4 | 147.0 |
| Blood | 5.4 | 16.8 | 302.6 | 6.9 | 10.4 | 147.0 |
| C | 5.4 | 17.0 | 303.0 | 6.9 | 10.4 | 146.1 |

## Scaling

![GPU timestamp scaling for box filtering and rasterization](vulkan-gpu.svg)

The chart plots the median of the nine host medians at each size. The vertical axis is logarithmic. Regenerate it with `python3 tools/vulkan_chart.py results/vulkan-gpu.json`.

The following ranges span the nine host medians for each case. They summarize the shared GPU workload.

| Workload | Size | Range across host medians |
|---|---:|---:|
| box | 32 | 5.4–5.5 µs |
| box | 128 | 16.8–17.1 µs |
| box | 512 | 302.4–303.1 µs |
| raster | 32 | 6.8–7.1 µs |
| raster | 128 | 10.3–10.4 µs |
| raster | 512 | 145.8–147.0 µs |

## Interpretation and limits

All languages call the same C Vulkan backend with identical SPIR-V. The GPU executes the same shader for every host. These measurements therefore describe a shared GPU workload and the cost of driving it through this particular worker. They cannot establish which language produces faster GPU code.

The worker adds IPC to every hardware submission. Small differences in host medians can reflect scheduling and IPC as well as language calls. The device figures are likewise not nine independent shader implementations. The existing cases are useful correctness and latency checks, with limited evidence about sustained GPU throughput or language performance. Do not use the table to rank languages.

A stronger GPU throughput study would use larger and more varied shaders, many submissions per timed batch, explicit warmup and clock/load reporting, and repeated independent runs. A separate language-overhead experiment should measure an in-process FFI baseline and the worker round trip independently. Neither experiment was measured in this report.

## Reproduce

From a clean checkout on x86-64 Linux with a Vulkan 1.2 GPU driver, run

```sh
./tools/run-vulkan-rom gpu --workloads box,raster --sizes 32,128,512 --out /tmp/vulkan-legacy-gpu.json
```

This reproduces the historical box and raster workloads into the specified output path. The current GPU default runs the scene and fractal shaders. See [Vulkan setup and methodology](../docs/vulkan.md) for device selection and options. Results will vary with the GPU, driver and system load.
