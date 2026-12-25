import sys

words = iter(map(int, sys.stdin.buffer.read().split()))
n = next(words)
rows = {}
snapshot = None
out = []
for _ in range(n):
    op, key, value = next(words), next(words), next(words)
    status, result = 0, 0
    if op == 0:
        if key in rows:
            status = 2
        else:
            rows[key] = value
    elif op == 1:
        if key not in rows:
            status = 1
        else:
            rows[key] = value
    elif op == 2:
        if key not in rows:
            status = 1
        else:
            del rows[key]
    elif op == 3:
        if key not in rows:
            status = 1
        else:
            result = rows[key]
    elif op in (4, 5):
        selected = [v for k, v in rows.items() if key <= k <= value]
        result = len(selected) if op == 4 else sum(selected)
    elif op == 6:
        if snapshot is not None:
            status = 3
        else:
            snapshot = rows.copy()
    elif op in (7, 8):
        if snapshot is None:
            status = 3
        else:
            if op == 8:
                rows = snapshot
            snapshot = None
    out.extend((str(status), str(result)))
print(" ".join(out))
