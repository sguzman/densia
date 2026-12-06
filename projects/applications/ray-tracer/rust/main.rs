use std::io::{self, Read};
fn main() {
    let mut s=String::new(); io::stdin().read_to_string(&mut s).unwrap();
    let a:Vec<i32>=s.split_whitespace().map(|x|x.parse().unwrap()).collect();
    let n=a[0]; let spheres=&a[2..];
    for y in 0..n { for x in 0..n {
        let mut best=f64::INFINITY; let mut pixel=0;
        for q in spheres.chunks_exact(5) {
            let d=q[3]*q[3]-(x-q[0]).pow(2)-(y-q[1]).pow(2);
            if d<0 {continue}
            let z=q[2] as f64-(d as f64).sqrt();
            if z<best {best=z; pixel= q[4]*(q[3]*q[3]+d)/(2*q[3]*q[3]);}
        }
        println!("{pixel}");
    }}
}
