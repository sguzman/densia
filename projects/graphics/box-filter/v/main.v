import os

fn main() {
	n := os.get_line().int()
	a := os.get_line().split(' ').map(it.int())
	for y in 0 .. n-2 {
		for x in 0 .. n-2 {
			mut s := 0
			for j in 0 .. 3 {
				for k in 0 .. 3 { s += a[(y+j)*n+x+k] }
			}
			println(s)
		}
	}
}
