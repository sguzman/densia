import os

fn main() {
	n := os.get_line().int()
	for y in 0 .. n {
		for x in 0 .. n {
			a := 3.0*f64(x)/n-2.0
			b := 3.0*f64(y)/n-1.5
			mut r := 0.0
			mut i := 0.0
			mut k := 0
			for k < 32 && r*r+i*i <= 4.0 {
				r,i = r*r-i*i+a,2.0*r*i+b
				k++
			}
			println(k)
		}
	}
}
