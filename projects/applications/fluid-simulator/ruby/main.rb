words = STDIN.read.split.map!(&:to_i).each
w, h, ticks = words.next, words.next, words.next
grid = Array.new(w*h) { words.next }
ticks.times do
  2.times do |parity|
    parity.step(h-1, 2) do |y|
      w.times do |x|
        a, b = y*w+x, ((y+1) % h)*w+x
        next if grid[a] < 0 || grid[b] < 0
        flow = [grid[a], 255-grid[b]].min
        grid[a] -= flow
        grid[b] += flow
      end
    end
  end
  2.times do |parity|
    h.times do |y|
      parity.step(w-1, 2) do |x|
        a, b = y*w+x, y*w+(x+1) % w
        next if grid[a] < 0 || grid[b] < 0
        total = grid[a]+grid[b]
        grid[a], grid[b] = total.div(2), (total+1).div(2)
      end
    end
  end
end
puts grid.join(" ")
