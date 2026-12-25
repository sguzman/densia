import sys


def edge(ax, ay, bx, by, px, py):
    return (bx - ax) * (py - 2 * ay) - (by - ay) * (px - 2 * ax)


words = iter(map(int, sys.stdin.read().split()))
w, h, n = next(words), next(words), next(words)
depth = [65536] * (w * h)
pixels = [0] * (w * h)
for _ in range(n):
    ax, ay, bx, by, cx, cy, z, color = (next(words) for _ in range(8))
    area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
    if not area:
        continue
    for y in range(h):
        for x in range(w):
            i = y * w + x
            if z >= depth[i]:
                continue
            e = (edge(ax, ay, bx, by, 2*x+1, 2*y+1),
                 edge(bx, by, cx, cy, 2*x+1, 2*y+1),
                 edge(cx, cy, ax, ay, 2*x+1, 2*y+1))
            if (area > 0 and min(e) >= 0) or (area < 0 and max(e) <= 0):
                depth[i], pixels[i] = z, color
print(*pixels)
