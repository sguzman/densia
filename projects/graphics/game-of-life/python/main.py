n=int(input())
a=list(map(int,input().split()))
for y in range(1,n-1):
 for x in range(1,n-1):
  s=sum(sum(a[j*n+x-1:j*n+x+2]) for j in range(y-1,y+2))
  print(int(s==3 or s==4 and a[y*n+x]))
