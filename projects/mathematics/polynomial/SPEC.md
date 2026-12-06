# Integer polynomial evaluation

Read signed integer x on the first line and one or more signed coefficients on the second line in descending degree order, separated by one ASCII space. Output the exact polynomial value. Use Horner evaluation or an equivalent exact algorithm; fixtures keep intermediate Horner values and final values within signed 53-bit integer range. Six fixtures include singleton, zero, signed, and two long polynomials evaluated at +/-1. Benchmarks include parsing and startup. No external dependencies.
