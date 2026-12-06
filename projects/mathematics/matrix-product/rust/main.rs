use std::io::{self, Read};
fn main() {
    let mut s = String::new();
    io::stdin().read_to_string(&mut s).unwrap();
    let v: Vec<i64> = s.split_whitespace().map(|x| x.parse().unwrap()).collect();
    let mut total = 0;
    for i in 0..2 { for j in 0..2 { for k in 0..2 {
        total += v[2*i+k]*v[4+2*k+j]*(1+2*i+j) as i64;
    }}}
    println!("{total}");
}
