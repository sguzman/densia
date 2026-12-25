ReadOp ← |1.1 ⇌ [(parse &sc) (parse &sc) (parse &sc)] ⋅
Pair ← |2.1 [⊓□□]
A ← |1.1 °□ first
B ← |1.1 °□ pick 1
Kind ← |1.1 ⊡0 A
Group ← |1.1 ⊡1 A
Val ← |1.1 ⊡2 A
Threshold ← |1.1 ⊡0 B
Weight ← |1.1 ⊡ ⊃(+1 Group) B
WM ← |1.1 = ⊃(+1 Group) (⇡25 ⋅)
CM ← |1.1 = ⊃(+9 Group) (⇡25 ⋅)
SM ← |1.1 = ⊃(+17 Group) (⇡25 ⋅)
Put ← |1.1 + ⊃(× ⊃B (¬ WM))(× ⊃Val WM)
Accept ← |1.1 × ⊃(≥ ⊃Threshold Val)(≠0 Weight)
Add ← |1.1 + ⊃B (+ ⊃CM (× ⊃(× ⊃Val Weight) SM))
Fact ← |1.1 switch(B|Add) Accept .
Update ← |1.1 switch(Put|Fact) Kind .
Step ← |1.1 Update Pair ReadOp ∘
Counts ← |1.1 ↙8 ↘9
Sums ← |1.1 ↙8 ↘17
Emit ← |1.0 ≡&p ♭ ⍉ ⊟ ⊃Counts Sums
Emit ⍥Step (parse &sc) ⊂ (parse &sc) ↯24 0
