import os
import math

fn main() {
	h := os.get_line().split(' ').map(it.int())
	n := h[0]
	mut s := [][]int{}
	for _ in 0 .. h[1] { s << os.get_line().split(' ').map(it.int()) }
	for y in 0 .. n {
		for x in 0 .. n {
			mut best := 1e30
			mut pixel := 0
			for q in s {
				dx := x-q[0]
				dy := y-q[1]
				rr := q[3]*q[3]
				d := rr-dx*dx-dy*dy
				if d < 0 { continue }
				z := f64(q[2])-math.sqrt(f64(d))
				if z < best { best = z; pixel = q[4]*(rr+d)/(2*rr) }
			}
			println(pixel)
		}
	}
}
