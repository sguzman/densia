import os

fn main() {
 v := os.get_raw_lines().join(' ').fields().map(it.int())
 w, h, n := v[0], v[1], v[2]
 mut p, mut hp, mut e, mut eh := v[3], v[4], v[5], v[6]
 mut g := v[7..7+w*h].clone()
 mut gold := 0
 mut turns := 0
 offset := [0,-w,1,w,-1]
 for i in 0..n {
  if hp == 0 { break }
  cmd := v[7+w*h+i]
  target := p + offset[cmd]
  if cmd != 0 && g[target] != -1 {
   if eh > 0 && target == e {
    eh = if eh > 2 { eh-2 } else { 0 }
    if eh == 0 { gold++ }
   } else {
    p = target
    if g[p] == 1 {
     hp = if hp+3 > 10 { 10 } else { hp+3 }
     g[p] = 0
    } else if g[p] == 2 { gold += 5; g[p] = 0 }
   }
  }
  if eh > 0 {
   dx, dy := p%w-e%w, p/w-e/w
   if (if dx < 0 { -dx } else { dx }) + (if dy < 0 { -dy } else { dy }) == 1 {
    hp--
   } else {
    sx := if dx > 0 { 1 } else if dx < 0 { -1 } else { 0 }
    sy := if dy > 0 { 1 } else if dy < 0 { -1 } else { 0 }
    if dx != 0 && g[e+sx] != -1 { e += sx }
    else if dy != 0 && g[e+w*sy] != -1 { e += w*sy }
   }
  }
  turns++
 }
 mut out := [turns,hp,gold,p,e,eh]
 out << g
 println(out.map(it.str()).join(' '))
}
