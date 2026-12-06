import os

fn main() {
	n := os.get_line().int()
	mut sum := i64(0)
	for x in 0 .. n {
		sum += i64(x) * x
	}
	println(sum)
}
