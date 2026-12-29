import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class RomLauncherTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / "tools").mkdir()
        (self.root / "bin").mkdir()
        self.launcher = self.root / "tools/run-vulkan-rom"
        shutil.copy2(ROOT / "tools/run-vulkan-rom", self.launcher)
        rom = self.root / "bin/rom"
        rom.write_text('#!/bin/sh\nprintf "ROM args:"\nprintf " <%s>" "$@"\nprintf "\\n"\necho "build output" >&2\nexit "${ROM_EXIT:-0}"\n')
        rom.chmod(0o755)
        self.env = dict(os.environ, PATH=str(rom.parent) + os.pathsep + os.environ["PATH"])

    def test_logs_both_streams_and_forwards_arguments(self):
        p = subprocess.run([self.launcher, "gpu", "--samples", "2"], env=self.env,
                           text=True, capture_output=True)
        self.assertEqual(p.returncode, 0, p.stderr)
        logs = list((self.root / "results/logs").glob("vulkan-gpu-*.log"))
        self.assertEqual(len(logs), 1)
        log = logs[0].read_text()
        self.assertIn("ROM args: <run> <.#vulkan-gpu> <--> <--samples> <2>", log)
        self.assertIn("build output", log)
        self.assertIn(log, p.stdout)

    def test_failure_is_preserved_and_logged(self):
        p = subprocess.run([self.launcher, "cpu"], env=dict(self.env, ROM_EXIT="7"),
                           text=True, capture_output=True)
        self.assertEqual(p.returncode, 7)
        log, = (self.root / "results/logs").glob("vulkan-cpu-*.log")
        self.assertIn("build output", log.read_text())

    def test_invalid_mode(self):
        p = subprocess.run([self.launcher, "bad"], env=self.env, text=True, capture_output=True)
        self.assertEqual(p.returncode, 2)
        self.assertFalse((self.root / "results/logs").exists())


if __name__ == "__main__":
    unittest.main()
