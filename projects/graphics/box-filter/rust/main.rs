use std::io::{self, Read};
fn main() {
    let mut s = String::new(); io::stdin().read_to_string(&mut s).unwrap();
    let mut t = s.split_whitespace(); let n: usize = t.next().unwrap().parse().unwrap();
    let a: Vec<u32> = t.map(|x| x.parse().unwrap()).collect();
    for y in 0..n-2 { for x in 0..n-2 {
        println!("{}", (0..3).map(|j| a[(y+j)*n+x..(y+j)*n+x+3].iter().sum::<u32>()).sum::<u32>());
    }}
}
