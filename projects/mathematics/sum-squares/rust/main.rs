fn main() {
    println!("{}", (0_u64..10_000).map(|n| n * n).sum::<u64>());
}
