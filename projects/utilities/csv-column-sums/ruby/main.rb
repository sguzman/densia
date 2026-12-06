puts Array.new(gets.to_i) { gets.split(',').map(&:to_i) }.transpose.map(&:sum)
