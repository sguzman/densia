Header ← ⇌ [(parse &sc) (parse &sc) (parse &sc)]
W ← ⊡0 Header
H ← ⊡1 Header
N ← ⊡2 Header
Top ← |1.1 ⊡0
Bottom ← |1.1 ⊡1
Valid ← |1.1 × ⊃(≥0 Top)(≥0 Bottom)
Flow ← |1.1 × ⊃(↧ ⊃Top (- ⊃Bottom (255 ⋅)))(Valid)
Fall ← |1.1 ⊟ ⊃(- ⊃Flow Top)(+ ⊃Flow Bottom)
LevelFlow ← |1.1 × ⊃(- ⊃(⌊ ÷2 + ⊃Top Bottom) Top)(Valid)
Level ← |1.1 ⊟ ⊃(- ⊃LevelFlow Top)(+ ⊃LevelFlow Bottom)
PairFall ← |1.1 ↯ [H W] ♭ ≡Fall ↯ [(÷2 H) 2 W]
PairLevel ← |1.1 ↯ [W H] ♭ ≡Level ↯ [(÷2 W) 2 H]
FallOdd ← |1.1 ↻ ¯1 PairFall ↻ 1
LevelEven ← |1.1 ⍉ PairLevel ⍉
LevelOdd ← |1.1 ⍉ ↻ ¯1 PairLevel ↻ 1 ⍉
Tick ← |1.1 LevelOdd LevelEven FallOdd PairFall
ReadCell ← |1.1 ⊂ ⊃(parse &sc ⋅)(∘)
Grid ← ↯ [H W] ⇌ ⍥ReadCell (× W H) []
≡&p ♭ ⍥Tick N Grid
