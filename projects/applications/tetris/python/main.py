import sys

SHAPES = {
    "I": [(0, 0), (1, 0), (2, 0), (3, 0)],
    "O": [(0, 0), (1, 0), (0, 1), (1, 1)],
    "T": [(0, 0), (1, 0), (2, 0), (1, 1)],
    "S": [(1, 0), (2, 0), (0, 1), (1, 1)],
    "Z": [(0, 0), (1, 0), (1, 1), (2, 1)],
    "J": [(0, 0), (0, 1), (1, 1), (2, 1)],
    "L": [(2, 0), (0, 1), (1, 1), (2, 1)],
}


def simulate(pieces):
    board = [0] * 20
    locked = cleared = top = 0

    def fits(cells, x, y):
        return all(0 <= x + a < 10 and 0 <= y + b < 20
                   and not (board[y + b] & (1 << (x + a)))
                   for a, b in cells)

    for kind, commands in pieces:
        cells = SHAPES[kind]
        x, y = 3, 0
        if not fits(cells, x, y):
            top = 1
            break
        for command in commands:
            if command == "C":
                height = 1 + max(b for _, b in cells)
                rotated = [(height - 1 - b, a) for a, b in cells]
                if fits(rotated, x, y):
                    cells = rotated
            elif command in "LR":
                nx = x + (-1 if command == "L" else 1)
                if fits(cells, nx, y):
                    x = nx
        while fits(cells, x, y + 1):
            y += 1
        for a, b in cells:
            board[y + b] |= 1 << (x + a)
        locked += 1
        remaining = [row for row in board if row != 1023]
        count = 20 - len(remaining)
        cleared += count
        board = [0] * count + remaining
    return [locked, cleared, top, *board]


tokens = iter(sys.stdin.read().split())
n = int(next(tokens))
pieces = [(next(tokens), next(tokens)) for _ in range(n)]
print(*simulate(pieces))
