Read ← |1.1 ⋅ parse &sc
Pair ← |2.1 [⊓□□]
A ← |1.1 °□ first
B ← |1.1 °□ pick 1
Op ← |1.1 ⊡0 A
Key ← |1.1 ⊡1 A
Val ← |1.1 ⊡2 A

Mask ← |1.1 = ⊃Key (⇡64 ⋅)
Put ← |1.1 + ⊃(× ⊃B (¬ Mask))(× ⊃(+1000001 Val) Mask)
Erase ← |1.1 × ⊃B (¬ Mask)
Keep ← |1.1 B
Update ← |1.1 switch(Put|Keep|Erase|Keep) Op .

Decode ← |1.1 ⊂ ⊃(≠0)(× ⊃(≠0)(-1000001))
Lookup ← |1.1 ⊡ ⊃Key B
Count ← |1.1 ⊂ 1 /+ ≠0 B
Result ← |1.1 switch(Decode Lookup|Decode Lookup|Decode Lookup|Count) Op .

ReadOp ← |1.1 ⇌ [(parse &sc) (parse &sc) (parse &sc)] ⋅
Apply ← |1.1 Pair ⊃A Update
Emit ← |1.0 ≡&p Result
Run ← |1.1 ⊃Emit B Apply Pair ReadOp .
◌ ⍥Run (parse &sc) ↯64 0
