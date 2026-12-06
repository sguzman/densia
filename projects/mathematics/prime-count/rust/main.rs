use std::io;
fn main() {
    let mut s = String::new();
    io::stdin().read_line(&mut s).unwrap();
    let n: u64 = s.trim().parse().unwrap();
    println!("{}", (2..=n).filter(|&x| (2..).take_while(|d| d*d <= x).all(|d| x%d != 0)).count());
}
