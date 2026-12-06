import os

fn main() {
	a := os.get_line().split(' ').map(it.i64())
	mut v := a[0]
	mut n := 1
	for x in a[1..] {
		if x == v { n++ } else { println('${v} ${n}'); v = x; n = 1 }
	}
	println('${v} ${n}')
}
