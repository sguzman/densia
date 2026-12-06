import re,sys
def parse(t):
 x=t.pop(0)
 if x!='(': return int(x) if re.fullmatch(r'-?\d+',x) else x
 a=[]
 while t[0]!=')': a.append(parse(t))
 t.pop(0)
 return a
def ev(x,e):
 if isinstance(x,int): return x
 if isinstance(x,str): return e[x]
 op,*a=x
 if op=='if': return ev(a[1] if ev(a[0],e) else a[2],e)
 if op=='let': return ev(a[2],e|{a[0]:ev(a[1],e)})
 if op=='fn': return lambda v:ev(a[1],e|{a[0]:v})
 if op=='call': return ev(a[0],e)(ev(a[1],e))
 u,v=[ev(y,e) for y in a]
 return {'+':lambda:u+v,'-':lambda:u-v,'*':lambda:u*v,'<':lambda:int(u<v),'=':lambda:int(u==v)}[op]()
for line in sys.stdin:
 print(ev(parse(re.findall(r'[^\s()]+|[()]',line)),{}))
