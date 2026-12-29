import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]/"tools"))
import vulkan_drivers as vd


class DriverTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)

    def test_resolves_relative_and_soname_manifests(self):
        libdir = self.root/"lib"
        libdir.mkdir()
        (libdir/"driver.so").touch()
        manifest = self.root/"driver.json"
        manifest.write_text(json.dumps({"file_format_version":"1.0.0", "ICD":{"library_path":"lib/driver.so"}}))
        other = self.root/"other.json"
        other.write_text(json.dumps({"ICD":{"library_path":"driver.so"}}))
        env = {"VK_DRIVER_FILES":os.pathsep.join(map(str, (manifest, other)))}
        with patch.object(vd, "LIB_DIRS", (str(libdir),)):
            normalized = vd.normalize_manifests(env, self.root)
        paths = normalized["VK_DRIVER_FILES"].split(os.pathsep)
        self.assertEqual(len(paths), 2)
        for path in paths:
            self.assertEqual(json.loads(Path(path).read_text())["ICD"]["library_path"], str(libdir/"driver.so"))
        self.assertEqual(json.loads(manifest.read_text())["ICD"]["library_path"], "lib/driver.so")
        self.assertEqual(env["VK_DRIVER_FILES"], os.pathsep.join(map(str, (manifest, other))))

    def test_falls_back_to_system_loader_before_timing(self):
        failed = subprocess.CompletedProcess([], 2, "", "vkCreateInstance failed: -9")
        passed = subprocess.CompletedProcess([], 0, json.dumps({"device_type":2,"device":"RTX","driver_info":"NVIDIA","loader":"/system/libvulkan.so.1"}), "")
        messages = []
        with patch.object(vd, "system_loader", return_value="/system/libvulkan.so.1"), \
             patch.object(vd, "normalize_manifests", return_value=None), \
             patch.object(vd.subprocess, "run", side_effect=[failed, passed]) as run:
            env, label = vd.select_loader("/probe", {"LD_PRELOAD":"existing.so"}, self.root, messages.append)
        self.assertEqual(env["LD_PRELOAD"], "/system/libvulkan.so.1:existing.so")
        self.assertIn("system loader", label)
        self.assertEqual(run.call_args.kwargs["env"]["DENSIA_VK_ITERATIONS"], "1")
        self.assertTrue(any("hardware ready" in message for message in messages))

    def test_failure_includes_loader_diagnostics(self):
        failed = subprocess.CompletedProcess([], 2, "", "vkCreateInstance failed: -9")
        messages = []
        with patch.object(vd, "system_loader", return_value=None), \
             patch.object(vd, "normalize_manifests", return_value=None), \
             patch.object(vd, "driver_library_directory", return_value=None), \
             patch.object(vd.subprocess, "run", return_value=failed) as run:
            with self.assertRaisesRegex(RuntimeError, "No usable Vulkan GPU"):
                vd.select_loader("/probe", {}, self.root, messages.append)
        self.assertEqual(run.call_args.kwargs["env"]["VK_LOADER_DEBUG"], "error,warn,driver")
        self.assertTrue(any("loader diagnostics" in message for message in messages))

    def test_cpu_cannot_pass_gpu_probe(self):
        cpu = subprocess.CompletedProcess([], 0, '{"device_type":4}', "")
        with patch.object(vd, "system_loader", return_value=None), \
             patch.object(vd, "normalize_manifests", return_value=None), \
             patch.object(vd, "driver_library_directory", return_value=None), \
             patch.object(vd.subprocess, "run", return_value=cpu):
            with self.assertRaisesRegex(RuntimeError, "invalid probe output"):
                vd.select_loader("/probe", {}, self.root, lambda _: None)

    def test_stages_driver_dependencies_without_replacing_c_runtime(self):
        libdir = self.root/"system"
        libdir.mkdir()
        for name in ("libGLX_nvidia.so.1", "libnvidia-glsi.so.1", "libc.so.6"):
            (libdir/name).touch()
        manifest = self.root/"nvidia.json"
        manifest.write_text(json.dumps({"ICD":{"library_path":"libGLX_nvidia.so.1"}}))
        def readelf(args, **kwargs):
            return subprocess.CompletedProcess(args, 0,
                " 0x1 (NEEDED) Shared library: [libnvidia-glsi.so.1]\n"
                " 0x2 (NEEDED) Shared library: [libc.so.6]\n", "")
        with patch.object(vd, "LIB_DIRS", (str(libdir),)), \
             patch.object(vd.shutil, "which", return_value="/usr/bin/readelf"), \
             patch.object(vd.subprocess, "run", side_effect=readelf):
            staged = vd.driver_library_directory({"VK_DRIVER_FILES":str(manifest)}, self.root)
        self.assertTrue((staged/"libnvidia-glsi.so.1").is_symlink())
        self.assertTrue((staged/"libGLX_nvidia.so.1").is_symlink())
        self.assertFalse((staged/"libc.so.6").exists())

    def test_retries_with_staged_driver_libraries(self):
        failed = subprocess.CompletedProcess([], 2, "", "missing libnvidia-glsi")
        passed = subprocess.CompletedProcess([], 0, json.dumps(
            {"device_type":2, "device":"RTX", "driver_info":"NVIDIA"}), "")
        with patch.object(vd, "system_loader", return_value=None), \
             patch.object(vd, "normalize_manifests", return_value=None), \
             patch.object(vd, "driver_library_directory", return_value=self.root/"driver-libs"), \
             patch.object(vd.subprocess, "run", side_effect=[failed, passed]):
            env, label = vd.select_loader("/probe", {"LD_LIBRARY_PATH":"/existing"}, self.root, lambda _: None)
        self.assertEqual(env["LD_LIBRARY_PATH"], str(self.root/"driver-libs")+":/existing")
        self.assertIn("host driver libraries", label)

    def test_invalid_policy(self):
        with self.assertRaisesRegex(RuntimeError, "DENSIA_VK_LOADER_MODE"):
            list(vd.candidates({"DENSIA_VK_LOADER_MODE":"bad"}, self.root))


if __name__ == "__main__":
    unittest.main()
