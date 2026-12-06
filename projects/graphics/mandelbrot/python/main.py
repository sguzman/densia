n = int(input())
for y in range(n):
 for x in range(n):
  c = complex(3*x/n-2,3*y/n-1.5)
  z,k = 0j,0
  while k<32 and z.real*z.real+z.imag*z.imag<=4: z,k=z*z+c,k+1
  print(k)
