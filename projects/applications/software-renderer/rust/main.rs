use std::io::{self, Read};

fn edge(ax: i64, ay: i64, bx: i64, by: i64, px: i64, py: i64) -> i64 {
    (bx - ax) * (py - 2 * ay) - (by - ay) * (px - 2 * ax)
}
fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut v = input.split_whitespace().map(|s| s.parse::<i64>().unwrap());
    let (w, h, n) = (v.next().unwrap() as usize, v.next().unwrap() as usize, v.next().unwrap());
    let mut depth = vec![65536; w*h];
    let mut pixels = vec![0; w*h];
    for _ in 0..n {
        let [ax, ay, bx, by, cx, cy, z, color] = std::array::from_fn(|_| v.next().unwrap());
        let area = (bx-ax)*(cy-ay) - (by-ay)*(cx-ax);
        if area == 0 { continue; }
        for y in 0..h {
            for x in 0..w {
                let i = y*w+x;
                if z >= depth[i] { continue; }
                let (px, py) = (2*x as i64+1, 2*y as i64+1);
                let e = [edge(ax,ay,bx,by,px,py), edge(bx,by,cx,cy,px,py), edge(cx,cy,ax,ay,px,py)];
                if e.iter().all(|&q| q*area.signum() >= 0) {
                    depth[i] = z;
                    pixels[i] = color;
                }
            }
        }
    }
    println!("{}", pixels.iter().map(|v| v.to_string()).collect::<Vec<_>>().join(" "));
}
