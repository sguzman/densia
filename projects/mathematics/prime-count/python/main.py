from math import isqrt
n = int(input())
print(sum(all(x%d for d in range(2,isqrt(x)+1)) for x in range(2,n+1)))
