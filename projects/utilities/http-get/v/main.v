import net.http
import os

fn main() {
	r := http.get(os.get_line()) or { panic(err) }
	if r.status_code != 200 { panic('HTTP error') }
	println(r.body.len)
}
