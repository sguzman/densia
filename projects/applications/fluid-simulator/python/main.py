import sys

v = iter(map(int, sys.stdin.read().split()))
w, h, ticks = next(v), next(v), next(v)
g = [next(v) for _ in range(w * h)]
for _ in range(ticks):
    for parity in range(2):
        for y in range(parity, h, 2):
            for x in range(w):
                a, b = y*w+x, ((y+1) % h)*w+x
                if g[a] < 0 or g[b] < 0:
                    continue
                flow = min(g[a], 255-g[b])
                g[a] -= flow
                g[b] += flow
    for parity in range(2):
        for y in range(h):
            for x in range(parity, w, 2):
                a, b = y*w+x, y*w+(x+1) % w
                if g[a] < 0 or g[b] < 0:
                    continue
                total = g[a]+g[b]
                g[a], g[b] = total//2, (total+1)//2
print(*g)
