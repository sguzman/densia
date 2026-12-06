gets.split.map(&:to_i).chunk(&:itself).each { |x,g| puts "#{x} #{g.size}" }
