use std::io::{self,Read};
fn main(){
 let mut b=String::new();io::stdin().read_to_string(&mut b).unwrap();
 let mut a=b.split_whitespace();
 let n:usize=a.next().unwrap().parse().unwrap();
 let t:usize=a.next().unwrap().parse().unwrap();
 let mut s:Vec<[f64;5]>=(0..n).map(|_|std::array::from_fn(|_|a.next().unwrap().parse().unwrap())).collect();
 for _ in 0..t{
  for i in 0..n{for j in 0..n{
   if i==j{continue}
   let dx=s[j][0]-s[i][0];let dy=s[j][1]-s[i][1];
   let k=s[j][4]/(1.+dx*dx+dy*dy).powf(1.5)*0.01;
   s[i][2]+=dx*k;s[i][3]+=dy*k;
  }}
  for q in &mut s{q[0]+=q[2]*0.01;q[1]+=q[3]*0.01;}
 }
 for q in s{for x in &q[..4]{println!("{}",(x*1e6+0.5).floor() as i64);}}
}
