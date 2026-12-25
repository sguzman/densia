# Software triangle renderer

Render a grayscale framebuffer using integer triangle coverage and a depth
buffer. The input header contains width, height and triangle count, each on a
separate line. Dimensions are 1–128 and the count is 0–10000. Each triangle
then contains eight integers on separate lines in this order

`ax ay bx by cx cy depth color`

Vertex coordinates are in −256 through 256, depth in 0–65535 and color in
0–255. The framebuffer starts at color zero and depth 65536.

Sample each pixel at its center. For an edge from a to b and a sample p, use
`(bx-ax)*(py-ay) - (by-ay)*(px-ax)`. Double coordinates and use odd integer
sample coordinates to avoid fractions. A nondegenerate triangle covers the
sample when all three edge values have the sign of its signed area or are zero.
Both triangles may cover a shared edge. A covered pixel is replaced only when
the triangle depth is strictly smaller than its stored depth. Equal depths
retain the earlier triangle. Degenerate triangles cover nothing.

Print all colors in row-major order, separated by whitespace. Triangles have
constant depth and color. The benchmark includes parsing and output.
