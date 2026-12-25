# Filtered hash join and grouped aggregation

Execute a deterministic inner join between a build table and a stream of
fact rows. Build rows map a group ID to a positive integer weight. Fact rows
contain a group ID and signed value. Filter facts by value >= threshold,
join on group ID, and aggregate each group into its row count and sum of
value * weight.

Input starts with threshold and record count N, one integer per line. Each
record has kind, group and value on separate lines. Kind 0 builds a mapping
and kind 1 probes it. All build records precede all probe records. Build
keys are unique. Groups range from 0 through 7, weights from 1 through 9,
and fact values and threshold from -1000 through 1000. N is at most 4096.
Unmatched and filtered facts do not contribute.

Output eight count/sum pairs in ascending group order, including zeros for
groups without matches. Duplicate facts count independently. Use only
standard libraries. Implementations may choose their own join data structure.

Fixtures cover empty inputs, missing build/probe rows, unmatched keys,
filter boundaries, negative values, duplicates, ordering and deterministic
larger inputs. Two larger inputs are benchmarked.
