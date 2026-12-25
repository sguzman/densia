use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut words = input.split_whitespace().map(|s| s.parse::<i64>().unwrap());
    let threshold = words.next().unwrap();
    let n = words.next().unwrap();
    let mut weights = [0; 8];
    let mut counts = [0; 8];
    let mut sums = [0i64; 8];
    for _ in 0..n {
        let kind = words.next().unwrap();
        let group = words.next().unwrap() as usize;
        let value = words.next().unwrap();
        if kind == 0 {
            weights[group] = value;
        } else if value >= threshold && weights[group] != 0 {
            counts[group] += 1;
            sums[group] += value * weights[group];
        }
    }
    for i in 0..8 { println!("{} {}", counts[i], sums[i]); }
}
