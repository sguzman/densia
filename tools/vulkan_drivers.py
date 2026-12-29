"""Discover Linux Vulkan loaders and adapt host ICDs for Nix processes."""
import json
import os
from pathlib import Path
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


HOST_LINKERS = ("/lib64/ld-linux-x86-64.so.2", "/usr/lib/ld-linux-x86-64.so.2",
                "/lib/x86_64-linux-gnu/ld-linux-x86-64.so.2")

def host_runtime(env):
    """Find the host linker and its libraries without mixing host and Nix glibc."""
    override = env.get("DENSIA_VK_HOST_LINKER")
    choices = (override,) if override else HOST_LINKERS
    linker = next((Path(p).resolve() for p in choices
                   if p and Path(p).is_file() and os.access(p, os.X_OK)), None)
    if not linker:
        raise RuntimeError("Host x86-64 dynamic linker not found; set DENSIA_VK_HOST_LINKER")
    dirs = [str(linker.parent), *LIB_DIRS, "/lib/x86_64-linux-gnu"]
    dirs = list(dict.fromkeys(d for d in dirs if Path(d).is_dir()))
    return str(linker), os.pathsep.join(dirs)

def candidates(env, directory):
    policy = env.get("DENSIA_VK_LOADER_MODE", "auto")
    if policy not in ("auto", "nix", "system"):
        raise RuntimeError("DENSIA_VK_LOADER_MODE must be auto, nix or system")
    linker, paths = host_runtime(env)
    system = system_loader()
    pinned_dir = env.get("DENSIA_VK_LOADER")
    pinned = str(Path(pinned_dir)/"libvulkan.so.1") if pinned_dir else None
    if policy == "system" and not system:
        raise RuntimeError("No system libvulkan.so.1 found")
    loaders = []
    if policy != "nix" and system:
        loaders.append(("system loader", system))
    if policy != "system":
        loaders.append(("linked loader", pinned if pinned and Path(pinned).is_file() else None))
    normalized = normalize_manifests(env, directory)
    manifests = [("original manifests", dict(env))]
    if normalized:
        manifests.append(("resolved host manifests", normalized))
    for loader_name, preload in loaders:
        for name, base in manifests:
            base = dict(base, DENSIA_VK_HOST_LINKER=linker, DENSIA_VK_HOST_LIBDIRS=paths)
            if preload:
                base["DENSIA_VK_HOST_PRELOAD"] = preload
            else:
                base.pop("DENSIA_VK_HOST_PRELOAD", None)
            yield f"host runtime, {loader_name}, {name}", base

def select_loader(executable, env, directory, progress):
    """Probe the real worker and ICD before starting timed samples."""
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
                device, driver = info["device"], info["driver_info"]
            except (ValueError, KeyError):
                attempts.append(f"{label}: invalid probe output")
                last = probe_env
                continue
            progress(f"Vulkan hardware ready: {device} / {driver} / loader={info.get('loader', 'unknown')}")
            return candidate, label
        attempts.append(f"{label}: exit {p.returncode}: {p.stderr.strip()[-1200:]}")
        last = probe_env
    if last is not None:
        debug_env = dict(last, VK_LOADER_DEBUG="error,warn,driver")
        p = subprocess.run([str(executable)], env=debug_env, text=True, capture_output=True)
        progress("Vulkan loader diagnostics:\n" + p.stderr[-16000:])
    raise RuntimeError("No usable Vulkan GPU found. " + " | ".join(attempts) +
                       ". Check the host runtime, Vulkan driver and its ICD manifest.")
