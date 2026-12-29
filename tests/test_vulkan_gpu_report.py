import json
from pathlib import Path
import statistics
import sys
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import vulkan_chart
import vulkan_lab as vk


class RetainedGpuReportTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.report = json.loads((ROOT / "results/vulkan-gpu.json").read_text())

    def test_device_and_coverage(self):
        r = self.report
        self.assertEqual(r["mode"], "hardware")
        self.assertIn(r["device"]["device_type"], (1, 2, 3))
        self.assertFalse(r["source"]["dirty"])
        self.assertEqual({(c["workload"], c["size"]) for c in r["cases"]},
                         {(w, n) for w in ("box", "raster") for n in (32, 128, 512)})
        for c in r["cases"]:
            self.assertEqual(tuple(c["languages"]), vk.HOSTS)
            self.assertEqual(c["checksum"], vk.expected_hash(c["workload"], c["size"]))

    def test_samples_and_medians(self):
        r = self.report
        for c in r["cases"]:
            for values in c["languages"].values():
                samples = values["samples"]
                self.assertEqual(len(samples), r["samples"])
                self.assertTrue(all(s["host_ns"] > 0 and s["setup_ns"] > 0 and
                                    s["process_ns"] > 0 and s["device_ns"] > 0 for s in samples))
                self.assertEqual(values["host_median_ns_per_step"],
                                 statistics.median(s["host_ns"] / r["iterations"] for s in samples))
                self.assertEqual(values["device_median_ns_per_step"],
                                 statistics.median(s["device_ns"] / r["iterations"] for s in samples))

    def test_charts_match_report(self):
        self.assertEqual((ROOT / "results/vulkan-gpu.html").read_text(), vk.render_html(self.report))
        svg = (ROOT / "results/vulkan-gpu.svg").read_text()
        ET.fromstring(svg)
        self.assertEqual(svg, vulkan_chart.render(self.report))


if __name__ == "__main__":
    unittest.main()
