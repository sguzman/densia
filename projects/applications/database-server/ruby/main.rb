words = STDIN.read.split.map!(&:to_i).each
n = words.next
rows = {}
snapshot = nil
n.times do
  op, key, value = words.next, words.next, words.next
  status = result = 0
  case op
  when 0
    if rows.key?(key)
      status = 2
    else
      rows[key] = value
    end
  when 1
    if rows.key?(key)
      rows[key] = value
    else
      status = 1
    end
  when 2
    if rows.key?(key)
      rows.delete(key)
    else
      status = 1
    end
  when 3
    if rows.key?(key)
      result = rows[key]
    else
      status = 1
    end
  when 4, 5
    values = rows.select { |k, _| k >= key && k <= value }.values
    result = op == 4 ? values.length : values.sum
  when 6
    if snapshot
      status = 3
    else
      snapshot = rows.dup
    end
  when 7, 8
    if snapshot
      rows = snapshot if op == 8
      snapshot = nil
    else
      status = 3
    end
  end
  puts "#{status} #{result}"
end
