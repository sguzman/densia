E = [[1, 0], [0, 1], [-1, 1], [1, -1]]
P = [[0, 0], [1, 0], [0, 1], [-1, 0]]
Q = [[1, 1], [0, 1]]
K = [[1, 0], [1, -1]]
O = [[1, 1], [-1, 1]]
F = [[1, -1], [-1, 2]]
G = [[1, 0], [1, 1]]
L = [[1, 0], [0, 1], [1, -1]]

def dot(a, b)
  a[0] * b[0] + a[1] * b[1]
end
def project(m, x)
  m.map { |row| dot(row, x) }
end
def add(a, b)
  a.zip(b).map { |x, y| x + y }
end

words = STDIN.read.split.map!(&:to_i).each
n = words.next
keys, values = [], []
n.times do |t|
  x = add(E[words.next], P[t % 4])
  q = project(Q, x)
  keys << project(K, x)
  values << x
  weights = keys.map { |k| 1 << ((dot(q, k).div(2).clamp(-4, 4)) + 4) }
  total = weights.sum
  context = 2.times.map { |d| weights.each_index.sum { |i| weights[i] * values[i][d] }.div(total) }
  h = add(x, project(O, context))
  f = add(project(F, h), [0, 1]).map { |v| [0, v].max }
  z = add(add(h, project(G, f)), [-1, 0])
  puts add(project(L, z), [0, 1, -1]).join(' ')
end
