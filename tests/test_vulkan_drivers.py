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
        manifest.write_text(json.dumps({"ICD":{"library_path":"lib/driver.so"}}))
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

    def test_host_runtime_requires_a_real_linker(self):
        with self.assertRaisesRegex(RuntimeError, "dynamic linker"):
            vd.host_runtime({"DENSIA_VK_HOST_LINKER": str(self.root/"missing")})

    def test_prefers_system_loader_in_host_runtime(self):
        passed = subprocess.CompletedProcess([], 0, json.dumps(
            {"device_type":2, "device":"RTX", "driver_info":"NVIDIA"}), "")
        messages = []
        with patch.object(vd, "host_runtime", return_value=("/host/ld.so", "/host/lib")), \
             patch.object(vd, "system_loader", return_value="/host/libvulkan.so.1"), \
             patch.object(vd, "normalize_manifests", return_value=None), \
             patch.object(vd.subprocess, "run", return_value=passed) as run:
            env, label = vd.select_loader("/probe", {}, self.root, messages.append)
        self.assertEqual(env["DENSIA_VK_HOST_LINKER"], "/host/ld.so")
        self.assertEqual(env["DENSIA_VK_HOST_PRELOAD"], "/host/libvulkan.so.1")
        self.assertNotIn("LD_LIBRARY_PATH", env)
        self.assertIn("host runtime", label)
        self.assertEqual(run.call_args.kwargs["env"]["DENSIA_VK_ITERATIONS"], "1")

    def test_retries_pinned_loader(self):
        (self.root/"libvulkan.so.1").touch()
        failed = subprocess.CompletedProcess([], 2, "", "driver failure")
        passed = subprocess.CompletedProcess([], 0, json.dumps(
            {"device_type":2, "device":"RTX", "driver_info":"NVIDIA"}), "")
        with patch.object(vd, "host_runtime", return_value=("/host/ld.so", "/host/lib")), \
             patch.object(vd, "system_loader", return_value="/host/libvulkan.so.1"), \
             patch.object(vd, "normalize_manifests", return_value=None), \
             patch.object(vd.subprocess, "run", side_effect=[failed, passed]):
            env, label = vd.select_loader("/probe", {"DENSIA_VK_LOADER":str(self.root)}, self.root, lambda _: None)
        self.assertEqual(env["DENSIA_VK_HOST_PRELOAD"], str(self.root/"libvulkan.so.1"))
        self.assertIn("linked loader", label)

    def test_failure_includes_loader_diagnostics(self):
        failed = subprocess.CompletedProcess([], 2, "", "vkCreateInstance failed: -9")
        messages = []
        with patch.object(vd, "host_runtime", return_value=("/host/ld.so", "/host/lib")), \
             patch.object(vd, "system_loader", return_value=None), \
             patch.object(vd, "normalize_manifests", return_value=None), \
             patch.object(vd.subprocess, "run", return_value=failed) as run:
            with self.assertRaisesRegex(RuntimeError, "No usable Vulkan GPU"):
                vd.select_loader("/probe", {}, self.root, messages.append)
        self.assertEqual(run.call_args.kwargs["env"]["VK_LOADER_DEBUG"], "error,warn,driver")
        self.assertTrue(any("loader diagnostics" in message for message in messages))

    def test_cpu_cannot_pass_gpu_probe(self):
        cpu = subprocess.CompletedProcess([], 0, '{"device_type":4}', "")
        with patch.object(vd, "host_runtime", return_value=("/host/ld.so", "/host/lib")), \
             patch.object(vd, "system_loader", return_value=None), \
             patch.object(vd, "normalize_manifests", return_value=None), \
             patch.object(vd.subprocess, "run", return_value=cpu):
            with self.assertRaisesRegex(RuntimeError, "invalid probe output"):
                vd.select_loader("/probe", {}, self.root, lambda _: None)

    def test_invalid_policy(self):
        with self.assertRaisesRegex(RuntimeError, "DENSIA_VK_LOADER_MODE"):
            list(vd.candidates({"DENSIA_VK_LOADER_MODE":"bad"}, self.root))


if __name__ == "__main__":
    unittest.main()
