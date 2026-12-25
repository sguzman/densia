# Fixed-point neural network inference

Evaluate a fixed 4–3–2 feed-forward network on N input vectors. Each input has
four signed integers in the range -1024 to 1024. Input begins with N
(0–100000), followed by four integers per example. Put each integer on its own
line. Print two integer outputs per example in input order.

The fixed-point scale is 16. For each neuron compute
floor(dot(weights, input) / 16) + bias. Apply ReLU to the three hidden
neurons, then evaluate the two output neurons without an activation.

| Layer | Weight rows | Bias |
|---|---|---|
| Hidden | [8,-4,12,0], [-8,16,4,-12], [0,8,-16,4] | [2,-3,1] |
| Output | [12,-8,4], [-4,8,16] | [1,-2] |

Floor rounds toward negative infinity. This benchmark measures inference with
fixed weights, including input parsing and output. It does not train the model.
