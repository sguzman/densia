import sys

W1 = [[8, -4, 12, 0], [-8, 16, 4, -12], [0, 8, -16, 4]]
W2 = [[12, -8, 4], [-4, 8, 16]]


def layer(x, weights, bias):
    return [sum(a * b for a, b in zip(row, x)) // 16 + c
            for row, c in zip(weights, bias)]


words = iter(map(int, sys.stdin.read().split()))
for _ in range(next(words)):
    x = [next(words) for _ in range(4)]
    hidden = [max(0, v) for v in layer(x, W1, [2, -3, 1])]
    print(*layer(hidden, W2, [1, -2]))
