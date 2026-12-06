import os
import math

fn main(){
 h:=os.get_line().split(' ').map(it.int())
 n:=h[0]
 mut s:=[][]f64{}
 for _ in 0..n {s<<os.get_line().split(' ').map(it.f64())}
 for _ in 0..h[1] {
  for i in 0..n {
   for j in 0..n {
    if i==j {continue}
    dx:=s[j][0]-s[i][0]
    dy:=s[j][1]-s[i][1]
    k:=s[j][4]/math.pow(1+dx*dx+dy*dy,1.5)*0.01
    s[i][2]+=dx*k
    s[i][3]+=dy*k
   }
  }
  for i in 0..n {
   s[i][0]+=s[i][2]*0.01
   s[i][1]+=s[i][3]*0.01
  }
 }
 for q in s {for x in q[..4] {println(i64(math.floor(x*1e6+0.5)))}}
}
