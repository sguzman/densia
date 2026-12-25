v = STDIN.read.split.map!(&:to_i).each
x, n = v.next, v.next
nodes = Array.new(n) { [v.next, v.next] }
fragments = []
nodes.reverse_each do |op, arg|
  case op
  when 0 then fragments << [arg]
  when 1 then fragments << [-5]
  when 5 then fragments << fragments.pop + [-4]
  else
    left, right = fragments.pop, fragments.pop
    fragments << left + right + [1-op]
  end
end
stack = []
fragments.pop.each do |ins|
  case ins
  when 0.. then stack << ins
  when -5 then stack << x
  when -4 then stack << -stack.pop
  else
    b, a = stack.pop, stack.pop
    stack << (ins == -1 ? a+b : ins == -2 ? a-b : a*b)
  end
end
puts stack.first
