a = list(map(int, input().split()))
print(len(a)*sum(x*x for x in a)-sum(a)**2)
