# Fixed-point causal transformer inference

Evaluate one frozen, single-head, decoder-style block on a sequence of
integer token IDs 0–3. Input is N followed by N token IDs, one integer per
line. Output three integer logits per token in order. N is 0–128.

The model uses two-dimensional token embeddings, periodic position vectors,
query/key/value projections, causal attention, an output projection, a
residual connection, a two-unit ReLU feed-forward layer with a second residual,
and a three-logit readout. The value projection is the identity. The model
has no layer normalization or training.

For token t, add its embedding to position t mod 4. Project this vector to
query and key, and use the vector itself as value. Attend to positions 0
through t inclusive. For each key, compute floor(dot(query, key)/2), clip
to [-4,4], and assign weight 2^(score+4). This is a discrete, base-two
approximation to softmax. Each context component is the floor of the weighted
sum of values divided by total weight. Floor rounds toward negative infinity.

Let h = x + O(context), f = ReLU(F(h) + [0,1]),
z = h + G(f) + [-1,0], and logits = L(z) + [0,1,-1].
Matrices are listed by output row.

| Parameter | Rows |
| --- | --- |
| Token embeddings | [1,0], [0,1], [-1,1], [1,-1] |
| Positions | [0,0], [1,0], [0,1], [-1,0] |
| Q | [1,1], [0,1] |
| K | [1,0], [1,-1] |
| O | [1,1], [-1,1] |
| F | [1,-1], [-1,2] |
| G | [1,0], [1,1] |
| L | [1,0], [0,1], [1,-1] |

Only standard libraries are used. Fixtures cover empty and short sequences,
repeated and alternating tokens, position wraparound, causal prefixes and
deterministic longer inputs. Benchmark the two longer sequences separately.
