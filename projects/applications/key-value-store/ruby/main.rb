words = STDIN.read.split.map!(&:to_i).each
slots = {}
words.next.times do
  op, key, value = words.next, words.next, words.next
  slots[key] = value if op == 0
  slots.delete(key) if op == 2
  if op == 3
    puts "1 #{slots.size}"
  elsif slots.key?(key)
    puts "1 #{slots[key]}"
  else
    puts "0 0"
  end
end
