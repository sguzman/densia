# Vulkan benchmarks

See the [CPU results](../results/c10-vulkan.md) and [RTX 3090 hardware results](../results/c10-vulkan-gpu.md) for measurements, charts and limitations.

On x86-64 Linux, run the complete CPU-only suite from the checkout.

```sh
nix run .#vulkan-cpu
```

This builds the pinned toolchains, validates the SPIR-V, selects Mesa Lavapipe, compiles all nine hosts, runs the checks and benchmarks, and writes `results/vulkan-cpu.json` and `results/vulkan-cpu.html`. Open the HTML file for charts. Missing tools, failed checks, or a non-CPU Vulkan device stop the run. The report is written only after every case passes. Existing reports at the output path are replaced on success.

The corresponding hardware command is

```sh
nix run .#vulkan-gpu
```

This requires a working local Vulkan 1.2 graphics driver. The runner rejects CPU devices in hardware mode. On NixOS it searches the system driver manifests, and on other Linux distributions it checks `/usr/share/vulkan/icd.d`. If needed, supply a driver manifest with `VK_DRIVER_FILES=/path/to/driver.json`. The host's dynamic linker and C runtime must be available to load that driver's libraries. Use `--device` to select a device by name. A GPU run writes `results/vulkan-gpu.json` and `results/vulkan-gpu.html`. Hardware results remain separate from software results.

## GPU driver discovery

The GPU command runs the Vulkan backend in a separate worker launched with the host's dynamic linker. This keeps the host driver and its dependencies on the host C runtime, even when the Nix toolchain uses a different glibc version. No system files are modified. Each language calls the same proxy ABI. Each submission waits for the worker, so hardware host timings include the IPC round trip. Device timestamps remain measured inside the Vulkan worker. Hardware host times are therefore not directly comparable to the in-process software host times.

The preflight first tries the system Vulkan loader and then the pinned loader, with original and resolved host ICD manifests. The selected strategy and device are recorded in the report. The default `DENSIA_VK_LOADER_MODE=auto` enables both. Use `nix` or `system` to restrict the loader choice. Explicit `VK_DRIVER_FILES` or `VK_ICD_FILENAMES` selections are respected. Driver manifests are copied to a temporary directory when their library paths need resolving.

The host linker is discovered from standard x86-64 Linux paths. Set `DENSIA_VK_HOST_LINKER` to override it if needed. If preflight fails, the newest `results/logs/vulkan-gpu-*.log` contains `Vulkan loader diagnostics`. A host runtime older than the compiled worker may be unable to run it. The log will show the missing glibc version in that case.

## ROM and persistent logs

For a combined Nix build and benchmark log, run from the checkout

```sh
./tools/run-vulkan-rom gpu
./tools/run-vulkan-rom cpu
```

The launcher runs `rom run` and saves both output streams in a timestamped file under `results/logs/`. It preserves the command's failure status and leaves the log available on failure. ROM's display may use a simpler format when output is piped to the log. Benchmark progress includes build commands, the current workload and host, and verified sample timings.

Additional benchmark arguments follow the mode, for example `./tools/run-vulkan-rom gpu --samples 3`. Local logs are ignored by Git. The JSON and HTML reports are still written to `results/` on success.

If ROM is not installed, the 26.11 package can launch the script with

```sh
nix shell github:NixOS/nixpkgs/nixos-26.11#rom -c ./tools/run-vulkan-rom gpu
```

This selects 26.11 for ROM only. Densia's toolchains remain pinned to the revision in `flake.lock`.

## Options

```sh
nix run .#vulkan-cpu -- --samples 3 --iterations 5 --sizes 32,128
nix run .#vulkan-gpu -- --device NVIDIA
```

The default is seven independent process samples, five serial submissions per sample, two warmup submissions, and sizes 32, 128 and 512. Software runs use four Mesa worker threads by default. Change this with `--threads`. Use `--out PATH` to choose a report path. The HTML report uses the same basename. Options are described by `--help`.

## Workloads and measurement

- **Box filter** runs a 3×3 integer filter on a deterministic image in a compute shader. The output has dimensions `(N−2) × (N−2)`.
- **Raster** draws eight full-screen triangles with changing scissors and integer colors into an offscreen `R32_UINT` image, then copies it to a host-visible buffer. It exercises a graphics pipeline without a window or display server.

All hosts use the same C Vulkan backend and identical SPIR-V. Hardware runs use a synchronous worker under the host runtime, while software runs call the backend in process. Each host controls the submission loop through its own FFI or native ABI. Blood uses a small dynamic-loading bridge. Thus the comparison measures host orchestration and shared driver execution. It does not compare nine independent shader compilers or implementations of Vulkan. Shader compilation is outside the timed loop.

The native backend checks every output element against a reference after warmup and after the timed loop. The Python runner independently computes the expected checksum and checks each process result. Host time includes calls, queue submission, fence waits and timestamp retrieval. Hardware host time also includes worker IPC. Vulkan timestamp duration is recorded when the queue supports timestamps. Setup and whole-process time are retained separately. The runner randomizes host order with a fixed seed and reports medians per submission. Every raw sample is retained.

Lavapipe executes Vulkan on the CPU. Its results depend on Mesa, LLVM, worker count and machine load. Hardware and software timings are not interchangeable. Timings include synchronization and readback, and are not a measure of peak GPU throughput. Use the recorded device, driver, tool versions and source digest when comparing runs.

## Development

With the same tools installed, run `python3 tools/vulkan_lab.py --help`. Set `DENSIA_VK_INCLUDE` and `DENSIA_VK_LOADER` if the Vulkan headers and loader are outside the compiler's default paths. Software runs outside Nix require an installed CPU Vulkan ICD. Set `VK_DRIVER_FILES` to its manifest. The runner builds in a temporary directory. The complete suite requires x86-64 for the NASM host.

Run the reference tests with `python3 -m unittest discover -s tests -p 'test_vulkan_lab.py' -v`.
