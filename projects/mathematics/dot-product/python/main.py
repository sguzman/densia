a, b = (map(int, input().split()) for _ in range(2))
print(sum(x*y for x, y in zip(a, b)))
