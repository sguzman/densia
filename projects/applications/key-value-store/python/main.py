import sys

words = iter(map(int, sys.stdin.read().split()))
slots = {}
for _ in range(next(words)):
    op, key, value = next(words), next(words), next(words)
    if op == 0:
        slots[key] = value
    elif op == 2:
        slots.pop(key, None)
    if op == 3:
        print(1, len(slots))
    elif key in slots:
        print(1, slots[key])
    else:
        print(0, 0)
