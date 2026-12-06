puts gets.split.map(&:to_i).each_cons(3).map(&:sum)
