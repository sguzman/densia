import os

fn main() {
	a := os.get_line().split(' ').map(it.i64())
	mut sum := i64(0)
	mut squares := i64(0)
	for x in a {
		sum += x
		squares += x*x
	}
	println(i64(a.len)*squares-sum*sum)
}
