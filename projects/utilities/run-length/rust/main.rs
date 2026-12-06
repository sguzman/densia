use std::io;
fn main() {
    let mut s=String::new(); io::stdin().read_line(&mut s).unwrap();
    let mut a=s.split_whitespace().map(|x|x.parse::<i64>().unwrap());
    let mut v=a.next().unwrap(); let mut n=1;
    for x in a { if x==v { n+=1; } else { println!("{v} {n}"); v=x; n=1; } }
    println!("{v} {n}");
}
