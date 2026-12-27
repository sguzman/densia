#!/usr/bin/env python3
"""Build an offline browser and paired, within-report cross-domain summaries."""
import argparse
import json
import math
import re
import statistics
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def number(value, positive=False):
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return None
    if not math.isfinite(value) or (positive and value <= 0):
        return None
    return value


def runtimes(impl):
    """Normalize old single-case and newer per-case reports."""
    cases = impl.get("cases")
    if not isinstance(cases, list):
        cases = [{"id": "default", "status": impl.get("status"),
                  "runtime": impl.get("runtime")}]
    result = {}
    for case in cases:
        if not isinstance(case, dict) or case.get("status") != "passed":
            continue
        runtime = case.get("runtime") or {}
        ms = number(runtime.get("median_wall_seconds"), positive=True)
        if ms is not None:
            result[str(case["id"])] = ms
    return result


def domains(root):
    mapping = {}
    for path in sorted((root / "projects").rglob("project.json")):
        spec = json.loads(path.read_text())
        project = spec["id"]
        if project in mapping:
            raise ValueError(f"duplicate project id: {project}")
        mapping[project] = path.relative_to(root).parts[1]
    return mapping


def collect(root):
    domain = domains(root)
    candidates = defaultdict(list)
    notes = []
    for path in sorted((root / "results").glob("*-benchmark.json")):
        name = path.relative_to(root).as_posix()
        try:
            report = json.loads(path.read_text())
            if report.get("mode") != "benchmark":
                raise ValueError("not a benchmark")
            if report.get("dirty") is not False:
                notes.append(name + " — excluded, dirty or unknown checkout")
                continue
            revision = report.get("revision", "")
            if not re.fullmatch(r"[0-9a-f]{40}", revision or ""):
                raise ValueError("missing full revision")
            for project in report["projects"]:
                pid = project["id"]
                impls = project["implementations"]
                languages = [i["language"] for i in impls]
                if len(languages) != len(set(languages)):
                    notes.append(name + " — duplicate language in " + pid)
                    continue
                passed = [i for i in impls if i.get("status") == "passed"]
                timed = sum(len(runtimes(i)) for i in passed)
                rank = (len(passed), timed, len(report["projects"]) == 1, name)
                candidates[pid].append((rank, name, report, impls))
        except (OSError, ValueError, KeyError, TypeError) as exc:
            notes.append(name + " — invalid report: " + str(exc))
    rows = []
    for pid in sorted(candidates):
        # Prefer the broadest report, then fill missing languages from other
        # clean reports. Ratios always use the Rust baseline in that same report.
        selected = []
        seen = set()
        for candidate in sorted(candidates[pid], key=lambda x: x[0], reverse=True):
            _, name, report, impls = candidate
            for impl in sorted(impls, key=lambda i: i["language"]):
                if impl["language"] not in seen:
                    selected.append((impl, name, report, impls))
                    seen.add(impl["language"])
        for impl, name, report, impls in sorted(selected, key=lambda x: x[0]["language"]):
            baseline = next((i for i in impls if i.get("language") == "Rust"
                             and i.get("status") == "passed"), None)
            base_times = runtimes(baseline) if baseline else {}
            base_bytes = number((baseline or {}).get("density", {}).get("utf8_bytes"), True)
            status = impl.get("status", "unknown")
            density = impl.get("density") or {}
            byte_count = number(density.get("utf8_bytes"))
            times = runtimes(impl) if status == "passed" else {}
            pairs = {k: times[k] / base_times[k] for k in sorted(times.keys() & base_times.keys())}
            build = impl.get("build") or {}
            rows.append({
                "project": pid, "domain": domain.get(pid, "unknown"),
                "language": impl["language"], "status": status,
                "bytes": byte_count, "lines": number(density.get("nonblank_lines")),
                "build_seconds": number(build.get("wall_seconds"), True),
                "version": impl.get("version"), "revision": report["revision"],
                "host": report.get("host"), "report": name,
                "times": times,
                "byte_ratio": byte_count / base_bytes if status == "passed" and
                              byte_count is not None and base_bytes else None,
                "time_ratio": statistics.median(pairs.values()) if pairs else None,
                "paired_cases": len(pairs),
            })
    for pid in sorted(domain.keys() - candidates.keys()):
        notes.append(pid + " — no clean benchmark report")
    return rows, notes


