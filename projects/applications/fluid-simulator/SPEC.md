# Conservative cellular fluid simulator

The rectangular grid has even width W and height H, each 2–64. Its outer
border consists of walls. Each cell is either a wall (-1) or water mass
0–255. Input starts with W, H and tick count N (0–10000), each on its own
line, followed by H × W cells in row-major order, one integer per line.

Each tick performs four passes in order:

1. Vertical pairs starting at rows 0, 2, 4, ...
2. Vertical pairs starting at rows 1, 3, 5, ... with wraparound.
3. Horizontal pairs starting at columns 0, 2, 4, ...
4. Horizontal pairs starting at columns 1, 3, 5, ... with wraparound.

The border walls make wraparound inert. A pair containing a wall is unchanged.
For a vertical pair, transfer min(top, 255 − bottom) from top to bottom.
For a horizontal pair, replace left with floor((left + right) / 2) and right
with ceil((left + right) / 2). Pairs within a pass are disjoint.

Print the final grid in row-major order as whitespace-separated integers.
Water mass is conserved and walls remain fixed. This is an integer cellular
model, not a continuous Navier–Stokes solver.
