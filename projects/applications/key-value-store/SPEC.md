# Bounded key-value store

Maintain a map from integer keys 0 through 63 to signed integer values from
-1000000 through 1000000. Initially every key is absent.

Input begins with the number of operations N on its own line. Each operation
then occupies three lines containing the opcode, key, and value respectively.
Unused fields are zero. Inputs are valid.

| Opcode | Operation | Result |
|---|---|---|
| 0 | SET key value, replacing any previous value | 1 value |
| 1 | GET key | 1 value if present, otherwise 0 0 |
| 2 | DELETE key, including absent keys | 0 0 |
| 3 | COUNT | 1 number-of-present-keys |

Print the two result integers for each operation in input order, separated by
whitespace. Zero and negative values are valid stored values. Larger fixtures
exercise replacement, deletion and repeated lookup. Only standard libraries
are used.
