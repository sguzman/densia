"""Discover Linux Vulkan loaders and adapt host ICDs for Nix processes."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess

LIB_DIRS = ("/run/opengl-driver/lib", "/usr/lib", "/usr/lib64",
            "/usr/lib/x86_64-linux-gnu", "/usr/local/lib")
LOADER_PATHS = ("/usr/lib/libvulkan.so.1", "/usr/lib64/libvulkan.so.1",
                "/usr/lib/x86_64-linux-gnu/libvulkan.so.1",
                "/run/opengl-driver/lib/libvulkan.so.1",
                "/run/current-system/sw/lib/libvulkan.so.1")
MANIFEST_DIRS = ("/run/opengl-driver/share/vulkan/icd.d",
                 "/run/current-system/sw/share/vulkan/icd.d",
                 "/etc/vulkan/icd.d", "/usr/local/share/vulkan/icd.d",
                 "/usr/share/vulkan/icd.d")

def system_loader():
    for name in LOADER_PATHS:
        p = Path(name)
        if p.is_file():
            return str(p.resolve())
    return None

def manifest_paths(env):
    explicit = env.get("VK_DRIVER_FILES") or env.get("VK_ICD_FILENAMES")
    if explicit:
        inputs = [Path(x) for x in explicit.split(os.pathsep) if x]
    else:
        data_home = Path(env.get("XDG_DATA_HOME", str(Path.home()/".local/share")))
        data_dirs = env.get("XDG_DATA_DIRS", "/usr/local/share:/usr/share").split(os.pathsep)
        dirs = [Path(d) for d in MANIFEST_DIRS] + [data_home/"vulkan/icd.d"]
        dirs += [Path(d)/"vulkan/icd.d" for d in data_dirs if d]
        inputs = [p for d in dirs if d.is_dir() for p in sorted(d.glob("*.json"))]
        inputs += [Path(x) for x in env.get("VK_ADD_DRIVER_FILES", "").split(os.pathsep) if x]
    paths = []
    for p in inputs:
        entries = sorted(p.glob("*.json")) if p.is_dir() else [p]
        for entry in entries:
            absolute = entry.absolute()
            if absolute.is_file() and absolute not in paths:
                paths.append(absolute)
    return paths

def resolve_library(manifest, lib):
    if not isinstance(lib, str):
        return None
    path = Path(lib)
    if path.is_absolute():
        return path if path.is_file() else None
    if "/" in lib:
        path = manifest.parent/path
        return path if path.is_file() else None
    return next((Path(d)/lib for d in LIB_DIRS if (Path(d)/lib).is_file()), None)

def normalize_manifests(env, directory):
    """Copy manifests with resolvable library paths to a private temporary directory."""
    out = directory/"icds"
    out.mkdir(exist_ok=True)
    paths = []
    for i, manifest in enumerate(manifest_paths(env)):
        try:
            doc = json.loads(manifest.read_text())
            resolved = resolve_library(manifest, doc["ICD"]["library_path"])
            if resolved is None:
                continue
            doc["ICD"]["library_path"] = str(resolved.resolve())
            target = out/f"{i}-{manifest.name}"
            target.write_text(json.dumps(doc))
            paths.append(str(target))
        except (OSError, ValueError, KeyError, TypeError):
            continue
    if not paths:
        return None
    result = dict(env, VK_DRIVER_FILES=os.pathsep.join(paths))
    result.pop("VK_ICD_FILENAMES", None)
    result.pop("VK_ADD_DRIVER_FILES", None)
    return result

# A blanket /usr/lib search path can replace glibc in Nix executables.
# Stage driver dependencies only, retaining the toolchain's C runtime.
CORE_LIBRARIES = ("libc.so", "ld-linux", "libm.so", "libmvec.so", "libdl.so",
                  "libpthread.so", "librt.so", "libresolv.so", "libutil.so",
                  "libanl.so", "libnss_", "libthread_db", "libBrokenLocale",
                  "libgcc_s.so", "libvulkan.so")

def driver_library_directory(env, directory):
    """Stage driver dependencies in a temporary directory using ELF DT_NEEDED."""
    readelf = shutil.which("readelf")
    if not readelf:
        return None
    roots = []
    for manifest in manifest_paths(env):
        try:
            doc = json.loads(manifest.read_text())
            lib = resolve_library(manifest, doc["ICD"]["library_path"])
            if lib:
                roots.append(lib)
        except (OSError, ValueError, KeyError, TypeError):
            continue
    if not roots:
        return None
    # NVIDIA loads some companion libraries by name at runtime.
    for libdir in LIB_DIRS:
        base = Path(libdir)
        if base.is_dir():
            for pattern in ("libnvidia-gl*.so*", "libnvidia-egl*.so*",
                            "libnvidia-gpucomp*.so*", "libnvidia-allocator*.so*",
                            "libnvidia-tls*.so*"):
                roots.extend(base.glob(pattern))
    dest = directory/"driver-libs"
    dest.mkdir(exist_ok=True)
    pending = list(roots)
    seen = set()
    while pending:
        path = pending.pop()
        try:
            real = path.resolve()
            if not real.is_file():
                continue
            if not path.name.startswith(CORE_LIBRARIES):
                link = dest/path.name
                if not link.exists():
                    link.symlink_to(real)
            if real in seen:
                continue
            seen.add(real)
            result = subprocess.run([readelf, "-d", str(real)], text=True,
                                    capture_output=True, check=False)
            if result.returncode:
                continue
            for name in re.findall(r"Shared library: \[([^\]]+)\]", result.stdout):
                if "/" in name or name.startswith(CORE_LIBRARIES):
                    continue
                found = next((Path(d)/name for d in LIB_DIRS if (Path(d)/name).is_file()), None)
                if found:
                    pending.append(found)
        except OSError:
            continue
    return dest if any(dest.iterdir()) else None

def candidates(env, directory):
    policy = env.get("DENSIA_VK_LOADER_MODE", "auto")
    if policy not in ("auto", "nix", "system"):
        raise RuntimeError("DENSIA_VK_LOADER_MODE must be auto, nix or system")
    loader = system_loader() if policy != "nix" else None
    if policy == "system" and not loader:
        raise RuntimeError("No system libvulkan.so.1 found")
    normalized = normalize_manifests(env, directory)
    bases = [("original manifests", dict(env))]
    if normalized:
        bases.append(("resolved host manifests", normalized))

    def loader_choices(choices, suffix=""):
        if policy != "system":
            for name, base in choices:
                yield f"linked loader, {name}{suffix}", base
        if loader:
            for name, base in choices:
                previous = base.get("LD_PRELOAD", "")
                base = dict(base, LD_PRELOAD=loader + (":" + previous if previous else ""))
                yield f"system loader {loader}, {name}{suffix}", base

    yield from loader_choices(bases)
    libs = driver_library_directory(env, directory)
    if libs:
        choices = []
        for name, base in bases:
            previous = base.get("LD_LIBRARY_PATH", "")
            base = dict(base, LD_LIBRARY_PATH=str(libs) + (":" + previous if previous else ""))
            choices.append((name, base))
        yield from loader_choices(choices, ", host driver libraries")

def select_loader(executable, env, directory, progress):
    """Probe the actual host executable before starting the timed suite."""
    attempts = []
    last = None
    for label, candidate in candidates(env, directory):
        probe_env = dict(candidate, DENSIA_VK_WORKLOAD="box", DENSIA_VK_SIZE="8",
                         DENSIA_VK_ITERATIONS="1")
        progress(f"Vulkan hardware preflight: {label}")
        p = subprocess.run([str(executable)], env=probe_env, text=True, capture_output=True)
        if p.returncode == 0:
            try:
                info = json.loads(p.stdout)
                if info["device_type"] not in (1, 2, 3):
                    raise ValueError("not a GPU")
            except (ValueError, KeyError):
                attempts.append(f"{label}: invalid probe output")
                last = candidate
                continue
            progress(f"Vulkan hardware ready: {info['device']} / {info['driver_info']} / loader={info.get('loader', 'unknown')}")
            return candidate, label
        attempts.append(f"{label}: exit {p.returncode}: {p.stderr.strip()[-1200:]}")
        last = candidate
    if last is not None:
        debug_env = dict(last, DENSIA_VK_WORKLOAD="box", DENSIA_VK_SIZE="8",
                         DENSIA_VK_ITERATIONS="1", VK_LOADER_DEBUG="error,warn,driver")
        p = subprocess.run([str(executable)], env=debug_env, text=True, capture_output=True)
        progress("Vulkan loader diagnostics:\n" + p.stderr[-16000:])
    raise RuntimeError("No usable Vulkan GPU found. " + " | ".join(attempts) +
                       ". Check the host Vulkan driver and its ICD manifest.")
