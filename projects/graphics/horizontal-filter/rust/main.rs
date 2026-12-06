use std::io;
fn main() {
    let mut s = String::new();
    io::stdin().read_line(&mut s).unwrap();
    let a: Vec<u32> = s.split_whitespace().map(|x| x.parse().unwrap()).collect();
    for w in a.windows(3) { println!("{}", w.iter().sum::<u32>()); }
}
