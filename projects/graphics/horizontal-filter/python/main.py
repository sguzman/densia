a = list(map(int,input().split()))
print(*(sum(a[i:i+3]) for i in range(len(a)-2)))
