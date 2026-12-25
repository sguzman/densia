def edge(ax, ay, bx, by, px, py)
  (bx - ax) * (py - 2 * ay) - (by - ay) * (px - 2 * ax)
end

words = STDIN.read.split.map!(&:to_i).each
w, h, n = words.next, words.next, words.next
depth = Array.new(w * h, 65536)
pixels = Array.new(w * h, 0)
n.times do
  ax, ay, bx, by, cx, cy, z, color = Array.new(8) { words.next }
  area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
  next if area.zero?
  h.times do |y|
    w.times do |x|
      i = y * w + x
      next if z >= depth[i]
      e = [edge(ax, ay, bx, by, 2*x+1, 2*y+1),
           edge(bx, by, cx, cy, 2*x+1, 2*y+1),
           edge(cx, cy, ax, ay, 2*x+1, 2*y+1)]
      if (area > 0 && e.min >= 0) || (area < 0 && e.max <= 0)
        depth[i], pixels[i] = z, color
      end
    end
  end
end
puts pixels.join(" ")
