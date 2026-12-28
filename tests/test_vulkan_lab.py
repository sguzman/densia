import importlib.util
from pathlib import Path
import unittest

SPEC = importlib.util.spec_from_file_location("vulkan_lab", Path(__file__).resolve().parents[1] / "tools/vulkan_lab.py")
vk = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(vk)


class VulkanReferenceTests(unittest.TestCase):
    def test_known_readback_hashes(self):
        # Independently checked against the Vulkan readback on Lavapipe.
        self.assertEqual(vk.expected_hash("box", 32), "d36f371bd5297d71")
        self.assertEqual(vk.expected_hash("raster", 32), "6bbd080ebb3bdf35")

    def test_small_and_odd_dimensions(self):
        for n in (8, 9, 17):
            for workload in ("box", "raster"):
                h = vk.expected_hash(workload, n)
                self.assertEqual(len(h), 16)
                self.assertEqual(h, vk.expected_hash(workload, n))
        self.assertNotEqual(vk.expected_hash("box", 9), vk.expected_hash("raster", 9))

    def test_host_list_is_complete(self):
        self.assertEqual(len(vk.HOSTS), 9)
        self.assertEqual(len(set(vk.HOSTS)), 9)


if __name__ == "__main__":
    unittest.main()
