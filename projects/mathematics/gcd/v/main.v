import os

fn main() {
	mut a := os.get_line().int()
	mut b := os.get_line().int()
	for b != 0 {
		a, b = b, a % b
	}
	println(a)
}
