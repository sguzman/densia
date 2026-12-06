n=int(input())
print(*map(sum,zip(*(map(int,input().split(',')) for _ in range(n)))))
