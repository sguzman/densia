import os

fn main() {
 words := os.get_raw_lines().join(' ').fields()
 n := words[0].int()
 mut slots := map[int]int{}
 for i in 0..n {
  op := words[1+3*i].int()
  key := words[2+3*i].int()
  value := words[3+3*i].int()
  if op == 0 { slots[key] = value }
  if op == 2 { slots.delete(key) }
  if op == 3 {
   println('1 ${slots.len}')
  } else if key in slots {
   println('1 ${slots[key]}')
  } else {
   println('0 0')
  }
 }
}
