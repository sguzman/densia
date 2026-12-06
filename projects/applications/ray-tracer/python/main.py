from math import sqrt
n,m=map(int,input().split())
s=[tuple(map(int,input().split())) for _ in range(m)]
for y in range(n):
 for x in range(n):
  best,p=float('inf'),0
  for a,b,z,r,c in s:
   d=r*r-(x-a)**2-(y-b)**2
   if d>=0 and z-sqrt(d)<best: best,p=z-sqrt(d),c*(r*r+d)//(2*r*r)
  print(p)
