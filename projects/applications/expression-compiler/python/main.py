import sys

v = iter(map(int, sys.stdin.read().split()))
x, n = next(v), next(v)
nodes = [(next(v), next(v)) for _ in range(n)]
fragments = []
for op, arg in reversed(nodes):
    if op == 0:
        fragments.append([arg])
    elif op == 1:
        fragments.append([-5])
    elif op == 5:
        fragments.append(fragments.pop() + [-4])
    else:
        left, right = fragments.pop(), fragments.pop()
        fragments.append(left + right + [-op + 1])
code = fragments.pop()
stack = []
for ins in code:
    if ins >= 0:
        stack.append(ins)
    elif ins == -5:
        stack.append(x)
    elif ins == -4:
        stack[-1] = -stack[-1]
    else:
        b, a = stack.pop(), stack.pop()
        stack.append(a+b if ins == -1 else a-b if ins == -2 else a*b)
print(stack[0])
