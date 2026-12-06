n = gets.to_i
a = gets.split.map(&:to_i).each_slice(n).to_a
puts a.each_cons(3).flat_map { |r| r.transpose.each_cons(3).map { |w| w.flatten.sum } }
