import os

fn main() {
	println(os.get_line().split(' ').map(if it.int() >= 128 { '255' } else { '0' }).join(' '))
}
