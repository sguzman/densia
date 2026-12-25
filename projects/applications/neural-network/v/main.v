import os

fn floor_div(a int, b int) int {
 return if a < 0 { -((-a + b - 1) / b) } else { a / b }
}
fn layer(x []int, weights [][]int, bias []int) []int {
 mut out := []int{cap:weights.len}
 for i, row in weights {
  mut sum := 0
  for j, w in row { sum += w * x[j] }
  out << floor_div(sum, 16) + bias[i]
 }
 return out
}
fn main() {
 words := os.get_raw_lines().join(' ').fields()
 n := words[0].int()
 w1 := [[8,-4,12,0],[-8,16,4,-12],[0,8,-16,4]]
 w2 := [[12,-8,4],[-4,8,16]]
 for i in 0..n {
  mut x := []int{cap:4}
  for j in 0..4 { x << words[1+4*i+j].int() }
  hidden := layer(x,w1,[2,-3,1]).map(if it < 0 { 0 } else { it })
  out := layer(hidden,w2,[1,-2])
  println('${out[0]} ${out[1]}')
 }
}
