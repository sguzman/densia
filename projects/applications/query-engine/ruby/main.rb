words = STDIN.read.split.map!(&:to_i).each
threshold, n = words.next, words.next
weights = Array.new(8, 0)
counts = Array.new(8, 0)
sums = Array.new(8, 0)
n.times do
  kind, group, value = words.next, words.next, words.next
  if kind == 0
    weights[group] = value
  elsif value >= threshold && weights[group] != 0
    counts[group] += 1
    sums[group] += value * weights[group]
  end
end
counts.zip(sums).each { |count, sum| puts "#{count} #{sum}" }
