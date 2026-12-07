# Split a parenthesized expression into its immediate child token arrays.
Tokens ← ♭ regex "[^\\s()]+|[()]"
Change ← - ⊃(≍")" °□)(≍"(" °□)
Depth ← \+ ≡Change
Inner ← ↘1 ↘¯1
# Start a new child whenever the preceding token depth is zero.
Groups ← -1 \+ =0 ↘¯1 ⊂0 Depth
Children ← ⊕□ ⊃Groups∘
≡(&p ⧻ °□) Children Inner Tokens &sc
