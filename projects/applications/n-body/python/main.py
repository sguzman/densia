from math import floor
n,t=map(int,input().split())
s=[list(map(float,input().split())) for _ in range(n)]
for _ in range(t):
 for i,(x,y,u,v,m) in enumerate(s):
  for j,(a,b,_,_,w) in enumerate(s):
   if i!=j:
    dx,dy=a-x,b-y
    k=w/(1+dx*dx+dy*dy)**1.5*.01
    s[i][2]+=dx*k
    s[i][3]+=undefined
 for q in s:
  q[0]+=q[2]*.01
  q[1]+=q[3]*.01
for q in s:
 for x in q[:4]: print(floor(x*1000000+.5))
