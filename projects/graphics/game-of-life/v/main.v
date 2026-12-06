import os

fn main() {
	n := os.get_line().int()
	a := os.get_line().split(' ').map(it.int())
	for y in 1 .. n-1 {
		for x in 1 .. n-1 {
			mut s := 0
			for j in y-1 .. y+2 {
				for k in x-1 .. x+2 { s += a[j*n+k] }
			}
			println(if s == 3 || (s == 4 && a[y*n+x] == 1) { 1 } else { 0 })
		}
	}
}
