use std::io;
fn main() {
    let mut line = String::new();
    io::stdin().read_line(&mut line).unwrap();
    let a: Vec<i64> = line.split_whitespace().map(|x| x.parse().unwrap()).collect();
    let s: i64 = a.iter().sum();
    println!("{}", a.len() as i64 * a.iter().map(|x| x*x).sum::<i64>() - s*s);
}
