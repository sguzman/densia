# Transactional database session

Implement a deterministic single-client database service over standard input
and output. The lab measures the session engine, including protocol parsing and
output. Network transport, persistence and concurrent clients are outside this
experiment.

A table contains at most one signed integer value per integer key 0–63.
Values are in −1,000,000 through 1,000,000. Initially the table is empty.
Input begins with N, followed by N triples of opcode, key and value, each
integer on its own line. Inputs are valid. Range bounds are inclusive and a
reversed range is empty. Unused fields are zero.

| Opcode | Operation | Result on success |
| --- | --- | --- |
| 0 | Insert key, value if absent | 0 |
| 1 | Update an existing key | 0 |
| 2 | Delete an existing key | 0 |
| 3 | Read key | Stored value |
| 4 | Count keys from key through value | Count |
| 5 | Sum values over the inclusive key range | Sum |
| 6 | Begin a transaction | 0 |
| 7 | Commit a transaction | 0 |
| 8 | Roll back a transaction | 0 |

Output a status and result pair for every operation. Status 0 means success,
1 means missing key, 2 means duplicate key, and 3 means invalid transaction
state. Errors return result 0 and leave the table unchanged. Transactions
support one snapshot at a time. Reads observe the current transaction's writes.
Commit retains them, and rollback restores the snapshot. Nested begin and
commit or rollback without an active transaction return status 3.

Use standard libraries only. Implement each language independently. The
fixtures cover empty sessions, missing keys, duplicates, signed values,
inclusive and reversed ranges, commit, rollback, invalid transaction states,
and deterministic larger sessions.
