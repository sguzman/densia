# Deterministic Tetris simulation

Read an integer N followed by N pairs of a piece letter and a command string.
Pieces are I, O, T, S, Z, J and L. A dash denotes no commands. Commands are
L (move left), R (move right) and C (rotate clockwise). Inputs are valid.

The board is 10 columns by 20 rows, initially empty. Coordinates start at
the top left, with x increasing rightward and y downward. Initial piece cells
are listed by rows, using # for occupied cells and . for empty cells.

| Piece | Rows |
|---|---|
| I | #### |
| O | ## / ## |
| T | ### / .#. |
| S | .## / ##. |
| Z | ##. / .## |
| J | #.. / ### |
| L | ..# / ### |

Each piece spawns with its bounding box at (3, 0). If it overlaps the board
or crosses a boundary, stop immediately and set top-out to 1. Apply commands
in order. A clockwise rotation uses (x, y) -> (height - 1 - y, x), keeping
the bounding box origin fixed. Ignore moves and rotations that do not fit.
There are no wall kicks. Then hard-drop the piece until the next downward
step would collide or cross the floor. Lock it, remove all full rows
simultaneously, and insert the same number of empty rows at the top.
Continue with the next piece. There is no randomness, timing, hold or scoring
system beyond the cleared-row count.

Output 23 whitespace-separated integers in this order: pieces locked, total
rows cleared, top-out (0 or 1), then the 20 board row bitmasks from top to
bottom. Bit x represents column x. Preserve the board at top-out. Compare
the entire state. Larger scripted inputs exercise repeated placement and
clearing. Use only standard libraries.
