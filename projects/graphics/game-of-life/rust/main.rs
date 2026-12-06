use std::io::{self, Read};
fn main() {
    let mut s=String::new(); io::stdin().read_to_string(&mut s).unwrap();
    let mut t=s.split_whitespace(); let n:usize=t.next().unwrap().parse().unwrap();
    let a:Vec<u32>=t.map(|x|x.parse().unwrap()).collect();
    for y in 1..n-1 { for x in 1..n-1 {
        let s:u32=(y-1..=y+1).map(|j|a[j*n+x-1..j*n+x+2].iter().sum::<u32>()).sum();
        println!("{}", (s==3 || s==4 && a[y*n+x]==1) as u8);
    }}
}
