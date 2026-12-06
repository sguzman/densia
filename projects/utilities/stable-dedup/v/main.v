import os

fn main() {
	mut seen := map[i64]bool{}
	for x in os.get_line().split(' ').map(it.i64()) {
		if x !in seen { seen[x] = true; println(x) }
	}
}
