import sys

words = iter(map(int, sys.stdin.buffer.read().split()))
threshold, n = next(words), next(words)
weights = {}
counts, sums = [0] * 8, [0] * 8
for _ in range(n):
    kind, group, value = next(words), next(words), next(words)
    if kind == 0:
        weights[group] = value
    elif value >= threshold and group in weights:
        counts[group] += 1
        sums[group] += value * weights[group]
print(" ".join(str(x) for pair in zip(counts, sums) for x in pair))
