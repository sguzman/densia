import os

fn main() {
	println(os.get_line().split(' ').filter(it != '').len)
}
