fn main() {
	mut sum := i64(0)
	for x in 0 .. 10000 {
		sum += i64(x) * x
	}
	println(sum)
}
