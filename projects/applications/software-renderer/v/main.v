import os

fn edge(ax int, ay int, bx int, by int, px int, py int) int {
 return (bx-ax)*(py-2*ay) - (by-ay)*(px-2*ax)
}
fn main() {
 words := os.get_raw_lines().join(' ').fields()
 w, h, n := words[0].int(), words[1].int(), words[2].int()
 mut depth := []int{len:w*h, init:65536}
 mut pixels := []int{len:w*h}
 for t in 0..n {
  k := 3 + 8*t
  ax, ay := words[k].int(), words[k+1].int()
  bx, by := words[k+2].int(), words[k+3].int()
  cx, cy := words[k+4].int(), words[k+5].int()
  z, color := words[k+6].int(), words[k+7].int()
  area := (bx-ax)*(cy-ay) - (by-ay)*(cx-ax)
  if area == 0 { continue }
  for y in 0..h {
   for x in 0..w {
    i := y*w+x
    if z >= depth[i] { continue }
    px, py := 2*x+1, 2*y+1
    a := edge(ax,ay,bx,by,px,py)
    b := edge(bx,by,cx,cy,px,py)
    c := edge(cx,cy,ax,ay,px,py)
    if (area > 0 && a >= 0 && b >= 0 && c >= 0) ||
       (area < 0 && a <= 0 && b <= 0 && c <= 0) {
     depth[i], pixels[i] = z, color
    }
   }
  }
 }
 println(pixels.map(it.str()).join(' '))
}
