use std::io;
fn main() {
    let mut s = String::new();
    io::stdin().read_line(&mut s).unwrap();
    let x: i64 = s.trim().parse().unwrap();
    s.clear();
    io::stdin().read_line(&mut s).unwrap();
    println!("{}", s.split_whitespace().map(|c| c.parse::<i64>().unwrap()).fold(0, |a,c| a*x+c));
}
