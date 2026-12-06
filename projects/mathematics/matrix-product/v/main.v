import os

fn main() {
	a := os.get_line().split(' ').map(it.i64())
	b := os.get_line().split(' ').map(it.i64())
	mut total := i64(0)
	for i in 0 .. 2 {
		for j in 0 .. 2 {
			for k in 0 .. 2 {
				total += (1+2*i+j)*a[2*i+k]*b[2*k+j]
			}
		}
	}
	println(total)
}
