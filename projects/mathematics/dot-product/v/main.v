import os

fn main() {
	a := os.get_line().split(' ').map(it.i64())
	b := os.get_line().split(' ').map(it.i64())
	mut sum := i64(0)
	for i, x in a {
		sum += x * b[i]
	}
	println(sum)
}
