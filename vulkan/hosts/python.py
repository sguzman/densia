import ctypes
import os

lib = ctypes.CDLL(os.environ["DENSIA_VK_LIB"])
for name in ("init", "count", "begin", "step", "finish"):
    fn = getattr(lib, "vkbench_" + name)
    fn.argtypes = []
    fn.restype = ctypes.c_int
lib.vkbench_init()
n = lib.vkbench_count()
lib.vkbench_begin()
for _ in range(n):
    lib.vkbench_step()
lib.vkbench_finish()
