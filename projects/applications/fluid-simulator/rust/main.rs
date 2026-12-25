use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut v = input.split_whitespace().map(|s| s.parse::<i32>().unwrap());
    let (w, h, n) = (v.next().unwrap() as usize, v.next().unwrap() as usize, v.next().unwrap());
    let mut g: Vec<i32> = (0..w*h).map(|_| v.next().unwrap()).collect();
    for _ in 0..n {
        for parity in 0..2 {
            for y in (parity..h).step_by(2) {
                for x in 0..w {
                    let (a, b) = (y*w+x, ((y+1)%h)*w+x);
                    if g[a] < 0 || g[b] < 0 { continue; }
                    let flow = g[a].min(255-g[b]);
                    g[a] -= flow;
                    g[b] += flow;
                }
            }
        }
        for parity in 0..2 {
            for y in 0..h {
                for x in (parity..w).step_by(2) {
                    let (a, b) = (y*w+x, y*w+(x+1)%w);
                    if g[a] < 0 || g[b] < 0 { continue; }
                    let total = g[a]+g[b];
                    g[a] = total/2;
                    g[b] = (total+1)/2;
                }
            }
        }
    }
    println!("{}", g.iter().map(|v| v.to_string()).collect::<Vec<_>>().join(" "));
}
