n = gets.to_i
puts (2..n).count { |x| (2..Integer.sqrt(x)).none? { |d| x%d == 0 } }
