import os

struct Expr {
 atom string
 args []Expr
}
struct Value {
 n i64
 param string
 body Expr
 env map[string]int
}
struct Machine {
mut:
 values []Value
}
struct Cursor {
mut:
 pos int
}
fn parse(tokens []string, mut c Cursor) Expr {
 x := tokens[c.pos]
 c.pos += 1
 if x != '(' { return Expr{atom:x} }
 mut a := []Expr{}
 for tokens[c.pos] != ')' { a << parse(tokens, mut c) }
 c.pos += 1
 return Expr{args:a}
}
fn (mut m Machine) put(v Value) int {
 m.values << v
 return m.values.len-1
}
fn (mut m Machine) ev(x Expr, e map[string]int) int {
 if x.args.len == 0 {
  if x.atom in e {return e[x.atom]}
  return m.put(Value{n:x.atom.i64()})
 }
 a:=x.args
 op:=a[0].atom
 match op {
  'if' {
   c:=m.ev(a[1],e)
   return m.ev(a[if m.values[c].n!=0 {2} else {3}],e)
  }
  'let' {
   v:=m.ev(a[2],e)
   mut q:=e.clone()
   q[a[1].atom]=v
   return m.ev(a[3],q)
  }
  'fn' {return m.put(Value{param:a[1].atom,body:a[2],env:e.clone()})}
  'call' {
   f:=m.ev(a[1],e)
   v:=m.ev(a[2],e)
   fun:=m.values[f]
   mut q:=fun.env.clone()
   q[fun.param]=v
   return m.ev(fun.body,q)
  }
  else {
   i:=m.ev(a[1],e)
   j:=m.ev(a[2],e)
   u:=m.values[i].n
   w:=m.values[j].n
   r:=match op {
    '+' {u+w}
    '-' {u-w}
    '*' {u*w}
    '<' {if u<w {i64(1)} else {i64(0)}}
    '=' {if u==w {i64(1)} else {i64(0)}}
    else {panic('unknown operator')}
   }
   return m.put(Value{n:r})
  }
 }
}
fn main(){
 for line in os.get_lines(){
  tokens:=line.replace('(',' ( ').replace(')',' ) ').fields()
  mut c:=Cursor{}
  x:=parse(tokens,mut c)
  mut m:=Machine{}
  i:=m.ev(x,map[string]int{})
  println(m.values[i].n)
 }
}
