import sys

v = iter(map(int, sys.stdin.read().split()))
w, h, n, p, hp, e, eh = (next(v) for _ in range(7))
g = [next(v) for _ in range(w*h)]
commands = [next(v) for _ in range(n)]
gold = turns = 0
offset = [0, -w, 1, w, -1]
for cmd in commands:
    if hp == 0:
        break
    target = p + offset[cmd]
    if cmd and g[target] != -1:
        if eh and target == e:
            eh = max(0, eh-2)
            if not eh:
                gold += 1
        else:
            p = target
            if g[p] == 1:
                hp = min(10, hp+3)
                g[p] = 0
            elif g[p] == 2:
                gold += 5
                g[p] = 0
    if eh:
        dx, dy = p % w - e % w, p//w - e//w
        if abs(dx)+abs(dy) == 1:
            hp = max(0, hp-1)
        else:
            if dx and g[e+(1 if dx > 0 else -1)] != -1:
                e += 1 if dx > 0 else -1
            elif dy and g[e+w*(1 if dy > 0 else -1)] != -1:
                e += w*(1 if dy > 0 else -1)
    turns += 1
print(turns, hp, gold, p, e, eh, *g)
