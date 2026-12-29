"""Exercise the real proxy/worker protocol without requiring a GPU."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT/"tools"))
from vulkan_drivers import host_runtime


@unittest.skipUnless(shutil.which("gcc") and sys.platform == "linux", "requires Linux and gcc")
class WorkerProtocolTests(unittest.TestCase):
    def test_worker_round_trip(self):
        try:
            linker, paths = host_runtime(os.environ)
        except RuntimeError as e:
            self.skipTest(str(e))
        with tempfile.TemporaryDirectory() as tmp:
            b = Path(tmp)
            stub = b/"stub.c"
            stub.write_text(r"""
#include <stdio.h>
#include <stdlib.h>
static int steps;
int vkbench_init(void) { return 0; }
int vkbench_count(void) { return 3; }
int vkbench_begin(void) { return 0; }
int vkbench_step(void) { ++steps; return 0; }
int vkbench_finish(void) { printf("{\"steps\":%d}\n", steps); return steps == 3 ? 0 : 2; }
""")
            client = b/"client.c"
            client.write_text(r"""
#include "vkbench.h"
int main(void) {
    vkbench_init();
    int n = vkbench_count();
    vkbench_begin();
    for (int i = 0; i < n; ++i) vkbench_step();
    return vkbench_finish();
}
""")
            def compile(*args):
                subprocess.run(["gcc", "-Wall", "-Wextra", "-Werror", "-I"+str(ROOT/"vulkan"),
                                *map(str, args)], check=True, capture_output=True)
            compile(ROOT/"vulkan/worker.c", stub, "-o", b/"worker")
            compile("-shared", "-fPIC", ROOT/"vulkan/proxy.c", "-o", b/"libproxy.so")
            compile(client, "-L"+tmp, "-lproxy", "-Wl,-rpath,"+tmp, "-o", b/"client")
            env = dict(os.environ, DENSIA_VK_HOST_LINKER=linker, DENSIA_VK_HOST_LIBDIRS=paths,
                       DENSIA_VK_WORKER=str(b/"worker"), DENSIA_VK_ITERATIONS="3")
            env.pop("DENSIA_VK_HOST_PRELOAD", None)
            result = subprocess.run([b/"client"], env=env, text=True, capture_output=True, timeout=15)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout.strip(), '{"steps":3}')
            env["DENSIA_VK_WORKER"] = str(b/"missing")
            result = subprocess.run([b/"client"], env=env, text=True, capture_output=True, timeout=15)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("worker failed", result.stderr)


if __name__ == "__main__":
    unittest.main()
