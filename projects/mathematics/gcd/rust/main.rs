use std::io::{self, Read};
fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut nums = input.split_whitespace().map(|s| s.parse::<u64>().unwrap());
    let (mut a, mut b) = (nums.next().unwrap(), nums.next().unwrap());
    while b != 0 { (a, b) = (b, a % b); }
    println!("{a}");
}
