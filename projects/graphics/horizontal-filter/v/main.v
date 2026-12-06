import os

fn main() {
	a := os.get_line().split(' ').map(it.int())
	for i in 0 .. a.len-2 {
		println(a[i]+a[i+1]+a[i+2])
	}
}
