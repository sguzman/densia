import os

fn floor_div(a i64, b i64) i64 {
 return if a < 0 { -((-a + b - 1) / b) } else { a / b }
}
fn main() {
 words := os.get_raw_lines().join(' ').fields()
 n := words[0].int()
 mut seed := words[1].i64()
 gain := words[2].i64()
 feedback := words[3].i64()
 mut filtered := i64(0)
 mut samples := []string{cap:n}
 for _ in 0..n {
  seed = 48271 * seed % 2147483647
  noise := seed % 511 - 255
  filtered = floor_div(feedback * filtered + (4 - feedback) * noise, 4)
  samples << floor_div(filtered * gain, 256).str()
 }
 println(samples.join(' '))
}
