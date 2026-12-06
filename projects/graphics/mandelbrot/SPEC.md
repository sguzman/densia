# Mandelbrot escape-count raster

Read n (a positive power of two, <=64 in fixtures). For each pixel (x,y) in row-major order, let c=(3x/n-2)+i(3y/n-1.5), z=0, k=0. While k<32 and squared magnitude of z <=4, update z=z*z+c and increment k. Output all n*n counts separated by whitespace. Fixed-iteration prefix-mask implementations are allowed; once a point escapes subsequent iterations cannot increase its count. Exact pixel comparison for five fixtures, timing 32 and 64. Floating-point boundary sensitivity and textual I/O are limitations. No external dependencies.