def summary(rows):
    groups = defaultdict(list)
    for row in rows:
        if row["status"] == "passed":
            groups[(row["domain"], row["language"])].append(row)
    result = []
    for (domain, language), items in sorted(groups.items()):
        sizes = [r["byte_ratio"] for r in items if r["byte_ratio"] is not None]
        times = [r["time_ratio"] for r in items if r["time_ratio"] is not None]
        result.append((domain, language, len(items), len(sizes),
                       statistics.median(sizes) if sizes else None,
                       len(times), statistics.median(times) if times else None))
    return result


def fmt(value):
    return "—" if value is None else f"{value:.2f}"


def markdown(rows, notes):
    lines = [
        "# C06 cross-domain analysis", "",
        "Ratios compare each implementation with Rust from the same project and",
        "the same clean benchmark report. Below 1 means fewer bytes or less time.",
        "Time ratios are the median of paired case medians per project, then the",
        "median across projects. Each project has equal weight. Coverage counts",
        "show how many projects contributed. Missing measurements are omitted.",
        "Wall time includes process startup and I/O. Reports from different hosts",
        "are never paired with one another. Domain summaries combine ratios from",
        "separate runs and are descriptive, not controlled cross-host rankings.",
        "", "| Domain | Language | Passed projects | Size pairs | Median byte ratio | Time pairs | Median time ratio |",
        "| --- | --- | ---: | ---: | ---: | ---: | ---: |",
    ]
    for d, lang, n, sn, size, tn, time in summary(rows):
        lines.append(f"| {d} | {lang} | {n} | {sn} | {fmt(size)} | {tn} | {fmt(time)} |")
    lines += ["", "## Coverage notes", ""]
    lines.extend("- " + note for note in notes)
    if not notes:
        lines.append("No excluded or missing reports were detected.")
    lines += ["", "## Report selection", "",
              "For each project, prefer the clean report with the most passing",
              "languages, then most timed cases, then prefer a single-project",
              "report. Ties use the lexicographically greatest path.",
              "Missing languages are filled from other clean reports. This is",
              "coverage selection, not a claim that the revision is the newest.",
              "The browser links the selected report and shows its revision.",
              "Dirty reports are excluded. Failed rows never enter ratios.", ""]
    return "\n".join(lines)


