# Vulkan benchmarks

Run on x86-64 Linux with a Vulkan 1.2 GPU driver

```sh
./tools/run-vulkan-rom gpu
```

The hardware default runs two rendered workloads at 256, 512 and 1024 pixels per side. It compiles the shaders, verifies each rendered image against a CPU reference, and writes `results/vulkan-gpu-shaders.json`, `results/vulkan-gpu-shaders.html` and a PNG for each workload and size. The HTML includes the rendered images and timing tables. A failed run leaves existing reports intact. The launcher retains a log under `results/logs/`.

For software Vulkan on Mesa Lavapipe, run `./tools/run-vulkan-rom cpu`. Its default remains the smaller box and raster checks. To exercise the new shaders on software Vulkan, use

```sh
./tools/run-vulkan-rom cpu --workloads scene,fractal --sizes 32,64 --samples 1 --iterations 1
```

## Rendered workloads

**Lit scene** uses a compute shader to ray march a floor, three spheres and a torus. It computes surface normals, a directional light, specular highlights, ambient occlusion and shadows. The scene is procedural and uses fixed-point arithmetic for deterministic output. It measures a ray-marching shader, not a mesh-rendering engine.

![CPU reference image of the lit scene](images/vulkan-scene-reference.png)

**Mandelbrot** computes up to 512 escape iterations per pixel and maps the result to a color palette. Pixels near the boundary can require substantially more work than pixels outside it.

![CPU reference image of the Mandelbrot shader](images/vulkan-fractal-reference.png)

These illustrations come from the independent CPU reference at 512 × 512. A successful run writes previews from the actual Vulkan readback and checks the complete image checksum against the reference.

The older `box` and `raster` workloads remain available for quick correctness and latency checks. Box filters a small integer image. Raster draws eight flat offscreen triangles and copies the result to a host-visible buffer. The [historical CPU](../results/c10-vulkan.md) and [GPU](../results/c10-vulkan-gpu.md) reports use these checks.

## Measurement

Each case uses seven fresh host processes per language by default. Each process runs two warmup submissions and five timed, serial submissions. The backend verifies the image after warmup and after the timed loop. The runner compares the final checksum with a separately compiled CPU reference. It stores all samples, device and tool versions, the source revision and a source digest.

Vulkan timestamps measure the GPU commands for each submission. Host elapsed time includes submission, fence waits, timestamp retrieval, language calls and, in hardware mode, synchronous communication with the host-runtime worker. Setup and whole-process time are recorded separately. The GPU runs the same SPIR-V for every language, so device times describe shader execution and host times describe this particular orchestration path. These measurements do not establish language-specific GPU code performance or peak sustained throughput.

Use `--workloads` and `--sizes` to select cases. For a longer sample, for example

```sh
./tools/run-vulkan-rom gpu --workloads scene,fractal --sizes 512,1024,2048 --samples 7 --iterations 20
```

This increases the number of serial submissions. It does not measure a pipelined throughput workload. Large sizes also increase CPU reference time. Use `--device NVIDIA` to select a device by name substring and `--out PATH` to choose the report basename. Run `--help` for other options.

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

## Development

With the required toolchains installed, run `python3 tools/vulkan_lab.py --help`. Set `DENSIA_VK_INCLUDE` and `DENSIA_VK_LOADER` if the Vulkan headers and loader are outside the compiler's default paths. Software runs outside Nix require a CPU Vulkan ICD. Set `VK_DRIVER_FILES` to its manifest.

The fixed-point reference can be run independently

```sh
gcc -O3 -std=c11 vulkan/shader_ref.c -o /tmp/densia-shader-ref
/tmp/densia-shader-ref 512 scene /tmp/scene.ppm
/tmp/densia-shader-ref 512 fractal /tmp/fractal.ppm
```

Each command prints the image checksum and writes an optional PPM. The runner builds this reference in its temporary directory. Run the tests with `python3 -m unittest discover -s tests -p 'test_vulkan*.py' -v`. The complete nine-host suite requires x86-64 for the NASM host.
