import os

fn main() {
 words := os.get_raw_lines().join(' ').fields()
 w, h, ticks := words[0].int(), words[1].int(), words[2].int()
 mut g := []int{len:w*h}
 for i in 0..w*h { g[i] = words[3+i].int() }
 for _ in 0..ticks {
  for parity in 0..2 {
   for y := parity; y < h; y += 2 {
    for x in 0..w {
     a, b := y*w+x, ((y+1)%h)*w+x
     if g[a] < 0 || g[b] < 0 { continue }
     flow := if g[a] < 255-g[b] { g[a] } else { 255-g[b] }
     g[a] -= flow
     g[b] += flow
    }
   }
  }
  for parity in 0..2 {
   for y in 0..h {
    for x := parity; x < w; x += 2 {
     a, b := y*w+x, y*w+(x+1)%w
     if g[a] < 0 || g[b] < 0 { continue }
     total := g[a]+g[b]
     g[a], g[b] = total/2, (total+1)/2
    }
   }
  }
 }
 println(g.map(it.str()).join(' '))
}
