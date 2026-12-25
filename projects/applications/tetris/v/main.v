import os

struct Cell {
 x int
 y int
}
fn shape(p string) []Cell {
 return match p {
  'I' { [Cell{x: 0, y: 0}, Cell{x: 1, y: 0}, Cell{x: 2, y: 0}, Cell{x: 3, y: 0}] }
  'O' { [Cell{x: 0, y: 0}, Cell{x: 1, y: 0}, Cell{x: 0, y: 1}, Cell{x: 1, y: 1}] }
  'T' { [Cell{x: 0, y: 0}, Cell{x: 1, y: 0}, Cell{x: 2, y: 0}, Cell{x: 1, y: 1}] }
  'S' { [Cell{x: 1, y: 0}, Cell{x: 2, y: 0}, Cell{x: 0, y: 1}, Cell{x: 1, y: 1}] }
  'Z' { [Cell{x: 0, y: 0}, Cell{x: 1, y: 0}, Cell{x: 1, y: 1}, Cell{x: 2, y: 1}] }
  'J' { [Cell{x: 0, y: 0}, Cell{x: 0, y: 1}, Cell{x: 1, y: 1}, Cell{x: 2, y: 1}] }
  'L' { [Cell{x: 2, y: 0}, Cell{x: 0, y: 1}, Cell{x: 1, y: 1}, Cell{x: 2, y: 1}] }
  else { panic('invalid piece') }
 }
}
fn fits(board []int, cells []Cell, x int, y int) bool {
 for p in cells {
  u, v := x+p.x, y+p.y
  if u < 0 || u >= 10 || v < 0 || v >= 20 { return false }
  if board[v] & (1 << u) != 0 { return false }
 }
 return true
}
fn main() {
 words := os.get_raw_lines().join(' ').fields()
 n := words[0].int()
 mut board := []int{len:20}
 mut locked := 0
 mut cleared := 0
 mut top := 0
 for i in 0..n {
  mut cells := shape(words[1+2*i])
  commands := words[2+2*i]
  mut x := 3
  mut y := 0
  if !fits(board,cells,x,y) {
   top=1
   break
  }
  for c in commands {
   if c == `C` {
    mut h := 0
    for p in cells { if p.y+1 > h { h=p.y+1 } }
    rotated := cells.map(Cell{x: h-1-it.y, y: it.x})
    if fits(board,rotated,x,y) { cells=rotated.clone() }
   } else if c == `L` || c == `R` {
    nx := x + if c == `L` { -1 } else { 1 }
    if fits(board,cells,nx,y) { x=nx }
   }
  }
  for fits(board,cells,x,y+1) { y++ }
  for p in cells { board[y+p.y] |= 1 << (x+p.x) }
  locked++
  mut remaining := []int{}
  for row in board { if row != 1023 { remaining << row } else { cleared++ } }
  board = []int{len:20-remaining.len}
  board << remaining
 }
 mut result := [locked,cleared,top]
 result << board
 println(result.map(it.str()).join(' '))
}
