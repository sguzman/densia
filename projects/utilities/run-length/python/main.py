from itertools import groupby
for x,g in groupby(map(int,input().split())): print(x,len(list(g)))
