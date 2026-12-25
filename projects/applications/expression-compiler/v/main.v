import os

fn main() {
 words := os.get_raw_lines().join(' ').fields()
 x := words[0].i64()
 n := words[1].int()
 mut fragments := [][]i64{}
 for i in 0..n {
  j := n-1-i
  op, arg := words[2+2*j].int(), words[3+2*j].i64()
  match op {
   0 { fragments << [arg] }
   1 { fragments << [i64(-5)] }
   5 {
    mut a := fragments.pop()
    a << -4
    fragments << a
   }
   else {
    mut a := fragments.pop()
    b := fragments.pop()
    a << b
    a << i64(1-op)
    fragments << a
   }
  }
 }
 mut stack := []i64{}
 for ins in fragments[0] {
  if ins >= 0 { stack << ins }
  else if ins == -5 { stack << x }
  else if ins == -4 {
   a := stack.pop()
   stack << -a
  } else {
   b, a := stack.pop(), stack.pop()
   if ins == -1 { stack << a+b }
   else if ins == -2 { stack << a-b }
   else { stack << a*b }
  }
 }
 println(stack[0])
}
