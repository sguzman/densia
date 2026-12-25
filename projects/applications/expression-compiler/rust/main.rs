use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut v = input.split_whitespace().map(|s| s.parse::<i64>().unwrap());
    let (x, n) = (v.next().unwrap(), v.next().unwrap() as usize);
    let nodes: Vec<_> = (0..n).map(|_| (v.next().unwrap(), v.next().unwrap())).collect();
    let mut fragments: Vec<Vec<i64>> = Vec::new();
    for (op, arg) in nodes.into_iter().rev() {
        match op {
            0 => fragments.push(vec![arg]),
            1 => fragments.push(vec![-5]),
            5 => { let mut a = fragments.pop().unwrap(); a.push(-4); fragments.push(a); }
            _ => {
                let mut left = fragments.pop().unwrap();
                left.extend(fragments.pop().unwrap());
                left.push(1-op);
                fragments.push(left);
            }
        }
    }
    let mut stack = Vec::new();
    for ins in fragments.pop().unwrap() {
        match ins {
            0.. => stack.push(ins),
            -5 => stack.push(x),
            -4 => { let a = stack.pop().unwrap(); stack.push(-a); }
            _ => {
                let b = stack.pop().unwrap();
                let a = stack.pop().unwrap();
                stack.push(match ins { -1 => a+b, -2 => a-b, _ => a*b });
            }
        }
    }
    println!("{}", stack[0]);
}
