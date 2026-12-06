x = gets.to_i
puts gets.split.map(&:to_i).reduce(0) { |a,c| a*x+c }
