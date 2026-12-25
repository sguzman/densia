def constant(v)
  [v] + Array.new(8, 0)
end

def multiply(a, b)
  c = Array.new(9, 0)
  9.times do |i|
    (9 - i).times { |j| c[i + j] += a[i] * b[j] }
  end
  c
end

def evaluate(a, x)
  a.reverse_each.reduce(0) { |v, c| v * x + c }
end

words = STDIN.read.split.map!(&:to_i).each
stack = []
words.next.times do
  op, arg = words.next, words.next
  case op
  when 0 then stack << constant(arg)
  when 1 then stack << [0, 1] + Array.new(7, 0)
  when 2, 3, 4
    b, a = stack.pop, stack.pop
    stack << case op
             when 2 then a.zip(b).map { |x, y| x + y }
             when 3 then a.zip(b).map { |x, y| x - y }
             when 4 then multiply(a, b)
             end
  when 5
    a = stack.pop
    stack << (1..8).map { |i| i * a[i] } + [0]
  when 6 then stack << constant(evaluate(stack.pop, arg))
  end
end
puts stack.first.join(" ")
