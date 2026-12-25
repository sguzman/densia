# Bounded polynomial algebra

Evaluate a postfix program over univariate integer polynomials. Coefficients
are ordered from degree 0 through degree 8. The stack starts empty and must
contain exactly one polynomial at the end.

Input starts with the instruction count N, followed by two lines per
instruction: opcode and argument. Unused arguments are zero.

| Opcode | Operation |
|---|---|
| 0 | Push the constant argument |
| 1 | Push x |
| 2 | Pop b then a, push a + b |
| 3 | Pop b then a, push a - b |
| 4 | Pop b then a, push a × b |
| 5 | Replace the top polynomial by its derivative |
| 6 | Replace the top polynomial by its value at the argument, as a constant |

Print nine integer coefficients in ascending degree order. Programs are valid,
all intermediate polynomial degrees are at most eight, evaluation arguments
are in -8 through 8, and every intermediate integer calculation has absolute
value below 2^45. This bound permits exact arithmetic in all six toolchains.
