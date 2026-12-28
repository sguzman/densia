import json
from pathlib import Path
import statistics
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import vulkan_lab as vk


class RetainedVulkanReportTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.report = json.loads((ROOT / "results/vulkan-cpu.json").read_text())

    def test_coverage_and_device(self):
        r = self.report
        self.assertEqual(r["mode"], "software")
        self.assertEqual(r["device"]["device_type"], 4)
        self.assertFalse(r["source"]["dirty"])
        self.assertEqual({(c["workload"], c["size"]) for c in r["cases"]},
                         {(w, n) for w in ("box", "raster") for n in (32, 128, 512)})
        for case in r["cases"]:
            self.assertEqual(tuple(case["languages"]), vk.HOSTS)
            self.assertEqual(case["checksum"], vk.expected_hash(case["workload"], case["size"]))

    def test_samples_and_medians(self):
        r = self.report
        for case in r["cases"]:
            for values in case["languages"].values():
                samples = values["samples"]
                self.assertEqual(len(samples), r["samples"])
                self.assertTrue(all(s["host_ns"] > 0 and s["setup_ns"] > 0 and s["process_ns"] > 0 for s in samples))
                self.assertEqual(values["host_median_ns_per_step"],
                                 statistics.median(s["host_ns"] / r["iterations"] for s in samples))
                device = [s["device_ns"] / r["iterations"] for s in samples if s["device_ns"] is not None]
                self.assertEqual(values["device_median_ns_per_step"], statistics.median(device) if device else None)

    def test_chart_is_current(self):
        self.assertEqual((ROOT / "results/vulkan-cpu.html").read_text(), vk.render_html(self.report))


if __name__ == "__main__":
    unittest.main()
