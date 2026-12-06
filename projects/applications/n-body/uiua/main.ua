Read ← ≡(⋕°□) ⊜□ ≠@ .
H ← Read &sc
N ← ⊢ H
T ← ⊡1 H
S ← ⍉ ↯ [N 5] ⍥(⊂ : Read &sc) N []
M ← ⊡4 S
Sq ← ×.
Delta ← ⊞- .
DX ← Delta ⊡0
DY ← Delta ⊡1
Weight ← ⁿ¯1.5 +1 + ⊃(Sq DX)(Sq DY)
Ax ← ≡(/+ × M) × ⊃DX Weight
Ay ← ≡(/+ × M) × ⊃DY Weight
VX ← + ⊃(⊡2)(×0.01 Ax)
VY ← + ⊃(⊡3)(×0.01 Ay)
X ← + ⊃(⊡0)(×0.01 VX)
Y ← + ⊃(⊡1)(×0.01 VY)
Step ← ⊂ ⊃(⊟ ⊃X Y)(⊟ ⊃VX VY)
≡&p ♭ ⌊ +0.5 ×1000000 ⍉ ⍥Step T ↙4 S
