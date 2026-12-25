import sys

E = [(1, 0), (0, 1), (-1, 1), (1, -1)]
P = [(0, 0), (1, 0), (0, 1), (-1, 0)]
Q = [(1, 1), (0, 1)]
K = [(1, 0), (1, -1)]
O = [(1, 1), (-1, 1)]
F = [(1, -1), (-1, 2)]
G = [(1, 0), (1, 1)]
L = [(1, 0), (0, 1), (1, -1)]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def project(m, x):
    return [dot(row, x) for row in m]


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def infer(tokens):
    keys, values = [], []
    for t, token in enumerate(tokens):
        x = add(E[token], P[t % 4])
        q = project(Q, x)
        keys.append(project(K, x))
        values.append(x)
        weights = [1 << (max(-4, min(4, dot(q, k) // 2)) + 4)
                   for k in keys]
        context = [sum(w * v[d] for w, v in zip(weights, values)) // sum(weights)
                   for d in range(2)]
        h = add(x, project(O, context))
        f = [max(0, v) for v in add(project(F, h), (0, 1))]
        z = add(add(h, project(G, f)), (-1, 0))
        yield add(project(L, z), (0, 1, -1))


words = iter(map(int, sys.stdin.buffer.read().split()))
n = next(words)
print(" ".join(str(v) for row in infer([next(words) for _ in range(n)]) for v in row))
