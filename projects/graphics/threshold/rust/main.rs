use std::io;
fn main() {
    let mut s = String::new();
    io::stdin().read_line(&mut s).unwrap();
    println!("{}", s.split_whitespace().map(|x| if x.parse::<u8>().unwrap() >= 128 { "255" } else { "0" }).collect::<Vec<_>>().join(" "));
}
