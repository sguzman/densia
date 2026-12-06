# Horizontal three-tap raster filter

Read a single row of at least three unsigned 8-bit grayscale pixels. Apply a valid convolution with kernel [1,1,1], no padding or normalization. Output the n-2 exact integer sums in order (range 0..765), separated by whitespace. This isolates the sliding-window operation without rounding or boundary policy. Six fixtures include an impulse, constant, ramp, minimum size, and two timed sizes. This is a one-dimensional filter, not a general 2D convolution. No third-party dependencies.
