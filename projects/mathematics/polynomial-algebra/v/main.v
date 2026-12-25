import os

fn constant(v i64) []i64 {
 mut p := []i64{len:9}
 p[0] = v
 return p
}
fn multiply(a []i64, b []i64) []i64 {
 mut c := []i64{len:9}
 for i in 0..9 {
  for j in 0..9-i { c[i+j] += a[i]*b[j] }
 }
 return c
}
fn evaluate(a []i64, x i64) i64 {
 mut v := i64(0)
 for i in 0..9 { v = v*x + a[8-i] }
 return v
}
fn main() {
 words := os.get_raw_lines().join(' ').fields()
 n := words[0].int()
 mut stack := [][]i64{}
 for i in 0..n {
  op := words[1+2*i].int()
  arg := words[2+2*i].i64()
  match op {
   0 { stack << constant(arg) }
   1 { mut x := constant(0); x[1] = 1; stack << x }
   2, 3, 4 {
    b := stack.pop()
    a := stack.pop()
    mut c := []i64{len:9}
    if op == 4 { c = multiply(a,b) } else {
     for j in 0..9 {
      if op == 2 { c[j] = a[j]+b[j] } else { c[j] = a[j]-b[j] }
     }
    }
    stack << c
   }
   5 {
    a := stack.pop()
    mut d := []i64{len:9}
    for j in 0..8 { d[j] = i64(j+1)*a[j+1] }
    stack << d
   }
   6 { a := stack.pop(); stack << constant(evaluate(a,arg)) }
   else { panic('invalid opcode') }
  }
 }
 println(stack[0].map(it.str()).join(' '))
}
