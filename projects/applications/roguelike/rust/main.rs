use std::io::{self, Read};

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut v = input.split_whitespace().map(|s| s.parse::<i32>().unwrap());
    let (w,h,n) = (v.next().unwrap(),v.next().unwrap(),v.next().unwrap());
    let (mut p,mut hp,mut e,mut eh) = (v.next().unwrap(),v.next().unwrap(),v.next().unwrap(),v.next().unwrap());
    let mut g: Vec<i32> = (0..w*h).map(|_| v.next().unwrap()).collect();
    let commands: Vec<i32> = (0..n).map(|_| v.next().unwrap()).collect();
    let (mut gold,mut turns) = (0,0);
    let offset = [0,-w,1,w,-1];
    for cmd in commands {
        if hp == 0 { break; }
        let target = p+offset[cmd as usize];
        if cmd != 0 && g[target as usize] != -1 {
            if eh > 0 && target == e {
                eh = (eh-2).max(0);
                if eh == 0 { gold += 1; }
            } else {
                p = target;
                match g[p as usize] {
                    1 => { hp = (hp+3).min(10); g[p as usize] = 0; }
                    2 => { gold += 5; g[p as usize] = 0; }
                    _ => {}
                }
            }
        }
        if eh > 0 {
            let (dx,dy) = (p%w-e%w,p/w-e/w);
            if dx.abs()+dy.abs() == 1 { hp = (hp-1).max(0); }
            else if dx != 0 && g[(e+dx.signum()) as usize] != -1 { e += dx.signum(); }
            else if dy != 0 && g[(e+w*dy.signum()) as usize] != -1 { e += w*dy.signum(); }
        }
        turns += 1;
    }
    print!("{turns} {hp} {gold} {p} {e} {eh}");
    for tile in g { print!(" {tile}"); }
    println!();
}
