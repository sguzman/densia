# Prefix expression compiler and stack VM

Compile one prefix expression into postfix stack bytecode, then execute it.
Input starts with the integer value of x and the node count N. Each node
then occupies two lines, opcode followed by argument. Nodes are in prefix
order. Opcode 0 is a literal and its argument is the nonnegative value.
Opcode 1 is x. Opcodes 2, 3 and 4 are binary addition, subtraction and
multiplication followed by their left and right expressions. Opcode 5 is
unary negation followed by its expression. Unused arguments are zero.

The compiler emits literal values directly, -5 for loading x, and -1, -2,
-3 and -4 for add, subtract, multiply and negate. The VM pops the right
operand before the left operand for binary operations. Print the single
resulting integer.

Inputs are valid trees with at most 1000 nodes and depth at most 64. Literal
values are 0–1000, x is -1000–1000, and all intermediate results have
absolute value below 2^45. The benchmark includes compilation and execution.
