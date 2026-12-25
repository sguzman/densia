use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut words = input.split_whitespace().map(|s| s.parse::<i32>().unwrap());
    let n = words.next().unwrap();
    let mut slots = [None; 64];
    let mut count = 0;
    for _ in 0..n {
        let op = words.next().unwrap();
        let key = words.next().unwrap() as usize;
        let value = words.next().unwrap();
        match op {
            0 => {
                if slots[key].is_none() { count += 1; }
                slots[key] = Some(value);
            }
            2 => {
                if slots[key].take().is_some() { count -= 1; }
            }
            _ => {}
        }
        if op == 3 {
            println!("1 {count}");
        } else if let Some(v) = slots[key] {
            println!("1 {v}");
        } else {
            println!("0 0");
        }
    }
}
