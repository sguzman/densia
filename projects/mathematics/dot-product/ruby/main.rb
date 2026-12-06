a, b = 2.times.map { gets.split.map(&:to_i) }
puts a.zip(b).sum { |x, y| x*y }
