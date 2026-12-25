W1 = [[8, -4, 12, 0], [-8, 16, 4, -12], [0, 8, -16, 4]]
W2 = [[12, -8, 4], [-4, 8, 16]]

def layer(x, weights, bias)
  weights.each_with_index.map do |row, i|
    row.zip(x).sum { |a, b| a * b }.div(16) + bias[i]
  end
end

words = STDIN.read.split.map!(&:to_i).each
words.next.times do
  x = Array.new(4) { words.next }
  hidden = layer(x, W1, [2, -3, 1]).map { |v| [0, v].max }
  puts layer(hidden, W2, [1, -2]).join(" ")
end
