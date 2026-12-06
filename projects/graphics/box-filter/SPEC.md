# 2D box filter

Read square raster width n >= 3, then n*n unsigned 8-bit pixels in row-major order on the second line. Apply a valid 3×3 all-ones convolution without normalization or padding. Output (n-2)^2 exact sums in row-major order, separated by whitespace. Asymmetric fixture detects transposed output. Benchmark 32×32 and 128×128. Separable and direct implementations permitted; not algorithm-controlled. No third-party dependencies.
