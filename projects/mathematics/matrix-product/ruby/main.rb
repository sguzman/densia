a,b = 2.times.map { gets.split.map(&:to_i) }
puts (0...2).to_a.repeated_permutation(3).sum { |i,j,k| (1+2*i+j)*a[2*i+k]*b[2*k+j] }
