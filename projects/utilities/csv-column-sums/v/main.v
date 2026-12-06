import os

fn main() {
	n := os.get_line().int()
	mut s := [i64(0),0,0]
	for _ in 0 .. n {
		for i,x in os.get_line().split(',') { s[i] += x.i64() }
	}
	for x in s { println(x) }
}
