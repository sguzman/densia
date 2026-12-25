import sys


def constant(v):
    return [v] + [0] * 8


def multiply(a, b):
    c = [0] * 9
    for i, x in enumerate(a):
        for j in range(9 - i):
            c[i + j] += x * b[j]
    return c


def evaluate(a, x):
    v = 0
    for c in reversed(a):
        v = v * x + c
    return v


words = iter(map(int, sys.stdin.read().split()))
stack = []
for _ in range(next(words)):
    op, arg = next(words), next(words)
    if op == 0:
        stack.append(constant(arg))
    elif op == 1:
        stack.append([0, 1] + [0] * 7)
    elif op in (2, 3, 4):
        b, a = stack.pop(), stack.pop()
        if op == 2:
            stack.append([x + y for x, y in zip(a, b)])
        elif op == 3:
            stack.append([x - y for x, y in zip(a, b)])
        else:
            stack.append(multiply(a, b))
    elif op == 5:
        a = stack.pop()
        stack.append([i * a[i] for i in range(1, 9)] + [0])
    else:
        stack.append(constant(evaluate(stack.pop(), arg)))
print(*stack[0])
