# Causal fixed-point attention with a power-of-two score table.
Pair ← |2.1 [⊓□□]
A ← |1.1 °□ first
B ← |1.1 °□ pick 1
Emb ← [[1 0] [0 1] [¯1 1] [1 ¯1]]
Pos ← [[0 0] [1 0] [0 1] [¯1 0]]
Pow ← [1 2 4 8 16 32 64 128 256]
Mat ← |2.1 /+ × ⍉
Embed ← |1.1 ⊡ ⊃A Emb
Position ← |1.1 ⊡ ⊃(◿4 ⧻ B) Pos
X ← |1.1 + ⊃Embed Position
Q ← |1.1 Mat [[1 1] [0 1]] X
K ← |1.1 Mat [[1 0] [1 ¯1]] X
KV ← |1.1 ⊂ ⊃K X
All ← |1.1 ⊂ ⊃B KV
Keys ← |1.1 ⍉ ↙2 ⍉ All
Vals ← |1.1 ⍉ ↘2 ⍉ All
Scores ← |1.1 ⌊ ÷2 Mat ⊃Keys Q
Weights ← |1.1 ⊡ ⊃(+4 ↧4 ↥¯4 Scores) Pow
Context ← |1.1 ⌊ ÷ ⊃(/+ Weights)(Mat ⊃(⍉ Vals) Weights)
H ← |1.1 + ⊃X (Mat [[1 1] [¯1 1]] Context)
F ← |1.1 ↥0 + [0 1] Mat [[1 ¯1] [¯1 2]] H
Z ← |1.1 + [¯1 0] + ⊃H (Mat [[1 0] [1 1]] F)
Output ← |1.1 + [0 1 ¯1] Mat [[1 0] [0 1] [1 ¯1]] Z
Run ← |1.1 All ≡&p Output . Pair (parse &sc) ∘
◌ ⍥Run (parse &sc) ↯0_4 0
