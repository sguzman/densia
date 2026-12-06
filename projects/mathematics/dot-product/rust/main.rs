use std::io;
fn main() {
    let mut a = String::new();
    let mut b = String::new();
    io::stdin().read_line(&mut a).unwrap();
    io::stdin().read_line(&mut b).unwrap();
    let parse = |s: &str| s.split_whitespace().map(|x| x.parse::<i64>().unwrap()).collect::<Vec<_>>();
    println!("{}", parse(&a).iter().zip(parse(&b)).map(|(x,y)| x*y).sum::<i64>());
}
