n=gets.to_i
a=gets.split.map(&:to_i).each_slice(n).to_a
puts a.each_cons(3).flat_map { |r| r.transpose.each_cons(3).map { |w| s=w.flatten.sum; s==3 || s==4 && w[1][1]==1 ? 1 : 0 } }
