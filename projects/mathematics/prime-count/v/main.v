import os

fn main() {
	n := os.get_line().int()
	mut count := 0
	for x in 2 .. n+1 {
		mut prime := true
		for d := 2; d*d <= x; d++ {
			if x%d == 0 {
				prime = false
				break
			}
		}
		if prime { count++ }
	}
	println(count)
}
