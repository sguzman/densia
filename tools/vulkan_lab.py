#!/usr/bin/env python3
"""Build and run the Densia Vulkan suite. All nine hosts are mandatory."""
import argparse
from datetime import datetime, timezone
import functools
import hashlib
import html
import json
import os
from pathlib import Path
import platform
import random
import shutil
import shlex
import statistics
import struct
import subprocess
import sys
import tempfile
import time
import zlib

HOSTS = ("Uiua", "Rust", "Python", "Ruby", "Common Lisp", "V", "x86-64 Assembly", "Blood", "C")
MASK = (1 << 64) - 1

def progress(message):
    stamp = datetime.now(timezone.utc).isoformat(timespec="seconds")
    print(f"[{stamp}] {message}", file=sys.stderr, flush=True)

def run(args, *, cwd=None, env=None):
    p = subprocess.run([str(a) for a in args], cwd=cwd, env=env, text=True,
                       stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if p.returncode:
        raise RuntimeError(f"{args[0]} exited {p.returncode}\n{p.stdout[-4000:]}\n{p.stderr[-4000:]}")
    return p.stdout

def fnv(values):
    h = 14695981039346656037
    for value in values:
        for shift in (0, 8, 16, 24):
            h = ((h ^ ((value >> shift) & 255)) * 1099511628211) & MASK
    return f"{h:016x}"

@functools.lru_cache(maxsize=None)
def expected_hash(workload, n):
    """Independent integer reference for the shader output, in row-major order."""
    if workload == "box":
        def pixel(x, y):
            return (17*x + 31*y + 13) % 256
        return fnv(sum(pixel(x+dx, y+dy) for dy in range(3) for dx in range(3)) // 9
                   for y in range(n-2) for x in range(n-2))
    if workload == "raster":
        def pixels():
            for y in range(n):
                for x in range(n):
                    color = 0x10203040
                    for k in range(1, 8):
                        ox, oy = (13*k) % (n//2), (7*k) % (n//2)
                        if ox <= x < ox+n//2 and oy <= y < oy+n//2:
                            color = 0x10203040 + k*0x01010101
                    yield color
        return fnv(pixels())
    raise ValueError(workload)

def build(root, build_dir, env):
    def compile_step(args, *, cwd=None, env=None):
        progress("build " + shlex.join(str(arg) for arg in args))
        result = subprocess.run([str(arg) for arg in args], cwd=cwd, env=env,
                                stdout=sys.stderr, stderr=sys.stderr)
        if result.returncode:
            raise RuntimeError(f"{args[0]} exited {result.returncode}")
    src = root / "vulkan"
    b = build_dir
    shader_dir = b / "shaders"
    shader_dir.mkdir()
    for name in ("box.comp", "scene.comp", "fractal.comp", "fullscreen.vert", "solid.frag"):
        out = shader_dir / (name + ".spv")
        compile_step(["glslangValidator", "-V", "--target-env", "vulkan1.2", src/"shaders"/name, "-o", out], env=env)
        compile_step(["spirv-val", "--target-env", "vulkan1.2", out], env=env)
    include = os.environ.get("DENSIA_VK_INCLUDE")
    loader = os.environ.get("DENSIA_VK_LOADER")
    flags = (["-I"+include] if include else []) + (["-L"+loader, "-Wl,-rpath,"+loader] if loader else [])
    lib = b / "libdensia_vk.so"
    if env.get("DENSIA_VK_NEEDS_REFERENCE") == "1":
        compile_step(["gcc", "-O3", "-std=c11", "-Wall", "-Wextra", "-Werror",
                      src/"shader_ref.c", "-o", b/"scene-ref"], env=env)
        env["DENSIA_VK_REFERENCE"] = str(b/"scene-ref")
    if env["DENSIA_VK_MODE"] == "hardware":
        native = b / "libdensia_vk_native.so"
        compile_step(["gcc", "-O3", "-std=c11", "-Wall", "-Wextra", "-Werror", "-fPIC", "-shared",
             src/"vkbench.c", *flags, "-Wl,--enable-new-dtags", "-o", native, "-l:libvulkan.so.1", "-ldl"], env=env)
        compile_step(["gcc", "-O3", "-std=c11", "-Wall", "-Wextra", "-Werror",
             src/"worker.c", "-Wl,--enable-new-dtags", "-L"+str(b), "-ldensia_vk_native", "-Wl,-rpath,"+str(b),
             "-o", b/"vk-worker"], env=env)
        compile_step(["gcc", "-O3", "-std=c11", "-Wall", "-Wextra", "-Werror", "-fPIC", "-shared",
             src/"proxy.c", "-o", lib], env=env)
        env["DENSIA_VK_WORKER"] = str(b/"vk-worker")
    else:
        compile_step(["gcc", "-O3", "-std=c11", "-Wall", "-Wextra", "-Werror", "-fPIC", "-shared",
             src/"vkbench.c", *flags, "-o", lib, "-l:libvulkan.so.1", "-ldl"], env=env)
    host = src / "hosts"
    link = ["-L"+str(b), "-ldensia_vk", "-Wl,-rpath,"+str(b)]
    compile_step(["gcc", "-O3", host/"c.c", *link, "-o", b/"c"], env=env)
    compile_step(["rustc", "-O", host/"rust.rs", "-L", "native="+str(b),
         "-C", "link-arg=-Wl,-rpath,"+str(b), "-o", b/"rust"], env=env)
    compile_step(["nasm", "-f", "elf64", host/"x86_64.asm", "-o", b/"assembly.o"], env=env)
    compile_step(["gcc", b/"assembly.o", *link, "-o", b/"assembly"], env=env)
    # V's linker flags must follow the generated object files.
    vsrc = b/"vhost.v"
    vsrc.write_text("#flag -L"+str(b)+"\n#flag -Wl,-rpath,"+str(b)+
                    "\n#flag -ldensia_vk\n"+(host/"v.v").read_text())
    compile_step(["v", "-prod", "-cc", "gcc", "-o", b/"vhost", vsrc], env=env)
    compile_step(["blood", "build", "bench.main", "--opt", "3", "-o", b/"blood"],
        cwd=host/"blood", env=env)
    env["DENSIA_VK_LIB"] = str(lib)
    env["DENSIA_VK_SHADER_DIR"] = str(shader_dir)
    return {
        "Uiua": ["uiua", "run", "--no-format", host/"uiua.ua", lib],
        "Rust": [b/"rust"], "Python": [sys.executable, host/"python.py"],
        "Ruby": ["ruby", host/"ruby.rb"], "Common Lisp": ["sbcl", "--script", host/"sbcl.lisp"],
        "V": [b/"vhost"], "x86-64 Assembly": [b/"assembly"], "Blood": [b/"blood"], "C": [b/"c"],
    }

def version(command, env):
    try:
        p = subprocess.run(command, env=env, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=20)
        return p.stdout.strip().splitlines()[0] if p.stdout.strip() else f"exit {p.returncode}"
    except (OSError, subprocess.TimeoutExpired) as e:
        return str(e)

def cpu_name():
    try:
        for line in Path("/proc/cpuinfo").read_text().splitlines():
            if line.startswith("model name"):
                return line.split(":", 1)[1].strip()
    except OSError:
        pass
    return platform.processor() or "unknown"

def preview_png(ppm):
    """Encode the verified GPU readback as an RGB PNG without extra packages."""
    magic, dimensions, maximum, pixels = ppm.split(b"\n", 3)
    width, height = map(int, dimensions.split())
    if magic != b"P6" or maximum != b"255" or len(pixels) != width*height*3:
        raise RuntimeError("invalid scene preview")
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind+data) & 0xffffffff)
    rows = b"".join(b"\0"+pixels[y*width*3:(y+1)*width*3] for y in range(height))
    return (b"\x89PNG\r\n\x1a\n" +
            chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)) +
            chunk(b"IDAT", zlib.compress(rows, 6)) + chunk(b"IEND", b""))

