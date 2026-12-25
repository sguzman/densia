Header ← ⇌ [(parse &sc) (parse &sc) (parse &sc)]
W ← ⊡0 Header
H ← ⊡1 Header
N ← ⊡2 Header
Xs ← +1 ×2 ◿ W ⇡ × W H
Ys ← +1 ×2 ⌊ ÷ W ⇡ × W H
Dx ← |1.1 - ⊃(⊡0)(⊡2)
Dy ← |1.1 - ⊃(⊡1)(⊡3)
Xdist ← |1.1 - ⊃(×2 ⊡0)(Xs ⋅)
Ydist ← |1.1 - ⊃(×2 ⊡1)(Ys ⋅)
Edge ← |1.1 - ⊃(× ⊃Dy Xdist)(× ⊃Dx Ydist)
BA ← |1.1 - ⊃(↙2)(↙2 ↘2)
CA ← |1.1 - ⊃(↙2)(↙2 ↘4)
Cross ← |1.1 - ⊃(× ⊃(⊡0_1)(⊡1_0))(× ⊃(⊡0_0)(⊡1_1))
Area ← |1.1 Cross ⊟ ⊃BA CA
Edges ← |1.1 ≡Edge ⊏ ⊃(⋅ [[0 1 2 3] [2 3 4 5] [4 5 0 1]]) ∘
Inside ← |1.1 × ⊃(≠0 Area)(/↧ ≥0 × ⊃Edges (± Area))

Pair ← |2.1 [⊓□□]
A ← |1.1 °□ first
B ← |1.1 °□ pick 1
Visible ← |1.1 × ⊃(Inside A)(> ⊃(⊡6 A)(⊡0 B))
NewDepth ← |1.1 + ⊃(× ⊃(⊡6 A) Visible)(× ⊃(⊡0 B)(¬ Visible))
NewColor ← |1.1 + ⊃(× ⊃(⊡7 A) Visible)(× ⊃(⊡1 B)(¬ Visible))
Update ← |1.1 ⊟ ⊃NewDepth NewColor
ReadTri ← |1.1 ⇌ [(parse &sc) (parse &sc) (parse &sc) (parse &sc) (parse &sc) (parse &sc) (parse &sc) (parse &sc)] ⋅
Run ← |1.1 Update Pair ReadTri .
Initial ← ⊟ ⊃(↯ × W H 65536)(↯ × W H 0)
≡&p ⊡1 ⍥Run N Initial
