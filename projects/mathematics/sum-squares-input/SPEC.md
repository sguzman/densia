# Variable-input sum of squares

Read one integer n (0 through 200000) from stdin. Enumerate integers in [0,n), square and sum, and print the exact integer result. Do not use the closed-form formula in implementations; the fixture oracle uses it. Upper bound keeps all results within exact binary64 integer range. Six fixtures include zero and three timed sizes. End-to-end timing includes startup; Rust may optimize the enumeration, which is permitted and must be noted. No external dependencies.
