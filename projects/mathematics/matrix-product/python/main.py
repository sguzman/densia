a,b = [list(map(int,input().split())) for _ in range(2)]
print(sum((1+2*i+j)*a[2*i+k]*b[2*k+j] for i in range(2) for j in range(2) for k in range(2)))
