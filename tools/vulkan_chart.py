#!/usr/bin/env python3
"""Render GPU timestamp scaling from a retained Vulkan report as an SVG."""
import argparse
import json
import math
from pathlib import Path
import statistics


def render(report):
    if report.get("mode") != "hardware":
        raise ValueError("expected a hardware report")
    cases = {(c["workload"], c["size"]): c for c in report["cases"]}
    sizes = sorted({size for _, size in cases})
    if len(sizes) < 2:
        raise ValueError("at least two sizes are required")
    series = {}
    for workload in ("box", "raster"):
        values = []
        for size in sizes:
            case = cases.get((workload, size))
            if not case:
                raise ValueError(f"missing {workload} {size}")
            times = [v["device_median_ns_per_step"] for v in case["languages"].values()]
            if not times or any(t is None or t <= 0 for t in times):
                raise ValueError("positive device timestamps are required")
            values.append(statistics.median(times) / 1000)
        series[workload] = values
    lo = math.floor(math.log10(min(map(min, series.values()))))
    hi = math.ceil(math.log10(max(map(max, series.values()))))
    if lo == hi:
        hi += 1
    left, right, top, bottom = 90, 730, 75, 315
    def x(i):
        return left + (right - left) * i / (len(sizes) - 1)
    def y(value):
        return bottom - (bottom - top) * (math.log10(value) - lo) / (hi - lo)
    parts = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 390" role="img" aria-labelledby="title desc">',
        '<title id="title">Vulkan GPU timestamp scaling</title>',
        '<desc id="desc">Median GPU time across host medians, in microseconds on a logarithmic axis.</desc>',
        '<rect width="800" height="390" rx="12" fill="#fff"/>',
        '<g font-family="system-ui, sans-serif" fill="#192536">',
        '<text x="32" y="32" font-size="20" font-weight="600">Vulkan GPU timestamp scaling</text>',
        '<text x="32" y="54" font-size="13">Median across host medians · µs per submission · logarithmic axis</text>',
    ]
    ticks = [v * 10**e for e in range(lo, hi + 1) for v in (1, 3)
             if 10**lo <= v * 10**e <= 10**hi]
    for tick in ticks:
        yy = y(tick)
        parts.append(f'<path d="M{left} {yy:.1f}H{right}" stroke="#dce3eb"/>')
        parts.append(f'<text x="{left-12}" y="{yy+4:.1f}" text-anchor="end" font-size="12">{tick:g}</text>')
    for i, size in enumerate(sizes):
        xx = x(i)
        parts.append(f'<text x="{xx:.1f}" y="338" text-anchor="middle" font-size="13">{size}×{size}</text>')
    for workload, color, label in (("box", "#2367ad", "Box filter"), ("raster", "#168269", "Raster")):
        values = series[workload]
        points = " ".join(f"{x(i):.1f},{y(v):.1f}" for i, v in enumerate(values))
        parts.append(f'<polyline points="{points}" fill="none" stroke="{color}" stroke-width="3"/>')
        for i, v in enumerate(values):
            xx, yy = x(i), y(v)
            other = series["raster" if workload == "box" else "box"][i]
            offset = -12 if v >= other else 20
            parts.append(f'<circle cx="{xx:.1f}" cy="{yy:.1f}" r="5" fill="{color}"/>')
            parts.append(f'<text x="{xx:.1f}" y="{yy+offset:.1f}" text-anchor="middle" font-size="12" fill="{color}">{v:.1f}</text>')
        lx = 280 if workload == "box" else 425
        parts.append(f'<path d="M{lx} 369h24" stroke="{color}" stroke-width="3"/>')
        parts.append(f'<text x="{lx+32}" y="373" font-size="13">{label}</text>')
    parts.append('</g></svg>')
    return "\n".join(parts) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    parser.add_argument("--out", type=Path)
    args = parser.parse_args()
    output = args.out or args.report.with_suffix(".svg")
    output.write_text(render(json.loads(args.report.read_text())))


if __name__ == "__main__":
    main()
