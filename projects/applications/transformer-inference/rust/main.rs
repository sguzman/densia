use std::io::{self, Read};

type Vec2 = [i64; 2];
const E: [Vec2; 4] = [[1, 0], [0, 1], [-1, 1], [1, -1]];
const P: [Vec2; 4] = [[0, 0], [1, 0], [0, 1], [-1, 0]];
const Q: [Vec2; 2] = [[1, 1], [0, 1]];
const K: [Vec2; 2] = [[1, 0], [1, -1]];
const O: [Vec2; 2] = [[1, 1], [-1, 1]];
const F: [Vec2; 2] = [[1, -1], [-1, 2]];
const G: [Vec2; 2] = [[1, 0], [1, 1]];
const L: [Vec2; 3] = [[1, 0], [0, 1], [1, -1]];

fn dot(a: Vec2, b: Vec2) -> i64 { a[0] * b[0] + a[1] * b[1] }
fn project<const N: usize>(m: [Vec2; N], x: Vec2) -> [i64; N] {
    m.map(|row| dot(row, x))
}
fn add(a: Vec2, b: Vec2) -> Vec2 { [a[0] + b[0], a[1] + b[1]] }

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut words = input.split_whitespace().map(|s| s.parse::<usize>().unwrap());
    let n = words.next().unwrap();
    let (mut keys, mut values) = (Vec::new(), Vec::new());
    let mut output = String::new();
    for t in 0..n {
        let x = add(E[words.next().unwrap()], P[t % 4]);
        let q = project(Q, x);
        keys.push(project(K, x));
        values.push(x);
        let weights: Vec<i64> = keys.iter().map(|&k| {
            1 << (dot(q, k).div_euclid(2).clamp(-4, 4) + 4)
        }).collect();
        let total: i64 = weights.iter().sum();
        let mut context = [0; 2];
        for (d, c) in context.iter_mut().enumerate() {
            let sum: i64 = weights.iter().zip(&values).map(|(w, v)| w * v[d]).sum();
            *c = sum.div_euclid(total);
        }
        let h = add(x, project(O, context));
        let f = add(project(F, h), [0, 1]).map(|v| v.max(0));
        let z = add(add(h, project(G, f)), [-1, 0]);
        let l = project(L, z);
        output.push_str(&format!("{} {} {}\n", l[0], l[1] + 1, l[2] - 1));
    }
    print!("{output}");
}
