import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import results_browser as browser


class BrowserTests(unittest.TestCase):
    def test_runtime_normalization(self):
        self.assertEqual(browser.runtimes({"status": "passed", "runtime": {"median_wall_seconds": 2}}), {"default": 2})
        self.assertEqual(browser.runtimes({"cases": [
            {"id": "a", "status": "passed", "runtime": {"median_wall_seconds": 3}},
            {"id": "b", "status": "failed", "runtime": {"median_wall_seconds": 4}},
            {"id": "c", "status": "passed", "runtime": {"median_wall_seconds": 0}},
        ]}), {"a": 3})

    def test_selection_and_pairing(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            manifest = root / "projects/utilities/demo/project.json"
            manifest.parent.mkdir(parents=True)
            manifest.write_text(json.dumps({"id": "demo"}))
            results = root / "results"
            results.mkdir()
            def impl(language, cases):
                return {"language": language, "status": "passed", "density": {"utf8_bytes": 100},
                        "cases": [{"id": k, "status": "passed", "runtime": {"median_wall_seconds": v}}
                                  for k, v in cases.items()]}
            report = {"mode": "benchmark", "dirty": False, "revision": "a" * 40,
                      "projects": [{"id": "demo", "implementations": [
                          impl("Rust", {"a": 2, "b": 4}), impl("Python", {"a": 6, "c": 100})]}]}
            (results / "clean-benchmark.json").write_text(json.dumps(report))
            (results / "dirty-benchmark.json").write_text(json.dumps(dict(report, dirty=True)))
            rows, notes = browser.collect(root)
            python = next(r for r in rows if r["language"] == "Python")
            self.assertEqual(python["time_ratio"], 3)
            self.assertEqual(python["paired_cases"], 1)
            self.assertEqual(python["byte_ratio"], 1)
            self.assertEqual(python["domain"], "utilities")
            self.assertEqual(len(notes), 1)
            self.assertEqual(browser.summary(rows)[0][0], "utilities")
            self.assertEqual(browser.markdown(rows, notes), browser.markdown(rows, notes))

    def test_supplemental_language_uses_its_own_baseline(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            manifest = root / "projects/utilities/demo/project.json"
            manifest.parent.mkdir(parents=True)
            manifest.write_text(json.dumps({"id": "demo"}))
            results = root / "results"
            results.mkdir()
            def impl(language, seconds):
                return {"language": language, "status": "passed",
                        "density": {"utf8_bytes": 100},
                        "runtime": {"median_wall_seconds": seconds}}
            def report(items):
                return {"mode": "benchmark", "dirty": False, "revision": "a" * 40,
                        "projects": [{"id": "demo", "implementations": items}]}
            (results / "broad-benchmark.json").write_text(json.dumps(report([
                impl("Rust", 1), impl("Python", 3), impl("Ruby", 4)])))
            (results / "paired-benchmark.json").write_text(json.dumps(report([
                impl("Rust", 2), impl("x86-64 Assembly", 6)])))
            rows, _ = browser.collect(root)
            assembly = next(r for r in rows if r["language"] == "x86-64 Assembly")
            self.assertEqual(assembly["time_ratio"], 3)
            self.assertEqual(assembly["report"], "results/paired-benchmark.json")

    def test_html_data_escaping(self):
        html = browser.browser([{"project": "</script><script>alert(1)</script>"}], [])
        self.assertNotIn("</script><script>alert", html)
        self.assertIn("\\u003c/script>", html)


if __name__ == "__main__":
    unittest.main()
