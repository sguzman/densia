n = int(input())
a = list(map(int,input().split()))
print(*(sum(sum(a[(y+j)*n+x:(y+j)*n+x+3]) for j in range(3)) for y in range(n-2) for x in range(n-2)))
