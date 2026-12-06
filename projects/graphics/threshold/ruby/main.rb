puts gets.split.map { |x| x.to_i>=128 ? 255 : 0 }.join(' ')
