use std::io;
fn main() {
    let mut s=String::new(); io::stdin().read_line(&mut s).unwrap();
    let n: usize=s.trim().parse().unwrap();
    for y in 0..n { for x in 0..n {
        let (a,b)=(3.0*x as f64/n as f64-2.0, 3.0*y as f64/n as f64-1.5);
        let (mut r,mut i,mut count)=(0.0,0.0,0);
        while count<32 && r*r+i*i<=4.0 { (r,i)=(r*r-i*i+a,2.0*r*i+b); count+=1; }
        println!("{count}");
    }}
}
