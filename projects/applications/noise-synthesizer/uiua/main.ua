Seed ← |1.1 ⊡0
Filter ← |1.1 ⊡1
Gain ← |1.1 ⊡2
Feedback ← |1.1 ⊡3
NextSeed ← |1.1 ◿2147483647 ×48271 Seed
Noise ← |1.1 -255 ◿511 NextSeed
NextFilter ← |1.1 ⌊ ÷4 + ⊃(× ⊃Feedback Filter)(× ⊃(- ⊃Feedback (4 ⋅)) Noise)
Advance ← |1.1 ⊂ ⊃(⊂ ⊃NextSeed NextFilter)(↘2)
Sample ← |1.1 ⌊ ÷256 × ⊃Filter Gain

Init ← |1.1 ⊂ ⊃(⊡1)(⊂ ⊃(0 ⋅)(↘2))
Run ← |1.1 ⊃(&p Sample)(∘) Advance
Data ← ⇌ [(parse &sc) (parse &sc) (parse &sc) (parse &sc)]
◌ ⍥Run (⊡0 Data) (Init Data)
