a = gets.split.map(&:to_i)
puts a.size*a.sum { |x| x*x } - a.sum**2
