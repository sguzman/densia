n = gets.to_i
n.times do |y|
 n.times do |x|
  c=Complex(3.0*x/n-2,3.0*y/n-1.5); z=0; k=0
  while k<32 && z.abs2<=4
   z=z*z+c; k+=1
  end
  puts k
 end
end
