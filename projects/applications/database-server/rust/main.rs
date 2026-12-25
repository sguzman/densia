use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut words = input.split_whitespace().map(|s| s.parse::<i64>().unwrap());
    let n = words.next().unwrap();
    let mut rows = [None; 64];
    let mut snapshot: Option<[Option<i64>; 64]> = None;
    let mut out = String::new();
    for _ in 0..n {
        let op = words.next().unwrap();
        let key = words.next().unwrap() as usize;
        let value = words.next().unwrap();
        let (mut status, mut result) = (0, 0);
        match op {
            0 => if rows[key].is_some() { status = 2 } else { rows[key] = Some(value) },
            1 => if rows[key].is_none() { status = 1 } else { rows[key] = Some(value) },
            2 => if rows[key].take().is_none() { status = 1 },
            3 => if let Some(v) = rows[key] { result = v } else { status = 1 },
            4 | 5 => {
                for (k, v) in rows.iter().enumerate() {
                    if k >= key && k as i64 <= value {
                        if let Some(v) = v { result += if op == 4 { 1 } else { *v }; }
                    }
                }
            }
            6 => if snapshot.is_some() { status = 3 } else { snapshot = Some(rows) },
            7 | 8 => if let Some(saved) = snapshot.take() {
                if op == 8 { rows = saved; }
            } else { status = 3 },
            _ => unreachable!(),
        }
        out.push_str(&format!("{status} {result}\n"));
    }
    print!("{out}");
}
