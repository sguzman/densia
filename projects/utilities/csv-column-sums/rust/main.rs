use std::io::{self, BufRead};
fn main() {
    let mut l=io::stdin().lock().lines(); let n:usize=l.next().unwrap().unwrap().parse().unwrap();
    let mut s=[0i64;3];
    for row in l.take(n) { for (i,x) in row.unwrap().split(',').enumerate() { s[i]+=x.parse::<i64>().unwrap(); } }
    for x in s { println!("{x}"); }
}
