# Fixed-point 4-3-2 feed-forward network, scale 16.
Mat ← |2.1 /+ × ⍉
Hidden ← |1.1 ↥0 + [2 ¯3 1] ⌊ ÷16 Mat [[8 ¯4 12 0] [¯8 16 4 ¯12] [0 8 ¯16 4]]
Output ← |1.1 + [1 ¯2] ⌊ ÷16 Mat [[12 ¯8 4] [¯4 8 16]] Hidden
ReadInput ← |1.1 ⇌ [(parse &sc) (parse &sc) (parse &sc) (parse &sc)] ⋅
Run ← |1.1 ⊃(≡&p Output ReadInput)(∘)
◌ ⍥Run (parse &sc) 0
