use std::io::{self, Read};

fn layer<const I: usize, const O: usize>(
    x: [i64; I], weights: [[i64; I]; O], bias: [i64; O],
) -> [i64; O] {
    std::array::from_fn(|i| {
        let sum: i64 = weights[i].iter().zip(x).map(|(a, b)| a * b).sum();
        sum.div_euclid(16) + bias[i]
    })
}

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut words = input.split_whitespace().map(|s| s.parse::<i64>().unwrap());
    let n = words.next().unwrap();
    for _ in 0..n {
        let x = std::array::from_fn(|_| words.next().unwrap());
        let hidden = layer(x, [[8, -4, 12, 0], [-8, 16, 4, -12], [0, 8, -16, 4]], [2, -3, 1])
            .map(|v| v.max(0));
        let [a, b] = layer(hidden, [[12, -8, 4], [-4, 8, 16]], [1, -2]);
        println!("{a} {b}");
    }
}
