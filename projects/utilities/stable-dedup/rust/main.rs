use std::{io,collections::HashSet};
fn main() {
    let mut s=String::new(); io::stdin().read_line(&mut s).unwrap();
    let mut seen=HashSet::new();
    for x in s.split_whitespace().map(|x|x.parse::<i64>().unwrap()) { if seen.insert(x) { println!("{x}"); } }
}
