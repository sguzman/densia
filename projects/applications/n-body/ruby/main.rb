n,t=gets.split.map(&:to_i)
s=Array.new(n){gets.split.map(&:to_f)}
t.times do
 s.each_with_index do |q,i|
  s.each_with_index do |r,j|
   next if i==j
   dx,dy=r[0]-q[0],r[1]-q[1]
   k=r[4]/(1+dx*dx+dy*dy)**1.5*0.01
   q[2]+=dx*k
   q[3]+=dy*k
  end
 end
 s.each{|q| q[0]+=q[2]*0.01; q[1]+=q[3]*0.01}
end
s.each{|q| q.take(4).each{|x| puts((x*1e6+0.5).floor)}}