HTML = r'''<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Densia results browser</title>
<style>
:root{color-scheme:light dark;font:16px system-ui,sans-serif}
body{max-width:1250px;margin:2rem auto;padding:0 1rem}
.controls{display:flex;flex-wrap:wrap;gap:1rem;align-items:end}
label{display:grid;gap:.3rem}input,select{font:inherit;padding:.4rem}
table{border-collapse:collapse;width:100%;font-variant-numeric:tabular-nums}
th,td{text-align:left;padding:.55rem;border-bottom:1px solid #8886;vertical-align:top}
th{position:sticky;top:0;background:Canvas}
small{display:block;opacity:.8}details{min-width:9rem}
.scroll{overflow:auto}a{color:LinkText}h1{margin-bottom:.3rem}
</style></head><body>
<h1>Densia results browser</h1>
<p>Clean benchmark reports, selected by coverage. Ratios use Rust from the same report.
Time includes process startup and I/O. Missing values are shown as —.</p>
<div class="controls">
<label>Search <input id="search" placeholder="Project or language"></label>
<label>Domain <select id="domain"></select></label>
<label>Language <select id="language"></select></label>
<label>Sort <select id="sort"><option value="project">Project</option>
<option value="bytes">Source bytes</option><option value="time_ratio">Time ratio</option>
<option value="byte_ratio">Byte ratio</option></select></label>
</div>
<p id="count" role="status"></p>
<div class="scroll"><table><thead><tr><th>Project</th><th>Language</th>
<th>Status</th><th>Nonblank lines</th><th>Bytes</th><th>Byte ratio</th>
<th>Time ratio</th><th>Build ms</th><th>Cases / provenance</th></tr></thead>
<tbody id="rows"></tbody></table></div>
<h2>Coverage notes</h2><ul id="notes"></ul>
<script id="data" type="application/json">__DATA__</script>
<script>
const data=JSON.parse(document.getElementById('data').textContent);
const el=id=>document.getElementById(id);
const fmt=n=>n==null?'—':n.toFixed(2);
function options(id,values){
  const select=el(id);select.add(new Option('All',''));
  [...new Set(values)].sort().forEach(v=>select.add(new Option(v,v)));
}
options('domain',data.rows.map(r=>r.domain));
options('language',data.rows.map(r=>r.language));
function cell(tr,value){const td=document.createElement('td');td.textContent=value;tr.append(td);return td}
function render(){
  const query=el('search').value.toLowerCase(),d=el('domain').value,l=el('language').value;
  const rows=data.rows.filter(r=>(!d||r.domain===d)&&(!l||r.language===l)&&
    (r.project+' '+r.language+' '+r.domain).toLowerCase().includes(query));
  const key=el('sort').value;
  rows.sort((a,b)=>key==='project'?
    a.project.localeCompare(b.project)||a.language.localeCompare(b.language):
    (a[key]??Infinity)-(b[key]??Infinity)||a.project.localeCompare(b.project));
  const body=el('rows');body.replaceChildren();
  for(const r of rows){
    const tr=document.createElement('tr');cell(tr,r.project+' · '+r.domain);
    cell(tr,r.language);cell(tr,r.status);cell(tr,r.lines??'—');cell(tr,r.bytes??'—');
    cell(tr,fmt(r.byte_ratio));cell(tr,fmt(r.time_ratio));cell(tr,fmt(r.build_seconds==null?null:r.build_seconds*1000));
    const td=cell(tr,''),details=document.createElement('details'),title=document.createElement('summary');
    title.textContent=Object.keys(r.times).length+' timed cases';details.append(title);
    for(const [name,seconds] of Object.entries(r.times)){
      const line=document.createElement('small');line.textContent=name+': '+fmt(seconds*1000)+' ms';details.append(line);
    }
    const rev=document.createElement('small');rev.textContent='Revision '+r.revision;details.append(rev);
    const host=document.createElement('small');host.textContent=JSON.stringify(r.host);details.append(host);
    const link=document.createElement('a');link.href=encodeURIComponent(r.report.split('/').pop());
    link.textContent='Benchmark report';details.append(link);td.append(details);body.append(tr);
  }
  el('count').textContent=rows.length+' of '+data.rows.length+' implementation records';
}
for(const id of ['search','domain','language','sort'])el(id).addEventListener('input',render);
for(const note of data.notes){const li=document.createElement('li');li.textContent=note;el('notes').append(li)}
render();
</script></body></html>
'''


def browser(rows, notes):
    payload = json.dumps({"rows": rows, "notes": notes}, ensure_ascii=True,
                         sort_keys=True, allow_nan=False).replace("<", "\\u003c")
    return HTML.replace("__DATA__", payload)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--check", action="store_true", help="check generated files without writing")
    args = parser.parse_args()
    root = args.root.resolve()
    rows, notes = collect(root)
    outputs = {"results/browser.html": browser(rows, notes),
               "results/c06-cross-domain.md": markdown(rows, notes)}
    stale = []
    for name, content in outputs.items():
        path = root / name
        if args.check:
            if not path.exists() or path.read_text() != content:
                stale.append(name)
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content)
    if stale:
        print("Stale generated files:", ", ".join(stale))
        return 1
    print(f"{len(rows)} implementation records, {len(notes)} coverage notes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
