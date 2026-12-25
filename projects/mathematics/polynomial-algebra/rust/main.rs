use std::io::{self, Read};
type Poly = [i64; 9];

fn constant(v: i64) -> Poly {
    let mut p = [0; 9];
    p[0] = v;
    p
}
fn multiply(a: Poly, b: Poly) -> Poly {
    let mut c = [0; 9];
    for i in 0..9 {
        for j in 0..9-i { c[i+j] += a[i] * b[j]; }
    }
    c
}
fn evaluate(a: Poly, x: i64) -> i64 {
    a.into_iter().rev().fold(0, |v, c| v * x + c)
}
fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut w = input.split_whitespace().map(|s| s.parse::<i64>().unwrap());
    let n = w.next().unwrap();
    let mut stack: Vec<Poly> = Vec::new();
    for _ in 0..n {
        let (op, arg) = (w.next().unwrap(), w.next().unwrap());
        match op {
            0 => stack.push(constant(arg)),
            1 => { let mut x = [0; 9]; x[1] = 1; stack.push(x); }
            2..=4 => {
                let b = stack.pop().unwrap();
                let a = stack.pop().unwrap();
                stack.push(match op {
                    2 => std::array::from_fn(|i| a[i] + b[i]),
                    3 => std::array::from_fn(|i| a[i] - b[i]),
                    _ => multiply(a, b),
                });
            }
            5 => {
                let a = stack.pop().unwrap();
                stack.push(std::array::from_fn(|i| if i < 8 { (i+1) as i64 * a[i+1] } else { 0 }));
            }
            6 => { let a = stack.pop().unwrap(); stack.push(constant(evaluate(a, arg))); }
            _ => unreachable!(),
        }
    }
    println!("{}", stack[0].map(|v| v.to_string()).join(" "));
}
