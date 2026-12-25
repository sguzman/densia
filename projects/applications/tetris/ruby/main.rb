SHAPES = {
  "I" => [[0,0],[1,0],[2,0],[3,0]],
  "O" => [[0,0],[1,0],[0,1],[1,1]],
  "T" => [[0,0],[1,0],[2,0],[1,1]],
  "S" => [[1,0],[2,0],[0,1],[1,1]],
  "Z" => [[0,0],[1,0],[1,1],[2,1]],
  "J" => [[0,0],[0,1],[1,1],[2,1]],
  "L" => [[2,0],[0,1],[1,1],[2,1]]
}
def fits(board, cells, x, y)
  cells.all? do |a,b|
    u, v = x+a, y+b
    u.between?(0,9) && v.between?(0,19) && (board[v] & (1 << u)).zero?
  end
end
words = STDIN.read.split
n = words.shift.to_i
board = Array.new(20,0)
locked = cleared = top = 0
n.times do
  cells = SHAPES.fetch(words.shift)
  commands = words.shift
  x, y = 3, 0
  unless fits(board,cells,x,y)
    top = 1
    break
  end
  commands.each_char do |c|
    if c == "C"
      h = cells.map(&:last).max + 1
      rotated = cells.map { |a,b| [h-1-b,a] }
      cells = rotated if fits(board,rotated,x,y)
    elsif c == "L" || c == "R"
      nx = x + (c == "L" ? -1 : 1)
      x = nx if fits(board,cells,nx,y)
    end
  end
  y += 1 while fits(board,cells,x,y+1)
  cells.each { |a,b| board[y+b] |= 1 << (x+a) }
  locked += 1
  remaining = board.reject { |r| r == 1023 }
  count = 20 - remaining.length
  cleared += count
  board = Array.new(count,0) + remaining
end
puts [locked,cleared,top,*board].join(" ")
