# Exact variance numerator

Read a nonempty vector of signed integers (absolute value at most 1000, length at most 10000), separated by one ASCII space on a single stdin line. Print n*sum(x*x)-sum(x)^2, the exact numerator of population variance when divided by n^2. No floating rounding or external dependencies. Includes constant, singleton, signed and two larger deterministic fixtures. Benchmarks include parsing and startup. Standard-library primitives permitted.
