v = STDIN.read.split.map!(&:to_i).each
w, h, n, p, hp, e, eh = Array.new(7) { v.next }
g = Array.new(w*h) { v.next }
commands = Array.new(n) { v.next }
gold = turns = 0
offset = [0, -w, 1, w, -1]
commands.each do |cmd|
  break if hp == 0
  target = p + offset[cmd]
  if cmd != 0 && g[target] != -1
    if eh > 0 && target == e
      eh = [0, eh-2].max
      gold += 1 if eh == 0
    else
      p = target
      if g[p] == 1
        hp = [10, hp+3].min
        g[p] = 0
      elsif g[p] == 2
        gold += 5
        g[p] = 0
      end
    end
  end
  if eh > 0
    dx, dy = p%w-e%w, p/w-e/w
    if dx.abs+dy.abs == 1
      hp = [0, hp-1].max
    else
      sx, sy = dx <=> 0, dy <=> 0
      if dx != 0 && g[e+sx] != -1
        e += sx
      elsif dy != 0 && g[e+w*sy] != -1
        e += w*sy
      end
    end
  end
  turns += 1
end
puts [turns, hp, gold, p, e, eh, *g].join(" ")
