#!/usr/bin/env python3
"""Dependency-free orchestration; not part of project source measurements."""
import argparse
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import threading
from decimal import Decimal, InvalidOperation
import gzip
import json
from pathlib import Path
import platform
import shutil
import statistics
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]


def density(project, implementation):
    rows = []
    for name in implementation["files"]:
        raw = (project / name).read_bytes()
        s = raw.decode("utf-8")
        rows.append(dict(file=name, lines=len(s.splitlines()),
                         nonblank_lines=sum(bool(x.strip()) for x in s.splitlines()),
                         codepoints=len(s), utf8_bytes=len(raw),
                         gzip_bytes=len(gzip.compress(raw, mtime=0))))
    return {"files": rows, **{k: sum(r[k] for r in rows)
            for k in ("lines", "nonblank_lines", "codepoints", "utf8_bytes", "gzip_bytes")}}


def expand(command, project, build):
    return [x.replace("{project}", str(project)).replace("{build}", str(build))
            for x in command]


def timed(command, directory, project, stdin=None):
    metric = directory / "time.txt"
    start = time.perf_counter()
    process = subprocess.run(["time", "-f", "%M", "-o", str(metric), "--", *command],
                             cwd=project, input=stdin, capture_output=True, text=True, timeout=120)
    elapsed = time.perf_counter() - start
    if process.returncode:
        raise RuntimeError(f"{command}: exit {process.returncode}: {process.stderr.strip()}")
    return process.stdout, {"wall_seconds": elapsed, "peak_rss_kib": int(metric.read_text().strip())}


def validate(stdout, expected, output_format="integer"):
    if output_format == "integer-vector":
        actual = stdout.split()
        if len(actual) != len(expected):
            raise ValueError(f"expected {len(expected)} elements, got {len(actual)}")
        for i, (token, value) in enumerate(zip(actual, expected)):
            try:
                validate(token, value)
            except ValueError as exc:
                raise ValueError(f"element {i}: {exc}") from exc
        return
    if output_format != "integer":
        raise ValueError(f"unknown output format: {output_format}")
    try:
        value = Decimal(stdout.strip())
    except InvalidOperation as exc:
        raise ValueError(f"non-numeric output: {stdout!r}") from exc
    if not value.is_finite() or value != Decimal(expected):
        raise ValueError(f"expected {expected}, got {stdout!r}")


def summarize(samples):
    return {"samples": samples,
            "median_wall_seconds": statistics.median(s["wall_seconds"] for s in samples),
            "max_peak_rss_kib": max(s["peak_rss_kib"] for s in samples)}


@contextmanager
def case_input(case):
    fixture = case.get("http_fixture")
    if fixture is None:
        yield case.get("stdin")
        return
    body = fixture["body"].encode("ascii")
    path = fixture.get("path", "/data")
    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            if self.path != path:
                self.send_error(404)
                return
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Connection", "close")
            self.end_headers()
            self.wfile.write(body)

        def log_message(self, *_):
            pass

    with ThreadingHTTPServer(("127.0.0.1", 0), Handler) as server:
        worker = threading.Thread(target=server.serve_forever, kwargs={"poll_interval": 0.01}, daemon=True)
        worker.start()
        try:
            yield f"http://127.0.0.1:{server.server_port}{path}\n"
        finally:
            server.shutdown()
            worker.join()


def execute(project, spec, impl, mode, repeat):
    row = {"language": impl["language"], "density": density(project, impl)}
    if mode == "measure":
        return {**row, "status": "source-only"}
    target = impl.get("platform")
    host = f"{platform.machine()}-{platform.system().lower()}"
    if target and target != host:
        return {**row, "status": "unsupported", "reason": f"requires {target}, host is {host}"}
    try:
        row["version"] = subprocess.check_output(impl["version"], text=True, timeout=30).strip()
        with tempfile.TemporaryDirectory(prefix="densia-") as tmp:
            build = Path(tmp)
            if impl["language"] == "Uiua":
                staged = build / "source"
                shutil.copytree(project, staged)
                project = staged
            row["build"] = None
            if "build" in impl:
                _, stats = timed(expand(impl["build"], project, build), build, project)
                row["build"] = stats
            command = expand(impl["run"], project, build)
            cases = spec.get("cases", [{"id": "default", "expected": spec["expected"]}] if "expected" in spec else [])
            if not cases:
                raise ValueError("no test cases")
            row["cases"] = []
            for case in cases:
                result = {"id": case["id"], "status": "pending"}
                row["cases"].append(result)
                with case_input(case) as stdin:
                    output, _ = timed(command, build, project, stdin)
                    validate(output, case["expected"], spec.get("output_format", "integer"))
                    result["status"] = "passed"
                    if mode == "benchmark" and case.get("benchmark", True):
                        samples = []
                        for _ in range(repeat):
                            output, stats = timed(command, build, project, stdin)
                            validate(output, case["expected"], spec.get("output_format", "integer"))
                            samples.append(stats)
                        result["runtime"] = summarize(samples)
            row["status"] = "passed"
            if len(row["cases"]) == 1 and "runtime" in row["cases"][0]:
                row["runtime"] = row["cases"][0]["runtime"]
    except (OSError, RuntimeError, ValueError, subprocess.SubprocessError) as exc:
        row.update(status="failed", error=str(exc))
    return row


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("mode", choices=["test", "measure", "benchmark"])
    parser.add_argument("--project")
    parser.add_argument("--language", action="append", help="Include this language (repeatable)")
    parser.add_argument("--repeat", type=int, default=7)
    args = parser.parse_args()
    if args.repeat < 1:
        parser.error("--repeat must be positive")
    manifests = [p for p in sorted((ROOT / "projects").rglob("project.json"))
                 if args.project is None or json.loads(p.read_text())["id"] == args.project]
    if args.language:
        manifests = [p for p in manifests if any(i["language"] in args.language
                     for i in json.loads(p.read_text())["implementations"])]
    if not manifests:
        parser.error("no matching project or language")
    try:
        revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
        dirty = bool(subprocess.check_output(["git", "status", "--porcelain"], cwd=ROOT, text=True).strip())
    except (OSError, subprocess.SubprocessError):
        revision, dirty = None, None
    report = {"mode": args.mode, "revision": revision, "dirty": dirty,
              "host": {"platform": platform.platform(), "machine": platform.machine()},
              "projects": []}
    for manifest in manifests:
        spec = json.loads(manifest.read_text())
        rows = [execute(manifest.parent, spec, i, args.mode, args.repeat)
                for i in spec["implementations"]
                if args.language is None or i["language"] in args.language]
        report["projects"].append({"id": spec["id"], "implementations": rows})
    print(json.dumps(report, indent=2))
    return int(any(r["status"] == "failed" for p in report["projects"] for r in p["implementations"]))


if __name__ == "__main__":
    raise SystemExit(main())
