use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut words = input.split_whitespace().map(|s| s.parse::<i64>().unwrap());
    let n = words.next().unwrap();
    let mut seed = words.next().unwrap();
    let gain = words.next().unwrap();
    let feedback = words.next().unwrap();
    let mut filtered = 0i64;
    let mut samples = Vec::with_capacity(n as usize);
    for _ in 0..n {
        seed = 48271 * seed % 2147483647;
        let noise = seed % 511 - 255;
        filtered = (feedback * filtered + (4 - feedback) * noise).div_euclid(4);
        samples.push((filtered * gain).div_euclid(256).to_string());
    }
    println!("{}", samples.join(" "));
}
