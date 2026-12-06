import os

fn main() {
	x := os.get_line().i64()
	mut a := i64(0)
	for c in os.get_line().split(' ') {
		a = a*x+c.i64()
	}
	println(a)
}