def source_state(root):
    def git(*args):
        try:
            return run(["git", "-C", root, *args]).strip()
        except (OSError, RuntimeError):
            return None
    digest = hashlib.sha256()
    paths = sorted((root/"vulkan").rglob("*")) + [root/"tools/vulkan_lab.py", root/"tools/vulkan_drivers.py"]
    for p in paths:
        if p.is_file():
            digest.update(str(p.relative_to(root)).encode()+b"\0")
            digest.update(p.read_bytes())
            digest.update(b"\0")
    status = git("status", "--porcelain")
    return {"revision": git("rev-parse", "HEAD"), "dirty": bool(status) if status is not None else None,
            "suite_sha256": digest.hexdigest()}

def render_html(report):
    esc = html.escape
    sections = []
    for case in report["cases"]:
        entries = [case["languages"][lang] for lang in HOSTS]
        maximum = max(v["host_median_ns_per_step"] for v in entries) or 1
        rows = []
        for lang, values in zip(HOSTS, entries):
            host = values["host_median_ns_per_step"]
            device = values["device_median_ns_per_step"]
            device_text = "Unavailable" if device is None else f"{device / 1e6:.3f} ms"
            device_bar = "" if device is None else f"<span class='device' style='width:{min(100, device / maximum * 100):.2f}%'></span>"
            rows.append(f"<tr><th>{esc(lang)}</th><td><div class='track'><span class='host' style='width:{host / maximum * 100:.2f}%'></span></div></td>"
                        f"<td>{host / 1e6:.3f} ms</td><td><div class='track'>{device_bar}</div></td><td>{device_text}</td></tr>")
        sections.append(f"<section><h2>{esc(case['workload'].title())} · {case['size']} × {case['size']}</h2>"
                        "<table><thead><tr><th>Host</th><th>Host time</th><th>Median</th><th>Device time</th><th>Median</th></tr></thead>"
                        f"<tbody>{''.join(rows)}</tbody></table></section>")
    previews = "".join(
        f'<figure><img src="{esc(p["file"], quote=True)}" alt="Rendered {esc(p["workload"])}" '
        f'style="max-width:100%;width:512px"><figcaption>{esc(p["workload"].title())} · '
        f'{int(p["size"])} × {int(p["size"])}</figcaption></figure>'
        for p in report.get("shader_previews", []))
    return f"""<!doctype html><html lang="en"><meta charset="utf-8">
<title>Densia Vulkan {esc(report['mode'])}</title>
<style>body{{font:15px system-ui;max-width:1050px;margin:2rem auto;padding:0 1rem;color:#182335}}
table{{border-collapse:collapse;width:100%}}td,th{{padding:.45rem;text-align:left;border-bottom:1px solid #ddd}}
.track{{width:100%;min-width:55px;height:10px;background:#eef1f5;border-radius:3px;overflow:hidden}}
.host,.device{{display:block;height:100%;border-radius:3px}}.host{{background:#3478c8}}.device{{background:#16876e}}
section{{margin:2rem 0}}th:first-child{{white-space:nowrap}}@media(max-width:600px){{td,th{{padding:.2rem;font-size:12px}}}}</style>
<h1>Densia Vulkan {esc(report['mode'])}</h1><p>{esc(report['device']['device'])} · {esc(report['device']['driver_info'])}</p>
<p>Median of {report['samples']} process samples. Host includes submission, fence wait and timestamp retrieval.{(" Hardware host times also include synchronous worker IPC." if report["mode"] == "hardware" else "")}
Device values are Vulkan timestamp durations. All outputs passed independent checks.
Each chart uses its own scale. Bars show time per submission.</p>
{previews}{''.join(sections)}</html>"""

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    p.add_argument("--mode", choices=("software", "hardware"), default="software")
    p.add_argument("--out", type=Path)
    p.add_argument("--samples", type=int, default=7)
    p.add_argument("--iterations", type=int, default=5)
    p.add_argument("--sizes", help="Comma-separated square sizes. Scene defaults to 256,512,1024.")
    p.add_argument("--workloads", help="Comma-separated box,raster,scene,fractal. Hardware defaults to scene,fractal.")
    p.add_argument("--threads", type=int, default=4, help="Mesa software driver worker count")
    p.add_argument("--device", help="Select a Vulkan device by name substring")
    a = p.parse_args()
    if platform.machine().lower() not in ("x86_64", "amd64"):
        p.error("the complete nine-host suite requires x86-64 for the NASM host")
    workloads = (a.workloads or ("scene,fractal" if a.mode == "hardware" else "box,raster")).split(",")
    if not workloads or len(set(workloads)) != len(workloads) or any(w not in ("box", "raster", "scene", "fractal") for w in workloads):
        p.error("--workloads must contain distinct names from box,raster,scene,fractal")
    try:
        sizes = [int(x) for x in (a.sizes or ("256,512,1024" if any(w in workloads for w in ("scene", "fractal")) else "32,128,512")).split(",")]
    except ValueError:
        p.error("--sizes must be comma-separated integers")
    if not sizes or len(set(sizes)) != len(sizes) or any(n < 8 or n > 2048 for n in sizes):
        p.error("sizes must be distinct integers between 8 and 2048")
    if not 1 <= a.samples <= 100 or not 1 <= a.iterations <= 10000 or not 1 <= a.threads <= 256:
        p.error("invalid samples, iterations or threads")
    root = a.root.resolve()
    name = "vulkan-cpu" if a.mode == "software" else "vulkan-gpu"
    if any(w in workloads for w in ("scene", "fractal")):
        name += "-shaders"
    out = (a.out or root/"results"/(name+".json")).resolve()
    env = dict(os.environ, DENSIA_VK_MODE=a.mode, DENSIA_VK_ITERATIONS=str(a.iterations))
    env["DENSIA_VK_NEEDS_REFERENCE"] = "1" if any(w in workloads for w in ("scene", "fractal")) else "0"
    for key in ("DENSIA_VK_PREVIEW", "DENSIA_VK_REFERENCE_HASH"):
        env.pop(key, None)
    if a.mode == "software":
        env["LP_NUM_THREADS"] = str(a.threads)
        env["MESA_SHADER_CACHE_DISABLE"] = "true"
    if a.device:
        env["DENSIA_VK_DEVICE"] = a.device
    else:
        env.pop("DENSIA_VK_DEVICE", None)
    commands = {"Uiua":["uiua","--version"], "Rust":["rustc","--version"], "Python":[sys.executable,"--version"],
                "Ruby":["ruby","--version"], "Common Lisp":["sbcl","--version"], "V":["v","version"],
                "x86-64 Assembly":["nasm","-v"], "Blood":["blood","--version"], "C":["gcc","--version"],
                "glslang":["glslangValidator","--version"], "spirv-val":["spirv-val","--version"]}
    versions = {k:version(v, env) for k,v in commands.items()}
    for executable in ("uiua","rustc","ruby","sbcl","v","nasm","blood","gcc","glslangValidator","spirv-val"):
        if not shutil.which(executable, path=env.get("PATH")):
            p.error(f"{executable} missing; use nix run .#vulkan-cpu or .#vulkan-gpu")
    progress(f"mode={a.mode} workloads={workloads} samples={a.samples} iterations={a.iterations} sizes={sizes}")
    for name, value in versions.items():
        progress(f"tool {name}: {value}")
    cases, device, previews = [], None, {}
    with tempfile.TemporaryDirectory(prefix="densia-vulkan-") as temp:
        hosts = build(root, Path(temp), env)
        if tuple(hosts) != HOSTS:
            raise RuntimeError("host list mismatch")
        loader_strategy = "pinned loader"
        if a.mode == "hardware":
            from vulkan_drivers import select_loader
            env, loader_strategy = select_loader(hosts["C"][0], env, Path(temp), progress)
        rng = random.Random(68032)
        for workload in workloads:
            for size in sizes:
                progress(f"reference workload={workload} size={size}")
                if workload in ("scene", "fractal"):
                    expected = run([env["DENSIA_VK_REFERENCE"], str(size), workload], env=env).strip()
                    if len(expected) != 16:
                        raise RuntimeError("invalid scene reference checksum")
                    env["DENSIA_VK_REFERENCE_HASH"] = expected
                else:
                    expected = expected_hash(workload, size)
                samples = {lang: [] for lang in HOSTS}
                env.update(DENSIA_VK_WORKLOAD=workload, DENSIA_VK_SIZE=str(size))
                for sample in range(a.samples):
                    order = list(HOSTS)
                    rng.shuffle(order)
                    for lang in order:
                        progress(f"running workload={workload} size={size} host={lang} sample={sample+1}/{a.samples}")
                        t = time.monotonic_ns()
                        sample_env = env
                        if workload in ("scene", "fractal") and sample == 0 and lang == "C":
                            sample_env = dict(env, DENSIA_VK_PREVIEW=str(Path(temp)/f"{workload}-{size}.ppm"))
                        raw = run(hosts[lang], env=sample_env)
                        wall = time.monotonic_ns()-t
                        try:
                            result = json.loads(raw)
                        except ValueError as e:
                            raise RuntimeError(f"{lang}: invalid JSON: {raw[-1000:]}") from e
                        if (result["workload"], result["size"], result["iterations"], result["checksum"]) != (workload, size, a.iterations, expected):
                            raise RuntimeError(f"{lang}: incorrect result: {result}")
                        if (a.mode == "software" and result["device_type"] != 4) or (a.mode == "hardware" and result["device_type"] not in (1, 2, 3)):
                            raise RuntimeError(f"{lang}: wrong device type")
                        info = {k:result[k] for k in ("device","driver","driver_info","loader","device_type","vendor_id","device_id","api_version","driver_version","timestamp_bits")}
                        if device is None:
                            device = info
                        if info != device:
                            raise RuntimeError("Vulkan device changed during run")
                        progress(f"passed workload={workload} size={size} host={lang} sample={sample+1}/{a.samples} "
                                 f"host_ms={result['host_ns']/a.iterations/1e6:.3f} "
                                 f"device_ms={'unavailable' if result['device_ns'] is None else format(result['device_ns']/a.iterations/1e6, '.3f')} "
                                 f"checksum={result['checksum']}")
                        samples[lang].append({"host_ns":result["host_ns"], "device_ns":result["device_ns"],
                                              "setup_ns":result["setup_ns"], "process_ns":wall})
                languages = {}
                for lang, records in samples.items():
                    dv = [r["device_ns"]/a.iterations for r in records if r["device_ns"] is not None]
                    languages[lang] = {"host_median_ns_per_step":statistics.median(r["host_ns"]/a.iterations for r in records),
                                       "device_median_ns_per_step":statistics.median(dv) if dv else None,
                                       "samples":records}
                cases.append({"workload":workload, "size":size, "checksum":expected, "languages":languages})
                if workload in ("scene", "fractal"):
                    previews[(workload, size)] = preview_png((Path(temp)/f"{workload}-{size}.ppm").read_bytes())
                print(f"Verified {workload} {size}: all {len(HOSTS)} hosts", file=sys.stderr, flush=True)
    report = {"schema":1, "mode":a.mode, "source":source_state(root), "platform":platform.platform(),
              "machine":platform.machine(), "cpu":cpu_name(), "recorded_utc":datetime.now(timezone.utc).isoformat(),
              "versions":versions, "device":device, "loader_strategy":loader_strategy,
              "software_threads":a.threads if a.mode == "software" else None,
              "samples":a.samples, "iterations":a.iterations, "warmup":2,
              "method":("Shared C Vulkan backend and SPIR-V; each host calls init/count/begin/step/finish. "
                        + ("Hardware calls use a synchronous host-runtime worker, including IPC in host time. "
                           if a.mode == "hardware" else "")) +
                       "Host time includes serial submit, fence wait and timestamp retrieval. Device time uses "
                       "Vulkan timestamps when supported. Setup and process times are recorded separately.",
              "cases":cases}
    out.parent.mkdir(parents=True, exist_ok=True)
    # Write only complete, verified reports.
    if previews:
        report["shader_previews"] = []
        for (workload, size), png in previews.items():
            preview = out.with_name(f"{out.stem}-{workload}-{size}.png")
            preview.write_bytes(png)
            report["shader_previews"].append({"workload": workload, "size": size, "file": preview.name})
    out.write_text(json.dumps(report, indent=2)+"\n")
    out.with_suffix(".html").write_text(render_html(report))
    print(f"Verified reports: {out} and {out.with_suffix('.html')}")

if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, OSError, KeyError) as e:
        sys.exit(f"Vulkan suite failed: {e}")
