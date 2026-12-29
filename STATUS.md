# State — 2026-12-29

C04 is complete. C05.01 polynomial algebra, C05.02 software renderer, C05.03 fluid simulator and C05.04 expression compiler passed all six pinned toolchains. The [compiler calibration](https://github.com/sguzman/densia/actions/runs/51803910349) passed 174 implementations across 29 projects. Compiler reports retain nine fixture groups and seven samples per benchmark case in results/.

C05.05 turn-based roguelike encounter passed all nine fixtures in all six pinned toolchains in [CI](https://github.com/sguzman/densia/actions/runs/51806912566). The run covered 180 implementations across 30 projects. Its scoped [test](results/c05-roguelike-test.json) and [benchmark](results/c05-roguelike-benchmark.json) reports are retained.

C05.06 transactional database session passed all ten fixtures in all six pinned toolchains in [focused CI](https://github.com/sguzman/densia/actions/runs/51812562622). The [test](results/c05-database-server-test.json) and [benchmark](results/c05-database-server-benchmark.json) reports are retained. This experiment models one session over standard I/O; network transport and persistence are outside its scope.

C05.07 fixed-point causal transformer inference passed all ten fixtures in six pinned toolchains in [CI](https://github.com/sguzman/densia/actions/runs/51818055801). The [test](results/c05-transformer-inference-test.json) and [benchmark](results/c05-transformer-inference-benchmark.json) reports are retained. C05.07 is complete. No human action is needed.

C05.08 filtered join and grouped query engine passed all ten fixtures in six pinned toolchains in [CI](https://github.com/sguzman/densia/actions/runs/51819588200). The [test](results/c05-query-engine-test.json) and [benchmark](results/c05-query-engine-benchmark.json) reports are retained. C06 is complete. The [offline browser](results/browser.html) and [cross-domain analysis](results/c06-cross-domain.md) cover 198 implementation records from selected clean reports. Five dirty or unknown reports were excluded. Regenerate with `python3 tools/results_browser.py` and verify with `--check` and `python3 -m unittest discover -s tests -v`. The [results browser CI](https://github.com/sguzman/densia/actions/runs/51820415087) passed the unit tests and generated-file check.

C07 x86-64 assembly is complete across all 33 projects. Native [NASM CI](https://github.com/sguzman/densia/actions/runs/52054474687) passed all 33 assembly and 33 Rust implementations. The clean [paired benchmark](results/c07-x86-64-paired-benchmark.json) records seven samples per timed case at revision bc833a02c76137b3ddb3454baf3b1302b3d4bb66. The browser now covers 231 implementation records. Historical six-language reports remain intact.

C08 Blood is complete across all 33 projects. The [Blood integration CI](https://github.com/sguzman/densia/actions/runs/52131127328) passed the x86-64 fixtures and paired benchmark, the Nix build and smoke check, and the native ARM smoke check. The [clean paired report](results/c08-blood-rust-paired-benchmark.json) records 33 Blood and 33 Rust implementations at revision 5875e6b7f838cae8f2e2fb45affa2b3a86b82d4d, with seven samples per timed case. The browser covers 264 implementation records.

The [property and benchmark run](https://github.com/sguzman/densia/actions/runs/52131127328) also passed 160 seeded cases against Blood, Rust and independent Python oracles. Compiler contract checks cover ownership, capabilities, failure handling and linear resources. The ARM run covers a smoke fixture only. No human action is required.

C09 C11 is complete across all 33 projects. The [C integration CI](https://github.com/sguzman/densia/actions/runs/52135144996) passed native x86-64 and ARM checks, the Nix smoke check, and AddressSanitizer/UndefinedBehaviorSanitizer checks. The [clean paired report](results/c09-c-rust-paired-benchmark.json) records 33 C and 33 Rust implementations at revision 1c17f461f54890c63f1a206122b449c0818cd8d7, with seven samples per timed case. The browser covers 297 implementation records across nine languages.

The sanitizer run covered 218 shared fixtures and 180 seeded cases against independent Python oracles. The [browser CI](https://github.com/sguzman/densia/actions/runs/52135144957) passed. No human action is required.

## C10 Vulkan

The [full Nix and Lavapipe run](https://github.com/sguzman/densia/actions/runs/52403855853) passed all nine hosts for compute box filtering and offscreen rasterization at three sizes. The [results](results/c10-vulkan.md), [raw samples](results/vulkan-cpu.json) and [offline charts](results/vulkan-cpu.html) are retained. The report identifies the clean source revision and driver.

The local RTX 3090 hardware run passed all 378 process samples across nine hosts and six cases. The [hardware analysis](results/c10-vulkan-gpu.md), [raw samples](results/vulkan-gpu.json) and [offline charts](results/vulkan-gpu.html) are retained. Hardware host timings include synchronous worker IPC, and all hosts share the same shaders. These results measure workload latency and orchestration, with limits on language rankings and sustained throughput.

The GPU default now runs a lit ray-marched scene and a Mandelbrot shader at 256, 512 and 1024 pixels. The previous box and raster measurements remain available as historical correctness and latency checks. Shader outputs are checked against independent CPU references and saved as PNG previews. New physical GPU timings remain unmeasured.
